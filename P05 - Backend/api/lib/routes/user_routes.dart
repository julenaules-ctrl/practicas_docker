import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/users_service.dart';
import '../utils/json_response.dart';

void registerUserRoutes(
  Router router,
  UsersService service,
) {

  // Obtener todos los usuarios.
  router.get('/api/users', (Request request) {

    final users = service.getAllUsers();

    return jsonResponse({
      'total': users.length,
      'data': users.map((user) => user.toJson()).toList(),
    });
  });

  // Obtener un usuario por ID.
  router.get('/api/users/<id>', (
    Request request,
    String id,
  ) {

    final userId = int.tryParse(id);

    if (userId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    final user = service.getUserById(userId);

    if (user == null) {
      return jsonResponse(
        {'error': 'Usuario no encontrado.'},
        statusCode: 404,
      );
    }

    return jsonResponse({
      'data': user.toJson(),
    });
  });

  // Crear un usuario.
  router.post('/api/users', (Request request) async {

    final contentType =
        request.headers['content-type'] ?? '';

    if (!contentType.toLowerCase().contains('application/json')) {
      return jsonResponse(
        {'error': 'Se requiere Content-Type application/json.'},
        statusCode: 415,
      );
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(await request.readAsString());
    } on FormatException {
      return jsonResponse(
        {'error': 'El cuerpo de la petición no contiene JSON válido.'},
        statusCode: 400,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return jsonResponse(
        {'error': 'Se esperaba un objeto JSON.'},
        statusCode: 400,
      );
    }

    final name = decoded['name'];
    final email = decoded['email'];

    if (name is! String || email is! String) {
      return jsonResponse(
        {'error': 'Los campos name y email son obligatorios.'},
        statusCode: 400,
      );
    }

    try {
      final user = service.createUser(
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
    }
  });
}