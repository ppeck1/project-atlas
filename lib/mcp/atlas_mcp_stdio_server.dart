import 'dart:convert';

import '../app/build_metadata.dart';
import 'atlas_mcp_server.dart';

class AtlasMcpJsonRpcServer {
  static const maxRequestBytes = 1024 * 1024;
  final AtlasMcpAdapter adapter;

  const AtlasMcpJsonRpcServer(this.adapter);

  Future<Map<String, Object?>?> handleJson(String line) async {
    if (utf8.encode(line).length > maxRequestBytes) {
      return _error(
        null,
        -32600,
        'Invalid Request',
        'Request exceeds the $maxRequestBytes byte limit.',
      );
    }
    Object? decoded;
    try {
      decoded = jsonDecode(line);
    } catch (_) {
      return _error(null, -32700, 'Parse error', 'Malformed JSON.');
    }
    if (decoded is! Map) {
      return _error(null, -32600, 'Invalid Request', 'Request must be a map.');
    }
    return handle(decoded.map((key, value) => MapEntry('$key', value)));
  }

  Future<Map<String, Object?>?> handle(Map<String, Object?> request) async {
    final isNotification =
        !request.containsKey('id') && request['method'] is String;
    final id = request['id'];
    final envelopeError = _validateEnvelope(request);
    if (envelopeError != null) {
      return isNotification
          ? null
          : _error(id, -32600, 'Invalid Request', envelopeError);
    }
    final method = request['method'];
    if (method is! String || method.trim().isEmpty) {
      return isNotification
          ? null
          : _error(id, -32600, 'Invalid Request', 'Missing method.');
    }
    try {
      Map<String, Object?> response;
      switch (method) {
        case 'initialize':
          response = _result(id, {
            'protocolVersion': '2025-06-18',
            'serverInfo': {'name': 'project-atlas', 'version': atlasBuildName},
            'capabilities': {
              'tools': {'listChanged': false},
            },
          });
          break;
        case 'tools/list':
          response = _result(id, {
            'tools': adapter.listTools().map((tool) => tool.toJson()).toList(),
          });
          break;
        case 'notifications/initialized':
          return null;
        case 'tools/call':
          final params = _params(request['params']);
          final name = _string(params['name']);
          if (name == null) {
            response = _error(
              id,
              -32602,
              'Invalid params',
              'Tool name required.',
            );
            break;
          }
          if (params.containsKey('arguments') && params['arguments'] is! Map) {
            response = _error(
              id,
              -32602,
              'Invalid params',
              'Tool arguments must be an object.',
            );
            break;
          }
          final arguments = _params(params['arguments']);
          final result = await adapter.callTool(name, arguments);
          response = _result(id, result.toJson());
          break;
        default:
          response = _error(id, -32601, 'Method not found', method);
      }
      return isNotification ? null : response;
    } on FormatException catch (error) {
      return isNotification
          ? null
          : _error(id, -32602, 'Invalid params', error.message);
    } catch (_) {
      return isNotification
          ? null
          : _error(id, -32603, 'Internal error', 'internal_error');
    }
  }

  String? _validateEnvelope(Map<String, Object?> request) {
    const allowed = {'jsonrpc', 'id', 'method', 'params'};
    if (request.keys.any((key) => !allowed.contains(key))) {
      return 'Request contains unknown envelope fields.';
    }
    if (request['jsonrpc'] != '2.0') return 'jsonrpc must equal "2.0".';
    if (request.containsKey('id')) {
      final id = request['id'];
      if (id != null && id is! String && id is! num) {
        return 'id must be a string, number, or null.';
      }
    }
    if (request.containsKey('params') && request['params'] is! Map) {
      return 'params must be an object.';
    }
    return null;
  }

  Map<String, Object?> _result(Object? id, Object? result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  Map<String, Object?> _error(
    Object? id,
    int code,
    String message,
    String data,
  ) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message, 'data': data},
  };

  Map<String, Object?> _params(Object? value) {
    if (value == null) return const {};
    if (value is! Map) {
      throw const FormatException('Parameters must be an object.');
    }
    return value.map((key, value) => MapEntry('$key', value));
  }

  String? _string(Object? value) {
    if (value == null) return null;
    final trimmed = '$value'.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
