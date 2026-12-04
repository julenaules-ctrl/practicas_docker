# Para hacer pruebas por consola con Docker
docker run --rm -it   -p 8080:8080   -v "$PWD":/app   -w /app   dart:3.14.2-sdk   sh -c "dart pub get && dart run bin/dev.dart"

# Para actualizar dependencias con Docker
docker run --rm \
  -v "$PWD:/app" \
  -w /app \
  dart:3.14.2-sdk \
  dart pub get

# Para limpiar el proyecto con Docker
sudo rm -rf .dart_tool build coverage .packages


# Para limpiar el proyecto con Docker
docker run --rm \
  -v "$PWD:/app" \
  -w /app \
  dart:3.14.2-sdk \
  dart pub cache clean

#
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e PUB_CACHE=/tmp/.pub-cache \
  -v "$PWD:/app" \
  -w /app \
  dart:3.14.2-sdk \
  dart pub get

