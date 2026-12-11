import '../models/artist.dart';
import '../repositories/artists_repository.dart';

class ArtistsService {
  final ArtistsRepository _repository;

  ArtistsService(this._repository);

  Future<List<Artist>> getAllArtists() => _repository.findAll();

  Future<Artist?> getArtistById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  Future<Artist> createArtist({
    required Object? name,
    Object? nationality,
    Object? birthDate,
    Object? deathDate,
  }) {
    final data = _validate(name, nationality, birthDate, deathDate);

    return _repository.create(
      name: data.name,
      nationality: data.nationality,
      birthDate: data.birthDate,
      deathDate: data.deathDate,
    );
  }

  Future<Artist?> updateArtist({
    required int id,
    required Object? name,
    Object? nationality,
    Object? birthDate,
    Object? deathDate,
  }) {
    _validateId(id);
    final data = _validate(name, nationality, birthDate, deathDate);

    return _repository.update(
      id: id,
      name: data.name,
      nationality: data.nationality,
      birthDate: data.birthDate,
      deathDate: data.deathDate,
    );
  }

  Future<bool> deleteArtist(int id) {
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

  ({String name, String? nationality, String? birthDate, String? deathDate})
  _validate(
    Object? name,
    Object? nationality,
    Object? birthDate,
    Object? deathDate,
  ) {
    if (name is! String || name.trim().isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }

    final cleanName = name.trim();

    if (cleanName.length > 100) {
      throw ArgumentError('El nombre no puede superar los 100 caracteres.');
    }

    final cleanNationality = _optionalText(
      nationality,
      field: 'La nacionalidad',
      maxLength: 60,
    );

    final birth = _optionalDate(birthDate, field: 'birthDate');
    final death = _optionalDate(deathDate, field: 'deathDate');

    if (birth != null && death != null && death.isBefore(birth)) {
      throw ArgumentError(
        'La fecha de fallecimiento no puede ser anterior a la de nacimiento.',
      );
    }

    return (
      name: cleanName,
      nationality: cleanNationality,
      birthDate: birth == null ? null : _formatDate(birth),
      deathDate: death == null ? null : _formatDate(death),
    );
  }

  String? _optionalText(
    Object? value, {
    required String field,
    required int maxLength,
  }) {
    if (value == null) return null;

    if (value is! String) {
      throw ArgumentError('$field debe ser un texto.');
    }

    final clean = value.trim();
    if (clean.isEmpty) return null;

    if (clean.length > maxLength) {
      throw ArgumentError('$field no puede superar los $maxLength caracteres.');
    }

    return clean;
  }

  // Acepta null o un texto con formato YYYY-MM-DD.
  DateTime? _optionalDate(Object? value, {required String field}) {
    if (value == null) return null;

    if (value is! String || value.trim().isEmpty) {
      throw ArgumentError('$field debe ser una fecha con formato YYYY-MM-DD.');
    }

    final text = value.trim();
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);

    if (match == null) {
      throw ArgumentError('$field debe tener el formato YYYY-MM-DD.');
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime.utc(year, month, day);

    // Detectar fechas imposibles (p. ej. 2023-02-30).
    if (date.year != year || date.month != month || date.day != day) {
      throw ArgumentError('$field no es una fecha válida.');
    }

    return date;
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
