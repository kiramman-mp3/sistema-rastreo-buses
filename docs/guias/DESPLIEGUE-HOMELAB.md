# Despliegue en el homelab

Cómo corre hoy la demostración pública (`https://buses.madebyjohan.xyz`). Es el despliegue vigente desde el 21-nov-2026; la guía genérica para un servidor con IP pública (con Caddy y Let's Encrypt, y la VM de Azure que se usó antes) sigue en [`PRODUCCION.md`](PRODUCCION.md). Los datos de esta página se tomaron del servidor (`~/apps/buses`, `~/infra`) el 21-nov-2026 y se actualizaron el 30-nov-2026 (IP real, respaldos y restauración al desplegar); los secretos viven solo allí, nunca en el repositorio.

## Qué hay en el servidor

Un equipo Linux (Debian 13, Docker 29) que aloja varios proyectos. Cada uno vive en `~/apps/<proyecto>/` con su carpeta `app/` (clon del repositorio) y su propio `compose.yaml`. Lo compartido está en `~/infra/`.

| Pieza | Contenedor | Qué hace |
|---|---|---|
| Túnel de Cloudflare | `cloudflared` (en `~/infra/compose.yaml`) | Recibe el tráfico público de los dominios y lo manda por la red Docker `edge` a `buses-web:80`. El TLS lo pone Cloudflare |
| Proxy | `buses-web` (Caddy 2) | Sirve HTTP (`auto_https off`) y confía en `X-Forwarded-Proto` del túnel. Pone las cabeceras de seguridad y el caché de estáticos |
| Odoo | `buses-odoo` (imagen `buses-odoo:16.0`, construida desde `docker/odoo`) | Módulo `bus_tracking`, desde `app/addons` montado de solo lectura |
| Traccar | `buses-traccar` (`traccar/traccar:6.16.0`) | Recibe el GPS (OsmAnd, puerto 5055) y reenvía cada posición a Odoo por webhook |
| Base de datos | `buses-db` (`postgres:17`) | Bases `buses` (Odoo) y `traccar`, en el volumen `db-data` |

Dominios del túnel:

| Dominio | Destino | Uso |
|---|---|---|
| `buses.madebyjohan.xyz` | `buses-web` → Odoo (8069; `/websocket` y `/longpolling` al 8072) | Panel, portal de pasajeros y API de la tableta |
| `gps-buses.madebyjohan.xyz` | `buses-web` → Traccar (5055) | A donde las tabletas envían la posición |

### Diferencias con `docker-compose.prod.yml`

El `compose.yaml` del homelab parte de `docker-compose.prod.yml`, con estos cambios:

- Postgres es local (contenedor `buses-db`), no Supabase.
- No hay ACME ni puertos 80 y 443 publicados: el único camino de entrada es el túnel, por la red `edge`.
- El Caddyfile se adaptó (`proxy/Caddyfile` es el de producción con TLS propio). Sigue bloqueando con 404 el webhook (`/bus_tracking/traccar/webhook`) y el gestor de bases (`/web/database/*`), que solo se alcanzan por la red interna.
- Desde el 30-nov-2026 el Caddyfile pasa a Odoo la IP real del visitante: lee `Cf-Connecting-IP` (`client_ip_headers`, solo si la petición viene de una red privada, es decir de `cloudflared`) y la manda como `X-Forwarded-For {client_ip}`. Sin eso, Odoo (`proxy_mode`) tomaba la IP de `cloudflared` para todas las peticiones y los límites de intentos (inicio de sesión de la tableta, `/quejas`, `buses.json`) se compartían entre todos. Un `X-Forwarded-For` enviado por el cliente se ignora, y Cloudflare rechaza con 403 un `Cf-Connecting-IP` falso. Copia del archivo anterior: `~/apps/buses/Caddyfile.bak-20261130`.
- `odoo.conf` del servidor: `dbfilter = ^buses$`, `list_db = False`, `proxy_mode = True`, 2 *workers*, un hilo de cron y límites de memoria de 1 GB (suave) y 1,25 GB (duro).

## Despliegue continuo

Un cron revisa GitHub cada 5 minutos (`~/infra/cd/deploy.sh`, entrada `*/5 * * * *`). Para este proyecto mira la rama **`main`**; `develop` nunca se despliega.

Qué hace cuando `main` tiene commits nuevos:

1. Baja el commit (`git fetch --depth=1`) y actualiza `app/` con `git reset --hard`. Si `app/` tiene cambios locales sin commit, **no despliega** y deja la marca `FAILED-buses`.
2. Reconstruye y levanta los contenedores (`docker compose up -d --build --remove-orphans`).
3. Si cambió algo dentro de `addons/`, antes de tocar el código respalda la base con `~/apps/buses/backup.sh pre-deploy-<commit>`; si el respaldo falla, no despliega. Después detiene Odoo, ejecuta `odoo -d buses -u bus_tracking --stop-after-init` (corre las migraciones de `addons/bus_tracking/migrations/`) y vuelve a levantar todo.
4. Espera hasta 3 minutos a que `https://buses.madebyjohan.xyz/web/login` responda 2xx o 3xx.
5. Si algo falla, vuelve al commit anterior y, si había respaldo previo, restaura la base de Odoo desde él (primero en `buses_rollback` y, si sale bien, la cambia por `buses`). Luego levanta todo de nuevo y deja `FAILED-buses` con el commit que falló. Se pierden las posiciones que llegaron durante el despliegue; Traccar y el filestore no se restauran porque el despliegue no los cambia. Copia del script anterior: `~/infra/cd/deploy.sh.bak-20261130`.

Solo corre un despliegue a la vez (`flock`). Para no esperar al cron:

```bash
ssh homelab '~/infra/cd/deploy.sh --dry-run buses'   # muestra qué se desplegaría, sin tocar nada
ssh homelab '~/infra/cd/deploy.sh buses'             # despliega ya
```

El registro está en `~/infra/cd/logs/deploy.log` (el detalle de cada compilación, en `logs/buses.log`) y se rota cada semana.

Por esto, **integrar en `main` equivale a publicar**: sigue el flujo de ramas del `CLAUDE.md` y haz el `merge` a `main` solo con `develop` probado.

## Respaldos

Desde el 30-nov-2026 hay dos copias:

| Copia | Dónde | Cuándo | Retención |
|---|---|---|---|
| En el servidor | `~/backups/buses/<fecha>/` (`odoo.dump`, `traccar.dump`, `filestore.tgz`, `SHA256SUMS`) | Cada día a las 03:00 (cron: `~/apps/buses/backup.sh`) y antes de cada actualización del módulo (`<fecha>-pre-deploy-<commit>`) | 14 días |
| Fuera del equipo | `%USERPROFILE%\Respaldos\buses-homelab\` en el PC del autor | Tarea programada de Windows «Respaldos buses homelab»: cada día a las 09:00 y al iniciar sesión, con [`scripts/pull-homelab-backups.ps1`](../../scripts/pull-homelab-backups.ps1) | 14 días (lo que promete la página pública de privacidad) |

`~/apps/buses/backup.sh` adapta [`scripts/backup.sh`](../../scripts/backup.sh) (pensado para `docker-compose.prod.yml` y `.env.prod`) a los contenedores `buses-db` y `buses-odoo`. Comprueba que cada volcado se pueda leer con `pg_restore --list` y escribe en `<fecha>.partial` hasta terminar, así que una carpeta sin ese sufijo es un respaldo completo. El script del PC solo baja carpetas terminadas y comprueba las sumas SHA-256.

Si algo falla queda una marca: `~/backups/buses/FAILED` en el servidor (registro en `~/backups/buses/backup.log`) y `FAILED` en la carpeta del PC (registro en `pull.log`). El PC además avisa en `pull.log` si el último respaldo diario del servidor tiene más de dos días.

Respaldo a mano y prueba de restauración en una base aparte (no toca `buses`):

```bash
ssh homelab '~/apps/buses/backup.sh manual'
ssh homelab 'd=$(ls -d ~/backups/buses/20*Z | tail -1); docker exec buses-db createdb -U odoo buses_check && docker exec -i buses-db pg_restore -U odoo -d buses_check --no-owner < "$d/odoo.dump" && docker exec buses-db psql -U odoo -d buses_check -Atc "select count(*) from bus_position"; docker exec buses-db dropdb -U odoo buses_check'
```

Los volcados anteriores (`buses-pre-cd-20261119T2159.sql.gz` y `buses-pre-demo-20261121.sql.gz`) siguen en `~/backups/`. No se respaldan los secretos (`.env`, `odoo.conf`, `admin_password`), que van en un gestor de contraseñas, ni los registros de Traccar.

## Datos de demostración para los reportes

La base del homelab tiene datos reales (una línea, dos buses) y, desde el 21-nov-2026, datos simulados para mostrar los reportes. El script [`scripts/demo_reportes.py`](../../scripts/demo_reportes.py) agrega las líneas L1 a L4, cuatro choferes (`chofer1` a `chofer4`), 21 días de viajes simulados por línea (con sus multas) y 24 quejas. No toca lo real: los viajes salen de buses simulados («Sim L1»…) y se marcan `simulated`.

```bash
ssh homelab 'docker exec -i buses-odoo sh -c "odoo shell -d buses --no-http --db_host db --db_user odoo --db_password \"\$PASSWORD\" --log-level=error"' < scripts/demo_reportes.py
```

En la base del homelab, el 30-nov-2026 solo existían `chofer3` y `chofer4` (`chofer1` y `chofer2` no están). Repetirlo agrega viajes en días anteriores y no duplica los de un día que ya tiene. Cada chofer de demostración recibe una contraseña aleatoria que el script muestra **una sola vez** al final (guárdala en un gestor de contraseñas). Hasta el 23-nov-2026 el script les ponía su usuario como contraseña (DEF-092); si encuentra un chofer así, le da una nueva.

Para cambiar solo las contraseñas de los choferes de demostración, sin agregar viajes:

```bash
ssh homelab 'docker exec -i buses-odoo sh -c "odoo shell -d buses --no-http --db_host db --db_user odoo --db_password \"\$PASSWORD\" --log-level=error"' <<'EOF'
import secrets
for user in env['res.users'].search([('login', 'in', ['chofer1', 'chofer2', 'chofer3', 'chofer4'])]):
    password = secrets.token_urlsafe(12)
    user.password = password
    print(user.login, password)
env.cr.commit()
EOF
```

Cambiar la contraseña cierra las sesiones de las tabletas de ese chofer; su credencial QR sigue valiendo.

## Operación diaria

| Tarea | Comando |
|---|---|
| Ver los contenedores | `ssh homelab 'docker ps --format "{{.Names}} {{.Status}}" \| grep buses'` |
| Ver el registro de Odoo | `ssh homelab 'docker logs --tail 100 buses-odoo'` |
| Ver el último despliegue | `ssh homelab 'tail -20 ~/infra/cd/logs/deploy.log'` |
| Saber si un despliegue falló | `ssh homelab 'ls ~/infra/cd/logs/FAILED-buses'` |
| Ver los respaldos del servidor | `ssh homelab 'ls ~/backups/buses; tail -3 ~/backups/buses/backup.log'` |
| Saber si un respaldo falló | `ssh homelab 'cat ~/backups/buses/FAILED'` y, en el PC, `Get-Content $env:USERPROFILE\Respaldos\buses-homelab\pull.log -Tail 5` |
| Comprobar que hay GPS entrando | `https://buses.madebyjohan.xyz/bus_tracking/health` (200 `ok` o 503 `stale`) |

## Lo que no está resuelto

- **DEF-092 sigue abierto en el servidor**: el 30-nov-2026 `chofer3` y `chofer4` seguían entrando con su usuario como contraseña. Se corrige con el comando de la sección anterior (o archivándolos) y se comprueba desde fuera que `/bus_tracking/driver/login` responde 401 con usuario = contraseña.
- La copia fuera del equipo depende de que el PC del autor esté encendido; si pasa días apagado, se pone al día al iniciar sesión mientras el respaldo siga dentro de los 14 días del servidor.
- Los avisos de fallo (despliegue o respaldo) son archivos `FAILED`: nadie recibe una notificación y no hay un monitor externo de disponibilidad.
- Odoo 16 ya no recibe parches de seguridad de Odoo S.A. (solo las tres últimas versiones tienen soporte).
- Ningún usuario interno tiene activada la verificación en dos pasos, aunque `auth_totp` está instalado.
- `cloudflared` corre con la etiqueta `latest`, sin versión fija.
- La salida a producción real (fase 46 de [`PLAN-AUDITORIA-2.md`](../arquitectura/PLAN-AUDITORIA-2.md): jornada con tabletas) sigue pendiente; este despliegue es la demostración.
- El túnel de Cloudflare es un tercero en el camino de los datos: el GPS pasa por su red antes de llegar a Traccar.
