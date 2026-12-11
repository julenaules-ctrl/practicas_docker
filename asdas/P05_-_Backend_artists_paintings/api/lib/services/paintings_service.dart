import '../models/painting.dart';
import '../repositories/paintings_repository.dart';

class PaintingsService {
  final PaintingsRepository _repository;

  PaintingsService(this._repository);

  Future<List<Painting>> getAllPaintings({int? artistId}) {
    if (artistId != null) _validateId(artistId);
    return _repository.findAll(artistId: artistId);
  }

  Future<Painting?> getPaintingById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  Future<Painting> createPainting({
    required Object? title,
    Object? year,
    Object? technique,
    required Object? artistId,
  }) {
    final data = _validate(title, year, technique, artistId);

    return _repository.create(
      title: data.title,
      year: data.year,
      technique: data.technique,
      artistId: data.artistId,
    );
  }

  Future<Painting?> updatePainting({
    required int id,
    required Object? title,
    Object? year,
    Object? technique,
    required Object? artistId,
  }) {
    _validateId(id);
    final data = _validate(title, year, technique, artistId);

    return _repository.update(
      id: id,
      title: data.title,
      year: data.year,
      technique: data.technique,
      artistId: data.artistId,
    );
  }

  Future<bool> deletePainting(int id) {
    _validateId(id);
    return _repository.delete(id);
  }

  // ---------------------------------
  // Validaciones
  // ---------------------------------

  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError('El identificador debe ser un número positivo.');
    }
  }

  ({String title, int? year, String? technique, int artistId}) _validate(
    Object? title,
    Object? year,
    Object? technique,
    Object? artistId,
  ) {
    if (title is! String || title.trim().isEmpty) {
      throw ArgumentError('El título es obligatorio.');
    }

    final cleanTitle = title.trim();

    if (cleanTitle.length > 150) {
      throw ArgumentError('El título no puede superar los 150 caracteres.');
    }

    int? cleanYear;
    if (year != null) {
      if (year is! int) {
        throw ArgumentError('El año debe ser un número entero.');
      }
      // Rango de SMALLINT.
      if (year < -32768 || year > 32767) {
        throw ArgumentError('El año está fuera de rango.');
      }
      cleanYear = year;
    }

    String? cleanTechnique;
    if (technique != null) {
      if (technique is! String) {
        throw ArgumentError('La técnica debe ser un texto.');
      }
      final t = technique.trim();
      if (t.length > 80) {
        throw ArgumentError('La técnica no puede superar los 80 caracteres.');
      }
      cleanTechnique = t.isEmpty ? null : t;
    }

    if (artistId is! int || artistId <= 0) {
      throw ArgumentError('artistId debe ser un entero positivo.');
    }

    return (
      title: cleanTitle,
      year: cleanYear,
      technique: cleanTechnique,
      artistId: artistId,
    );
  }
}
