# Usar la app a diario en modo producción

El modo desarrollo (`docker compose up`, puerto 3000) es lento: en cada visita Rails revisa si
cambió el código, a través de la carpeta de Windows y OneDrive que Docker monta. Una página tarda
unos 1,9 s aunque Rails la arme en 0,3 s. Para estudiar, usa el modo producción.

| | Desarrollo | Uso diario |
|---|---|---|
| Dirección | http://localhost:3000 | **http://localhost:3100** |
| Arranque | `docker compose up` | `docker compose up -d app` |
| Base de datos | `japones_app_development` | `japones_app_production` |
| Código | Se recarga al guardar | Fijo: se actualiza reconstruyendo |

Cómo se estudia con la app, pantalla por pantalla: [Qué hace la app](funcionalidades.md).

## Una sola vez

1. Abre Docker Desktop y espera a *Engine running*.
2. Crea `.env` en la raíz con la clave de `config/master.key` (git lo ignora):

   ```sh
   echo "RAILS_MASTER_KEY=$(cat config/master.key)" > .env
   ```

3. Arranca la app con `docker compose up -d app` y abre <http://localhost:3100>.

## Día a día

- **Arrancar:** `docker compose up -d app`. Arranca también la base de datos y queda encendido
  aunque reinicies Docker (`restart: unless-stopped`). La primera vez construye la imagen y tarda
  unos minutos.
- **Actualizar tras traer cambios de main:** `docker compose up -d --build app`. Las migraciones
  se aplican solas al arrancar (`bin/docker-entrypoint` corre `db:prepare`).
- **Parar:** `docker compose stop app`.

## Datos

- La base de uso empezó el 6 de diciembre como copia de la de desarrollo. Desde entonces van por
  separado: lo que estudias en el 3100 no se mezcla con las pruebas del 3000.
- Para importar la guía en la base de uso: `docker compose run --rm app bin/rails minna:import`
  (o `kanji_study:import`).
- **Copia de seguridad:**
  `docker compose exec -T db pg_dump -U postgres -Fc japones_app_production > copia.dump`.
- Para traer tus datos de estudio a desarrollo, por ejemplo para probar con ellos, haz el camino
  inverso con `pg_restore` sobre `japones_app_development`.

## Por qué no usa HTTPS

En producción Rails fuerza HTTPS. En local no hace falta, y además el navegador fijaría HSTS para
`localhost` y rompería el puerto 3000. Por eso el servicio lleva `RAILS_LOCAL_HTTP=1` (ver
`config/environments/production.rb`). En AWS no se pone.
