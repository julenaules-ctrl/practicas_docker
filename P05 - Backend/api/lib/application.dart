import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'repositories/users_repository.dart';
import 'services/users_service.dart';
import 'routes/health_routes.dart';
import 'routes/user_routes.dart';
import 'utils/json_response.dart';

Handler createHandler() {

  // Configuración del router.
  final router = Router(
    notFoundHandler: (Request request) {
      return jsonResponse(
        {
          'error': 'Ruta no encontrada.',
          'path': '/${request.url.path}',
        },
        statusCode: 404,
      );
    },
  );

  // Inicializar las dependencias.
  final repository = UsersRepository();
  final service = UsersService(repository);

  // Registrar las rutas.
  registerHealthRoutes(router);
  registerUserRoutes(router, service);

  // Construir la aplicación Shelf.
  return const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);
}