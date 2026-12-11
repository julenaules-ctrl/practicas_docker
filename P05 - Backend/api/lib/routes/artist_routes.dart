import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/artists_service.dart';
import '../services/paintings_service.dart';
import '../utils/json_response.dart';
import '../utils/request_utils.dart';

const _uniqueMessage = 'Ya existe un artista con ese nombre.';
const _deleteBlockedMessage =
    'No se puede eliminar el artista porque tiene cuadros asociados.';

void registerArtistRoutes(
  Router router,
  ArtistsService service,
  PaintingsService paintingsService,
) {
  // GET /api/artists
  router.get('/api/artists', (Request request) {
    return guarded(() async {
      final artists = await service.getAllArtists();

      return jsonResponse({
        'total': artists.length,
        'data': artists.map((a) => a.toJson()).toList(),
      });
    });
  });

  // GET /api/artists/:id
  router.get('/api/artists/<id>', (Request request, String id) {
    final artistId = parseId(id);
    if (artistId == null) return invalidIdResponse();

    return guarded(() async {
      final artist = await service.getArtistById(artistId);

      if (artist == null) return notFoundResponse('Artista no encontrado.');

      return jsonResponse({'data': artist.toJson()});
    });
  });

  // GET /api/artists/:id/paintings
  router.get('/api/artists/<id>/paintings', (Request request, String id) {
    final artistId = parseId(id);
    if (artistId == null) return invalidIdResponse();

    return guarded(() async {
      final artist = await service.getArtistById(artistId);

      if (artist == null) return notFoundResponse('Artista no encontrado.');

      final paintings = await paintingsService.getAllPaintings(
        artistId: artistId,
      );

      return jsonResponse({
        'total': paintings.length,
        'data': paintings.map((p) => p.toJson()).toList(),
      });
    });
  });

  // POST /api/artists
  router.post('/api/artists', (Request request) async {
    final parsed = await readJsonBody(request);
    if (parsed.errorResponse != null) return parsed.errorResponse!;

    final body = parsed.data!;

    return guarded(() async {
      final artist = await service.createArtist(
        name: body['name'],
        nationality: body['nationality'],
        birthDate: body['birthDate'],
        deathDate: body['deathDate'],
      );

      return jsonResponse(
        {'data': artist.toJson()},
        statusCode: 201,
        headers: {'location': '/api/artists/${artist.id}'},
      );
    }, uniqueMessage: _uniqueMessage);
  });

  // PUT /api/artists/:id
  router.put('/api/artists/<id>', (Request request, String id) async {
    final artistId = parseId(id);
    if (artistId == null) return invalidIdResponse();

    final parsed = await readJsonBody(request);
    if (parsed.errorResponse != null) return parsed.errorResponse!;

    final body = parsed.data!;

    return guarded(() async {
      final artist = await service.updateArtist(
        id: artistId,
        name: body['name'],
        nationality: body['nationality'],
        birthDate: body['birthDate'],
        deathDate: body['deathDate'],
      );

      if (artist == null) return notFoundResponse('Artista no encontrado.');

      return jsonResponse({'data': artist.toJson()});
    }, uniqueMessage: _uniqueMessage);
  });

  // DELETE /api/artists/:id
  router.delete('/api/artists/<id>', (Request request, String id) {
    final artistId = parseId(id);
    if (artistId == null) return invalidIdResponse();

    return guarded(() async {
      final deleted = await service.deleteArtist(artistId);

      if (!deleted) return notFoundResponse('Artista no encontrado.');

      return Response(204);
    }, foreignKeyMessage: _deleteBlockedMessage, foreignKeyStatus: 409);
  });
}
