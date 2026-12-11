import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';

import 'json_response.dart';

// ===================================
// LECTURA DEL CUERPO JSON
// ===================================

class JsonBodyResult {
  final Map<String, dynamic>? data;
  final Response? errorResponse;

  const JsonBodyResult.success(this.data) : errorResponse = null;

  const JsonBodyResult.failure(this.errorResponse) : data = null;
}

Future<JsonBodyResult> readJsonBody(Request request) async {
  // Comprobar Content-Type.
  final contentType = request.headers['content-type'] ?? '';

  if (!contentType.toLowerCase().contains('application/json')) {
    return JsonBodyResult.failure(
      jsonResponse({
        'error': 'Se requiere Content-Type application/json.',
      }, statusCode: 415),
    );
  }

  // Decodificar JSON.
  dynamic decoded;

  try {
    decoded = jsonDecode(await request.readAsString());
  } on FormatException {
    return JsonBodyResult.failure(
      jsonResponse({
        'error': 'El cuerpo no contiene JSON válido.',
      }, statusCode: 400),
    );
  }

  // Comprobar que sea un objeto JSON.
  if (decoded is! Map<String, dynamic>) {
    return JsonBodyResult.failure(
      jsonResponse({'error': 'Se esperaba un objeto JSON.'}, statusCode: 400),
    );
  }

  return JsonBodyResult.success(decoded);
}

// ===================================
// IDENTIFICADORES
// ===================================

// Devuelve null si el identificador de la ruta no es un entero.
int? parseId(String raw) => int.tryParse(raw);

Response invalidIdResponse() {
  return jsonResponse({
    'error': 'El identificador no es válido.',
  }, statusCode: 400);
}

Response notFoundResponse(String message) {
  return jsonResponse({'error': message}, statusCode: 404);
}

// ===================================
// GESTIÓN DE ERRORES
// ===================================

// Ejecuta la acción y traduce los errores a respuestas HTTP.
//  - ArgumentError (validación)        -> 400
//  - 23505 unique_violation            -> 409 (uniqueMessage)
//  - 23503 foreign_key_violation       -> foreignKeyStatus (foreignKeyMessage)
//  - 23514 check_violation             -> 400
//  - resto                             -> 500
Future<Response> guarded(
  Future<Response> Function() action, {
  String uniqueMessage = 'Ya existe un registro con esos datos.',
  String foreignKeyMessage = 'Violación de integridad referencial.',
  int foreignKeyStatus = 409,
}) async {
  try {
    return await action();
  } on ArgumentError catch (error) {
    return jsonResponse({'error': error.message.toString()}, statusCode: 400);
  } catch (error) {
    stderr.writeln('Error en la API: $error');

    if (error is ServerException) {
      switch (error.code) {
        case '23505':
          return jsonResponse({'error': uniqueMessage}, statusCode: 409);
        case '23503':
          return jsonResponse({
            'error': foreignKeyMessage,
          }, statusCode: foreignKeyStatus);
        case '23514':
          return jsonResponse({
            'error': 'Los datos no cumplen las restricciones de la base de datos.',
          }, statusCode: 400);
      }
    }

    return jsonResponse({
      'error': 'Error interno del servidor.',
    }, statusCode: 500);
  }
}
