import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'routes/health_routes.dart';
import 'routes/artist_routes.dart';
import 'routes/painting_routes.dart';

import 'services/artists_service.dart';
import 'services/paintings_service.dart';

Handler createHandler({
  required ArtistsService artistsService,
  required PaintingsService paintingsService,
}) {
  // Crear el router.
  final router = Router(
    notFoundHandler: (Request request) {
      return Response(
        404,
        body: 'Ruta no encontrada: /${request.url.path}',
      );
    },
  );

  // Registrar las rutas.
  registerHealthRoutes(router);

  registerArtistRoutes(router, artistsService, paintingsService);
  registerPaintingRoutes(router, paintingsService);

  // Construir la aplicación Shelf.
  return const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);
}