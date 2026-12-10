
import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/users_service.dart';
import '../utils/json_response.dart';


// ===================================
// REGISTRO DE RUTAS
// ===================================

void registerUserRoutes(
  Router router,
  UsersService service,
) {

  // ---------------------------------
  // GET /api/users
  // Obtener todos los usuarios.
  // ---------------------------------

  router.get('/api/users', (Request request) async {
    try {
      final users = await service.getAllUsers();

      return jsonResponse({
        'total': users.length,
        'data': users.map((user) => user.toJson()).toList(),
      });

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // GET /api/users/:id
  // Obtener un usuario por ID.
  // ---------------------------------

  router.get('/api/users/<id>', (
    Request request,
    String id,
  ) async {
    final userId = int.tryParse(id);

    if (userId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final user = await service.getUserById(userId);

      if (user == null) {
        return jsonResponse(
          {'error': 'Usuario no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': user.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // POST /api/users
  // Crear un usuario.
  // ---------------------------------

  router.post('/api/users', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final name = body['name'];
    final email = body['email'];

    if (name is! String || email is! String) {
      return jsonResponse(
        {'error': 'Los campos name y email son obligatorios.'},
        statusCode: 400,
      );
    }

    try {
      final user = await service.createUser(
        name: name,
        email: email,
      );

      return jsonResponse(
        {'data': user.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/users/${user.id}',
        },
      );

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // PUT /api/users/:id
  // Actualizar un usuario.
  // ---------------------------------

  router.put('/api/users/<id>', (
    Request request,
    String id,
  ) async {
    final userId = int.tryParse(id);

    if (userId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final name = body['name'];
    final email = body['email'];

    if (name is! String || email is! String) {
      return jsonResponse(
        {'error': 'Los campos name y email son obligatorios.'},
        statusCode: 400,
      );
    }

    try {
      final user = await service.updateUser(
        id: userId,
        name: name,
        email: email,
      );

      if (user == null) {
        return jsonResponse(
          {'error': 'Usuario no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': user.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });
}


// ===================================
// VALIDACIÓN DEL CUERPO JSON
// ===================================

class _JsonBodyResult {
  final Map<String, dynamic>? data;
  final Response? errorResponse;

  const _JsonBodyResult.success(this.data)
      : errorResponse = null;

  const _JsonBodyResult.failure(this.errorResponse)
      : data = null;
}

Future<_JsonBodyResult> _readJsonBody(
  Request request,
) async {

  // Comprobar Content-Type.
  final contentType = request.headers['content-type'] ?? '';

  if (!contentType.toLowerCase().contains('application/json')) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se requiere Content-Type application/json.'},
        statusCode: 415,
      ),
    );
  }

  // Decodificar JSON.
  dynamic decoded;

  try {
    decoded = jsonDecode(await request.readAsString());

  } on FormatException {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'El cuerpo no contiene JSON válido.'},
        statusCode: 400,
      ),
    );
  }

  // Comprobar que sea un objeto JSON.
  if (decoded is! Map<String, dynamic>) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se esperaba un objeto JSON.'},
        statusCode: 400,
      ),
    );
  }

  return _JsonBodyResult.success(decoded);
}


// ===================================
// GESTIÓN DE ERRORES
// ===================================

Response _handleError(Object error) {
  stderr.writeln('Error en UsersRepository/UsersService: $error');

  // Correo electrónico duplicado.
  if (error is ServerException && error.code == '23505') {
    return jsonResponse(
      {
        'error': 'Ya existe un usuario con ese correo electrónico.',
      },
      statusCode: 409,
    );
  }

  // Error interno.
  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}
