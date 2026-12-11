import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/paintings_service.dart';
import '../utils/json_response.dart';
import '../utils/request_utils.dart';

const _uniqueMessage = 'Ya existe un cuadro con ese título para ese artista.';
const _artistNotFoundMessage = 'El artista indicado en artistId no existe.';

void registerPaintingRoutes(Router router, PaintingsService service) {
  // GET /api/paintings            (filtro opcional: ?artistId=1)
  router.get('/api/paintings', (Request request) {
    int? artistId;
    final rawArtistId = request.url.queryParameters['artistId'];

    if (rawArtistId != null) {
      artistId = parseId(rawArtistId);
      if (artistId == null) return invalidIdResponse();
    }

    return guarded(() async {
      final paintings = await service.getAllPaintings(artistId: artistId);

      return jsonResponse({
        'total': paintings.length,
        'data': paintings.map((p) => p.toJson()).toList(),
      });
    });
  });

  // GET /api/paintings/:id
  router.get('/api/paintings/<id>', (Request request, String id) {
    final paintingId = parseId(id);
    if (paintingId == null) return invalidIdResponse();

    return guarded(() async {
      final painting = await service.getPaintingById(paintingId);

      if (painting == null) return notFoundResponse('Cuadro no encontrado.');

      return jsonResponse({'data': painting.toJson()});
    });
  });

  // POST /api/paintings
  router.post('/api/paintings', (Request request) async {
    final parsed = await readJsonBody(request);
    if (parsed.errorResponse != null) return parsed.errorResponse!;

    final body = parsed.data!;

    return guarded(() async {
      final painting = await service.createPainting(
        title: body['title'],
        year: body['year'],
        technique: body['technique'],
        artistId: body['artistId'],
      );

      return jsonResponse(
        {'data': painting.toJson()},
        statusCode: 201,
        headers: {'location': '/api/paintings/${painting.id}'},
      );
    },
        uniqueMessage: _uniqueMessage,
        foreignKeyMessage: _artistNotFoundMessage,
        foreignKeyStatus: 400);
  });

  // PUT /api/paintings/:id
  router.put('/api/paintings/<id>', (Request request, String id) async {
    final paintingId = parseId(id);
    if (paintingId == null) return invalidIdResponse();

    final parsed = await readJsonBody(request);
    if (parsed.errorResponse != null) return parsed.errorResponse!;

    final body = parsed.data!;

    return guarded(() async {
      final painting = await service.updatePainting(
        id: paintingId,
        title: body['title'],
        year: body['year'],
        technique: body['technique'],
        artistId: body['artistId'],
      );

      if (painting == null) return notFoundResponse('Cuadro no encontrado.');

      return jsonResponse({'data': painting.toJson()});
    },
        uniqueMessage: _uniqueMessage,
        foreignKeyMessage: _artistNotFoundMessage,
        foreignKeyStatus: 400);
  });

  // DELETE /api/paintings/:id
  router.delete('/api/paintings/<id>', (Request request, String id) {
    final paintingId = parseId(id);
    if (paintingId == null) return invalidIdResponse();

    return guarded(() async {
      final deleted = await service.deletePainting(paintingId);

      if (!deleted) return notFoundResponse('Cuadro no encontrado.');

      return Response(204);
    });
  });
}
