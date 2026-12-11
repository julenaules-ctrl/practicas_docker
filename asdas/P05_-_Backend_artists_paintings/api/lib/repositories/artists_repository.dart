import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/artist.dart';

class ArtistsRepository {
  final PostgresDatabase _database;

  ArtistsRepository(this._database);

  // Columnas devueltas (las fechas se formatean como texto YYYY-MM-DD).
  static const _columns = '''
    id,
    name,
    nationality,
    to_char(birth_date, 'YYYY-MM-DD') AS birth_date,
    to_char(death_date, 'YYYY-MM-DD') AS death_date,
    created_at
  ''';

  // Obtener todos los artistas.
  Future<List<Artist>> findAll() async {
    final result = await _database.pool.execute('''
      SELECT $_columns
      FROM public.artists
      ORDER BY id
      ''');

    return [for (final row in result) Artist.fromMap(row.toColumnMap())];
  }

  // Buscar un artista por identificador.
  Future<Artist?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT $_columns
        FROM public.artists
        WHERE id = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return Artist.fromMap(result.first.toColumnMap());
  }

  // Crear un artista.
  Future<Artist> create({
    required String name,
    String? nationality,
    String? birthDate,
    String? deathDate,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.artists (name, nationality, birth_date, death_date)
        VALUES (
          @name,
          @nationality,
          CAST(CAST(@birth_date AS TEXT) AS DATE),
          CAST(CAST(@death_date AS TEXT) AS DATE)
        )
        RETURNING $_columns
        '''),
      parameters: {
        'name': name,
        'nationality': nationality,
        'birth_date': birthDate,
        'death_date': deathDate,
      },
    );

    return Artist.fromMap(result.first.toColumnMap());
  }

  // Actualizar un artista.
  Future<Artist?> update({
    required int id,
    required String name,
    String? nationality,
    String? birthDate,
    String? deathDate,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.artists
        SET name = @name,
            nationality = @nationality,
            birth_date = CAST(CAST(@birth_date AS TEXT) AS DATE),
            death_date = CAST(CAST(@death_date AS TEXT) AS DATE)
        WHERE id = @id
        RETURNING $_columns
        '''),
      parameters: {
        'id': id,
        'name': name,
        'nationality': nationality,
        'birth_date': birthDate,
        'death_date': deathDate,
      },
    );

    if (result.isEmpty) {
      return null;
    }

    return Artist.fromMap(result.first.toColumnMap());
  }

  // Eliminar un artista. Devuelve false si no existe.
  Future<bool> delete(int id) async {
    final result = await _database.pool.execute(
      Sql.named('DELETE FROM public.artists WHERE id = @id RETURNING id'),
      parameters: {'id': id},
    );

    return result.isNotEmpty;
  }
}
