import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum AuthResultType { admin, company, candidate, unknown }

class AuthResult {
  final AuthResultType type;
  final String? token;
  AuthResult({required this.type, this.token});
}

class AuthService {
  static Future<AuthResult> login(String email, String password) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Auth/Login',
    );
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final role = data['role'] ?? data['userType'] ?? '';
      final token = data['token'];
      switch (role) {
        case 'admin':
          return AuthResult(type: AuthResultType.admin, token: token);
        case 'company':
          return AuthResult(type: AuthResultType.company, token: token);
        case 'candidate':
          return AuthResult(type: AuthResultType.candidate, token: token);
        default:
          return AuthResult(type: AuthResultType.unknown, token: token);
      }
    } else {
      throw Exception('Invalid credentials or network error');
    }
  }

  /// URL del endpoint de borrado de cuenta (método principal **DELETE**).
  /// Única fuente de verdad: candidato, cliente y supervisor deben usar solo
  /// [deleteAccount], nunca duplicar la URL en las pantallas.
  static const String deleteAccountEndpoint =
      'https://ovion-rest.azurewebsites.net/api/Auth/DeleteAccount';

  static bool _deleteAccountOk(int code) =>
      code == 200 || code == 204 || code == 202;

  static String? _deleteAccountErrorMessage(String body) {
    if (body.isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) return null;
      final m = decoded['message'] ??
          decoded['detail'] ??
          decoded['title'] ??
          decoded['error'];
      if (m != null) return m.toString();

      // Respuestas tipo API Ovion / ASP.NET: { "code", "description", "type" }
      final desc = decoded['description'];
      final code = decoded['code'];
      if (desc != null || code != null) {
        final c = code?.toString();
        final d = desc?.toString();
        if (c != null && c.isNotEmpty && d != null && d.isNotEmpty) {
          return '$c\n$d';
        }
        if (d != null && d.isNotEmpty) return d;
        if (c != null && c.isNotEmpty) return c;
      }

      final errs = decoded['errors'];
      if (errs is Map && errs.isNotEmpty) {
        final first = errs.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
    } catch (_) {}
    return null;
  }

  static String _deleteAccountStatusHint(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Petición incorrecta (400). El servidor rechazó la solicitud '
            '(cabeceras, método HTTP o cuerpo no válidos para este endpoint). '
            'Revisa el mensaje o la respuesta del servidor debajo.';
      case 429:
        return 'Demasiadas peticiones (429). El servidor limitó el tráfico; '
            'espera varios minutos y vuelve a intentar.';
      case 401:
        return 'Sesión no válida (401). Vuelve a iniciar sesión.';
      case 403:
        return 'No autorizado (403).';
      default:
        return 'Error ($statusCode)';
    }
  }

  /// Texto para mostrar en UI cuando el DELETE falla (código + mensaje + cuerpo).
  static String _deleteAccountFailureDisplay(
    int statusCode,
    String? parsedMessage,
    String rawBody,
  ) {
    final hint = parsedMessage ?? _deleteAccountStatusHint(statusCode);
    final buf = StringBuffer('HTTP $statusCode');
    if (hint.isNotEmpty) {
      buf.writeln();
      buf.writeln();
      buf.write(hint);
    }
    // Si ya mostramos texto parseado del JSON, no repetir el mismo cuerpo crudo.
    final raw = rawBody.trim();
    if (raw.isNotEmpty && parsedMessage == null) {
      buf.writeln();
      buf.writeln();
      buf.write('Server response:');
      buf.writeln();
      buf.write(raw.length > 800 ? '${raw.substring(0, 800)}…' : raw);
    }
    return buf.toString();
  }

  /// Registra en consola (solo **debug**) el rechazo completo del servidor.
  static void _logDeleteRejected(String intento, http.Response r) {
    if (!kDebugMode) return;
    debugPrint('');
    debugPrint('── DeleteAccount RECHAZADO: $intento ──');
    debugPrint('HTTP ${r.statusCode} ${r.reasonPhrase}');
    debugPrint('URL: ${r.request?.url}');
    debugPrint('Cuerpo respuesta (completo):');
    debugPrint(r.body, wrapWidth: 2000);
    debugPrint('── fin rechazo ──');
    debugPrint('');
  }

  /// Elimina la cuenta en [deleteAccountEndpoint] con **solo** `DELETE`.
  ///
  /// Cabeceras: `Authorization: Bearer <token>` y `Accept: application/json`.
  /// Sin cuerpo. La palabra "DELETE" en la UI solo habilita el botón.
  static Future<DeleteAccountResult> deleteAccount(String token) async {
    final url = Uri.parse(deleteAccountEndpoint);
    var bearer = token.trim();
    if (bearer.toLowerCase().startsWith('bearer ')) {
      bearer = bearer.substring(7).trim();
    }
    final authHeaders = <String, String>{
      'Authorization': 'Bearer $bearer',
      'Accept': 'application/json',
    };

    try {
      if (kDebugMode) {
        debugPrint('[AuthService.deleteAccount] DELETE $url');
      }

      final delResp = await http.delete(url, headers: authHeaders);
      if (_deleteAccountOk(delResp.statusCode)) {
        return DeleteAccountResult(success: true);
      }
      if (!_deleteAccountOk(delResp.statusCode)) {
        _logDeleteRejected('DELETE', delResp);
      }

      final bestMsg = _deleteAccountErrorMessage(delResp.body);
      final lastCode = delResp.statusCode;

      return DeleteAccountResult(
        success: false,
        message: _deleteAccountFailureDisplay(
          lastCode,
          bestMsg,
          delResp.body,
        ),
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[AuthService.deleteAccount] excepción: $e');
        debugPrint('$st');
      }
      return DeleteAccountResult(
        success: false,
        message:
            'Network or client error (no HTTP response):\n\n${e.toString()}',
      );
    }
  }
}

class DeleteAccountResult {
  final bool success;
  final String? message;

  DeleteAccountResult({required this.success, this.message});
}
