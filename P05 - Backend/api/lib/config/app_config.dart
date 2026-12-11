import 'dart:io';

class AppConfig {
  final String postgresHost;
  final int postgresPort;
  final String postgresDatabase;
  final String postgresUsername;
  final String postgresPassword;

  const AppConfig._({
    required this.postgresHost,
    required this.postgresPort,
    required this.postgresDatabase,
    required this.postgresUsername,
    required this.postgresPassword,
  });

  // Leer y validar las variables de entorno.
  factory AppConfig.fromEnvironment({Map<String, String>? environment}) {
    final env = environment ?? Platform.environment;

    return AppConfig._(
      postgresHost: _required(env, 'POSTGRES_HOST'),
      postgresPort: _port(env, 'POSTGRES_PORT'),
      postgresDatabase: _required(env, 'POSTGRES_DB'),
      postgresUsername: _required(env, 'POSTGRES_APP_USER'),
      postgresPassword: _required(env, 'POSTGRES_APP_PASSWORD'),
    );
  }

  // Obtener una variable obligatoria.
  static String _required(Map<String, String> env, String name) {
    final value = env[name]?.trim();

    if (value == null || value.isEmpty) {
      throw StateError('Falta la variable de entorno: $name');
    }

    return value;
  }

  // Obtener y validar un puerto.
  static int _port(Map<String, String> env, String name) {
    final value = _required(env, name);
    final port = int.tryParse(value);

    if (port == null || port < 1 || port > 65535) {
      throw StateError('El puerto configurado en $name no es válido.');
    }

    return port;
  }
}
