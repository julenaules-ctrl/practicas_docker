# Imagen oficial de Dart
FROM dart:3.14.2-sdk

# Directorio de trabajo
WORKDIR /app

# Caché de paquetes Dart
ENV PUB_CACHE=/opt/dart-pub-cache

# Copiar archivos de dependencias
COPY pubspec.yaml pubspec.lock ./

# Descargar dependencias
RUN dart pub get

# Copiar el código fuente
COPY . .

# Permitir escritura en las carpetas de dependencias
RUN chmod -R a+rwX /app/.dart_tool /opt/dart-pub-cache

# Puerto de la API
EXPOSE 8080

# Comando por defecto
CMD ["dart", "run", "--enable-vm-service", "bin/dev.dart"]