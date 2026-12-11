import '../utils/db_parsers.dart';

class Painting {
  final int id;
  final String title;
  final int? year;
  final String? technique;
  final int artistId;
  final String artistName;
  final DateTime createdAt;

  const Painting({
    required this.id,
    required this.title,
    required this.year,
    required this.technique,
    required this.artistId,
    required this.artistName,
    required this.createdAt,
  });

  // Construir un cuadro a partir de un registro de PostgreSQL.
  factory Painting.fromMap(Map<String, dynamic> map) {
    return Painting(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String,
      year: (map['year'] as num?)?.toInt(),
      technique: map['technique'] as String?,
      artistId: (map['artist_id'] as num).toInt(),
      artistName: map['artist_name'] as String,
      createdAt: parseDateTime(map['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'technique': technique,
      'artistId': artistId,
      'artistName': artistName,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}
