# Scripts de Operación, Mantenimiento y Desarrollo

Herramientas para poner en marcha y mantener el servidor, respaldar y restaurar las bases, preparar datos de desarrollo y de demostración, medir la calidad y descargar las compilaciones de la app.

---

## Catálogo de Scripts

### Servidor con `docker-compose.prod.yml` (`.env.prod`)

| Script | Propósito | Uso básico |
|---|---|---|
| [`init-prod.sh`](init-prod.sh) | Primera puesta en marcha: secretos, `config/odoo.prod.conf`, bases e instalación del módulo. Se puede repetir: nunca pisa un `.env.prod`, una configuración o una base que ya existan. | `sudo ./scripts/init-prod.sh` |
| [`backup.sh`](backup.sh) | Respaldo en `backups/<fecha>/`: `odoo.dump`, `traccar.dump`, `filestore.tgz` y `SHA256SUMS`. Borra los de más de `BACKUP_KEEP_DAYS` días (14). No incluye los secretos. | `./scripts/backup.sh` |
| [`restore.sh`](restore.sh) | Restaura un respaldo de `backup.sh`. Con `--target-db` solo restaura la base de Odoo con otro nombre, para probar el respaldo; con `--yes` reemplaza las bases y el filestore (destructivo). | `./scripts/restore.sh backups/<fecha> --target-db buses_check` |
| [`reset-prod.sh`](reset-prod.sh) | Borra los datos de producción y vuelve a empezar: respalda, borra la base de Odoo, su filestore y la de Traccar, y corre `init-prod.sh`. Pide escribir el nombre de la base. Solo con el Postgres local. | `sudo ./scripts/reset-prod.sh` |
| [`bootstrap-traccar.sh`](bootstrap-traccar.sh) | Para un Traccar reinstalado cuando Odoo perdió sus credenciales: crea otro administrador con contraseña aleatoria, guarda en Odoo un token de la API y cierra el autorregistro. | `./scripts/bootstrap-traccar.sh` |
| [`db.sh`](db.sh) | Funciones de base de datos que usan los cuatro scripts anteriores (Supabase o el contenedor `db`). No se ejecuta solo. | `. scripts/db.sh` |

El homelab no usa estos scripts: tiene su propio `compose.yaml` y su `backup.sh` en el servidor (ver `docs/guias/DESPLIEGUE-HOMELAB.md`).

### Respaldos del homelab

| Script | Propósito | Uso básico |
|---|---|---|
| [`pull-homelab-backups.ps1`](pull-homelab-backups.ps1) | Copia fuera del equipo: baja por scp los respaldos del homelab (`~/backups/buses/`), comprueba sus SHA-256 y guarda 14 días, como promete la página de privacidad. Lo corre la tarea programada «Respaldos buses homelab». | `powershell -File scripts/pull-homelab-backups.ps1` |

### Datos de desarrollo y de demostración (se pasan a `odoo shell`)

| Script | Propósito | Uso básico |
|---|---|---|
| [`dev_seed.py`](dev_seed.py) | 4 líneas de Ambato con sus paradas, 6 buses y los choferes `chofer1` (con turno abierto) y `chofer2`, con su usuario como contraseña. **Solo para desarrollo**: nunca en un servidor público. | `docker compose exec -T odoo odoo shell -d buses --no-http --db_host db --db_user odoo --db_password odoo < scripts/dev_seed.py` |
| [`demo_reportes.py`](demo_reportes.py) | 21 días de viajes simulados por línea, con sus multas, cuatro choferes con contraseña aleatoria y 24 quejas, para mostrar los reportes. No toca datos reales. | Igual que el anterior, con `scripts/demo_reportes.py` |
| [`seed_recorridos.py`](seed_recorridos.py) | Crea los 12 recorridos simulados de prueba e imprime su informe, que se copia a `docs/calidad/13-recorridos-de-prueba.md`. Solo en el Odoo de desarrollo. | Igual, con `--log-level=error` |
| [`doc_metricas.py`](doc_metricas.py) | Escribe `docs/calidad/14-metricas-de-transporte.md` desde el código de los 12 indicadores. Necesita los recorridos de `seed_recorridos.py`. | Igual, en el Odoo de desarrollo |

### Calidad

| Script | Propósito | Uso básico |
|---|---|---|
| [`sonar-coverage.sh`](sonar-coverage.sh) | Cobertura que lee SonarQube: `coverage.xml` del módulo (en una base que luego se borra) y `lcov.info` de la tableta. | `./scripts/sonar-coverage.sh` |
| [`sonar-scan.sh`](sonar-scan.sh) | Corre la cobertura y después `sonar-scanner` en un contenedor contra el SonarQube de `docker-compose.sonar.yml`. | `SONAR_TOKEN=<token> ./scripts/sonar-scan.sh` |

### Compilaciones de la app (Windows)

| Script | Propósito | Uso básico |
|---|---|---|
| [`download-apk.ps1`](download-apk.ps1) | Espera a que termine un build de Android en EAS (consulta cada 45 s) y descarga el APK a `dist-mobile/`. | `powershell -File scripts/download-apk.ps1 -BuildId <id>` |
| [`download-builds.ps1`](download-builds.ps1) | Lo mismo para un build de Android y uno de iOS a la vez (consulta cada 30 s). | `powershell -File scripts/download-builds.ps1 -AndroidBuildId <id> -IosBuildId <id>` |

El identificador del build se ve en la salida de `npm run eas:android` o en expo.dev.

---

## Detalles de Ejecución

### 1. Respaldos (`backup.sh` y `restore.sh`)

* Cada respaldo es una carpeta `backups/<fecha UTC>/` con los volcados en formato propio de Postgres (`pg_dump -Fc`), el filestore y sus sumas SHA-256. `restore.sh` comprueba las sumas antes de tocar nada.
* Para programarlo en el servidor:
  ```bash
  0 2 * * * cd /opt/rastreo-buses && ./scripts/backup.sh > /dev/null 2>&1
  ```
* Un respaldo solo sirve si se puede restaurar: pruébalo de vez en cuando con `--target-db`, que no toca la base de producción.
* La retención (14 días) es la que promete la página pública de privacidad. Si cambia, hay que cambiar también `BACKUP_DAYS` en `addons/bus_tracking/models/privacy_text.py`.

### 2. Datos de demostración (`demo_reportes.py`)

Cada chofer de demostración nuevo recibe una contraseña aleatoria, que el script muestra **una sola vez**. Si encuentra un chofer que todavía tenga su usuario como contraseña, le pone una nueva. En el homelab se pasa al contenedor `buses-odoo` (comando en `docs/guias/DESPLIEGUE-HOMELAB.md`).
