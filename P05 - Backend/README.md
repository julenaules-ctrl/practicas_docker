# 7.1. Validar la configuración
Ejecuta:
LOCAL_UID="$(id -u)" \
LOCAL_GID="$(id -g)" \
docker compose -f compose.dev.yml config


Esto permite comprobar que Compose interpreta correctamente el YAML y las variables.



# 7.2. Construir y arrancar
LOCAL_UID="$(id -u)" \
LOCAL_GID="$(id -g)" \
docker compose -f compose.dev.yml up --build