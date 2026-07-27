import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:win32/win32.dart';

/// Small persistent store for integration credentials protected by the current
/// Windows user's DPAPI key. The file holds ciphertext only.
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecretStoreCorruptionException implements Exception {
  final String quarantinedPath;
  final bool backupRecovered;

  const SecretStoreCorruptionException({
    required this.quarantinedPath,
    required this.backupRecovered,
  });

  @override
  String toString() =>
      'The encrypted secret store was corrupt and quarantined. '
      'backupRecovered=$backupRecovered';
}

class SecretStoreCorruptionState {
  final String quarantinedPath;
  final bool backupRecovered;
  final DateTime detectedAt;

  const SecretStoreCorruptionState({
    required this.quarantinedPath,
    required this.backupRecovered,
    required this.detectedAt,
  });
}

class WindowsSecretStore implements SecretStore {
  static const _fileName = 'atlas_secure_secrets.json';
  static const _description = 'Project Atlas integration secret';
  static const _maxStoreBytes = 1024 * 1024;

  final File? fileOverride;
  final List<int> Function(List<int>)? protectOverride;
  final String Function(List<int>)? unprotectOverride;
  SecretStoreCorruptionState? lastCorruption;

  WindowsSecretStore({
    this.fileOverride,
    this.protectOverride,
    this.unprotectOverride,
  });

  @override
  Future<String?> read(String key) async {
    final values = await _readValues();
    final encoded = values[key];
    if (encoded is! String || encoded.isEmpty) return null;
    try {
      return _decodeProtectedValue(encoded);
    } catch (_) {
      final recovered = await _recoverCorruptStore(await _file());
      final backupValue = recovered[key];
      if (backupValue is! String || backupValue.isEmpty) return null;
      try {
        return _decodeProtectedValue(backupValue);
      } catch (_) {
        throw SecretStoreCorruptionException(
          quarantinedPath: lastCorruption!.quarantinedPath,
          backupRecovered: false,
        );
      }
    }
  }

  @override
  Future<void> write(String key, String value) async {
    final values = await _readValues();
    values[key] = base64Encode(
      protectOverride?.call(utf8.encode(value)) ?? _protect(utf8.encode(value)),
    );
    await _writeValues(values);
  }

  @override
  Future<void> delete(String key) async {
    final values = await _readValues();
    if (values.remove(key) != null) await _writeValues(values);
  }

  Future<File> _file() async {
    if (fileOverride != null) return fileOverride!;
    final support = await getApplicationSupportDirectory();
    return File(p.join(support.path, _fileName));
  }

  Future<Map<String, Object?>> _readValues() async {
    final file = await _file();
    if (!await file.exists()) return <String, Object?>{};
    try {
      return await _decodeStoreFile(file);
    } catch (_) {
      return _recoverCorruptStore(file);
    }
  }

  Future<void> _writeValues(Map<String, Object?> values) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    final backup = File('${file.path}.bak');
    if (await temporary.exists()) await temporary.delete();
    await temporary.writeAsString(jsonEncode(values), flush: true);
    var movedPrimary = false;
    try {
      if (await file.exists()) {
        if (await backup.exists()) await backup.delete();
        await file.rename(backup.path);
        movedPrimary = true;
      }
      await temporary.rename(file.path);
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      if (movedPrimary && !await file.exists() && await backup.exists()) {
        await backup.rename(file.path);
      }
      rethrow;
    }
  }

  Future<Map<String, Object?>> _decodeStoreFile(File file) async {
    final length = await file.length();
    if (length > _maxStoreBytes) {
      throw const FormatException('Secret store exceeds its byte limit.');
    }
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map) {
      throw const FormatException('Secret store root must be an object.');
    }
    final values = Map<String, Object?>.from(decoded);
    if (values.values.any((value) => value is! String)) {
      throw const FormatException('Secret store values must be ciphertext.');
    }
    return values;
  }

  Future<Map<String, Object?>> _recoverCorruptStore(File file) async {
    final timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    final quarantine = File('${file.path}.corrupt-$timestamp');
    if (await file.exists()) await file.rename(quarantine.path);
    final backup = File('${file.path}.bak');
    try {
      final recovered = await _decodeStoreFile(backup);
      await _writeValues(recovered);
      lastCorruption = SecretStoreCorruptionState(
        quarantinedPath: quarantine.path,
        backupRecovered: true,
        detectedAt: DateTime.now(),
      );
      return recovered;
    } catch (_) {
      lastCorruption = SecretStoreCorruptionState(
        quarantinedPath: quarantine.path,
        backupRecovered: false,
        detectedAt: DateTime.now(),
      );
      throw SecretStoreCorruptionException(
        quarantinedPath: quarantine.path,
        backupRecovered: false,
      );
    }
  }

  String _decodeProtectedValue(String encoded) =>
      unprotectOverride?.call(base64Decode(encoded)) ??
      _unprotect(base64Decode(encoded));

  List<int> _protect(List<int> value) => _crypt(value, protect: true);
  String _unprotect(List<int> value) => utf8.decode(_crypt(value));

  List<int> _crypt(List<int> value, {bool protect = false}) {
    if (!Platform.isWindows) {
      throw UnsupportedError('Windows DPAPI is required for secret storage.');
    }
    final input = calloc<CRYPT_INTEGER_BLOB>();
    final output = calloc<CRYPT_INTEGER_BLOB>();
    final inputBytes = calloc<Uint8>(value.length);
    final description = protect ? _description.toNativeUtf16() : nullptr;
    final outputDescription = calloc<Pointer<Utf16>>();
    try {
      input.ref
        ..cbData = value.length
        ..pbData = inputBytes;
      inputBytes.asTypedList(value.length).setAll(0, value);
      final ok = protect
          ? CryptProtectData(
              input,
              description.cast<Utf16>(),
              nullptr.cast<CRYPT_INTEGER_BLOB>(),
              nullptr,
              nullptr.cast<CRYPTPROTECT_PROMPTSTRUCT>(),
              1,
              output,
            )
          : CryptUnprotectData(
              input,
              outputDescription,
              nullptr.cast<CRYPT_INTEGER_BLOB>(),
              nullptr,
              nullptr.cast<CRYPTPROTECT_PROMPTSTRUCT>(),
              1,
              output,
            );
      if (ok == 0) throw WindowsException(HRESULT_FROM_WIN32(GetLastError()));
      return List<int>.from(output.ref.pbData.asTypedList(output.ref.cbData));
    } finally {
      if (output.ref.pbData != nullptr) LocalFree(output.ref.pbData);
      if (outputDescription.value != nullptr)
        LocalFree(outputDescription.value);
      calloc.free(description);
      calloc.free(outputDescription);
      calloc.free(inputBytes);
      calloc.free(output);
      calloc.free(input);
    }
  }
}

/// Test-only implementation that keeps protected values out of the filesystem.
class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
