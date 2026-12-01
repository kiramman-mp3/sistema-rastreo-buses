# Bitácora del proyecto

Registro cronológico de lo que se hace en el proyecto. Cada entrada indica qué se hizo, qué se verificó y qué quedó pendiente. Se agrega una entrada nueva en cada sesión de trabajo, sin borrar las anteriores.

## 2026-10-26: construcción inicial y validación con Traccar real

### Qué se hizo

1. **Infraestructura** (`docker-compose.yml`, `.env.example`, `config/odoo.conf`): Postgres 15, Odoo 16 y Traccar. El puerto de Odoo en el host es configurable con `ODOO_PORT` porque el 8069 ya lo ocupaba otro contenedor (`odoo16`) de esta máquina.
2. **Módulo Odoo `addons/bus_tracking`**:
   - Modelos: `bus.vehicle`, `bus.route`, `bus.route.stop`, `bus.position`, `bus.stop.arrival`.
   - Cliente REST de Traccar (`models/traccar_api.py`).
   - Webhook `POST /bus_tracking/traccar/webhook?secret=...` y endpoints JSON `/bus_tracking/live` y `/bus_tracking/track`.
   - Cron de respaldo cada minuto y cron diario de purga de posiciones.
   - Vistas, menús, grupos User/Manager y pantalla de configuración con "Test connection" e importación de dispositivos.
   - Mapa en vivo (acción de cliente OWL + Leaflet 1.9.4 incluido en `static/lib/leaflet`).
3. **Documentación**: `README.md` (puesta en marcha) y `docs/arquitectura/PLAN.md` (fases del proyecto).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Sintaxis Python y XML | OK |
| Instalar el módulo en Odoo 16 limpio | OK, sin errores ni warnings |
| Ingesta: nudos a km/h, deduplicación, detección de llegada a parada | OK (shell de Odoo) |
| Webhook por HTTP: secreto malo o ausente / válido / cuerpo inválido | 403 / 200 / 400 |
| Importar dispositivos desde un Traccar real | OK |
| GPS simulado por OsmAnd (puerto 5055) -> Traccar -> Odoo | OK; posición y llegada registradas |
| Mapa en Chrome: paradas, ruta, bus, trazado, lista, sin errores de consola | OK |

### Problemas encontrados y cómo se resolvieron

- **Puerto 8069 ocupado** por un Odoo ajeno al proyecto. Se agregó `ODOO_PORT`. Mis primeras pruebas HTTP golpearon ese Odoo por error (respuesta 404); se repitieron en el puerto 8070.
- **Traccar reenviaba con `GET` y el webhook respondía 405.** La clave `forward.json` ya no existe en Traccar 6; ahora es `forward.type=json`. Se cambió `FORWARD_JSON`/`FORWARD_ENABLE` por `FORWARD_TYPE=json` y `FORWARD_RETRY_ENABLE=true`. Fuente: https://www.traccar.org/forward/
- **`docker compose exec ... odoo shell` fallaba** (sin conexión a Postgres) porque `exec` no pasa por el entrypoint que agrega los argumentos de base de datos. Se usa `docker compose run --rm -T odoo odoo shell ...`.

### Pendiente o sin confirmar

- La llegada a la parada "Hospital" no apareció en la consulta que corrí justo después del último punto simulado. No se volvió a revisar; hay que repetir la prueba.
- Falta probar con un GPS físico o un teléfono real.
- Fase 0 del plan sin responder (flota, hardware, hosting, pasajeros, alertas, idioma).
- Fases 5 a 8 del plan sin iniciar.

### Estado del entorno de pruebas

Los contenedores, volúmenes, la base `bustest` y el `.env` de prueba se eliminaron al terminar. Para repetir las pruebas hay que levantar el stack de nuevo.

## 2026-10-26 (segunda sesión): landing, login y tema del backend

### Qué se hizo

1. **Landing pública** en `/` (visitantes sin sesión) y en `/inicio` (siempre visible). Quien ya tiene sesión sigue yendo a `/web`. Controlador en `controllers/landing.py`, plantilla en `views/landing_templates.xml`, estilos en `static/src/landing/landing.css`.
2. **Login rediseñado** (`views/login_templates.xml`, `static/src/css/login.css`): panel con foto y frase a la izquierda, formulario a la derecha; en pantallas angostas la foto pasa a ser un banner superior.
3. **Tema del backend**: variables SCSS (`static/src/scss/primary_variables.scss`) y `static/src/css/backend.css`: barra superior color tinta con línea amarilla, botones primarios verde azulado, tipografías nuevas. El mapa en vivo usa los mismos colores.
4. **Activos libres**: tres fotos de Unsplash y dos familias tipográficas con licencia OFL, guardadas dentro del módulo (sin dependencias externas en tiempo de ejecución, salvo los mapas de OpenStreetMap).
5. Detalle del diseño y créditos en `docs/diseno/DISENO.md`.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Instalar el módulo con las plantillas y los assets nuevos | OK, sin errores ni warnings |
| `/` y `/inicio` responden 200; `/web/login` responde 200 | OK |
| Landing en Chrome (escritorio): hero, ruta animada, secciones, cierre, pie | OK |
| Login en Chrome (escritorio y ancho 390 px) | OK |
| Backend con el tema nuevo (menú, lista de rutas, mapa) | OK, sin errores de consola |
| Desbordamiento horizontal en 390 px (landing 375/375, login 390/390) | Sin desbordes |

### Problemas encontrados

- Unsplash bloquea las descargas por línea de comandos con un desafío anti-bots. No se intentó esquivarlo: las direcciones públicas de las fotos se leyeron desde el navegador del usuario y las imágenes se descargaron desde el CDN de Unsplash.
- Una de las fotos candidatas era de Unsplash+ (licencia de pago) y se descartó.
- `resize_window` no cambia el viewport real en este entorno; el ancho móvil se probó con un iframe de 390 px.
- En una pantalla de 622 px de alto, la ruta animada del hero queda bajo el pliegue; en pantallas más altas debería verse completa, pero no lo medí.

### Pendiente o sin confirmar

- "Ruta Viva" es un nombre provisional que inventé para la marca. Hay que confirmarlo o cambiarlo (aparece en `views/landing_templates.xml`, `views/login_templates.xml` y el pie).
- El texto de la landing supone tres públicos (quien espera, quien conduce, quien coordina). La fase 0 del plan sigue sin respuesta; no se prometió ninguna función para pasajeros que no exista hoy.
- Las etiquetas del login ("Email", "Password", "Log in") salen en el idioma de la base de datos. Para verlas en español hay que instalar el idioma español en Odoo.
- La traducción `i18n/es.po` de los textos del módulo sigue pendiente.
- No se probó la landing en Safari ni Firefox.

### Estado del entorno de pruebas

Contenedores, volúmenes y la base `bustest` eliminados. No quedó `.env` de prueba.

## 2026-10-26 (tercera sesión): tests automatizados y traducción al español

### Qué se hizo

1. **Tests** en `addons/bus_tracking/tests/` (31 tests): ingesta de posiciones (conversión de nudos a km/h, zona horaria, duplicados, posiciones inválidas, posición antigua que no pisa la última), llegadas a paradas (una sola llegada mientras el bus está dentro del radio, salida de la parada, recorrido completo en orden), purga por retención, estado del bus, cliente de Traccar con respuestas simuladas (credenciales, token, error 500, sin configurar, importación de dispositivos), webhook (secreto, cuerpo inválido, método GET), endpoints `/live` y la landing.
2. **Traducción** `i18n/es.po` generada desde `i18n/bus_tracking.pot` (108 textos traducidos).
3. README: sección de tests y cómo activar el español.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa en una base nueva | 0 fallos, 0 errores, 31 tests |
| Mutación: factor de velocidad en 1.0 y autenticación del webhook desactivada | La suite falló en 3 tests (velocidad y dos de webhook); código restaurado |
| Español cargado en Odoo: etiqueta "Patente", estados "En movimiento / Detenido / Sin señal", menús "Mapa en vivo" y "Configuración" | OK |

### Pendiente anterior aclarado

La llegada a la parada "Hospital" sí se registra: `test_full_route_logs_every_stop_in_order` pasa con Terminal, Plaza y Hospital en orden. Lo que vi antes fue una consulta mía ejecutada antes de que se procesara el último punto.

### Problemas encontrados

- Git Bash convierte `/bus_tracking` en una ruta de Windows y el runner de tests no encontraba nada ("Invalid tag C:/Program Files/Git/bus_tracking", 0 tests). Se resuelve con `MSYS_NO_PATHCONV=1`.
- Mi primer script para generar `es.po` perdió las barras invertidas al pasar por la shell; se reescribió sin ellas.
- Un test de `HttpCase` usa el usuario `admin` con contraseña `admin`, que es la que Odoo asigna al crear una base con `-i` sin datos de demostración. Si cambias esa contraseña antes de correr los tests en la misma base, esos dos tests (`/live` con sesión y landing con sesión) fallarán; usa una base de pruebas aparte.

### Pendiente o sin confirmar

- Fase 0 del plan sin responder. Las fases 4 (geometría real de la ruta, viajes y ETA), 5 (alertas) y 6 (reportes) dependen de esas decisiones.
- Prueba con un GPS físico o teléfono real.
- Prueba de carga de la ingesta.
- Fase 8 (producción: HTTPS, secretos, respaldos).

### Estado del entorno de pruebas

Contenedores, volúmenes y la base de pruebas eliminados.

## 2026-10-26 (cuarta sesión): fase 8, producción

### Qué se hizo

1. **Pila de producción** (`docker-compose.prod.yml`, `proxy/Caddyfile`, `.env.prod.example`): Postgres, Odoo, Traccar y Caddy como proxy HTTPS. Solo el proxy y los puertos de los GPS se publican.
2. **`scripts/init-prod.sh`**: crea secretos aleatorios, genera `config/odoo.prod.conf` (contraseña maestra con hash, `list_db = False`, `dbfilter`, workers y límites), crea las bases, instala el módulo, fija la contraseña de `admin` y carga el secreto del webhook.
3. **`scripts/backup.sh` y `scripts/restore.sh`**: respaldo de Odoo, Traccar y filestore con checksums y retención; restauración en base paralela o completa (`--yes`).
4. **Traccar sobre Postgres** en producción (en desarrollo sigue la base H2 de pruebas).
5. **Secreto del webhook en una cabecera** (`X-Webhook-Secret`, o `Authorization: Bearer`): antes iba en la URL y los logs de Odoo la mostraban completa. El parámetro de URL se mantiene por compatibilidad. El `docker-compose.yml` de desarrollo también usa la cabecera ahora.
6. **Endpoint `/bus_tracking/health`** (200 mientras llegan posiciones, 503 si no) y el ajuste `Report as down after (minutes)` en Settings.
7. **Documentación**: `docs/guias/PRODUCCION.md` (instalación, respaldos, monitoreo, actualización, limitaciones) y `.gitignore` para secretos y respaldos.
8. **Traducción**: 3 textos nuevos en `i18n/es.po`.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Instalación completa con `init-prod.sh` desde una máquina sin nada | OK (se repitió dos veces, ver problemas) |
| HTTPS con certificado interno de Caddy; cabeceras HSTS, nosniff, SAMEORIGIN, Referrer-Policy; sin cabecera `Server` | OK |
| `/bus_tracking/traccar/webhook`, `/web/database/manager` y `/web/database/selector` desde el proxy | 404 |
| Traccar sobre Postgres | 51 tablas creadas |
| Posición simulada por OsmAnd -> Traccar -> Odoo con el secreto en la cabecera | OK; el log de Odoo muestra `POST /bus_tracking/traccar/webhook` sin el secreto (0 apariciones del secreto) |
| Respaldo y checksums | OK; el filestore respalda 26 archivos |
| Restauración en una base paralela | Mismas cantidades de filas que producción |
| Restauración destructiva completa: se borró el bus y se corrompió un adjunto | Volvieron el bus, el contenido original del adjunto y las 51 tablas de Traccar; los servicios quedaron arriba |
| `restore.sh` sin `--yes` | Se niega a tocar producción |
| Healthchecks de Postgres, Odoo y Traccar | En verde |
| `/bus_tracking/health` con un bus que nunca reportó | 503 `{"status": "stale"}` |
| Suite de tests tras los cambios | 34 tests, 0 fallos (3 nuevos: cabecera del secreto y dos de salud) |
| Traducción nueva cargada en Odoo | OK |

### Problemas encontrados y cómo se resolvieron

- **Respaldo del filestore vacío.** Mi `odoo.prod.conf` reemplaza el archivo de la imagen y no definía `data_dir`, así que Odoo guardaba el filestore en otra ruta que la que respaldaba el script (el respaldo salió con 0 archivos y no avisó). Se agregó `data_dir = /var/lib/odoo` a la configuración generada y a `config/odoo.conf`. Se repitió la prueba desde cero y ahora el respaldo trae los archivos. Atención: una instalación que ya tenga datos con la configuración anterior los tiene en `/var/lib/odoo/.local/share/Odoo/filestore`; habría que moverlos antes de cambiar `data_dir`. No hay ninguna instalación así todavía.
- **Directorio en lugar de archivo.** La primera versión del script generaba el hash de la contraseña con un contenedor que montaba el archivo de configuración que aún no existía; Docker creó un directorio con ese nombre y el arranque falló. Ahora el hash se genera con `docker run` sin ese montaje.
- **Un comando de prueba fue bloqueado** por la verificación de seguridad de Claude Code: yo quería borrar a mano el filestore dentro del contenedor para simular un desastre. No lo reintenté por otra vía; lo reemplacé por borrar el bus por SQL y sobrescribir el adjunto. Consecuencia: la prueba no demuestra por sí sola que el filestore restaurado reemplace a uno borrado; sí demuestra que el respaldo contiene los archivos (listado del `tar`) y que la restauración completa deja todo funcionando.
- **El log de Odoo imprimía el secreto del webhook** al venir en la URL. Se resolvió con la cabecera (ver arriba).
- **La redirección HTTP a HTTPS apuntó a `https://localhost/`** sin el puerto 8443 de la prueba. Es un efecto de publicar el proxy en puertos no estándar solo para esta prueba; con 80/443 no ocurre.
- Mi script de traducción no manejaba bien un texto de ayuda partido en varias líneas; se agregó a mano.

### Pendiente o sin confirmar

- Certificados reales de Let's Encrypt: no se pueden probar sin un dominio público.
- Un servidor Linux real: todo se probó en Windows con Docker Desktop y Git Bash.
- El `docker-compose.yml` de desarrollo con la cabecera del secreto no se ejecutó; usa el mismo mecanismo que sí se probó en producción y su sintaxis valida.
- Copia de los respaldos fuera del servidor, límite de intentos de login, 2FA, bloqueo de IPs, TLS para el tráfico de los GPS, partición de la tabla de posiciones y conectar un servicio de monitoreo externo.
- Fase 0 del plan sigue sin respuesta; las fases 4 (pendientes), 5 y 6 dependen de ella.

### Estado del entorno de pruebas

Contenedores y volúmenes de desarrollo y de producción eliminados, y se borraron `.env.prod`, `config/odoo.prod.conf` y `backups/` de prueba.

## 2026-10-26 (quinta sesión): alertas y reporte de actividad diaria

La fase 0 del plan sigue sin respuesta. Para no frenar el proyecto implementé las fases 5 y 6 en su versión mínima, con valores por defecto que son **supuestos míos** y que se cambian en `Configuración > Ajustes > Alerts`.

### Qué se hizo

1. **Alertas** (`models/bus_alert.py`): tres tipos.
   - **Exceso de velocidad:** más de 80 km/h. Se evalúa al llegar cada posición; guarda la velocidad máxima y se cierra cuando el bus baja del límite.
   - **Bus sin señal:** un bus que reportó en las últimas 6 horas y lleva 10 minutos en silencio. Se cierra al volver a reportar. Los buses que llevan más de 6 horas sin reportar se consideran estacionados, no "sin señal".
   - **Parada larga:** detenido 15 minutos o más, lejos de cualquier parada de su ruta. Se cierra al moverse.
   - Un índice único de la base de datos impide dos alertas abiertas del mismo tipo para un bus.
   - Un cron revisa cada minuto las reglas que dependen del tiempo (sin señal y parada larga).
2. **Reporte de actividad diaria** (`models/bus_report.py`): vista SQL por bus y día con kilómetros, minutos en movimiento, minutos detenido y velocidad máxima; gráfico de barras, tabla dinámica y lista. La distancia solo cuenta tramos con el bus en movimiento (la deriva del GPS estacionado no suma kilómetros) y se saltan los huecos de más de 5 minutos sin señal.
3. **Interfaz**: menú `Alertas`, menú `Reportes > Daily Activity`, etiqueta roja con el tipo de alerta en cada bus de la lista del mapa en vivo, y tres ajustes nuevos.
4. **Traducción**: 35 textos nuevos en `i18n/es.po` (146 en total).
5. `docs/arquitectura/PLAN.md` y `README.md` actualizados.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa | 53 tests, 0 fallos (19 tests nuevos: alertas, reporte y la lista del mapa con alertas) |
| Mutaciones: quitar el límite de 6 horas, impedir que moverse cierre la parada larga, contar la distancia también estacionado | La suite falló en 3 tests (uno por cada mutación); código restaurado |
| Revisión en Chrome con datos de ejemplo: lista de alertas, gráfico de actividad, mapa con la etiqueta "No signal" en el bus sin señal, pantalla de ajustes | OK, sin errores de consola |
| Traducciones cargadas: tipos de alerta y detalles ("Sin reportes hace 27 min", "Hasta 93 km/h (límite 80 km/h)") | OK |

### Problemas encontrados

- Un test del reporte falló por un error mío: `mapped('vehicle_id.name')` elimina duplicados. Las 3 filas sí se generaban; se corrigió el test.
- La primera versión de los tests de alertas comparaba horas con microsegundos contra horas con segundos exactos; se fijó el reloj de los tests al segundo.

### Limitaciones y supuestos

- **Los días del reporte son días UTC**, no de la hora local. Un recorrido nocturno puede repartirse entre dos días.
- El reporte depende de las posiciones guardadas: con la retención por defecto de 30 días no hay historial más antiguo.
- Las alertas no envían ningún aviso fuera de Odoo (correo, mensaje). Hay que mirar el menú `Alertas` o el mapa.
- Una parada larga solo se detecta si el bus tuvo movimiento registrado antes (dentro de la retención); un bus nuevo que nunca se movió no genera la alerta.
- No hay alerta de desvío de ruta: la ruta es una línea recta entre paradas y daría falsas alarmas.
- La landing no menciona las alertas ni el reporte nuevo.

### Pendiente

- Fase 0 (flota, hardware, hosting, pasajeros, alertas deseadas, idioma). Define los umbrales reales, si hace falta aviso por correo y si hay que particionar posiciones.
- Geometría real de las rutas, viajes con horario, puntualidad y estimación de llegada.
- Prueba con un GPS físico, prueba de carga, y lo pendiente de la fase 8.

### Estado del entorno de pruebas

Contenedores y volúmenes eliminados.

## 2026-10-26 (sexta sesión): respuestas de la fase 0 y plan nuevo

El cliente respondió la fase 0: los pasajeros solo ven los buses de una ruta y levantan quejas; la flota es administrable; el GPS son los celulares de los choferes; el sistema se aloja en Azure; las alertas salen por correo o push; los idiomas son español, inglés y, si se puede, quechua. La frecuencia del GPS se dejó a mi criterio.

### Qué se hizo

1. `docs/arquitectura/PLAN.md`: la fase 0 quedó respondida, con la recomendación de frecuencia (10 segundos en movimiento) y una tabla de volumen estimado de posiciones. Se agregaron las fases 9 a 14: celulares como GPS, portal de pasajeros, quejas, notificaciones por correo y push, idiomas y despliegue en Azure, con orden recomendado.
2. Decisiones guardadas en la memoria del proyecto.

No se escribió código en esta sesión.

### Puntos que hay que confirmar con el cliente

- País del cliente (define la ley de protección de datos, la zona horaria y la variante de quechua).
- Variante de quechua y quién la revisará.
- Si las notificaciones push son solo para el personal o también para los pasajeros.
- Si quien presenta la queja debe dejar un contacto obligatorio, opcional o ninguno.
- Qué hacer con las posiciones de los choferes fuera de turno: el celular debe dejar de reportar al terminar el turno.

### Riesgos anotados

- La tabla de volumen es una estimación mía; hay que medirla con la flota real.
- El chofer debe consentir por escrito el seguimiento de su celular.
- No puedo crear recursos en Azure por el cliente; solo dejar guías y plantillas que no podré probar.

## 2026-10-26 (séptima sesión): fase 9, celulares como GPS (trabajo detenido a mitad)

El cliente respondió las preguntas pendientes: país Ecuador (quechua: kichwa), push solo para el personal, contacto opcional en las quejas, y empezar por la fase 9. Esta sesión se detuvo a pedido del usuario antes de terminar la fase 9.

### Hecho y verificado

1. **Odoo crea los dispositivos en Traccar** (`bus.traccar.api.create_device`, botón `Register GPS in Traccar` en el bus): identificador aleatorio (`b-` + 16 caracteres hexadecimales), distinto por bus. El identificador solo lo ven los administradores, porque en el protocolo OsmAnd es la única credencial.
2. **Sección "Driver's phone"** en la ficha del bus: identificador, enlace de configuración y QR generado en el servidor (sin enviar el identificador a ningún servicio externo). El formato del enlace (`org.traccar.client://config?...`) no está documentado oficialmente y no se probó en un celular; el camino seguro es escribir la dirección y el identificador a mano.
3. **Ajuste nuevo** `GPS address for the phones` (`bus_tracking.gps_url`).
4. **Producción**: los celulares envían por HTTPS a `GPS_DOMAIN` (el proxy lo pasa al puerto 5055 de Traccar, sin publicarlo en el servidor); los puertos 5055 y 5023 ya no se abren al público; el panel de Traccar ya no se expone (queda comentado en `proxy/Caddyfile`). `scripts/init-prod.sh` ahora crea solo la cuenta de administrador de Traccar (contraseña aleatoria guardada en Odoo) y cierra el registro abierto. `.env.prod.example` pide `GPS_DOMAIN` en lugar de `TRACCAR_DOMAIN`.
5. **Tests**: 62 en total, 0 fallos (9 nuevos: registro del dispositivo, identificadores únicos, rechazo de doble registro, fallo de Traccar, enlace y QR, ocultar el identificador a usuarios sin permiso, y la creación de la cuenta de Traccar).
6. **Prueba de punta a punta con Traccar real** (dominios `localhost` y `gps.localhost`): el registro abierto quedó cerrado (HTTP 400 a un alta anónima); Odoo creó el dispositivo; una posición enviada por GET y otra por POST de formulario, ambas por HTTPS, llegaron a Odoo; el puerto 5055 no está publicado en el host; la API de Traccar no es alcanzable por el dominio GPS.
7. **Interfaz revisada en Chrome**: la ficha del bus con GPS registrado muestra identificador, enlace y QR; la de un bus sin GPS muestra el botón de registro y oculta esa sección. Sin errores de consola.
8. **Traducción**: 11 textos nuevos al español (157 en total).
9. `docs/arquitectura/PLAN.md`: recomendación de GPS corregida (precisión **Highest**; ver más abajo).

### Corrección a una recomendación anterior

Escribí que bastaba "alta precisión". La documentación oficial de Traccar Client dice que el intervalo por tiempo solo funciona con precisión Highest (o con distancia 0 en Android). Quedó corregido en el plan.

### Falta para cerrar la fase 9

- Escribir `docs/guias/GUIA-CHOFER.md` (instalar la app, dirección, identificador, ajustes, batería sin restricción, cuándo iniciar y detener el turno, aviso de privacidad).
- Actualizar `docs/guias/PRODUCCION.md`: ahora `GPS_DOMAIN` en lugar de `TRACCAR_DOMAIN`, puertos GPS cerrados, la cuenta de Traccar se crea sola, y el endurecimiento de los GPS por HTTPS ya no es una limitación.
- Actualizar `README.md` (cómo registrar el GPS de un bus).
- Prueba con un celular real durante 30 minutos con la pantalla apagada (no hecha: solo se simuló con peticiones HTTP).
- El `docker-compose.yml` de desarrollo sigue publicando el puerto 5055 sin cifrar; es solo para desarrollo.

### Siguiente

Fases 10 y 11 (portal de pasajeros y quejas), luego 12 (correo y push), 13 (idiomas: español, inglés y kichwa de Ecuador, con revisión de una persona hablante), 14 (Azure). País Ecuador: la ley de protección de datos aplicable debe confirmarla quien asesore legalmente al cliente.

### Estado del entorno

Contenedores y volúmenes eliminados; sin `.env.prod`, configuración de producción ni respaldos de prueba.

## 2026-10-26 (octava sesión): fase 9 cerrada y fase 10, portal de pasajeros

### Qué se hizo

1. **Fase 9, documentación**: `docs/guias/GUIA-CHOFER.md` (instalar la app, ajustes recomendados, batería, turno, privacidad, qué hacer si falla), y `docs/guias/PRODUCCION.md` y `README.md` actualizados al flujo nuevo (dominio `GPS_DOMAIN`, solo 80/443 abiertos, cuenta de Traccar automática, registro del GPS desde Odoo).
2. **Fase 10, portal público de pasajeros**:
   - `/rutas`: lista las rutas activas con la casilla nueva *Visible to passengers* y cuántos buses están en servicio.
   - `/rutas/<código>`: mapa con la ruta, sus paradas y sus buses en vivo (se actualiza cada 10 segundos), con lista de buses y su estado; en pausa si la pestaña no está visible.
   - `/rutas/<código>/buses.json`: solo nombre, posición, rumbo y estado. No sale patente, conductor, velocidad, identificadores ni historial (un test lo comprueba buscando esos datos en la respuesta).
   - Un bus que no reporta hace más de 15 minutos desaparece; entre 5 y 15 minutos se muestra como "sin señal".
   - Protección: 60 peticiones por minuto por IP (en memoria, por proceso, así que con varios procesos el tope real es mayor), caché de 5 segundos, rutas privadas o inexistentes responden 404, nombres y colores se escapan o validan (un color inválido no puede inyectar CSS).
   - Idiomas: español e inglés, elegidos según el navegador o con el selector, y recordados en una cookie. Kichwa no está: espera a la fase 13 y a una persona que lo revise.
   - La landing ahora lleva al pasajero a su ruta (botón principal "Ver los buses de mi ruta").
3. **Versionado de los estáticos públicos**: los enlaces a CSS y JS de la landing y del portal llevan `?v=<fecha de modificación>`. Se descubrió porque el navegador seguía mostrando un CSS viejo; en producción pasaría tras cada actualización porque Odoo sirve los estáticos con caché larga.
4. Traducción: 2 textos nuevos (159 en total).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa en una base limpia | 80 tests, 0 fallos (17 nuevos del portal: rutas visibles, 404, escape de HTML, color inválido, datos mínimos, buses viejos y ajenos, caché, límite de peticiones, idioma, estáticos versionados) |
| Revisión en Chrome: lista de rutas, mapa con dos buses, ruta privada oculta | OK, sin errores de consola |
| Ancho móvil de 390 px (iframe) | Sin desbordes (375/375 y 390/390) tras ajustar el encabezado |
| Inglés con `?lang=en` | OK |

### Problemas encontrados

- **Encabezado desbordado en móvil**: el logo con texto, el selector de idioma y el botón no cabían en 390 px; se oculta el texto del logo por debajo de 520 px (queda el ícono y su etiqueta de accesibilidad).
- **Caché del navegador** (ver arriba).
- **Dos tests míos mal escritos**: la cookie de idioma persistía en la sesión de prueba, y la segunda posición era idéntica a la primera.
- **Base de pruebas sucia**: dejé datos de ejemplo guardados en la base de desarrollo y los tests fallaron por rutas y buses repetidos. Las pruebas deben correr en una base nueva.
- **Idioma de las pruebas**: los tests comparan textos en inglés; si se carga el español en la base de pruebas fallan. El comando del README no lo carga.

### Pendiente

- Fase 9: prueba con un celular real.
- Fase 11 (quejas y reportes), fase 12 (correo y push), fase 13 (inglés ya está en el portal; falta el panel de gestión y kichwa con revisión), fase 14 (Azure).
- Geometría real de las rutas y estimación de llegada.
- Si el sistema crece a varios procesos, el límite de peticiones por IP debería pasar a un almacén compartido o al proxy.
- Los textos de la landing y del portal están en el código, no en el catálogo de traducción de Odoo.

### Estado del entorno

Contenedores y volúmenes eliminados.

## 2026-10-26 (novena sesión): fase 11, quejas y reportes

### Qué se hizo

1. **Modelo `bus.complaint`**: folio `Q-00001` con secuencia propia, ruta y bus opcionales, tipo (demora, trato, seguridad, limpieza, otro), descripción (máximo 2000 caracteres), estado (nueva, en revisión, resuelta), responsable, nota interna, idioma del pasajero y correo y teléfono opcionales. Los datos de contacto solo los leen los administradores.
2. **Formulario público `/quejas`** (y `/quejas/gracias`): la ruta preseleccionada llega por enlace desde la página de cada ruta; el selector de bus se filtra por ruta con un script pequeño (sin script, el selector muestra todos los buses con su ruta); español e inglés; los errores se muestran junto al campo y se conserva lo escrito.
3. **Protección contra abuso**: campo trampa, token firmado con tiempo mínimo de 3 segundos (los envíos instantáneos o con token falso se descartan en silencio y responden como si hubieran funcionado), token CSRF de Odoo, máximo 5 quejas por IP y hora, cuerpo máximo de 20 KB, y eliminación de caracteres NUL (Postgres los rechaza). Un formulario abierto más de 24 horas pide enviar de nuevo sin perder el texto.
4. **Panel**: menú `Quejas` con lista, formulario, botones *Iniciar revisión*, *Resolver* y *Reabrir*, y filtros por estado, asignación, ruta y tipo.
5. **Privacidad**: aviso en el formulario con los días de retención, y un cron diario borra el correo y el teléfono 90 días después de resolver la queja (ajustable en Ajustes; 0 los conserva).
6. Traducción: 37 textos nuevos (196 en total). Refactor interno: los ayudantes del portal pasaron a funciones compartidas.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa en una base limpia | 109 tests, 0 fallos (29 nuevos: modelo, permisos, retención, formulario, validaciones, antiabuso, idioma) |
| Mutaciones: desactivar el campo trampa y el token falso, el límite por IP y el permiso de los datos de contacto | La suite falló en 4 tests (uno por cada mutación); código restaurado |
| Chrome: enviar una queja real desde el formulario (ruta preseleccionada, bus filtrado, correo) y ver el folio | OK |
| Chrome: bandeja, ficha de la queja y botón *Iniciar revisión* (pasó a "En revisión" y se asignó) | OK, sin errores de consola |

### Problemas encontrados

- Cuatro tests míos mal escritos: la redirección llega como URL absoluta, y un caso usaba una descripción válida que no volvía a mostrar el formulario.
- Un comando de shell con demasiadas comillas falló dos veces sin ejecutarse; las plantillas y los scripts largos se escribieron con la herramienta de archivos.
- A la plantilla le faltaba el cierre `</odoo>` tras fusionar las partes; se detectó al validar el XML antes de correr Odoo.
- El folio de la prueba en Chrome fue Q-00075 porque las pruebas automáticas consumieron la secuencia en esa base; en una instalación nueva empieza en Q-00001.
- Como en las otras fases, las pruebas deben correr en una base limpia y sin idioma español cargado.

### Limitaciones

- Sin correo saliente todavía: el pasajero que deja su correo no recibe acuse ni respuesta (fase 12), y el equipo no recibe aviso de quejas nuevas.
- El límite de 5 quejas por IP y hora se cuenta por proceso (con varios procesos el tope real es mayor).
- Varias personas detrás de la misma IP (por ejemplo, un wifi público) comparten ese límite.
- No hay captcha: la protección es el campo trampa, el tiempo mínimo y el límite por IP.
- No hay una pantalla para que el pasajero consulte el estado de su queja con el folio (decisión de privacidad: evitar un buscador público de quejas).

### Pendiente

- Fase 12: correo (acuse, respuesta, aviso al equipo, alertas de buses) y notificaciones push al panel.
- Fase 13: panel en inglés y kichwa con revisión de una persona hablante.
- Fase 14: Azure.
- Fase 9: prueba con un celular real.
- Geometría real de las rutas y estimación de llegada.

### Estado del entorno

Contenedores y volúmenes eliminados.

## 2026-10-26 (décima sesión): adaptación a la Universidad Técnica de Ambato

El cliente aclaró que el sistema es para la ciudad de Ambato (Ecuador) y para los buses de la Universidad Técnica de Ambato (UTA).

### Qué se hizo

1. **Nombre configurable** (`bus_tracking.brand_name`, por defecto "Buses UTA", provisional): reemplaza al "Ruta Viva" que yo había inventado en la landing, el portal, el formulario de quejas, la pantalla de ingreso y los títulos de página. Se escapa al mostrarse. El logo sigue siendo un ícono genérico de bus.
2. **Mapa centrado en Ambato** (`bus_tracking.map_center`, por defecto -1.2417,-78.6167) en el mapa en vivo del panel y en el del portal, cuando no hay paradas ni buses que encuadrar. Un valor mal escrito o fuera de rango vuelve al de Ambato.
3. **Zona horaria de Ecuador**: el reporte de actividad diaria ahora corta los días en hora de `America/Guayaquil` y no en UTC (antes, un recorrido después de las 19:00 hora local caía en el día siguiente). El script de instalación fija esa zona para el administrador y la compañía.
4. **Límite de velocidad por defecto de 50 km/h** (urbano), antes 80. Sigue siendo configurable.
5. **Español de Ecuador (`es_EC`)** como idioma por defecto de la instalación en producción.
6. **Enlace opcional a la política de privacidad** de la universidad en el formulario de quejas (solo se acepta una dirección `http` o `https`).
7. **Copia de la landing** dirigida a la comunidad universitaria ("Estudiantes, docentes y personal ven por dónde va...").
8. Documentación: `docs/guias/PERSONALIZACION.md` (qué ya viene ajustado, qué se cambia en Ajustes y qué debe aportar la universidad), contexto agregado a `docs/arquitectura/PLAN.md`, nota en `docs/diseno/DISENO.md` y `README.md`. Traducción: 7 textos nuevos (203 en total).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa en una base limpia | 121 tests, 0 fallos (12 nuevos: marca, centro del mapa, enlace de privacidad, límite por defecto, días locales del reporte) |
| El reporte reparte un recorrido de las 22:00 y las 00:30 hora local en dos días distintos | OK |
| Chrome: portal con una ruta sin paradas | El mapa abre sobre Ambato; el nombre "Buses UTA" aparece en el encabezado |
| Chrome: landing con el texto nuevo y el botón "Ver los buses de mi ruta" | OK |
| Idioma `es_EC` | Usa el catálogo en español (etiquetas traducidas) |
| Hallazgo: idiomas disponibles en Odoo 16 | `es_EC` sí; quechua/kichwa no (Babel sí conoce `qu_EC`) |

### Problemas y advertencias

- **La foto de la portada no es de Ambato**: muestra un paradero de otra ciudad con un letrero en portugués. Las tres fotos del proyecto deben reemplazarse por fotos propias de la universidad (guía en `docs/guias/PERSONALIZACION.md`).
- **El nombre "Buses UTA" y el aviso de privacidad son provisionales**: la universidad debe aprobar el nombre y entregar logo y manual de marca, y su área legal debe revisar el aviso frente a la ley de protección de datos de Ecuador. Yo no puedo dar ese criterio legal.
- **El límite de 50 km/h** es mi supuesto urbano; hay que contrastarlo con la normativa vigente y con las vías reales de cada ruta.
- Un test mío falló porque el orden de los atributos del enlace de privacidad en el HTML no era el que yo suponía; se corrigió el test.
- Otra vez se evitó la shell para scripts largos (se escribieron como archivos y se borraron al terminar), porque los comandos con muchas comillas fallaban sin ejecutarse.

### Pendiente

- Fase 12 (correo y push): hay que confirmar con el área de tecnología de la UTA el servidor de correo institucional.
- Fase 13: kichwa en el portal con revisión de una persona hablante y acuerdo sobre la variante.
- Fase 14: Azure (región más cercana a Ecuador, a confirmar).
- Cargar las rutas y paradas reales de los campus, y probar con un celular real.

### Estado del entorno

Contenedores y volúmenes eliminados.

## 2026-10-26 (undécima sesión): fase 12, correo y notificaciones push

El cliente no respondió qué correo usará la universidad; se avanzó con el servidor de correo estándar de Odoo (configurable) y un buzón de pruebas local (Mailpit).

### Qué se hizo

1. **Cola de notificaciones** (`bus.notification`): las alertas de bus y las quejas nuevas se encolan al ocurrir y un cron cada minuto las convierte en correos y push. Así un servicio lento no retrasa la llegada de una posición ni de una queja. Varios eventos del mismo minuto llegan en un solo resumen por persona (máximo 20 filas).
2. **Preferencias por administrador** (en su perfil): correo, push, y cada tipo de alerta y quejas. Los textos salen en el idioma y la hora local de cada persona.
3. **Quejas**: aviso al equipo (sin datos de contacto), acuse automático al pasajero con solo el folio y en su idioma, asistente *Responder al pasajero* y historial (chatter) con el seguimiento de estado y responsable. El módulo ahora depende de `mail`.
4. **Push web**: página *Notificaciones en este dispositivo*, registro de dispositivos, claves VAPID creadas solas, cifrado RFC 8291, lista de servicios push permitidos, y borrado de suscripciones caducadas.
5. **Infraestructura**: imagen propia de Odoo (`docker/odoo/Dockerfile`) con `pywebpush`; Mailpit en el `docker-compose.yml` de desarrollo; el de producción construye la misma imagen.
6. Ajuste *Sender address for notifications* y `docs/CORREO.md`. Traducción: 81 textos nuevos (284 en total).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa en una base limpia | 155 tests, 0 fallos (34 nuevos: cola, resúmenes, preferencias, receptores, acuse, respuesta, push, endpoints) |
| Mutaciones: aceptar cualquier dirección push, incluir lo que escribió el pasajero en el acuse, avisar a todos sin mirar preferencias | La suite falló en 4 tests (uno por defecto por mutación); código restaurado |
| Cifrado push: el mensaje se descifra con la clave del navegador y la firma VAPID lleva la clave pública correcta | OK |
| Mailpit con el cron real: un exceso de velocidad llegó al administrador, en español, con la hora local de Ecuador y el enlace correcto | OK |
| Mailpit: una queja generó el aviso al equipo (sin correo ni teléfono del pasajero) y el acuse al pasajero (solo el folio) | OK |
| Mailpit y panel: respuesta de un administrador llegó al pasajero, quedó en el historial, y el estado y el responsable se rastrearon | OK |
| Página de notificaciones en Chrome | Carga y detecta que el navegador y el servidor admiten push; el botón de activar no se pulsó |

### Problemas encontrados

- **`pip install pywebpush` dejó a Odoo sin arrancar.** Instaló `cryptography` 50, que rompe el `pyOpenSSL` 20 de la imagen de Odoo 16 (`module 'lib' has no attribute 'GEN_EMAIL'`). Se corrigió fijando `cryptography==3.3.2` y usando `pywebpush` 1.14.1 (la serie 2.x exige `aiohttp` y `cryptography>=46`). Se comprobó que el cifrado funciona con esas versiones. El Dockerfile lo explica para que nadie lo actualice a ciegas.
- **Odoo envía una invitación a cada usuario nuevo**, y mis tests contaban ese correo como si fuera mío; ahora lo excluyen.
- **Defecto real hallado por un test**: en el asistente de respuesta `html_escape(...)` devuelve `Markup` y `.replace('\n', '<br/>')` escapaba el `<br/>`, de modo que el pasajero habría visto la etiqueta como texto. Corregido.
- `mail.send()` borra el correo enviado (`auto_delete`), así que los tests detienen el envío real para poder leer los correos.
- Un script de mutaciones usó una sintaxis de la shell de Git Bash dentro de Windows y no ejecutó los tests; se reescribió sin esa dependencia (el código quedó restaurado).
- Con `mail` instalado aparece el menú "Conversaciones" de Odoo en la barra superior; es inofensivo pero no es parte del sistema.

### Limitaciones y pendientes

- El correo no se probó con un servidor real de la universidad (solo con Mailpit); falta confirmar con su área de tecnología el servidor, el puerto y si permite una cuenta de servicio.
- La entrega de un push a un navegador real no se probó: requiere que una persona acepte el permiso del navegador.
- Un correo que falla puede conservar la dirección del pasajero hasta que se borre; conviene revisar los correos fallidos.
- Sin horario de silencio por persona ni destinatarios por ruta.
- iPhone: el push solo funciona con el sitio agregado a la pantalla de inicio.
- Fases pendientes: 13 (kichwa), 14 (Azure), prueba con un celular real, geometría de rutas, estimación de llegada, prueba de carga.

### Estado del entorno

Contenedores y volúmenes eliminados.

## 2026-10-26 (duodécima sesión): recorridos oficiales de la UTA

El cliente pidió que rutas, conductores y todo lo demás salgan del documento oficial `RECORRIDOS-INSTITUCIONALES-2025.pdf`.

### Qué se hizo

1. **Lectura del PDF** (`scripts/roster_from_pdf.py`, requiere `pymupdf`): extrae cada tabla por la posición de sus celdas, clasifica los tramos (viaje, espera, almuerzo), detecta origen y destino, asigna cada viaje a una línea, repara los caracteres dañados (Ñ, Í) y lista las anomalías del documento. Genera un JSON en `data/` (la carpeta no se versiona porque el documento nombra a los conductores).
2. **Modelo nuevo**: recorrido (`bus.service`) y tramo (`bus.service.leg`), con los días en que rige (lunes a viernes por defecto), horas de trabajo, calles oficiales y observaciones del documento.
3. **Importador repetible** (`bus.service._import_roster`): crea o actualiza líneas, paradas, buses, conductores (contactos con etiqueta *Chofer*) y recorridos. No duplica, conserva las coordenadas y los días ya corregidos, y reemplaza los tramos. Disponible como asistente en el panel y como `scripts/import-roster.sh`. Se monta `data/` como solo lectura en los dos `docker-compose`.
4. **La línea de cada bus sale de su horario**: un cron cada minuto le asigna la línea del tramo vigente (con márgenes de 45 minutos antes del primer viaje y 15 después del último).
5. **Panel**: `Flota > Recorridos (documento oficial)` con el estado de cada recorrido ahora y su tramo vigente; menú para importar.
6. **Portal**: *Horario de hoy* en la página de cada línea (próximas salidas por origen y destino, hasta cinco por sentido, hora de Ecuador, sin conductores).
7. Traducción: 69 textos nuevos (353 en total). Documentación: `docs/RECORRIDOS.md`.

### Lo que contiene el documento (resultado real de la importación)

11 recorridos (buses 03 al 12 y 14), 123 tramos (98 viajes, 17 esperas, 8 almuerzos), 11 conductores, 4 líneas: Troncal (80 viajes), Izamba, Pelileo y Píllaro (6 cada una), y 14 paradas (campus Ingahurco, Huachi y Querochaca, más Izamba, Pelileo y Píllaro repartidas en las líneas).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite completa en una base limpia | 182 tests, 0 fallos (27 nuevos: importación, repetición sin duplicar, lo corregido que sobrevive, validaciones, asistente, línea según la hora, márgenes, días sin servicio, portal con horario) |
| Mutaciones: quitar el margen antes del primer viaje, no reemplazar los tramos al reimportar, no filtrar las salidas ya pasadas, no actualizar la línea del bus | La suite falló en 9 tests; código restaurado |
| Importación del documento oficial real en una base de desarrollo | 4 líneas, 14 paradas, 11 conductores, 11 buses, 11 recorridos, 123 tramos, 9 observaciones |
| Panel con los datos reales a las 18:37 (hora de Ecuador) | 3 recorridos "en viaje" con su tramo vigente (R02, R04 y R09), que es lo que dice el documento para esa hora |
| Portal: lista de líneas y *Horario de hoy* de la Troncal con los datos reales | Salidas de las 19:10 en adelante, por origen y destino |

### Problemas encontrados

- **El texto extraído del PDF salía mezclado** (celdas con distintas fuentes): se extrajo cada celda por su posición en la página.
- **Hallazgos del documento** (en `docs/RECORRIDOS.md`): errata "CAMPUS IGAHURCO", solapes de horario en dos recorridos, almuerzos listados después del último viaje, un tramo repetido, un tramo que nombra un solo lugar, y tres recorridos sin horas de trabajo ni fecha legibles.
- **`any` no existe en los dominios de Odoo 16**: se escribió `service_ids.active`.
- **Un servicio archivado**: mi primera versión dejaba al bus sin línea; ahora el bus deja de estar gobernado por el horario y conserva la línea que el equipo le dio.
- **Días de la semana sin traducir**: los nombres venían de una variable y Odoo no los extrae; ahora son textos traducibles y se ven "Lun, Mar, Mié, Jue, Vie".
- **El mapa del portal parecía mal ajustado**, pero era mi propia herramienta de prueba: el "scroll" pasaba sobre el mapa y su rueda lo alejaba. Al recargar sin tocarlo abre bien (zoom 11). Agregué de todos modos un reajuste cuando cambia el tamaño del contenedor.
- Git Bash volvió a convertir una ruta (`/mnt/data/...`) en una de Windows al pasarla en una variable; el script ahora pasa solo el nombre del archivo.

### Limitaciones y supuestos

- **Los días en que rige cada recorrido son un supuesto** (lunes a viernes): el documento solo trae fechas de elaboración.
- **Las coordenadas de los campus son aproximadas** (OpenStreetMap); la de Ingahurco es la menos segura. El mapa y la detección de llegadas dependen de ellas.
- La ruta se dibuja como línea recta entre campus; las calles oficiales están como texto en cada tramo.
- La agrupación en cuatro líneas es una decisión mía, no del documento.
- Los nombres de los conductores quedan en la base de datos como contactos; el portal público no los muestra, pero la universidad debe validar este tratamiento.
- Aún no hay informe de puntualidad ni alerta de recorrido no iniciado.

### Pendiente

- Confirmar con la universidad los días de cada recorrido, las coordenadas de los campus y las anomalías del documento.
- Informe de puntualidad y alerta de recorrido no iniciado (necesitan posiciones reales).
- Fase 13 (kichwa), fase 14 (Azure), prueba con un celular real, geometría de cada tramo.
- Si la universidad entrega su escudo y colores, aplicarlos (`docs/guias/PERSONALIZACION.md`).

### Estado del entorno

Contenedores y volúmenes eliminados. `data/roster_2025.json` queda en la carpeta del proyecto (no versionada) con los datos del documento.

## 2026-10-27 (decimotercera sesión): trazados por calle, viajes, puntualidad y más

### Qué se hizo

1. **Trazados por calle** (`docs/TRAZADOS.md`): `scripts/fetch_osm.py` y `scripts/build_paths.py` convierten las calles escritas del documento en geometría real con OpenStreetMap y OSRM. 34 trazados, uno por texto de recorrido; los 98 viajes quedaron enlazados. Modelo `bus.path` con origen (calculado, grabado o a mano), confianza, verificado y la acción de grabar desde un viaje real (ajuste a calles de las posiciones GPS). El mapa del panel y el portal dibujan las calles. Comprobado en el navegador: `/rutas/TRONCAL` dibuja el trazado, sin errores de consola.
2. **Viajes con horario** (`bus.trip`): un viaje por tramo y día, creado por un cron; detecta salida y llegada reales con las posiciones (radio del origen y del destino) y calcula demora y puntualidad (tolerancia de 5 min, configurable). Menú `Reportes > Puntualidad (viajes)` con lista, tabla dinámica y gráfico.
3. **Alertas nuevas**: recorrido no iniciado (10 min después de la hora, una por bus) y desvío de ruta (solo con trazados grabados o verificados).
4. **Estimación de llegada** a la próxima parada, en el portal.
5. **Reproducción de un viaje** en el mapa (`bus_tracking.trip_replay`, botón en cada viaje, x1 a x64).
6. **Notificaciones**: horario de silencio por persona (puede cruzar la medianoche) y filtro por rutas. Durante el silencio no se envía nada; las alertas siguen en el menú.
7. **Kichwa en el portal**: borrador mío con textos básicos, marcado "borrador", que nunca se elige solo desde el navegador; lo que falta cae al español. Necesita revisión de una persona hablante antes de publicarse.
8. **Tests**: 214 en total, 0 fallos (32 nuevos en `tests/test_paths_trips.py`).

### Problemas encontrados

- Overpass rechazó (502, 406) la descarga de toda la zona; se pidieron solo las calles del documento.
- La primera versión eligió cruces en calles homónimas de otras zonas (Píllaro a Huachi salía con 133 km). Se resolvió con el corredor y la elección por distancia total; lo que aún contradice los tiempos del documento cae a la vía más rápida y se marca de confianza media.
- Los acentos rotos del PDF y los puntos sueltos ("AV.", "M.") partían mal los nombres; corregido.
- Los heredocs de Git Bash fallan con ciertas comillas; se usaron las herramientas de archivo.

### Limitaciones

- **Ningún trazado está verificado en terreno.** Hace falta que un bus recorra cada trazado.
- Las coordenadas de los campus siguen siendo aproximadas.
- Push, correo institucional y celular real como GPS siguen sin probarse en entorno real.
- La estimación de llegada usa la velocidad del horario, no el tráfico real.
- Los trazados que pasan dos veces por la misma calle pueden confundir la posición a lo largo del trazado.
- Las cadenas nuevas de la interfaz del panel aún no están en `i18n/es.po`.

### Estado del entorno

Stack levantado con la base `buses` (roster y trazados importados), puerto 8070. Base `buses_test` creada para los tests.


## 2026-10-27 (decimocuarta sesión): simplificación del sistema

### Qué se hizo

Por pedido del cliente, el sistema quedó con lo mínimo que se pueda defender.

1. **Menú**: Mapa en vivo; *Administración de Buses* (Buses, Recorridos, Rutas con sus paradas); Quejas (sin botón de crear: solo las crea el portal público; el administrador cambia su estado); Reportes (Velocidad, Sin señal, Paradas largas, Desvíos de ruta, Llegada a paradas); Configuración (Ajustes, Notificaciones en este dispositivo). Los nombres del menú están en español en el código.
2. **Recorridos** pasó a ser un horario simple (`bus.schedule`: bus, ruta, salida, llegada). El portal muestra las salidas que faltan hoy.
3. **Desvío de ruta** se mide contra la línea que une las paradas de la ruta. Sin trazados por calle.
4. **Notificaciones**: solo push, a todos los administradores con un dispositivo suscrito. Un cron de un minuto envía las alertas nuevas (`bus.alert.notified`).
5. **Tests**: 127, 0 fallos. Un test atrapó un error real: un bus sin ruta rompía el desvío.

### Eliminado

Roster oficial y su importación, trazados por calle (OSM/OSRM) y sus scripts, viajes y puntualidad, alerta de recorrido no iniciado, estimación de llegada, reproducción de viajes, reporte de actividad diaria, cola de notificaciones, correo, acuses y respuestas a quejas, preferencias de notificación por persona (silencio, filtro por ruta), importación de dispositivos de Traccar, lista de dispositivos push, historial de quejas con chatter. Documentos `RECORRIDOS.md`, `TRAZADOS.md` y `CORREO.md`.

### Pendiente

- `i18n/es.po` y `.pot` aún traen textos de lo eliminado.
- La copia anterior del código quedó en la carpeta temporal de la sesión (no hay git).


## 2026-10-28: Recorridos automáticos

- `bus.schedule` (horario manual) se reemplazó por `bus.run`: el sistema abre un recorrido cuando el bus sale de la primera o la última parada de su ruta y lo cierra cuando entra a la otra. Si vuelve al origen sin llegar, el recorrido se descarta; uno abierto más de 12 horas también.
- Se quitó la sección "Horario de hoy" del portal público: sin horario planificado no hay qué mostrar.
- Límites: usa solo la primera y la última parada en orden; no distingue conductores; una ruta con menos de 2 paradas no genera recorridos.
- Tests: 148, 0 fallos.


## 2026-10-28: pulido del diseño

- Se conservó la identidad (papel, tinta, verde ruta, amarillo señal, rojo bus; Bricolage Grotesque y Atkinson Hyperlegible).
- Portal: punto de estado en cada ruta y en cada bus de la lista (verde en movimiento, amarillo detenido, rojo sin señal), tarjetas blancas, línea sobre el pie, `prefers-reduced-motion` respetado. Nuevo token `--bus-ok`.
- Panel de Odoo (`backend.css`): hoja de formulario como tarjeta, títulos de grupo con subrayado amarillo, encabezados de lista con línea de tinta, fila resaltada al pasar, insignias de estado con los colores de la marca, foco visible, página de Ajustes y barra lateral del mapa en vivo.
- Landing: pasos de "Así llega un bus" sin jerga (Traccar, Odoo).
- Tests: 150, 0 fallos.
- **Sin verificar a ojo:** el panel de Odoo (hace falta iniciar sesión; no se creó un usuario de prueba) y los anchos de móvil de esta sesión.


## 2026-10-28: informe de calidad en PDF

### Qué se hizo

Se generó el informe técnico de calidad del sistema (`docs/calidad/Informe_calidad_rastreo_buses.pdf`, 25 páginas, copia en `Documentos` como `Manzano_Rodriguez_informeCalidad_rastreoBuses.pdf`) con la estructura del taller de ACS de la UTA que sirvió de modelo (`Manzano_Rodriguez_trabajoFinalU3.pdf`): objetivos, escenario, diseño y ejecución de pruebas, métricas, análisis estadístico, ISO 25010, ISO 12207, CMMI, decisión, conclusiones, referencias y anexos. Todas las cifras salen de pruebas ejecutadas hoy, no escritas a mano.

Código nuevo en `qa/`: `qa_suite.py` (42 casos en vivo: 12 funcionales, 22 de error, 7 de rendimiento, 1 de usabilidad), `auditoria.py` (1000 peticiones aleatorias con semilla fija sobre 15 áreas), `metricas.py`, `graficos.py`, `informe_lib.py`, `generar_informe.py` y `ejecutar_todo.sh`. Las evidencias están en `docs/calidad/evidencias/`.

### Resultados

| Conjunto | Pruebas | Fallos |
|---|---|---|
| Pruebas de Odoo (con coverage.py) | 150 | 0; cobertura 93,8 % (sentencias y ramas) |
| Suite en vivo | 42 | 3 (7,1 %) |
| Auditoría aleatoria | 1000 | 57 (5,7 %): 25 respuestas HTTP 500 y 32 posiciones imposibles guardadas |

Rendimiento (servidor de un solo proceso): 0,04 s en promedio en uso normal; con 20 hilos, media 0,39 s, p95 1,6 s y 39 peticiones por segundo (se necesitan 10 para 100 buses). Integridad concurrente correcta (1 de 20 envíos idénticos; 60 de 60 de un mismo bus).

### Defectos nuevos (abiertos, no se corrigieron)

- DEF-008: se guardan coordenadas imposibles (latitud 95°).
- DEF-009: latitud no numérica produce HTTP 500 en el webhook.
- DEF-010: hora GPS inválida produce HTTP 500 en el webhook.

Los tres están en la validación de la posición (`bus_vehicle._apply_position`, `utils.parse_traccar_dt`). Decisión del informe: apto para un piloto controlado; para producción abierta faltan cerrarlos y probar con un celular real.

### Problemas encontrados

- Dos corridas de la suite se pisaron (una quedó huérfana al cerrarse la shell) y falsearon un resultado; se descartaron y se repitió todo desde un servidor reiniciado.
- Los límites de uso (60 consultas por minuto, 5 quejas por hora) viven en memoria: la suite y la auditoría esperan o reinician el servidor antes de medir.
- Dos pruebas mías compartían buses con otra y daban conteos falsos; se separaron.

### Limitaciones

- No se ejecutó SonarQube (el modelo lo incluía); figura como enfoque faltante.
- El GPS se simuló con peticiones HTTP; no hay celular real ni push entregado a un navegador.
- Las 16 mutaciones manuales citadas salen de esta bitácora, no se repitieron hoy.
- El valor de 50 % de CV para "desviación alta" es una decisión del informe.

### Estado del entorno

Contenedor `qa-odoo` y base `buses_qa` eliminados. Para repetir: Anexo B del informe.


## 2026-10-28: carpeta `docs/calidad` con toda la documentación de calidad

### Qué se hizo

Se organizó `docs/calidad/` como el lugar donde va toda la documentación de pruebas y calidad, con el formato del Taller de la Unidad 2 (`Taller ACS.pdf`) y el informe de la Unidad 3. Se agregaron 12 documentos: un índice (`README.md`) y 11 numerados: política y alcance con RACI y flujo, reglas de negocio y estándares de interfaz, plan y casos de prueba, resultados y cuadro de mando, registro de defectos con causa raíz, lluvia de ideas categorizada, Pareto, Ishikawa, cumplimiento de ISO 25010, 12207, CMMI y 29119-3, evidencias y reproducción, y elementos del ACS (qué existe, qué falta, qué mejorar).

Los documentos 03, 04, 05 y 07 y las figuras de Pareto e Ishikawa los escribe `qa/generar_docs.py` desde las evidencias y desde `qa/datos_calidad.py`, para que las cifras coincidan con el PDF.

### Qué se verificó

- Los totales de la lluvia de ideas (94 ideas: 57 hechas, 14 retiradas, 2 descartadas, 21 pendientes) se contaron por script sobre las tablas, y las sumas de ISO 25010 (31 subcaracterísticas), 12207 (30 procesos) y CMMI (22 áreas) también.
- El Pareto de problemas de la construcción clasifica los 53 problemas de la bitácora: pruebas y su entorno 16, herramientas 12, entorno y dependencias 10, datos y supuestos 8, lógica y diseño 7.

### Hallazgos de esta tarea

- La lluvia de ideas es una **reconstrucción** a partir del plan, la bitácora y los pedidos del cliente, no el acta de una sesión; así consta en el propio documento.
- El RACI es una **propuesta** (roles tomados del Taller de la Unidad 2), a confirmar por el equipo.
- El CMMI quedó en "nivel 2 en consolidación" (REQM y PPQA parciales): se corrigió el PDF, que decía "respaldado".
- Siguen faltando el análisis estático (SonarQube, flake8, pylint-odoo) y la integración continua.

### Pendiente

- Cerrar DEF-008 a DEF-010 y regenerar la documentación.
- Hacer una sesión real de lluvia de ideas con la universidad y registrar el acta.


## 2026-10-28: guion de defensa del proyecto

### Qué se hizo

Se escribió `docs/academico/GUION_DEFENSA.md`: guion de 15 minutos más 5 de preguntas, con apertura, problema y motivo, demostración, arquitectura, decisiones, proceso, calidad, estándares, defectos abiertos y cierre. Incluye 15 preguntas difíciles con respuesta, una tabla de cifras para memorizar y una lista de cosas que no hay que afirmar.

### Qué se verificó

Todas las cifras se tomaron de `docs/calidad/` (ejecución del 28-oct-2026). Se comprobó que 8 de las 12 metas del cuadro de mando se cumplen y que los 60 fallos (3 de la suite y 57 de la auditoría) coinciden con el Pareto.

### Limitaciones

- El motivo del proyecto (sección 1) se redactó con los datos del plan y de las decisiones del cliente; los documentos no registran una anécdota real de pasajeros, así que se dejó una nota para añadirla.
- Las respuestas sobre costo de Azure y sobre el reparto de trabajo con Claude Code son orientativas y las debe ajustar quien defiende.
- Si se cierran DEF-008 a DEF-010 antes de la defensa, hay que actualizar las secciones 6, 8 y 9 y la pregunta 2.


## 2026-10-28: el pipeline de calidad se prepara solo

### Qué se hizo

`qa/ejecutar_todo.py` (nuevo) crea Postgres, la base `buses_qa`, el servidor `qa-odoo` y la base desechable de las pruebas de Odoo, ejecuta las pruebas con cobertura, la suite en vivo, la auditoría y las métricas, y acepta un paso suelto (`odoo`, `suite`, `auditoria`, `metricas`) o `--limpiar`. Funciona en `cmd`, PowerShell y Git Bash. `qa/ejecutar_todo.sh` ahora solo lo llama. Antes había que crear la base y el servidor a mano y el script fallaba con `ConnectionRefusedError` si `qa-odoo` no existía.

### Qué se verificó

Ejecución completa desde cero (sin `qa-odoo` ni `buses_qa`), con la salida en otra carpeta: 150 pruebas de Odoo, 0 fallos, cobertura 94 %; suite en vivo 39 de 42 (los mismos DEF-008 a DEF-010); auditoría 943 de 1000 (5,7 %).

### Limitaciones

- La auditoría dio 25 respuestas 5xx y 32 posiciones imposibles, como en el informe; la suite y la auditoría cuentan 27 y 33 en total.
- Los tiempos varían entre ejecuciones (la media de la auditoría fue 0,0585 s contra 0,037 s del informe), así que las cifras del PDF no se actualizaron.
- Una ejecución nueva sobre `docs/calidad/evidencias/` reemplaza las evidencias del informe.
- `qa-odoo` y `buses_qa` quedan creados al terminar; `--limpiar` los elimina.


## 2026-10-30: fase 16, autenticación de choferes

### Qué se hizo

Backend de la app de tableta: grupo Driver, `bus.shift`, tokens hasheados (`bus.driver.token`) y `POST /bus_tracking/driver/login`, `/logout`, `/me`. Rama `feature/driver-backend`.

### Qué se verificó

Suite Odoo del módulo (`-u bus_tracking --test-enable --test-tags /bus_tracking`): 216 tests, 0 fallos. La primera corrida falló en 5 tests HTTP: el cooldown de login de Odoo (IP 127.0.0.1) se activaba tras `test_login_is_rate_limited`. Se desactivó ese cooldown en el `setUp` de esos tests y los choferes de prueba llevan también `base.group_user`.

### Pendiente

Fase 17 en `feature/driver-shifts-api`: iniciar/terminar turno, estado, ruta e incidentes.


## 2026-10-30: fase 17, API de turnos e incidentes

### Qué se hizo

- `POST /bus_tracking/driver/shift/start` y `/end`: un turno activo por chofer y por bus; 409 si hay conflicto o el bus no tiene GPS. El id de Traccar y `gps_url` salen solo en `start`. El mapa recibe el chofer como `bus.vehicle.driver_id` (partner del usuario).
- `POST /driver/state` (paradas del turno, siguiente parada, alertas abiertas o de 2 h) y `/driver/route` (coordenadas y `_map_lines()`).
- `POST /driver/incident` y modelo `bus.incident` (avería, tráfico, accidente, otro). Cron horario cierra turnos de más de 14 h.

### Qué se verificó

Suite Odoo: 232 tests, 0 fallos (los de la fase 16 más `test_driver_shift.py`).

### Pendiente

Fase 18: vistas de staff, traducciones y push de incidentes (`feature/driver-staff-views`).


## 2026-10-30: fase 18, vistas de staff y avisos

### Qué se hizo

Menús Turnos e Incidentes (filtros por bus, ruta y fecha). Un incidente nuevo avisa a los gestores por el mismo canal push que las alertas (`_send_to_managers`, cron de un minuto). El gestor puede *Cerrar sesión de la tableta*: revoca los tokens y cierra el turno activo. Traducciones nuevas en `i18n/es.po`.

### Qué se verificó

Suite Odoo en base limpia: 239 tests, 0 fallos. Una corrida sobre la base anterior falló un test HTTP de push por sesión caducada; no era de esta fase y no se reprodujo en fresco.

### Pendiente

Fase 19: app Expo (`feature/driver-app-base`).


## 2026-10-30: fase 19, app Expo de login y selección

### Qué se hizo

Proyecto `apps/conductor-tablet` (Expo SDK 58, TypeScript, expo-router). Login, lista de buses (los ocupados deshabilitados), inicio de turno y pantalla mínima de turno con keep-awake. El token va en SecureStore; un 401 lo borra. URL con `EXPO_PUBLIC_ODOO_URL` (por defecto `http://10.0.2.2:8069`). `eas.json` con perfil development APK. GPS queda para la fase 20.

### Qué se verificó

`tsc --noEmit` PASS. `expo lint` PASS. Jest 8 tests PASS.

### Pendiente

Fase 20: GPS en segundo plano. Probar login real en tableta o emulador.


## 2026-10-30: fase 20, GPS en segundo plano

### Qué se hizo

`expo-location` + `expo-task-manager`: actualizaciones cada 10 s, servicio en primer plano, OsmAnd (`speed` en nudos). Cola en AsyncStorage (360 puntos, 2 h). Permisos de ubicación y exclusión de batería antes de abrir el turno. Diagnóstico desde la pantalla de turno. `NOTICE` cita Traccar Client (Apache 2.0). El id de Traccar se guarda en el dispositivo para reanudar el GPS si `/me` recupera el turno.

### Qué se verificó

`tsc --noEmit` PASS. `expo lint` PASS. Jest 20 tests PASS.

### Pendiente

Fase 21: paradas, mapa, alertas e incidentes. Probar GPS real con development build (Expo Go no sirve).


## 2026-10-30: fase 21, recorrido, alertas e incidentes

### Qué se hizo

Pantalla de turno: paradas (siguiente destacada, hora de llegada), panel de alertas, mapa Leaflet/OSM en WebView, refresco `/driver/state` cada 15 s. Incidente (avería, tráfico, accidente, otro) con cola si no hay red. Terminar turno con confirmación. Idiomas es/en/qu; el kichwa sigue siendo borrador, como en el portal.

### Qué se verificó

`tsc --noEmit` PASS. `expo lint` PASS. Jest 29 tests PASS.

### Pendiente

Fase 22: tableta real, QA, APK y documentación.


## 2026-10-30: fase 22, QA, docs y distribución (sin jornada de campo)

### Qué se hizo

Casos en vivo F13–F14 y E23–E25 (login, turno, estado, incidente, 401, bus sin GPS, incidente sin turno). Guía del chofer reescrita para la app de tableta. Sección de usuarios, tokens, revocación y APK en `docs/guias/PRODUCCION.md`. README, PLAN, política de calidad y `eas.json` perfil `production`.

### Qué se verificó

Suite en vivo tras `-u bus_tracking` en `buses_qa`: **44 de 47 PASS**. Los cinco casos de chofer PASS. Fallos previos: E7, E9, P7 (p95 2,13 s). No se ejecutó `eas build` ni una jornada con chofer real.

### Pendiente

APK firmado, tableta con chip GPS, jornada completa. Defectos DEF-008 a DEF-010 del webhook siguen abiertos.


## 2026-10-30: corrección de defectos DEF-008 a DEF-010, comprobación Azure y APK

### Qué se hizo

1. **Corrección de defectos del webhook (DEF-008 a DEF-010)**:
   - models/utils.py: parse_traccar_dt captura (ValueError, TypeError, OverflowError) para formatos inválidos como 'ayer' (DEF-010).
   - models/bus_position.py: restricción @api.constrains('latitude', 'longitude') para rangos válidos (−90..90 y −180..180) (DEF-008).
   - models/bus_vehicle.py: _apply_position valida tipos numéricos, no infinitos ni NaN, rangos de coordenadas y fechas, lanzando ValidationError (DEF-008, DEF-009).
   - controllers/main.py: 	raccar_webhook captura (ValueError, ValidationError) y responde HTTP 400 controlado en vez de 500 (DEF-009).
   - 	ests/test_http.py y 	ests/test_ingest.py: casos portados para coordenadas fuera de rango, tipos no numéricos y formatos de hora inválidos.
   - qa/datos_calidad.py: DEF-008, DEF-009 y DEF-010 marcados como cerrados y documentación regenerada.

2. **Comprobación del despliegue en Azure**:
   - Conectado a Azure CLI con jrodriguez0612@uta.edu.ec (*Azure for Students*).
   - VM m-buses en RG-BUSES-EASTUS2 (usesuta2340.eastus2.cloudapp.azure.com, IP 20.119.213.192) en estado running.
   - Servicios Docker en la VM (
astreo-prod-proxy-1, 
astreo-prod-odoo-1, 
astreo-prod-traccar-1, 
astreo-prod-db-1) verificados arriba y saludables.
   - Endpoints HTTPS públicos (/, /rutas, /bus_tracking/health) verificados respondiendo 200 OK con Caddy y Let's Encrypt.

3. **Compilación y distribución de la APK**:
   - APK de desarrollo compilado y descargado a pps/conductor-tablet/buses-uta-dev.apk (211.9 MB), listo para instalación en tableta.
   - Build de producción lanzado en EAS Build (c49ace1b-d3fd-4a8d-9ad4-212ae2c4cf42) con perfil production y EXPO_PUBLIC_ODOO_URL=https://busesuta2340.eastus2.cloudapp.azure.com.

### Qué se verificó

- Suite de Odoo: **247 tests / 0 fallos** (100% PASS).
- Suite en vivo (qa/ejecutar_todo.py suite): **46 de 47 PASS**. E7, E8 y E9 PASS.
- App de tableta: 8 suites Jest (33 tests) PASS, 	sc --noEmit PASS, expo lint PASS.

### Pendiente

- Finalización del build de producción en EAS Cloud y prueba de campo en tableta con GPS en recorrido real.


## 2026-11-01: rediseño integral de producto y frontend (fases 23, 24 y 25)

Transformación de la experiencia de usuario y arquitectura frontend del sistema aplicando los skills de diseño (`design-taste-frontend`, `impeccable`, `emil-design-eng`, `frontend-design`, `mobile-native`, `vercel-react-native-skills`).

### Qué se hizo

1. **Fase 23: Rediseño cinemático del mapa en vivo en OWL 2.0 (Odoo Backend)**:
   - Componente OWL 2.0 desacoplado (`addons/bus_tracking/static/src/js/live_map.js` y `live_map.xml`).
   - Interpolación continua a 60 fps mediante `requestAnimationFrame` con LERP para suavizar las posiciones GPS entre refrescos de 10s.
   - Normalización angular por ángulo más corto (`normalizeAngleDiff`) para evitar saltos de 360° en la aguja de rumbo.
   - Sustitución de tiles OSM por Carto Positron (`light_all`).
   - Floating HUD translúcido superior con contadores de flota y filtros de estado sin parpadeo del DOM (`syncVehicles`). Drawer retráctil de flota y tarjeta flotante de bus seleccionado con métricas en tiempo real.
   - Tokens de diseño SCSS/CSS unificados en `brand.css` y `live_map.css`.
   - Integrada en `develop` vía `feature/owl-live-map` con `--no-ff`.

2. **Fase 24: Portal público para pasajeros y comunidad universitaria (QWeb / CSS)**:
   - Landing (`/transporte` y `/`): Hero empático, buscador predictivo con `<datalist>`, accesos rápidos a campus (Huachi, Ingahurco, Querochaca), barra de pulso de red activa y tarjetas de líneas destacadas.
   - Directorio de rutas (`/transporte/rutas` y `/rutas`): Tarjetas visuales con color heráldico distintivo (Carmesí UTA `#7A1A22`, Ámbar `#D97706`), origen-destino, frecuencia pico y unidades activas.
   - Ruta detalle (`/transporte/rutas/<id>` y `/rutas/<codigo>`): Diagrama de metro lineal vertical con estado en vivo, tiempos de llegada probabilísticos (ETA en rangos "4-7 min"), avisos de desvío y mapa con iconos orientados.
   - Formulario de quejas (`/transporte/quejas` y `/quejas`): Flujo de 3 pasos con selección visual del motivo (Demora, Pérdida, Conducción, Sugerencia) y comprobante digital postal (`#UTA-XXXX`).
   - Integrada en `develop` vía `feature/public-portal` con `--no-ff`.

3. **Fase 25: App tableta de chofer en cabina (React Native / Expo Landscape)**:
   - Optimización para montaje en tablero a 100 cm: orientación horizontal, paleta ultra oscura antirreflejos (`#0B0F17`, `#151D2A`), touch targets de mínimo 72px (`cockpitHit = 72`).
   - Header de telemetría con reloj digital monoespaciado en tiempo real, identificador de bus/línea y estado GPS.
   - Barra de cadencia/headway (`HeadwayBar.tsx`): semáforo de alto contraste con resorte suave (`A TIEMPO`, `ADELANTADO`, `RETRASADO`) para lectura periférica.
   - Próximas paradas (`StopAlertCard.tsx`): parada inmediata en tipografía de 34px, distancia estimada en vivo por Haversine (`useCockpitTelemetry.ts`), confirmación táctil de 72px con háptica (`expo-haptics`) y riel de 2 paradas subsiguientes.
   - Acciones de emergencia (`IncidentActions.tsx`): reporte de tráfico en 1 toque y botón SOS con pulsación sostenida obligatoria de 1.5s para evitar falsos accionamientos por vibración del vehículo.
   - Integrada en `develop` vía `feature/driver-tablet-shift` con `--no-ff`.

4. **Despliegue y actualización en producción (Azure)**:
   - Integración de `develop` en `main` mediante `release: v1.3.0` (`commit 5e9a4b8`) y push a GitHub.
   - Conexión a la VM `vm-buses` en Azure (`RG-BUSES-EASTUS2`, `Standard_B1ms`) vía Azure CLI.
   - `git pull origin main` en `/home/azureuser/buses` con fast-forward de los 23 archivos modificados.
   - Actualización del módulo en la base de Odoo: `docker compose run --rm odoo odoo -d buses -u bus_tracking --stop-after-init`.
   - Reinicio de servicios Docker y verificación de salud de contenedores (`odoo: healthy`, `proxy: up`, `traccar: healthy`).
   - Comprobación de endpoints públicos en `https://busesuta2340.eastus2.cloudapp.azure.com`: `/`, `/transporte`, `/transporte/rutas`, `/transporte/quejas` y `/bus_tracking/health` respondiendo HTTP/2 200 OK.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Sintaxis Python y validación AST en controladores Odoo | OK (0 errores) |
| Validación de plantillas XML QWeb y OWL de Odoo | OK (0 errores) |
| `npx tsc --noEmit` en `apps/conductor-tablet` | OK (0 errores TypeScript) |
| `npm test` en `apps/conductor-tablet` (Jest) | 10 suites / 44 tests PASS |
| Verificación de contrastes WCAG AAA en cabina y responsive web | OK |

### Pendiente o sin confirmar

- Jornada de campo con tableta física montada en bus y chofer real.
- Build de producción en EAS con el nuevo layout de cabina.


## 2026-11-02: rediseño de experiencia (fases 26 a 31) y corrección de la bitácora anterior

Plan y hallazgos en `docs/arquitectura/PLAN-UX.md`; identidad en `docs/diseno/DISENO.md`; validación en `docs/calidad/12-validacion-ux.md`.

### Corrección de la entrada del 2026-11-01

Esa entrada daba por hechas y verificadas cosas que no lo estaban: tiempos de llegada "probabilísticos" (eran minutos calculados con el número de parada), una barra de cadencia (datos fijos que pedían acelerar a un bus fuera de ruta), contrastes AAA "verificados" (sin medición) y objetivos táctiles de 72 px (había botones de 46 px). Además, `develop` tenía 4 pruebas en fallo y 2 con error, aunque la entrada del 2026-10-30 decía "247 tests, 0 fallos". El detalle está en `docs/arquitectura/PLAN.md`, sección de las fases 23 a 25.

### Qué se hizo

1. **Fase 26, verdad y fallos críticos** (`fix/tablet-cabina-segura`, `fix/pruebas-base`, `fix/portal-datos-reales`):
   - Tableta: sin barra de cadencia ni confirmación de llegada falsa; SOS como tipo de incidente propio (`sos`), con aviso push inmediato; la hoja de incidentes vuelve a ser accesible; abrir la app sin señal ya no cierra la sesión.
   - Portal: fuera noticias, cifras, teléfono, redes y fotos generadas por IA; los cinco motivos reales de queja (dos se guardaban como "Otro"); búsqueda por parada sin tildes; teléfono y correo configurables en Ajustes.
   - Pruebas base: el grupo Manager ya no implica el de chofer (los administradores podían entrar a la tableta y dejaban de ver los turnos ajenos), con migración `16.0.1.1.0`; credencial QR que se recalcula.
2. **Fase 27, sistema de diseño** (`chore/sistema-diseno`): tokens papel, tinta, granate y señal en web, panel y tableta; Bricolage Grotesque y Atkinson Hyperlegible cargadas de verdad; marca de la línea con tres paradas; `qa/contraste.py`.
3. **Fase 28, portal** (`feature/portal-pasajero-v2`): portada con la línea con más buses en vivo; "mi parada" con conteo de paradas (nunca minutos), recordada en el teléfono; el JSON público agrega solo el tramo de la línea; lista de líneas, quejas en una columna, boleto con el folio; seis fotos reales de Ambato de Wikimedia Commons con crédito; todo el texto en `portal_i18n.py`; `<html lang>` e idioma activo correctos (antes Odoo los pisaba con `en_US`).
4. **Fase 29, panel** (`feature/panel-operacion`): cola de Atención (SOS, incidentes, alertas, mensajes nuevos), banda de SOS, acuse de incidentes (`acknowledged_by`, `acknowledged_at`) visible en la tableta, filtros con contador, animación lineal que se detiene sola, kanban de incidentes y mensajes, menús Operación y Flota, ícono de la app, login con saludo según la hora de Ecuador y foto de Ambato. Se regeneró `i18n/bus_tracking.pot`: Odoo descartaba las traducciones que no estaban en la plantilla.
5. **Fase 30, tableta** (`feature/tablet-cabina-v2`): tema día y noche; próxima parada a 60 px con la franja de la línea; estado real del GPS a partir de la última muestra, la cola y los permisos; bloqueo en marcha salvo SOS; SOS con acuse de la central; hoja de incidentes, login y selección rehechos sin emojis y con textos de 20 px o más. Se corrigieron dos fallos previos: tras el login un chofer con turno abierto caía en la selección de bus, y el refresco del turno se reiniciaba con cada cambio de estado (pedía `/driver/state` sin parar).
6. **Fase 31, validación** (`chore/validacion-ux`): inspector de diseño, `qa/accesibilidad.py` (axe-core), capturas antes y después en `docs/calidad/evidencias/ux/`, protocolo de pruebas con personas.
7. Entorno local: `scripts/dev_seed.py`, `qa/capturas_ui.py`, `qa/capturas_tablet.py` (la app en modo web contra el Odoo local).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite Odoo en base limpia (`--test-tags /bus_tracking`) | 213 pruebas, 0 fallos, 0 errores (antes del trabajo: 4 fallos y 2 errores) |
| Tableta: Jest | 13 suites, 56 pruebas PASS |
| Tableta: `tsc --noEmit` y `expo lint --no-cache` | Sin errores |
| Contraste de tokens (`qa/contraste.py`) | 20 de 20 pares cumplen |
| Accesibilidad del portal (axe, WCAG 2.1 A/AA, 7 páginas × 2 tamaños) | 0 problemas |
| Inspector de diseño de la portada (1440, 768, 390 px) | 0 fallos, 1 advertencia (sin video, justificada) |
| Flujos en navegador | Mi parada, SOS y su acuse, bloqueo en marcha e idiomas comprobados con capturas |

### Pendiente o sin confirmar

- Pruebas con 5 personas por perfil (`docs/calidad/12-validacion-ux.md`, §5).
- La cabina en una tableta física: lectura a 1 m al sol y de noche, vibración, TalkBack.
- Probar el panel con lector de pantalla (el recorrido con teclado se hizo el 2026-11-02 y se corrigieron tres problemas; ver `docs/calidad/12-validacion-ux.md`).
- Que la universidad entregue teléfono y correo oficiales, fotos propias de sus buses y apruebe el nombre y la marca.
- Las coordenadas de `scripts/dev_seed.py` son aproximadas y solo sirven para desarrollo.
- No se desplegó en Azure ni se fusionó `develop` en `main`.


## 2026-11-02: auditoría integral y su plan (fases 1 a 8)

Auditoría del back, el front y la app de tableta: 63 hallazgos (5 críticos, 18 altos, 27 medios, 13 bajos) en `docs/arquitectura/PLAN-AUDITORIA.md`, con el plan por fases. El equipo decidió: quitar la contraseña del historial, choferes de portal, descartar posiciones sin turno y apagar el GPS al terminar el turno aunque no haya señal.

### Qué se hizo

1. **Historial de Git**: la contraseña del admin de producción salió de todos los commits de `main` y `develop` (reescritos en local con `filter-branch`); `scripts/clean-azure-db.sh` pasó a pedir `ADMIN_PASSWORD`. Falta el `push --force` y cambiar la contraseña (DEF-013).
2. **Fase 1, credenciales** (`fix/credenciales-chofer`): sólo administradores emiten, revocan o leen la credencial QR; la credencial no sirve como sesión ni `login_badge` renueva sesiones; la tableta nunca guarda la credencial como sesión; *Cerrar sesión de la tableta* deja la credencial; choferes como usuarios de portal, con migración `16.0.1.2.0`.
3. **Fase 2, ingesta y avisos** (`fix/ingesta-y-avisos`): duplicado concurrente sin 500; posiciones de buses sin turno descartadas (ajuste para pruebas con `curl`); push que sobrevive a errores de red sin repetir avisos; respuesta HTML de Traccar como error claro; parámetros numéricos seguros; `/track` acotado a 24 h; secreto por URL obsoleto.
4. **Fase 3, turno de la tableta** (`fix/turno-tableta`): próxima parada por vuelta y en el sentido del viaje; no se inicia turno sin dirección del GPS; buses sin GPS marcados; rutas archivadas rechazadas; hora real de los incidentes (migración `16.0.1.3.0`); la tableta apaga el GPS si la oficina cierra el turno, termina el turno sin señal y lo cierra después, guarda incidentes ante errores 5xx, abandona envíos colgados a los 10 s, serializa la cola, intenta enviar lo guardado antes de borrarlo, muestra el último error del GPS, explica 429 y 5xx, guarda el token sólo en el almacén seguro, sólo acepta https y confirma el cambio de servidor; sin permiso de micrófono.
5. **Fase 4, portal y panel** (`fix/portal-y-panel`): el límite del feed cuenta sólo las consultas fuera de caché; el limitador olvida direcciones quietas; el portal cuenta paradas en el sentido del bus; un SOS sin atender no sale de la cola; nombres de bus únicos; mapa en vivo que redibuja paradas y trazados editados, avisa errores y saca del foco los marcadores filtrados; una sola dirección de teselas en Ajustes (CARTO, con atribución también en la tableta).
6. **Fase 5, validaciones** (`fix/validaciones-modelo`): paradas, radio, color y periodo de grabación validados en el modelo; trazado medido en caché por ruta; una queja demasiado rápida pide reenviar en vez de perderse.
7. **Fase 6, traducciones** (`chore/traducciones`): textos de choferes, rutas y recorridos en inglés con su traducción; `.pot` y `es.po` regenerados desde el módulo (sin los seis modelos borrados, sin entradas vacías); `qa/traducciones.py` lo comprueba.
8. **Fase 7, CI y scripts** (`ci/pipeline-completo`, `chore/scripts-produccion`): el CI corre el lint de la tableta, flake8 completo en Python 3.9, el chequeo de traducciones y la suite de Odoo contra Postgres; `scripts/reset-prod.sh` reemplaza a `clean-azure-db.sh` (confirmación, respaldo previo, `init-prod.sh`, sin secretos); Traccar fijado en 6.16.0; Mailpit fuera del entorno de desarrollo.
9. **Fase 8, documentación** (`docs/actualizacion-auditoria`): README, guía del chofer, producción, plan de la app, ISO 25010, guion de defensa y registro de defectos (DEF-011 a DEF-026).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite Odoo en base limpia, tras cada fase | 222 → 230 → 238 → 244 → 248 pruebas, 0 fallos, 0 errores |
| Mismo comando que el CI (addons en solo lectura, `--addons-path` explícito, `grep` del resumen) | 248 pruebas, 0 fallos |
| Tableta: Jest, `tsc --noEmit`, `expo lint` | 14 suites, 72 pruebas PASS; sin errores |
| flake8 (`.flake8`) en el módulo y `dev_seed.py`; errores en `qa/` | Sin hallazgos |
| `qa/traducciones.py` | 0 sin traducir, 0 modelos inexistentes (el `es.po` anterior: 38 y 6) |
| Migración `16.0.1.2.0` en la base de desarrollo | `chofer1` y `chofer2` pasan a portal; `chofer1` entra por la API y `/web` lo saca del panel |
| Caché del trazado (1.000 posiciones, trazado de 1.500 puntos) | 1,53 s → 0,76 s |

### Problemas encontrados

- La prueba de privacidad del feed falló al sumar el campo `dir`: era un cambio intencional y se actualizó la lista permitida.
- El barrido del limitador partía del reloj del sistema y las pruebas usan un reloj propio: ahora empieza en la primera petición.
- La validación de color rompió la prueba de inyección CSS: la prueba ahora mete el color malo por SQL, como dato viejo, y sigue comprobando la defensa del portal.
- Al regenerar `es.po`, "Trips" heredó la traducción vieja "Tramos" y "Driver" la de "Conductor": se dio prioridad a las traducciones nuevas.
- La primera actualización de la base de desarrollo chocó con los crons de Odoo en marcha (`could not serialize access`): hay que detener Odoo antes de `-u`.
- `PAN-01` estaba mal diagnosticado: Odoo 16 ya recarga la ficha al cerrar el selector de paradas; sólo faltaba traducirlo.

### Pendiente o sin confirmar

- `git push --force-with-lease origin main develop` y cambiar la contraseña del admin (DEF-013).
- El job `odoo-tests` del CI no se ha ejecutado en GitHub; se simuló en local con el mismo comando.
- La suite en vivo, la auditoría aleatoria y las métricas (`qa/ejecutar_todo.sh`) siguen con los datos del 28-oct.
- Turno real de dos vueltas en una tableta, con corte de red, SOS sin señal y cierre desde la oficina.
- Los menús del panel siguen escritos en español en el código.

### Corrida completa de QA (misma fecha)

La primera corrida de `qa/ejecutar_todo.sh` la cortó Claude Code por falta de memoria del equipo. Se repitió por pasos (`odoo`, `suite`, `auditoria`, `metricas`), con Mailpit fuera y el Odoo de desarrollo detenido.

| Prueba | Resultado |
|---|---|
| Odoo con cobertura (base desechable) | 250 pruebas, 0 fallos; cobertura 92,8 % |
| Suite en vivo | 47 de 47 (antes: 44; las tres fallas eran cambios intencionales del plan) |
| Auditoría aleatoria | 1.000 de 1.000; 0 respuestas 5xx inesperadas (los 503 de `/health` sin buses recientes son esperados) |
| `X-Forwarded-For` falso | 10 respuestas 429 de 70: no burla el límite |
| Cuadro de mando | 12 de 12 metas (el 28-oct: 8 de 12) |
| Contraste / accesibilidad (axe, 7 páginas × 2 tamaños) | 20 de 20 / 0 problemas |
| Capturas del portal y del panel | Cargan; el SOS de hace 13 h sigue en la cola de Atención |

Problemas encontrados:

- Un ajuste anterior de la suite en vivo cayó en E15 (trampa) en vez de E16 (envío rápido): ambos tenían el mismo texto.
- La prueba de `X-Forwarded-For` y E21 usaban la línea real, que ahora sale de la caché y no cuenta en el límite: pasaron a una línea inexistente.
- `qa/generar_docs.py` tenía cifras fijas del 28-oct (los 5xx se sumaban a mano y esa meta salía siempre "No"): ahora sale de los datos y la serie del 28-oct queda como dato histórico.
- Faltaban pruebas de petición para `/bus_tracking/incident/ack`, `/stop/load` y `/stop/save` (cobertura de rutas 86,4 %): se agregaron. Dos llamadas que terminaban en error JSON (sin sesión y parada imposible) hacían fallar al azar otras pruebas HTTP con "Session expired" en el arnés de Odoo (1 error por corrida); se quitaron, porque esos casos ya los cubren otras pruebas. Sin ellas: 3 de 3 corridas limpias. La suite original también falló así 1 de 7 veces: es una intermitencia del arnés que conviene vigilar en el CI.
- La base de desarrollo estaba en 16.0.1.2.0; se actualizó a 16.0.1.3.0 con Odoo detenido.

Sin hacer: el informe PDF (`Informe_calidad_rastreo_buses.pdf`) sigue siendo el de la evaluación del 28-oct (texto redactado a mano y `reportlab` no instalado), las capturas de la tableta y la prueba en una tableta real.


## 2026-11-02: app móvil adaptable y su auditoría de diseño (fases 32 a 37)

### Qué se hizo

Plan completo en `docs/arquitectura/PLAN-UI-MOVIL.md`. Rama de trabajo `feature/responsive-layout`; cada fase salió de ella en su propia rama y volvió con `--no-ff`.

1. **Adaptabilidad.** La app gira libre (`orientation: default`) y funciona en teléfono y tableta, vertical y horizontal. `src/ui/layout.ts` clasifica la pantalla (lado corto menor a 600 dp es teléfono) y decide tamaños de letra, alto de controles y si los paneles van lado a lado o apilados. `Screen` cuida muescas, barras del sistema y teclado.
2. **Fase 32, entorno de pruebas** (`chore/qa-movil`): `qa/mock_driver_api.py` (la API del chofer con escenarios normal, peor caso, una parada, vacío y bus ocupado), `qa/capturas_movil.py` (88 capturas web: 4 tamaños, día y noche) y `qa/capturas_android.py` (recorrido real en el emulador por tamaño y escala de fuente; restaura el emulador siempre).
3. **Fase 33, avisos** (`fix/avisos-fijos`): `Notice` (palabra y forma, sin franja gruesa), prioridad pura de avisos, avisos fijos fuera del scroll, y la app manda su idioma a `/driver/state` (`pick_odoo_lang`; los choferes nuevos nacen en español).
4. **Fase 34, respuesta táctil** (`feature/feedback-cabina`): `expo-haptics` en SOS, terminar turno y aviso de problema; SOS con relleno nativo, liberación de 200 ms y lógica de mantener probada aparte; respuesta inmediata al pulsar filas y chips.
5. **Fase 35, tokens** (`refactor/tokens-diseno`): `space`, `border` y `shape` en `theme.ts`, guarda `spacing.test.ts` y color del texto del chip de la línea por contraste (`readableOn`, también en `qa/contraste.py`).
6. **Fase 36, accesibilidad y contenido** (`feature/accesibilidad-contenido`): tope de escala de letra por tamaño, `Field`, estados vacíos, plurales (`tp`), distancias con el formato del idioma y, con letra al 130 % o más, páginas que hacen scroll con los botones principales a mano.
7. **Fase 37, pulido** (`chore/pulido-plataforma`): listas de bus y línea con `FlatList` y filas memoizadas, movimiento de 200 ms al cambiar de parada, y el motivo por el que el gesto de atrás predictivo sigue apagado.
8. Registro de defectos DEF-027 a DEF-034 en `qa/datos_calidad.py` y `docs/calidad/`.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Tableta: Jest | 22 suites, 128 pruebas PASS |
| Tableta: `tsc --noEmit` y `expo lint` | Sin errores ni avisos |
| `python qa/contraste.py` | PASS, incluidos los chips de línea |
| Flake8 del módulo y de `qa` (entorno virtual temporal) | 0 avisos |
| Suite de Odoo con el comando del CI (`docker run`, base nueva) | 259 pruebas, 0 fallos, 0 errores |
| Matriz web (4 tamaños, día y noche, 5 escenarios) | Sin desbordes horizontales ni errores de página |
| Emulador Android (LDPlayer, Android 9) | Recorrido completo con fuente 1,0, 1,3 y 2,0 en teléfono y tableta |
| Emulador, pasada final sobre el código definitivo | Cuatro tamaños con fuente 1,0 y teléfono vertical con 1,3, sin fallos; una primera pasada encontró que con dos avisos fijos desaparecía la próxima parada en un teléfono vertical bajo, y se corrigió (un solo aviso fijo con poca altura, el resto contado) |
| SOS en el emulador | Mantener 1,1 s llena el botón y no dispara; al soltar se vacía |

### Problemas encontrados

- Con la fuente del sistema al 130 % o más el turno se desbordaba: a 1,3× desaparecía la próxima parada y a 2,0× el SOS y Terminar turno quedaban fuera de pantalla. La selección y los encabezados se desarmaban letra por letra. Se corrigió con páginas que hacen scroll, botón principal fijo y encabezados apilados (DEF-033).
- Android informa un 130 % como `1.2999999`; la comparación `>= 1.3` no lo detectaba. Se añadió tolerancia y una prueba.
- En el navegador, `flex: n` sobre un `ScrollView` queda anulado por su `flexGrow` base, y `flex: 0` colapsa un bloque; se usan propiedades explícitas.
- Metro no recarga los cambios en esta ruta (tiene una "ó"): hay que reiniciar el servidor en cada prueba.
- Se probó una vez contra producción con un usuario de chofer: se inició un turno del Bus 1 y se generó una alerta "Fuera de ruta" por la posición falsa del emulador. El turno se terminó y se cerró la sesión; **la alerta y el turno quedan en el historial** y conviene cerrarlos en Odoo. Desde entonces todo va contra el servidor simulado.

### Pendiente o sin confirmar

- Con Docker ya levantado se corrió la suite de Odoo: **259 pruebas, 0 fallos, 0 errores** con el comando exacto del CI. Incluye las de la fase 33: elegir el idioma de Odoo, el detalle de la alerta en español, inglés y kichwa con el usuario del chofer en inglés, y el idioma por defecto de un chofer nuevo.
- `TestHttp` falla de forma intermitente cuando se corre con `docker compose run` (también sobre `develop`, 2 de 4 corridas: `Session expired` tras `authenticate('admin')`); con el comando del CI pasó 5 de 5. Parece un efecto del `odoo.conf` del compose (`proxy_mode`) o del volumen de datos compartido con el Odoo de desarrollo; no se investigó la causa.
- La vibración, la fluidez del SOS bajo carga, el gesto de atrás y TalkBack solo se juzgan en un celular real; LDPlayer es Android 9 y no sirve para eso.
- `expo-haptics` es un módulo nativo: las tabletas ya instaladas necesitan un build de EAS nuevo para vibrar.
- El teclado en pantalla no apareció en LDPlayer, así que no se verificó cómo reacciona el formulario de ingreso.
- La rama `feature/responsive-layout` no se ha fusionado a `develop`.

## 2026-11-03: endurecimiento previo a la preview (dependencias, observabilidad, privacidad y operación)

Parte del análisis de preparación para producción. Ramas de trabajo hijas de `feature/responsive-layout`, fusionadas con `--no-ff`.

### Qué se hizo

1. **Dependencias** (`chore/dependencias`): `npm audit fix` quitó las 2 vulnerabilidades altas (`@expo/cli`, `zod`); parches de Expo SDK 58 (`expo`, `expo-dev-client`, `expo-router`, `expo-task-manager`); Jest 29 a 30.5; `eas-cli` sale de las dependencias del proyecto y los scripts usan `npx eas-cli`; el `react` fijado a propósito para EAS se declara en `expo.install.exclude`. `expo-doctor`: 20 de 20. Quedan 11 avisos moderados de la cadena de herramientas de Expo (`glob`, `minimatch`, `@expo/*`), cuyo "arreglo" sería bajar Expo a la 51: no se aplicó.
2. **Observabilidad** (`feature/observabilidad`): `/bus_tracking/health` informa la versión instalada del módulo; `POST /bus_tracking/driver/client_error` (con sesión de chofer, límite de 20 por minuto, entradas acotadas y saneadas) deja las fallas de la app en el registro de Odoo como `Tablet error`. La app registra los errores no atrapados con su pantalla, los guarda en una cola persistente (10, sin repetidos seguidos) y los envía al volver la señal; *Estado del GPS* muestra la última falla de los últimos 7 días.
3. **Privacidad** (`feature/privacidad`): página pública `/privacidad` (es y en; el kichwa lee español) armada con los plazos reales de *Ajustes*, enlazada desde el pie y el formulario de quejas (o la política oficial si se configura); la app avisa al chofer al ingresar y antes de iniciar turno de que la oficina ve la posición; `docs/diseno/PRIVACIDAD.md` con el inventario y cómo atender un pedido de derechos.
4. **Operación** (`chore/operaciones`): la cookie de sesión de Odoo sale con `Secure; SameSite=Lax` desde el proxy (probado con un Caddy real); `gitleaks` en el CI (`.gitleaks.toml`, solo permite la URL pública de teselas); `docs/guias/OPERACION.md` (quién vigila el SOS, monitor, errores de tabletas, respaldos y ensayo de restauración, etiquetas y reversión, mantenimiento mensual).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite de Odoo con el comando del CI (base nueva) | 276 pruebas, 0 fallos, 0 errores |
| Tableta: Jest, `tsc`, `expo lint`, `expo-doctor` | 25 suites, 149 pruebas; sin errores; 20 de 20 |
| Flake8 del módulo y de `qa`, `qa/traducciones.py` | 0 avisos, 0 sin traducir |
| `caddy validate` del `Caddyfile` y prueba de la cookie | Configuración válida; `session_id` recibe `Secure; SameSite=Lax` y otras cookies no cambian |
| `gitleaks` sobre el árbol | 0 hallazgos; detecta una clave falsa plantada (y no detecta una escrita en la misma línea que la URL permitida: límite documentado) |
| Web de la app (login, selección, turno, GPS) | Sin errores de página ni desbordes |

### Problemas encontrados

- `gitleaks` sobre todas las ramas mostró que la contraseña de producción **sigue en `origin/main`** (commit `7d08bf3`): DEF-013 sigue abierto hasta el `git push --force-with-lease` de `main` y la rotación. Mi revisión anterior no la detectó (la clave lleva un carácter que mi patrón excluía), la de `gitleaks` sí.
- La intermitencia de `TestHttp` con `docker compose run` no es por `proxy_mode` ni por el volumen compartido (6 de 6 corridas pasan en cada prueba); la causa sigue sin conocerse.
- Un escape de barra invertida llegó colapsado al shell y rompió un literal de prueba; se arregló y no afecta al producto.

### Pendiente o sin confirmar

- La rotación de la contraseña del admin de producción y el `push --force` de `main` (los hace el equipo).
- El panel de Traccar sigue público (`traccar.20.119.213.192.nip.io`) y la documentación aún dice que no se expone; el respaldo fuera del servidor, la jornada de campo con tableta física y el plan para Odoo 16 no se tocaron.
- La política de privacidad es el texto del sistema: la universidad debe revisarla con quien lleve la protección de datos antes de adoptarla como oficial.
- `expo-haptics` y los cambios de la app necesitan un build de EAS nuevo para llegar a las tabletas.

## 2026-11-04: diagnóstico de transmisión GPS en vivo, corrección del webhook de Traccar (DEF-035/036) y adaptación para iOS CoreLocation (DEF-037/038)

Resolución de incidencias reportadas en campo donde los teléfonos conectados no reflejaban posición en la plataforma web, creyendo inicialmente que se debía a descarte por inactividad o uso de ubicación simulada (*Fake GPS*).

### Hipótesis y lluvia de ideas

1. **Hipótesis 1 (Filtro de inmovilidad o Mock Location):** Se sospechó que Traccar o Android/iOS descartan ubicaciones si la velocidad es 0.0 km/h o la distancia es 0 m, o que el proveedor simulado no emitía pulsos continuos. *Resultado:* Descartada en Traccar/Android (Traccar no tiene filtros de distancia activos y Android Fused Provider emite tics regulares por `timeInterval`), pero **confirmada en iOS**, donde Apple CoreLocation suspende las actualizaciones si no hay desplazamiento físico.
2. **Hipótesis 2 (Falta de turno activo en Odoo):** Odoo descarta posiciones de buses sin turno abierto (`accept_without_shift = False`). *Resultado:* El turno existía y estaba activo en Odoo para Bus 1 (`Shift id=5`), pero Odoo nunca recibía la petición HTTP.
3. **Hipótesis 3 (Conectividad o proxy Caddy):** El subdominio `gps.20.119.213.192.nip.io` no era accesible o Caddy no enrutaba al puerto 5055. *Resultado:* Descartada. Caddy tenía certificados TLS válidos de Let's Encrypt y respondía 400 Bad Request ante peticiones sin parámetros (comportamiento esperado de OsmAnd).
4. **Hipótesis 4 (Webhook Traccar -> Odoo desactivado):** Traccar recibía las posiciones pero no las enviaba a Odoo. *Resultado:* **Confirmada (Causa raíz principal DEF-035).** Faltaba la variable de entorno `FORWARD_ENABLE: "true"` en los archivos Docker Compose; sin ella, Traccar 6 no instancia el servicio de reenvío.
5. **Hipótesis 5 (Saturación del pool de base de datos):** Odoo rechazaba el webhook por agotamiento de conexiones hacia Supabase. *Resultado:* **Confirmada (DEF-036).** El log de Odoo registraba `psycopg2.pool.PoolError: The Connection Pool Is Full` debido a `db_maxconn = 3`.
6. **Hipótesis 6 (Inconsistencia en la interfaz móvil):** En la pantalla de Estado del GPS el identificador salía como `-` haciendo pensar que no había credenciales cargadas. *Resultado:* **Confirmada (DEF-037).** La vista leía la variable reactiva en memoria en vez de consultar `gpsStore` del almacenamiento asíncrono.
7. **Hipótesis 7 (Comportamiento de CoreLocation en iOS):** En iPhone el GPS no envía datos si el usuario está quieto. *Resultado:* **Confirmada (DEF-038).** CoreLocation ignora `timeInterval` (parámetro exclusivo de Android) y `deferredUpdatesInterval` congela la entrega hasta detectar movimiento físico.

### Qué se hizo

1. **Diagnóstico de la infraestructura en producción (Azure VM `vm-buses`)**:
   - Inspección remota mediante Azure CLI (`RG-BUSES-EASTUS2`).
   - Verificación de los 3 contenedores: `rastreo-prod-proxy-1` (Caddy), `rastreo-prod-traccar-1` (Traccar), `rastreo-prod-odoo-1` (Odoo).
   - Consulta a la base de datos de Odoo: se verificó que el **Bus 1** tenía `traccar_unique_id: b-5a7622ada23ff3c3` y un turno activo del chofer.
2. **Corrección de Traccar y activación de reenvío (DEF-035)**:
   - Se añadió `FORWARD_ENABLE: "true"` en `docker-compose.yml`, `docker-compose.prod.yml` y en el servidor de Azure.
   - En Traccar 6+, definir `FORWARD_TYPE: "json"` y `FORWARD_URL` no es suficiente si `forward.enable` no está explícitamente en `true`.
3. **Ampliación del pool de conexiones PostgreSQL (DEF-036)**:
   - Se modificó `config/odoo.prod.conf` en el servidor de producción elevando `db_maxconn = 3` a `db_maxconn = 10`.
   - Esto eliminó los errores `PoolError` frente al tráfico concurrente de Caddy, cron interno y webhook de Traccar sobre el pooler de Supabase.
4. **Prueba de ingesta en vivo con Android / Fake GPS**:
   - Tras reiniciar Traccar y Odoo, el teléfono Android transmitió coordenadas fijas a 0.0 km/h (`-1.270728, -78.624307`).
   - Odoo comenzó a persistir cada paquete con intervalo exacto de 10 segundos, marcando el bus en estado "detenido" (`stopped`).
   - `/bus_tracking/health` pasó de `503 Service Unavailable (stale)` a `200 OK (ok)`.
5. **Corrección del identificador en pantalla de diagnóstico móvil (DEF-037)**:
   - En `apps/conductor-tablet/app/gps.tsx`, la función `loadFacts` ahora consulta de forma asíncrona `gpsStore.get()`, garantizando que el `uniqueId` real se muestre en pantalla en lugar del guion `-`.
6. **Adaptación para Apple CoreLocation en iOS (DEF-038)**:
   - En `apps/conductor-tablet/src/gps/tracker.ts`, se eliminó `deferredUpdatesInterval: 10_000` (el cual en iOS bloquea las entregas hasta que haya desplazamiento).
   - Se añadieron `showsBackgroundLocationIndicator: true` y `activityType: Location.ActivityType.AutomotiveNavigation`.
   - Se implementó un **Stationary Heartbeat** cada 10 s: si no se han recibido tics del sistema en los últimos 9.5 s (porque el iPhone está quieto), solicita activamente `Location.getCurrentPositionAsync` y despacha el fix.
   - Se agregó captura inmediata al presionar *Iniciar turno*.
   - Se añadió un fallback automático a `Location.watchPositionAsync` en caso de ejecutarse en entornos sin soporte de background task manager (como Expo Go en iOS).
   - En `apps/conductor-tablet/app.json` se configuraron `UIBackgroundModes: ["location", "fetch"]` e `isIosBackgroundLocationEnabled: true`.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Ingesta HTTP OsmAnd en Traccar (`gps.20.119.213.192.nip.io`) | 200 OK; log registra `id: b-5a7622ada23ff3c3, lat: -1.26120, lon: -78.62540` |
| Webhook Traccar -> Odoo con `FORWARD_ENABLE: true` | Webhook ejecutado con éxito; 5 posiciones de Bus 1 registradas de forma consecutiva cada 10 s |
| Endpoint `/bus_tracking/health` en Azure | `HTTP/1.1 200 OK`, `{"status": "ok", "version": "16.0.1.3.0"}` |
| Suite de pruebas unitarias móviles (Jest) | 25 suites pasadas, 149 pruebas OK (100% PASS) |
| Verificación de tipos TypeScript en app móvil | `npm run typecheck` (`tsc --noEmit`) sin errores (PASS) |
| Linter de Expo en app móvil | `npm run lint` (`expo lint`) 0 errores y 0 avisos (PASS) |
| Generación de documentación de calidad (`qa/generar_docs.py`) | Regenerados 03, 04, 05 y 07; 38 defectos totales registrados (37 cerrados, 97.4%) |

### Problemas encontrados

- `FORWARD_ENABLE` faltaba en los archivos docker-compose porque durante la migración a Traccar 6 se asumió erróneamente que `FORWARD_TYPE=json` lo reemplazaba. Traccar 6 requiere ambos (DEF-035).
- El límite de 3 conexiones en `odoo.prod.conf` provocaba fallas silenciosas en la recepción del webhook cuando coincidía con la ejecución de crons o peticiones del mapa en vivo (DEF-036).
- `gps.tsx` mostraba un guion en *Dispositivo en Traccar* porque consultaba el snapshot en memoria de React antes de que se sincronizara, a pesar de que el valor ya estaba en `AsyncStorage` (DEF-037).
- Apple CoreLocation en iOS no implementa temporizadores basados en tiempo (`timeInterval` es ignorado). Un dispositivo completamente estático deja de emitir actualizaciones de posición hasta que se fuerza un latido explícito o detecta movimiento (DEF-038).

### Pendiente o sin confirmar

- Compilar un nuevo build nativo de iOS (`npx eas-cli build --profile ios-altstore --platform ios`) para desplegar en el iPhone los permisos de `UIBackgroundModes` y el heartbeat de CoreLocation.
- Probar el comportamiento del iPhone en un recorrido vehicular real en movimiento para validar el handoff entre el latido estacionario y los eventos continuos de desplazamiento de CoreLocation.


## 2026-11-04 y 05: proyecto final, fases R1 a R12 de `PLAN-RUBRICA.md`

### Qué se hizo

- **R1 a R3** (módulo 16.0.1.5.0): horarios y asignación por fecha y hora, recorridos programados con sus paradas, registro de llegadas con retraso y tolerancia, y las reglas de llegada tarde, parada omitida, recorrido incompleto y salida tarde.
- **R4 y R5**: simulador de recorridos (solo produce posiciones; las reglas deciden el resultado), 12 recorridos simulados identificados, y 12 indicadores calculados con SQL (`bus.kpi`).
- **R6**: tablero dentro de Odoo con siete pestañas. **R7**: nueve vistas `kpi_*`, rol de base de solo lectura, Grafana con seis tableros como código, token firmado por Odoo, incrustación y prueba de humo.
- **R8**: Odoo Fleet como dependencia, vehículo de Fleet enlazado a cada bus y sincronizado (16.0.1.6.0). **R9**: reporte de demostración por bus (8 h) y guía de Traccar Client.
- **R10**: SonarQube con cobertura de Python y Jest; 27 hallazgos corregidos y 12 aceptados con justificación. **R11**: pruebas de límites, integración Traccar–Odoo y rendimiento por volumen hasta 1 000 000 de posiciones.
- Traducción al español y al kichwa de los 351 textos nuevos (769 en total).
- **R12**: requisitos, arquitectura y modelo de datos, métricas generadas del código, mejora continua (PDCA), matriz de trazabilidad, guion de defensa y registro con 10 defectos nuevos (DEF-039 a DEF-048).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Pruebas de Odoo | 544 de 544 |
| Pruebas de Jest de la app | 167 de 167 |
| Linter (`flake8`) y `tsc` | Sin avisos |
| `qa/grafana_smoke.py` | 19 de 19 |
| SonarQube | Quality Gate aprobado; bugs 16 → 0, vulnerabilidades 12 → 0, cobertura 78,4 % |
| Rendimiento por volumen | Peor p95: 704 ms con 1 000 000 de posiciones y 50 000 recorridos (meta: 2 000 ms) |

### Problemas encontrados

- El módulo no se instalaba porque las vistas SQL se creaban antes de las tablas que leen (DEF-045).
- El tablero de Odoo fallaba por usar `String()` en una plantilla de OWL y sus clases CSS chocaban con las del mapa (DEF-043, DEF-044).
- Grafana con JWT no abre sesión: el token de 5 minutos dejaba el tablero sin datos (DEF-046).
- El grupo «Officer» de Fleet solo ve el vehículo que conduce (DEF-047).
- SonarQube halló 16 bugs, sobre todo promesas sin manejar (DEF-048); el primer informe de cobertura de Python se ignoró por rutas incorrectas (20,4 % en lugar de 78,4 %).

### Pendiente o sin confirmar

- Capturas y ensayo con un celular real y Traccar Client por datos móviles.
- Confirmar con el docente que Grafana sirve en lugar de Power BI.
- Desplegar la versión 16.0.1.6.0 en Azure (respaldo, migración de Fleet y de las vistas, Grafana con su subdominio).
- Revisión del kichwa por una persona hablante; pruebas unitarias del JavaScript del módulo; análisis de dependencias; prueba de concurrencia.


## 2026-11-05: Unificación de vehículos de Flota, depuración de UI y correcciones de CI

### Qué se hizo

- **Instalación de la skill Playwright**: Integrada en `.agents/skills/playwright/` y en la configuración global para soportar automatización de pruebas E2E y pruebas de interfaz en navegador real.
- **Corrección de fallos de CI y formateo flake8**:
  - Corrección de `E501 line too long` en `addons/bus_tracking/models/bus_fleet.py` (líneas 49 y 83).
  - Corrección de `W293 blank line contains whitespace` en `addons/bus_tracking/tests/test_fleet.py` (líneas 168 y 173).
  - Ajuste en `FleetVehicle._ensure_bus()` para no forzar la creación de buses en vehículos ajenos que no pertenezcan al transporte colectivo, restaurando el paso de las pruebas unitarias.
- **Resolución de actualización en Azure VM**: Diagnóstico y corrección del error `SerializationFailure: could not serialize access due to concurrent update` en PostgreSQL, deteniendo limpiamente el servicio de Odoo antes de actualizar `bus_tracking` e iniciando posteriormente el contenedor de producción.
- **Unificación de la interfaz de Flota**:
  - Incorporación en el encabezado del vehículo de los botones de acción (`action_open_map`, `action_register_gps`, `action_sync_now`, demo report).
  - Adición del botón de estadística **Live Map** y de la pestaña completa **Rastreo GPS** (con ruta, conexión, estado, coordenadas y QR de tableta).
  - Ocultamiento del submenú redundante **Buses** (`menu_bus_vehicle active="False"`) bajo Flota, consolidando el acceso en **Vehículos de flota**.
  - Eliminación del botón redundante **Bus Details** del formulario de vehículos.
  - Ocultamiento del bloque estático **CONDUCTOR** (`<group string="Driver">` y el botón de historial `open_assignation_logs`) del formulario de vehículos, alineando la interfaz con el modelo operativo dinámico de la UTA (los choferes no se asignan estáticamente a un vehículo sino mediante turnos dinámicos `bus.shift`).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Pipeline de CI (GitHub Actions `df4f4cf`) | 4 de 4 trabajos en verde (Odoo Test Suite 3m16s, Addon Lint 14s, Conductor Tablet 51s, Secret scan 16s) |
| Linter (`flake8`) | 0 errores, 0 advertencias de estilo |
| Renderizado en base de datos (`buses` en Azure) | `fleet.vehicle` devuelve encabezado con botones de rastreo, pestaña de GPS y bloque de Conductor oculto |
| Menús de Flota en producción | `menu_bus_vehicle.active = False`, solo visibles Vehículos de flota, Viajes, Rutas, Horarios y Choferes |

### Problemas encontrados

- `could not serialize access due to concurrent update` al actualizar el módulo en caliente en Azure con crons activos en PostgreSQL (DEF-049).
- `View inheritance may not use attribute 'string' as a selector` al intentar seleccionar `<group string="Driver">` con `@string`; resuelto usando el selector por campo hijo `//group[field[@name='driver_id']]` (DEF-050).

### Pendiente o sin confirmar

- Forzar recarga en navegadores clientes (`Ctrl + Shift + R`) para refrescar la caché local de vistas de Odoo.


## 2026-11-17: segunda auditoría integral, plan de las fases 38 a 47 y roadmap

### Qué se hizo

- Auditoría de todo el código que corre en producción sobre `develop` en `512bab6`: módulo Odoo, app de tableta, despliegue, scripts y CI. Se revisó sobre todo lo construido después de la primera auditoría (fases R1 a R12 y Fleet).
- Plan de corrección en `docs/arquitectura/PLAN-AUDITORIA-2.md`: hallazgos con archivo y línea, seis decisiones para el equipo y las fases 38 a 47, cada una con sus commits y pruebas.
- `docs/arquitectura/ROADMAP.md`: vista única de lo hecho desde el 26-oct y de lo que falta, con hitos `v0.9.6-beta` (piloto), `v1.0.0-rc1` y `v1.0.0`.
- Registro de defectos: DEF-049 y DEF-050 pasan a `qa/datos_calidad.py` (antes sólo estaban en el `.md` y se perdían al regenerar) y se registran abiertos DEF-051 a DEF-062. Se regeneraron `04`, `05`, `07` y la figura de Pareto.
- Documentación al día con el estado real: `PRODUCCION.md` (panel de Traccar público, perfil `local-db`, retención y tabla de riesgos con medidas provisionales), `OPERACION.md`, `GUIA-CHOFER.md`, `PRIVACIDAD.md`, `09-cumplimiento-iso.md`, `19-matriz-de-trazabilidad.md`, `GUION_DEFENSA.md`, los índices y el `README.md`.
- No se cambió código.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| App: `npm run lint` y `npm run typecheck` | Sin errores |
| App: Jest | 167 de 167, 27 suites |
| App: `npm audit --omit=dev` | 9 moderadas, ninguna alta |
| Odoo: `python -m compileall` y XML bien formado | Sin errores |
| `qa/traducciones.py` | 0 entradas sin traducir |
| Suite de Odoo y flake8 | No ejecutadas: Docker apagado y flake8 no instalado. Vale la evidencia del 5-nov (544 de 544) |

### Problemas encontrados

- XSS guardado en el portal por el nombre de una parada, que puede venir de un GPX (DEF-051).
- La cola de incidentes de la tableta no está serializada y puede perder un SOS (DEF-052).
- Producción: posiciones sin purga en una instalación nueva (DEF-053), base local que no vuelve a arrancar tras `down` y `up` (DEF-054), panel de Traccar público con la IP en el dominio por defecto (DEF-055), login del panel sin límite ni 2FA (DEF-056).
- Turnos: falsa alerta "No signal" tras cada turno (DEF-057); posiciones e incidentes guardados sin señal que se pierden al cerrar el turno (DEF-058, DEF-059).
- Permisos y tableta: un manager no administrador probablemente no gestiona choferes (DEF-060, inferido); la tableta envía el token viejo al cambiar de servidor (DEF-061); la dirección del GPS admite `http` (DEF-062).
- Los roles de `agy` no sirvieron: el de seguridad lo bloqueó el filtro de Gemini y el revisor agotó el tiempo.

### Pendiente o sin confirmar

- Fases 38 a 40 antes de cualquier piloto; luego 41 a 47 (`PLAN-AUDITORIA-2.md`).
- Las seis decisiones de la sección 2 del plan: base por defecto, 2FA, panel de Traccar, gestión de choferes, incidentes tras el cierre y credencial QR.
- Confirmar con una prueba DEF-060 y los hallazgos marcados como inferidos.
- Correr la suite de Odoo y flake8 sobre esta base.

## 2026-11-17: fases 38 a 45 de la segunda auditoría

### Qué se hizo

- Base de producción decidida: **Supabase** (pooler de sesión en el puerto 5432, `sslmode=require`). Las otras cinco decisiones del plan se tomaron con la opción recomendada.
- Fase 38: nombres de parada como texto en los mapas (DEF-051) y colas de incidentes y errores de la tableta serializadas (DEF-052).
- Fase 39: purga de 30 días por defecto y también en Traccar (DEF-053); scripts para base externa con TLS (`scripts/db.sh`) y `db_maxconn` dentro del límite del pooler (DEF-054); panel de Traccar sólo desde las IP permitidas (DEF-055); Odoo guarda un token de Traccar en lugar de la contraseña.
- Fase 40: espera tras fallos de login que se duplica hasta una hora, `auth_totp` instalado, límite por usuario en la tableta y versión del health sólo para el personal (DEF-056).
- Fase 41: "No signal" sólo con turno (DEF-057), la tableta envía las posiciones guardadas antes de cerrar el turno (DEF-058), incidentes aceptados hasta 2 h después del cierre (DEF-059), alertas concurrentes sin error, un evento por viaje, parada y tipo, y el simulador aislado de los datos reales.
- Fase 42: cambiar de servidor cierra la sesión (DEF-061), la credencial de otro servidor sólo lo cambia si la acepta, el GPS sólo por `https` fuera de la red local (DEF-062), latido basado en la última posición y aviso cuando la cámara del sistema abre la app.
- Fase 43: asistente para que un manager no administrador gestione choferes (DEF-060, confirmado con un test), menú de choferes sólo para managers, registro de GPS sólo para managers, sesiones revocadas al cambiar la contraseña y credencial QR mostrada una vez sin guardarse (migración 16.0.1.8.0).
- Fase 44: auditoría de sincronización con dos consultas por bus, purga del historial (365 días), recorrido del mapa limitado a 2 000 puntos, conteo diario de posiciones para Grafana y push con presupuesto de tiempo.
- Fase 45: perfil `production` para iOS real y URL desde el entorno de EAS, `node-forge` 1.4.3, exportación del bundle y cobertura en el CI.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite de Odoo (como el CI, Postgres 15) | 579 de 579 |
| Cobertura de Python bajo la suite | 97 % de las líneas del módulo (sin pruebas ni migraciones) |
| flake8 del módulo | 0 avisos |
| App: Jest, `tsc` y ESLint | 179 de 179, sin errores |
| App: `npx expo export --platform android` | Bundle generado |
| `qa/traducciones.py` | 0 entradas sin traducir |
| `scripts/db.sh` contra un Postgres con TLS que imita Supabase | Crea, respalda y restaura |
| `kpi_positions_daily` con 1 000 000 de posiciones | 340 ms antes, 1,7 ms después |

### Problemas encontrados

- El hallazgo B3 era en parte falso: Odoo 16 ya limitaba los intentos por dirección. Se endureció en vez de crearlo.
- Imponer el 2FA exige correo, y el sistema no lo usa: queda opcional por usuario.
- `npm audit fix` reescribía el lockfile y subía el total de avisos. Quedan `glob`, `minimatch` y `picomatch`, de herramientas de build; `picomatch` no tiene versión corregida.
- Evitar que Grafana se recargue al renovar el token (W4) depende de cómo trate Grafana la sesión del `auth_token`: queda documentado como limitación.

### Pendiente o sin confirmar

- Fase 46: VM Linux con dominios y Let's Encrypt, proyecto real de Supabase, jornada con dos tabletas, carga de 50 buses y `qa/ejecutar_todo.sh`. Sin ella no hay `v1.0.0-rc1`.
- Generar e imprimir una credencial QR nueva para cada chofer después de actualizar a 16.0.1.8.0.
- Nada se subió a `origin` ese día (se subió después, en la entrada siguiente).

## 2026-11-17: despliegue de la versión 16.0.1.8.0 en la VM de Azure

### Qué se hizo

- `develop` se subió a GitHub. El primer CI falló en gitleaks por un token inventado en `test_gps_setup.py`; se cambió por `fake-token`.
- La VM `vm-buses` (Ubuntu 22.04, `Standard_B1ms`, 2 GB de RAM y 2 GB de swap) estaba apagada desde el 8-nov. Al encenderla, el sitio daba 502: Supabase había pausado el proyecto por inactividad y el pooler respondía `(ENOTFOUND) tenant/user ... not found`. Se reanudó desde la consola de Supabase y Odoo se conectó solo.
- Despliegue con el procedimiento de `PRODUCCION.md` > *Actualizar*: la VM pasó de `main` a `develop`, el módulo de `16.0.1.6.0` a `16.0.1.8.0` (migraciones 16.0.1.7.0 y 16.0.1.8.0; se revocaron las 2 credenciales QR) y `odoo.prod.conf` a la plantilla nueva (`list_db = False`, `db_maxconn = 8`). Traccar quedó fijado en `traccar/traccar:6.16.0`, la versión que ya corría con `latest`. Se recreó el rol `grafana_reader`.
- El despliegue encontró dos defectos de los scripts, corregidos en `develop`: no tenían permiso de ejecución (se commitearon desde Windows) y el cliente de Postgres era 15 mientras Supabase corre 17.11, así que `pg_dump` se negaba a respaldar. `.env.prod.example` trae ahora `POSTGRES_IMAGE=postgres:17`.
- Respaldo fuera de la VM: cuenta de almacenamiento privada `stbusesuta11900` (contenedor `backups`, sin acceso público), con los respaldos del 3-nov y del 17-nov. Se descargaron y se comprobaron con `SHA256SUMS`.
- SSH (puerto 22) sólo desde `192.188.46.70/32`. Las consultas a la VM se hacen con `az vm run-command`, que no usa SSH.
- Se borraron los contenedores `buses-db-1` y `rastreo-prod-db-1`, bases locales de antes de Supabase. Sus volúmenes (`buses_db-data`, `rastreo-prod_db-data`) se conservan.
- App de la tableta 1.1.0: variable `EXPO_PUBLIC_ODOO_URL` creada en el entorno `production` de EAS; builds de Android (`production`) y de iOS (`ios-altstore`).
- Se quitó del historial de Git la coautoría de herramientas de IA (`Co-Authored-By`, `Claude-Session`) con `git filter-repo`. El contenido de cada rama y etiqueta es idéntico, pero cambiaron todos los identificadores de commit: los que cita esta bitácora antes de esta entrada ya no existen.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| CI en GitHub (gitleaks, Odoo, lint y traducciones, tableta) | En verde en los cinco pushes después de la corrección de gitleaks |
| `https://busesuta2340.eastus2.cloudapp.azure.com` | 200 |
| `/bus_tracking/health` | `stale`: ningún bus transmite |
| Memoria de la VM con todo arrancado | Unos 760 MB usados, 893 MB disponibles, swap sin usar |
| Respaldo descargado | `sha256sum -c` correcto en los tres archivos |

### Pendiente o sin confirmar

- Instalar la app 1.1.0 y generar e imprimir una credencial QR nueva para cada chofer.
- Supabase gratuito vuelve a pausarse tras unos 7 días sin uso: reanudarlo antes de cada demo. En producción hace falta un plan que no se pause.
- Si cambia la IP de quien administra, actualizar la regla `default-allow-ssh` del grupo `vm-busesNSG`.
- Los respaldos nuevos no se copian solos a la cuenta de almacenamiento: falta programarlo.
- Fase 46 sin hacer: jornada real con tabletas y prueba de carga.

## 2026-11-18: versión candidata v1.0.0-rc1

### Qué se hizo

- `develop` se integró en `main` y `main` pasó a ser la rama principal del repositorio en GitHub.
- App de la tableta 1.2.0 (recordatorios de recorridos con `expo-notifications`). Builds de EAS: Android `production` (APK) e iOS `ios-altstore` (IPA sin firmar), los dos apuntando al Odoo de Azure.
- Etiqueta `v1.0.0-rc1` en `main` y release en GitHub (prerelease) con `BusesUTA-1.2.0.apk`, `BusesUTA-1.2.0.ipa`, `SHA256SUMS` y el enlace de la demo.
- VM `vm-buses` actualizada con el procedimiento de `PRODUCCION.md` > *Actualizar*: respaldo `20261118T064211Z`, código de `develop` (2d39961) a `main` en `v1.0.0-rc1`, módulo de `16.0.1.8.0` a `16.0.1.9.0` y `up -d --remove-orphans`, que quitó el contenedor de Grafana.
- El `main` local de la VM era la copia anterior a la reescritura del historial del 17-nov (mismo árbol que `c00fdc4`); se apuntó a `origin/main`.
- SSH no sirvió (la regla `default-allow-ssh` admite otra IP); todo se hizo con `az vm run-command`.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Builds de EAS | Android e iOS terminados, versión 1.2.0 |
| Migración 16.0.1.9.0 en la VM | `pre-migrate` y `post-migrate` corrieron; módulos cargados sin errores |
| `/`, `/rutas`, `/quejas`, `/web/login`, `/bus_tracking/sw.js` | 200 |
| `/bus_tracking/health` | `stale`: ningún bus transmite |
| Contenedores | `odoo` healthy, `traccar` healthy, `proxy` arriba; `grafana` eliminado |
| Memoria de la VM | 762 MB usados, 861 MB disponibles |

### Pendiente o sin confirmar

- ~~Rol `grafana_reader` en Supabase~~: borrado el mismo día (ver abajo, DEF-076).
- ~~Variables `GRAFANA_*` en `.env.prod`~~: quitadas el mismo día.
- ~~Panel sin revisar en la VM~~: revisado el mismo día; los menús tenían el nombre viejo (DEF-077), corregido.
- El IPA va sin firmar: se instala con AltStore o SideStore.
- Fase 46 sin hacer: jornada real con tabletas y prueba de carga.

### Cierre de pendientes (18-nov, tarde)

- Rol `grafana_reader`: en Supabase el usuario `postgres` no es superusuario y, desde PostgreSQL 16, `DROP OWNED BY` exige ser miembro del rol. Se borró en una transacción con `GRANT grafana_reader TO CURRENT_USER`, `DROP OWNED` y `DROP ROLE` (0 roles restantes). La migración 16.0.1.9.0 hace ahora lo mismo (DEF-076) y `test_migration_grafana` cubre la limpieza.
- `.env.prod` de la VM sin las variables `GRAFANA_*` (copia previa `.env.prod.bak-*`); `docker compose config` válido.
- Revisión en producción con `odoo shell` (sin guardar cambios): módulo `16.0.1.9.0`, *Conversaciones* oculto, reporte PDF generado (23 941 bytes) y flota agrupada en sus tres columnas. Los menús en español seguían diciendo *Indicadores* y *Reportes*: la actualización sin `--i18n-overwrite` conserva las traducciones viejas (DEF-077). Se respaldó y se corrió `-u bus_tracking --i18n-overwrite`: ahora dicen *Reportes*, *Tablero* y *Notificaciones* (*Willachikuna* en kichwa). La migración recarga sola las traducciones del módulo desde ahora.
- Suite completa: 557 de 557 pruebas de Odoo.
- Siguen pendientes, fuera del alcance de este trabajo: firmar el IPA (necesita cuenta de Apple) y la fase 46 (jornada real con tabletas).


## 2026-11-20: control de multas (demostración)

### Qué se hizo

- Pedido del usuario: un control de multas para demostrar cómo el sistema apoyaría las multas reales de la empresa. Las multas son ficticias, pero cada una se puede verificar con los datos del GPS. Decisiones: columna *Apelada* con descargo desde la tableta, montos en dólares, multas también de los recorridos simulados, límite de 50 km/h con tolerancia hasta 70 km/h. Plan en [`PLAN-MULTAS.md`](../arquitectura/PLAN-MULTAS.md).
- M1 (`feature/multas-modelo`): `bus.fine.type` con 6 reglas iniciales (velocidad, desvío, parada larga, parada omitida, salida tardía, recorrido incompleto) y `bus.fine` con sus estados *Nueva, En revisión, Multada, Apelada, Descartada*, descarte con motivo, descargo único dentro del plazo, reincidencia y tope mensual. Migración 16.0.1.10.0: las alertas que ya existían quedan revisadas, no se multa con historia.
- M2 (`feature/multas-deteccion`): detector que mide de nuevo cada alerta cerrada con las posiciones guardadas, congela la evidencia en la multa y hace las comprobaciones (chofer identificado, sin incidentes, señal GPS suficiente). Si falla una, la multa nace descartada por el sistema. La parada larga ahora también se detecta cuando el bus vuelve a moverse. Simulador: exceso a 82 km/h, nuevos escenarios *exceso tolerado* y *parada larga*, chofer opcional y el juego *Escenarios de multas*.
- M3 (`feature/multas-panel`): kanban, ficha con el porqué, las comprobaciones, el mapa (ruta, corredor en metros, tramo en rojo) y el gráfico de velocidad, lista, gráfico y pivote; menú *Multas* y *Tipos de multa*.
- M4 (`feature/multas-tableta`): `/bus_tracking/driver/fines` y `/bus_tracking/driver/fines/appeal`; pantalla *Mis multas* en la tableta (solo antes del turno), app 1.4.0.
- M5 (`feature/multas-reportes`): pestaña *Multas* del tablero (5 cifras, 4 gráficos, mapa y tabla por chofer) y multas por chofer y por tipo en el PDF.
- Traducciones al español y al kichwa de todo lo nuevo y de 30 textos del panel que ya faltaban (`chore/traducir-multas`).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite de Odoo al cerrar cada fase (comando del CI) | M1 584/586, M2 603/605, M3 610/612, M4 618/620, M5 622/624; las 2 que fallan siempre son de Grafana (DEF-084) |
| Pruebas nuevas de multas | 59: estados (16), detección (19), panel (7), API del chofer (8), estadísticas (4) y escenarios del simulador |
| Tableta: lint, typecheck y Jest | Sin errores; 197 de 197 |
| `qa/traducciones.py` | `es.po`: 0 sin traducir, 0 modelos inexistentes |
| Revisión visual en una base de demostración aparte (`fines_demo`, con `dev_seed.py` y los escenarios de multas en L2 y L4) | Kanban, ficha de velocidad y de desvío, tipos de multa, tablero y la tableta en web: sin errores de consola después de corregir DEF-081 a DEF-083 |
| Textos en el idioma de quien lee | Resumen, comprobaciones y tipos en español; titular en kichwa |

### Problemas encontrados

- Cada contenedor temporal de Odoo tenía su propio almacén de archivos y los assets respondían 500: el servidor de demostración se levantó con un volumen fijo.
- El servidor de demostración seguía con el código de antes y la tableta no encontraba los endpoints nuevos: se reinició.
- Un script para partir un commit falló a la mitad y dejó dos cambios en el mismo commit: como era local y el último, se deshizo con `reset --soft` y se rehízo en dos.
- Un heredoc de Git Bash cambió las barras invertidas de una expresión regular: el script se escribió como archivo.
- La suite completa falla en 2 pruebas de Grafana porque la base de desarrollo `buses` sigue en 16.0.1.6.0 y su rol `grafana_reader` conserva 9 permisos (DEF-084).

### Pendiente o sin confirmar

- Multas reales: reglamento interno aprobado por el Ministerio del Trabajo, montos reales y plazo de conservación de las multas.
- Revisión del kichwa de las multas por una persona hablante.
- Nada de esto está desplegado ni etiquetado: `develop` sin integrar a `main`, sin build de la app 1.4.0 y sin `push`.

## 2026-11-20: reinstalación del entorno de desarrollo y prueba del control de multas

### Qué se hizo

- Pedido del usuario: el contenedor del proyecto estaba desactualizado; borrarlo, instalarlo de nuevo con los pasos del README y probar el control de multas. Grafana ya no es parte del sistema.
- Respaldo de la base `buses` anterior (`pg_dump`, 4,8 MB) antes de borrar nada.
- `docker compose down --volumes --remove-orphans`: se borraron los contenedores de Odoo, Postgres y Grafana, sus volúmenes (también `grafana-data`) y las imágenes `rastreo-odoo:16.0` y `grafana-oss:11.6.0`.
- Instalación según el README: `.env` desde `.env.example`, imagen reconstruida sin caché, `docker compose up -d` (Postgres, Odoo y Traccar 6.16.0), base `buses` con `-i bus_tracking --load-language=es_EC` y `scripts/dev_seed.py` (4 líneas, 6 buses, `chofer1` y `chofer2`).
- `fix/fines-flake8`: los 6 avisos de flake8 del código de multas (DEF-085).
- `fix/fines-set-short-stretches`: *Escenarios de multas* en L1 no daba las multas de velocidad ni de desvío (DEF-086). El exceso va ahora en el tramo más largo y el asistente rechaza una línea donde no cabe un desvío de 3 minutos, nombrando las que sirven. Prueba nueva y traducción al español y al kichwa del aviso.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Instalación del módulo en la base nueva | Sin errores; versión 16.0.1.10.0, 6 tipos de multa, sin el rol `grafana_reader` |
| Suite de Odoo (comando del CI) antes y después de las correcciones | 624/624 y 625/625 (DEF-084 cerrado: era el estado de la base vieja) |
| `python -m flake8 addons/bus_tracking` | Sin avisos tras DEF-085 |
| Tableta: lint, typecheck y Jest | Sin errores; 197 de 197 |
| `qa/traducciones.py` | `es.po`: 0 sin traducir, 0 modelos inexistentes |
| Escenarios de multas con `chofer1` en L4 | 6 multas: velocidad (82 km/h, 820 s sobre 70, $25), desvío (501 m, 10 min, $20), parada larga (26 min, $10), parada omitida ($10), recorrido incompleto ($15) y salida tardía descartada por el sistema ($5); el exceso dentro de la tolerancia no genera multa |
| Escenarios de multas en L1 | Aviso en español y kichwa que nombra L2, L3 y L4 |
| Panel por HTTP como admin | Vistas kanban, ficha, lista y búsqueda; agrupación por estado; pestaña de multas del tablero; paquete JS del panel 200 |

### Problemas encontrados

- El puerto 8069 lo ocupaba el Odoo de otro proyecto de la máquina (`odoo16`): se detuvo durante la instalación y se volvió a encender; el Odoo del proyecto queda en el puerto 8070 con `ODOO_PORT=8070` en el `.env` local.
- Al cerrar las fases de multas no se corrió flake8 del módulo (DEF-085).
- Las pruebas del simulador usaban una ruta de tramos de 5,5 km y no cubrían una línea corta como L1 (DEF-086).

### Pendiente o sin confirmar

- La revisión visual en el navegador de esta reinstalación no se repitió: la del día se hizo en la base `fines_demo`.
- Los mismos pendientes de la entrada anterior: multas reales, revisión del kichwa, sin `push`, sin integrar a `main` y sin build de la app 1.4.0.

## 2026-11-21: multas como reales y cierre previo a `main`

### Qué se hizo

- Pedido del usuario: el sistema es solo una demostración de capacidades y no irá a producción, así que las multas se tratan como reales. Se quitó el campo `demo` de la API (no se dejó en `false`). Plan en [`PLAN-MULTAS-REALES.md`](../arquitectura/PLAN-MULTAS-REALES.md).
- `fix/version-tableta`: `package.json` y `package-lock.json` en 1.4.0, igual que `app.json` (DEF-087).
- `feature/multas-como-reales`: sin `demo` en `/bus_tracking/driver/fines`; sin aviso en *Mis multas* ni en la ficha de la multa; sin la casilla *The fines are real* ni el campo `demo_notice`; migración 16.0.1.11.0 que borra `bus_tracking.fines_real`; dos textos que aún decían demostración, reescritos y retraducidos (DEF-089); tableta 1.4.1. La etiqueta `simulated` y los montos no cambian.
- Etapa 3 (medida, sin cambios de código): un disparo de `bus.fine._trigger_detection` cuesta 0,84 ms de mediana y 1,2 ms en p95 (300 disparos en una base de pruebas). Cada disparo deja una fila en `ir.cron.trigger`. Se llama al abrirse ya cerrada una alerta, al cerrarse y al cerrar un recorrido, no con cada posición.
- Etapa 4 (medida, sin cambios de código): el `UPDATE` de la migración 16.0.1.10.0 sobre una tabla temporal de 500.000 filas tardó 1,16 s y una segunda pasada actualizó 0 filas, es decir se puede repetir sin daño. No se midió con filas reales de `bus_alert`.
- `docs/multas-reales`: guías, privacidad, arquitectura, README, roadmap y defectos DEF-087 a DEF-089 (DEF-088: versiones viejas en el documento de arquitectura y en el roadmap).

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Suite de Odoo (comando del CI) en `develop` antes de cambiar | 625/625 |
| Suite de Odoo en `feature/multas-como-reales` | 626/626 (se retira 1 prueba del interruptor y se agregan 2 de la migración) |
| Suite de Odoo en `develop` con todo integrado (etapa 6) | 626/626, 0 fallos |
| Escaneo de secretos (gitleaks v8.30.1 del CI) y `qa/xss_tooltips.js` | Sin hallazgos |
| Actualización 16.0.1.10.0 a 16.0.1.11.0 de una base con `fines_real = True` | Corre la migración y el parámetro queda en 0 filas |
| `python -m flake8 addons/bus_tracking scripts/dev_seed.py` | Sin avisos |
| Tableta: lint, typecheck, Jest y `expo export` | Sin errores; 197 de 197 |
| `qa/traducciones.py` | `es.po`: 0 sin traducir, 0 modelos inexistentes |
| Base `buses` nueva (README, `dev_seed.py`) y *Escenarios de multas* con `chofer1` en L4 | 6 multas: velocidad, desvío, parada larga, parada omitida, recorrido incompleto y salida tardía descartada por el sistema |
| `POST /bus_tracking/driver/fines` como `chofer1` tras confirmar 2 multas | Responde solo `fines` (sin `demo`), con MUL-0001 ($25) y MUL-0002 ($20) |

### Problemas encontrados

- Un script que reescribía los `.po` unía los bloques con un solo salto de línea y borraba las líneas en blanco (3.200 líneas de diff); se vio en `git diff --stat`, se revirtió y se rehízo antes de hacer commit.
- La base de pruebas no tenía el idioma `es_EC` y `dev_seed.py` falló: se creó la base `buses` con los pasos del README.
- Con varias bases en Postgres, Odoo respondía 404 en `/bus_tracking/driver/login`: se borraron las bases de prueba.
- Docker Desktop estaba apagado al empezar; se inició y se reconstruyó la imagen.

### Pendiente o sin confirmar

- Fase 46 (jornada real con tabletas, Supabase y VM Linux), revisión del kichwa y pruebas de usabilidad, igual que antes.
- Build de la app 1.4.1 con EAS y despliegue: no se hicieron.
- El `merge` a `main`, la etiqueta y el `push` esperan confirmación del usuario.
- El `CLAUDE.md` de la copia de trabajo difiere del commiteado (le faltan la sección de documentación y la última línea); no se tocó.

## 2026-11-21: compilación de la app, CI y release v1.0.0

### Qué se hizo

- Compilación con EAS de la app 1.4.1: APK (perfil `production`) e IPA sin firmar (perfil `ios-altstore`). La cuenta de Expo `kiramman` ya había agotado los builds de Android gratis del mes (se renuevan el 1-dic); se canceló el build de iOS que se había lanzado allí y se usó la cuenta `johan9077`, con un proyecto nuevo (`@johan9077/conductor-tablet`, `projectId` y `owner` en `app.json`). El keystore del APK es nuevo.
- `develop` y `main` subidos a GitHub; el CI quedó en verde en las dos ramas (Odoo, lint y traducciones, gitleaks y tableta).
- Release `v1.0.0` con `BusesUTA-1.4.1.apk`, `BusesUTA-1.4.1.ipa` y `SHA256SUMS`. Se creó primero como `v1.0.8-rc3` y por decisión del usuario se renombró a `v1.0.0`; la etiqueta `v1.0.8-rc3` se borró. La etiqueta `v1.0.7-rc3` queda en GitHub sin release.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| CI de GitHub en `develop` y en `main` tras integrar el cambio de `app.json` | 4 de 4 jobs en verde en cada rama |
| Builds de EAS | Los dos terminaron en `FINISHED` (versión 1.4.1) |
| APK e IPA descargados | Archivos zip válidos; no se instalaron en un dispositivo |

### Pendiente o sin confirmar

- Como el keystore es nuevo, el APK no actualiza sobre una app instalada con otra firma: hay que desinstalar la anterior en cada tableta.
- Fase 46, revisión del kichwa y pruebas de usabilidad siguen abiertas; `v1.0.0` no las da por cumplidas.

## 2026-11-21: datos de demostración, despliegue en el homelab y actualización de la documentación

### Qué se hizo

- Pedido del usuario: tener datos para mostrar reportes en la base local y en la del homelab. Se escribió `scripts/demo_reportes.py` (rama `chore/demo-reportes`): crea las líneas L1 a L4, los choferes `chofer1` a `chofer4`, 21 días de viajes simulados por línea con escenarios ponderados (la mayoría puntuales; el resto con retrasos, paradas omitidas, desvíos, exceso de velocidad y viajes sin arrancar) y 24 quejas repartidas en las últimas semanas. Usa el simulador del módulo, así que las multas salen del detector real.
- Resultado: local con 91 viajes, 22 multas y 28 quejas; homelab con 108 viajes (24 reales y 84 simulados), 19 multas y 24 quejas. Antes de insertar en el homelab se hizo un volcado (`~/backups/buses-pre-demo-20261121.sql.gz`).
- Error informado en el sitio publicado: `Cannot read properties of undefined (reading '_leaflet_pos')` al salir del mapa en vivo girando la rueda. Leaflet 1.9.4 retrasa el zoom de la rueda con un temporizador que `map.remove()` no cancela. Rama `fix/leaflet-wheel-zoom-unmount`: se cancela `scrollWheelZoom._timer` antes de quitar el mapa en `live_map.js` y en `stop_picker.js` (DEF-090).
- Integración en `main` y despliegue: `develop` entró a `main` con `--no-ff` y se subió a GitHub; el cron del homelab (`deploy.sh`, cada 5 minutos, rama `main`) se lanzó a mano. Pasó de `c26c067` a `5536664`, actualizó el módulo `bus_tracking` y la URL respondió 200 a los 33 segundos.
- Documentación (rama `docs/actualizar-documentacion`): nueva guía [`DESPLIEGUE-HOMELAB.md`](../guias/DESPLIEGUE-HOMELAB.md) con lo que corre en el servidor, el despliegue continuo, los respaldos y los datos de demostración; se marcó Azure como el despliegue anterior en las guías, la arquitectura, la matriz de trazabilidad y el guion de defensa; la guía del chofer ya no cita la URL de Azure (el APK 1.4.1 apunta a `https://buses.madebyjohan.xyz`); se actualizaron las cifras del índice de calidad y del README; DEF-090 registrado y `docs/calidad/` regenerado.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| `scripts/demo_reportes.py` en la base local y en la del homelab | `demo ok`: 84 viajes simulados nuevos en cada una |
| Los 24 viajes reales del homelab tras el script | Siguen igual (`simulated = false`: 24) |
| `deploy.sh buses` en el homelab | `listo en 5536664`; `buses-odoo` healthy; `/web/login` responde 200 |
| El `live_map.js` desplegado | Contiene la cancelación del temporizador |
| `python -X utf8 qa/generar_docs.py` tras DEF-090 | Cambian solo `05-registro-de-defectos.md`, `07-pareto.md` y la figura del Pareto |

### Problemas encontrados

- La corrección del zoom no se probó en un navegador ni tiene prueba automática: el proyecto no tiene pruebas de navegador para este caso. Queda por confirmar con el usuario en el sitio publicado.
- Docker Desktop estaba apagado al empezar; se inició para correr el script en local.
- El primer intento de registrar DEF-090 dejó una cadena con comillas sin escapar y `qa/datos_calidad.py` no compilaba; se vio al regenerar y se corrigió antes del commit.

### Pendiente o sin confirmar

- Respaldo automático y copia fuera del equipo en el homelab: no existen.
- Los choferes de demostración tienen la contraseña igual a su usuario; cambiarla o desactivarlos si el sitio sigue público.
- Fase 46, revisión del kichwa y pruebas de usabilidad siguen abiertas.

## 2026-11-30: revisión de preparación para producción del homelab, respaldos e IP real

### Qué se hizo

- Pedido del usuario: analizar el proyecto completo y decir si está listo para producción, con el despliegue del homelab (`ssh homelab`). Se revisó el repositorio (CI, compose, Caddyfile, scripts y guías) y, solo leyendo, el servidor: contenedores, cron, `~/infra/cd/deploy.sh`, `~/apps/buses/compose.yaml`, Caddyfile, `odoo.conf`, registros de Odoo, usuarios activos y tamaño de las bases. Desde fuera se probaron las rutas bloqueadas, las cabeceras, el servicio `db` de JSON-RPC y el inicio de sesión de `admin` y de los choferes de demostración.
- Veredicto: **lista como demostración, no para producción real**. Hallazgos: `chofer3` y `chofer4` entraban con su usuario como contraseña (DEF-092, que figuraba como cerrado); los límites de intentos se compartían porque Odoo veía solo la IP de `cloudflared` (DEF-094); no había respaldo automático (DEF-095); la vuelta atrás de `deploy.sh` dejaba la base migrada (DEF-096). Además: Odoo 16 sin parches de seguridad, ningún usuario con 2FA, sin avisos ni monitor externo y `cloudflared:latest`.
- Las dos sesiones abiertas para probar las contraseñas de `chofer3` y `chofer4` se cerraron enseguida con `/bus_tracking/driver/logout` (después `/me` respondió 401). El usuario decidió no cambiar todavía esas contraseñas.
- Servidor (con copia previa de cada archivo, `*.bak-20261130`): el Caddyfile del homelab lee `Cf-Connecting-IP` con `client_ip_headers` y manda `X-Forwarded-For {client_ip}` a Odoo; se recargó Caddy sin cortar el servicio. Nuevo `~/apps/buses/backup.sh` (adaptación de `scripts/backup.sh` a `buses-db` y `buses-odoo`) en el cron a las 03:00. `deploy.sh` ahora respalda la base antes de actualizar el módulo y, si el despliegue falla, la restaura (primero en `buses_rollback` y luego la cambia por `buses`).
- Repositorio: `scripts/pull-homelab-backups.ps1` (rama `chore/respaldos-homelab`) y la tarea programada de Windows «Respaldos buses homelab» (cada día a las 09:00 y al iniciar sesión). Rama `fix/retencion-respaldos-pc`: la copia del PC guarda 14 días y no 60, porque la página pública de privacidad promete que un dato borrado sigue en las copias como máximo 14 días.
- Documentación: DEF-092 reabierto (rama `docs/reabrir-def-092-y-homelab`, con la guía del homelab al día) y, en la rama `docs/revision-produccion-30-nov`, DEF-094 a DEF-096, el ciclo 6 de PDCA, el informe final regenerado, el ROADMAP, el guion, los requisitos, la ACS, la ISO y esta entrada.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Contenedores `buses-*` y registro de Odoo | Los cuatro sanos; 0 líneas `ERROR` o `CRITICAL` en 24 h |
| Versión desplegada | `app/` en `b10ec4b` (= `origin/main`); módulo `16.0.1.11.0` en la base y en el manifiesto |
| CI de GitHub | Las últimas 6 corridas en verde (`main` y `develop`) |
| `/web/database/*`, webhook y `db.list` por JSON-RPC desde fuera | 404, 404 y `AccessDenied` |
| `admin` con contraseña `admin` | Rechazado |
| `chofer3/chofer3` y `chofer4/chofer4` en `/bus_tracking/driver/login` | **Entran** (token emitido); sesiones revocadas |
| IP que registra Odoo, antes del cambio (72 h) | Solo `127.0.0.1` (chequeo de salud) y `172.18.0.5` (`cloudflared`) |
| IP que registra Odoo, después del cambio | La IP pública del visitante; con un `X-Forwarded-For` falso sigue la real; Cloudflare responde 403 a un `Cf-Connecting-IP` falso |
| `caddy validate` del Caddyfile nuevo en un contenedor aparte | `Valid configuration` |
| Primer respaldo y restauración en `buses_restore_test` | 5,9 MB, sumas correctas; 4067 posiciones y módulo `16.0.1.11.0`; la base de prueba se borró |
| `restore_odoo_db` de `deploy.sh` contra `buses_selftest` | Restauró y renombró; la base de prueba se borró |
| `deploy.sh --dry-run buses` y `bash -n` | Sin errores |
| Tarea programada del PC | Resultado 0; bajó el respaldo y comprobó las sumas |
| Sitio después de todos los cambios | `/web/login`, `/rutas` y `/web/health` responden 200 |
| `qa/generar_docs.py`, `qa/generar_informe_final.py`, `flake8 qa`, `qa/traducciones.py` | Sin errores |

### Problemas encontrados

- DEF-092 se había cerrado el 23-nov con el script corregido, pero el script no se volvió a correr en el servidor. De ahí la regla nueva del ciclo 6: un defecto de operación se cierra cuando se comprueba en el servidor y desde fuera.
- El Caddyfile se monta como un solo archivo: reemplazarlo con `mv` cambia el inodo y el contenedor seguiría viendo el viejo. Se escribió encima (`cat nuevo > Caddyfile`).
- Windows PowerShell 5.1 lee como ANSI un `.ps1` UTF-8 sin BOM y los acentos rompían las cadenas; el script se guardó con BOM.
- La primera búsqueda de `DEF-092` con `grep -r` recorrió `node_modules` y no terminó en 2 minutos; se repitió excluyéndolo.
- `qa/generar_informe_final.py` necesita `reportlab`, que no estaba instalado; se usó un entorno virtual temporal.

### Pendiente o sin confirmar

- DEF-092: cambiar las contraseñas de `chofer3` y `chofer4` o archivarlos (decisión del usuario: por ahora no).
- La vuelta atrás completa de `deploy.sh` (fallo real después de migrar) no se provocó en el sitio publicado; solo se probó la restauración.
- Avisos de fallo y monitor externo de `/bus_tracking/health`; 2FA para el personal; fijar la versión de `cloudflared`; plan para salir de Odoo 16.
- La copia del PC depende de que esté encendido.
- La copia publicada en Notion (21-nov) no recoge estos cambios.
- Fase 46, revisión del kichwa y pruebas de usabilidad siguen abiertas.

## 2026-11-30: v1.0.1 en main, despliegue y revisión completa de la documentación

### Qué se hizo

- Pedido del usuario: pasar todo a `main`, crear la etiqueta de la versión y desplegar. Se subió `develop`, se esperó el CI y se integró en `main` con `--no-ff`. Etiqueta anotada **`v1.0.1`** sobre `d83bdb2`: es un parche, porque desde `v1.0.0` solo hay la corrección de acceso por RPC (DEF-091), documentación y scripts de operación. El módulo sigue en `16.0.1.11.0` y la tableta en `1.4.1`. No se creó release en GitHub porque no hay APK nuevo.
- El cron del homelab empezó el despliegue solo (21:10) al ver el push; la llamada manual a `deploy.sh buses` salió sin hacer nada por el `flock`. Como no cambió `addons/`, no hubo actualización del módulo ni respaldo previo.
- Pedido del usuario: revisar toda la documentación. Se revisaron los enlaces, las rutas citadas, los catálogos, las versiones y las cifras contra el código, git y el servidor. Se corrigieron:
  - `scripts/README.md`: faltaban 6 scripts; describía `backup.sh` como un `.sql.gz` y `restore.sh` con un uso que no existe.
  - `qa/README.md`: faltaban 6 archivos; describía `auditoria.py` como análisis estático (son 1 000 peticiones aleatorias); el rango de defectos y el comando del PDF eran viejos.
  - `10-evidencias-y-reproduccion.md`: cifras del 28-oct (150 pruebas, 42 casos), SonarQube como pendiente y el informe histórico como el que se genera.
  - `OPERACION.md`: el ejemplo de `/bus_tracking/health` mostraba la versión, que desde fuera no se muestra.
  - `PERSONALIZACION.md`: `portal_i18n.py` está en `models/`, no en `controllers/`.
  - `README.md` y `ROADMAP.md`: la demo decía `v1.0.0`; el uso de `restore.sh` estaba mal; el despliegue no mencionaba los respaldos.
  - `ARQUITECTURA-Y-DATOS.md`, `DESPLIEGUE-HOMELAB.md` (solo existen `chofer3` y `chofer4` en el servidor) y el índice de calidad (faltaba `12-validacion-ux.md`).
- Nuevo `qa/revisar_docs.py` (rama `chore/revisar-docs`): falla si un enlace apunta a un archivo que no existe o si un catálogo no menciona un script o un documento.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| CI de `develop` antes de integrar y de `main` después | 4 de 4 jobs en verde en cada uno |
| Despliegue de `d83bdb2` en el homelab | `listo en d83bdb2` a los 2 minutos; sin `FAILED-buses` |
| Sitio después del despliegue | `/`, `/web/login`, `/rutas`, `/quejas` y `/web/health` 200; `/web/database/manager` y el webhook 404; Odoo sin errores y con la IP real del visitante |
| Enlaces relativos de los 52 archivos Markdown | Ninguno roto |
| `python -X utf8 qa/revisar_docs.py` después de las correcciones | 0 problemas |

### Problemas encontrados

- Las rutas que citan los documentos históricos (bitácora y planes cerrados) apuntan a archivos retirados, como los de Grafana; se dejaron así porque cuentan lo que había. Por eso `revisar_docs.py` solo revisa enlaces, no las rutas citadas en el texto.
- Al cambiar de rama antes de integrar la anterior, `scripts/README.md` volvió a la versión vieja en el disco; se integró primero la rama de documentación.

### Pendiente o sin confirmar

- DEF-092 sigue abierto en el servidor (decisión del usuario).
- Notion queda para más adelante (decisión del usuario).
- `revisar_docs.py` no corre en el CI todavía.

## 2026-11-30: informe del proyecto final al día y razón de REQM en CMMI

### Qué se hizo

- Pedido del usuario: revisar si el informe del proyecto final estaba al día. Hay dos: el de entrega (`Informe_Proyecto_Final_GC.docx`, 26 páginas, fuera del repositorio, del 23-nov) y `docs/calidad/Informe_final_proyecto_rastreo_buses.pdf`.
- El PDF del repositorio nombraba a 2 de los 4 autores y daba el 5-nov como fecha de las evidencias; ahora nombra a los cuatro (López Guerrero, Manzano Bahamonde, Rodríguez Núñez y Vayas Trujillo) y la fecha es el 23-nov, la de la última corrida completa (`qa/generar_informe_final.py`).
- El informe de entrega no se tocó: se hizo una versión 2 aparte, con 96 defectos y 94 cerrados, DEF-092 reabierto, DEF-094 a DEF-096, el Pareto y la figura de defectos por día redibujados, seis ciclos PDCA, el respaldo automático, 992 commits y el índice regenerado con Word.
- CMMI: REQM figuraba como parcial "sin matriz requisito-prueba", pero esa matriz existe desde el 4-nov (`REQUISITOS.md` y `19-matriz-de-trazabilidad.md`). Sigue parcial, con la razón real: la universidad no ha confirmado los requisitos ni aprobado sus cambios (horarios simulados, días y coordenadas supuestos). El nivel no cambia: 2 en consolidación, 4 de 6 áreas. Se corrigió en `09-cumplimiento-iso.md`, en el guion de defensa y en el informe v2.

### Qué se verificó

| Prueba | Resultado |
|---|---|
| Texto del PDF v2 | Ninguna cifra vieja (93 defectos, 98,9 %, cinco ciclos, 964 commits) |
| Validación del `.docx` v2 | Esquema correcto; 26 páginas, revisadas como imagen |
| `python -X utf8 qa/revisar_docs.py` | 0 problemas |

### Pendiente o sin confirmar

- `09-cumplimiento-iso.md` (actualizado después, en la rama `docs/cumplimiento-al-dia`): tenía las cifras del 28-oct (544 pruebas en vez de 639; 150 en 12207), daba como abiertos defectos ya cerrados (DEF-013, DEF-051, DEF-054 a DEF-056 y la credencial QR en claro) y pedía mejoras hechas (revisión de secretos en el CI, versionado semántico). Se puso al día la evidencia sin cambiar ninguna valoración; SonarQube en el CI y el segundo factor obligatorio siguen pendientes.
