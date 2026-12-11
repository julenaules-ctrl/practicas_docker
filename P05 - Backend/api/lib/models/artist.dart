import '../utils/db_parsers.dart';

class Artist {
  final int id;
  final String name;
  final String? nationality;
  final String? birthDate; // YYYY-MM-DD
  final String? deathDate; // YYYY-MM-DD
  final DateTime createdAt;

  const Artist({
    required this.id,
    required this.name,
    required this.nationality,
    required this.birthDate,
    required this.deathDate,
    required this.createdAt,
  });

  // Construir un artista a partir de un registro de PostgreSQL.
  // Las fechas llegan ya como texto (to_char) desde el repositorio.
  factory Artist.fromMap(Map<String, dynamic> map) {
    return Artist(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String,
      nationality: map['nationality'] as String?,
      birthDate: map['birth_date'] as String?,
      deathDate: map['death_date'] as String?,
      createdAt: parseDateTime(map['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nationality': nationality,
      'birthDate': birthDate,
      'deathDate': deathDate,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}
