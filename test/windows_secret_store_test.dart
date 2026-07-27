import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_atlas/services/windows_secret_store.dart';

void main() {
  late Directory tempDir;
  late File storeFile;
  late WindowsSecretStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('atlas_secret_store_');
    storeFile = File(p.join(tempDir.path, 'secrets.json'));
    store = WindowsSecretStore(
      fileOverride: storeFile,
      protectOverride: (value) => value,
      unprotectOverride: utf8.decode,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('writes atomically and retains the previous valid backup', () async {
    await store.write('token', 'first');
    await store.write('token', 'second');

    expect(await store.read('token'), 'second');
    final backup = File('${storeFile.path}.bak');
    expect(await backup.exists(), isTrue);
    final backupJson = jsonDecode(await backup.readAsString()) as Map;
    expect(utf8.decode(base64Decode('${backupJson['token']}')), 'first');
    expect(await File('${storeFile.path}.tmp').exists(), isFalse);
  });

  test('quarantines corruption and recovers the valid backup', () async {
    await store.write('token', 'first');
    await store.write('token', 'second');
    await storeFile.writeAsString('{broken', flush: true);

    expect(await store.read('token'), 'first');
    expect(store.lastCorruption?.backupRecovered, isTrue);
    expect(await File(store.lastCorruption!.quarantinedPath).exists(), isTrue);
  });

  test('surfaces explicit corruption when no valid backup remains', () async {
    await store.write('token', 'first');
    await store.write('token', 'second');
    await storeFile.writeAsString('{broken', flush: true);
    await File('${storeFile.path}.bak').writeAsString('{also broken');

    await expectLater(
      store.read('token'),
      throwsA(
        isA<SecretStoreCorruptionException>().having(
          (error) => error.backupRecovered,
          'backupRecovered',
          isFalse,
        ),
      ),
    );
    expect(store.lastCorruption?.backupRecovered, isFalse);
  });
}
