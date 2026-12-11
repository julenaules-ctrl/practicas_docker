import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/painting.dart';

class PaintingsRepository {
  final PostgresDatabase _database;

  PaintingsRepository(this._database);

  // Columnas devueltas (incluye el nombre del artista).
  static const _columns = '''
    p.id,
    p.title,
    p.year,
    p.technique,
    p.artist_id,
    a.name AS artist_name,
    p.created_at
  ''';

  // Obtener todos los cuadros, opcionalmente filtrados por artista.
  Future<List<Painting>> findAll({int? artistId}) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT $_columns
        FROM public.paintings p
        JOIN public.artists a ON a.id = p.artist_id
        WHERE (CAST(@artist_id AS BIGINT) IS NULL OR p.artist_id = @artist_id)
        ORDER BY p.id
        '''),
      parameters: {'artist_id': artistId},
    );

    return [for (final row in result) Painting.fromMap(row.toColumnMap())];
  }

  // Buscar un cuadro por identificador.
  Future<Painting?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT $_columns
        FROM public.paintings p
        JOIN public.artists a ON a.id = p.artist_id
        WHERE p.id = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return Painting.fromMap(result.first.toColumnMap());
  }

  // Crear un cuadro.
  Future<Painting> create({
    required String title,
    int? year,
    String? technique,
    required int artistId,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        WITH p AS (
          INSERT INTO public.paintings (title, year, technique, artist_id)
          VALUES (@title, CAST(@year AS SMALLINT), @technique, @artist_id)
          RETURNING *
        )
        SELECT $_columns
        FROM p
        JOIN public.artists a ON a.id = p.artist_id
        '''),
      parameters: {
        'title': title,
        'year': year,
        'technique': technique,
        'artist_id': artistId,
      },
    );

    return Painting.fromMap(result.first.toColumnMap());
  }

  // Actualizar un cuadro.
  Future<Painting?> update({
    required int id,
    required String title,
    int? year,
    String? technique,
    required int artistId,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        WITH p AS (
          UPDATE public.paintings
          SET title = @title,
              year = CAST(@year AS SMALLINT),
              technique = @technique,
              artist_id = @artist_id
          WHERE id = @id
          RETURNING *
        )
        SELECT $_columns
        FROM p
        JOIN public.artists a ON a.id = p.artist_id
        '''),
      parameters: {
        'id': id,
        'title': title,
        'year': year,
        'technique': technique,
        'artist_id': artistId,
      },
    );

    if (result.isEmpty) {
      return null;
    }

    return Painting.fromMap(result.first.toColumnMap());
  }

  // Eliminar un cuadro. Devuelve false si no existe.
  Future<bool> delete(int id) async {
    final result = await _database.pool.execute(
      Sql.named('DELETE FROM public.paintings WHERE id = @id RETURNING id'),
      parameters: {'id': id},
    );

    return result.isNotEmpty;
  }
}
