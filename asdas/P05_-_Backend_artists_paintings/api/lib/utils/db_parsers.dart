// Convertir el valor recibido de la base de datos en DateTime.
DateTime parseDateTime(Object? value) {
  if (value is DateTime) {
    return value.toUtc();
  }

  if (value is String) {
    return DateTime.parse(value).toUtc();
  }

  throw FormatException('Fecha no válida: $value');
}
