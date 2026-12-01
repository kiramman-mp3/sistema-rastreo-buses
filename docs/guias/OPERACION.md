# Operación diaria

Lo que hay que hacer, y quién, para que el sistema funcione cuando hay buses y choferes reales. La instalación y las actualizaciones están en `docs/guias/PRODUCCION.md`; los datos personales, en `docs/diseno/PRIVACIDAD.md`.

Lo marcado como **propuesta** es un valor razonable para empezar: la universidad debe confirmarlo.

## 1. Qué versión corre

```bash
curl -s https://<DOMAIN>/bus_tracking/health
# {"status": "ok"}
```

`status` es `ok` (200) o `stale` (503, ningún bus ha reportado en el plazo de *Ajustes*). La versión del módulo solo aparece para el personal con sesión iniciada: abre la misma dirección en el navegador con la sesión de Odoo y verás, por ejemplo, `{"status": "ok", "version": "16.0.1.11.0"}`. Desde fuera no se muestra, para no decirle a nadie qué fallos conocidos tiene la versión instalada. Anótala en cada despliegue (sección 5). Con `-u bus_tracking` la versión sube sola si el módulo la cambió.

## 2. Quién vigila el SOS

Un SOS solo sirve si alguien lo ve. El sistema lo deja en la cola **Atención** del mapa del personal, avisa por notificación a los dispositivos suscritos y, cuando alguien lo marca como visto, la tableta del chofer muestra quién y a qué hora.

- **Responsable de turno** (propuesta): una persona nombrada por cada franja en que haya buses en ruta, con la cola de Atención abierta o las notificaciones activas en su celular.
- **Notificaciones**: cada responsable abre *Configuración > Notificaciones en este dispositivo* y las activa en su celular y en su PC. Mínimo dos dispositivos distintos, para que un celular sin batería no deje el SOS sin ver. En Windows, el aviso sale en el centro de notificaciones: *Configuración de Windows > Sistema > Notificaciones* debe tenerlas activas para Chrome o Edge, y *No molestar* apagado. Usa *Enviar una prueba* para comprobarlo.
- **Qué hacer**: abrir el SOS, **marcarlo como visto** (el chofer lo ve en su pantalla) y llamar al chofer. Si no contesta, llamar a la central y avisar a la autoridad que corresponda.
- **Tiempo de respuesta** (propuesta): visto en menos de 5 minutos. Revisa una vez al mes cuántos SOS hubo y cuánto tardaron (la ficha guarda hora de envío y de acuse).
- **Fuera de servicio**: si nadie vigila (noche, feriado), dilo a los choferes: el SOS queda guardado pero nadie lo atiende hasta que alguien entre.
- **Defectos abiertos** (auditoría del 17-nov, `docs/arquitectura/PLAN-AUDITORIA-2.md`): un SOS guardado sin señal puede perderse en la tableta (DEF-052) o al terminar el turno (DEF-059). Hasta la fase 41, pide a los choferes que confirmen todo SOS por radio o teléfono.

## 3. Monitoreo

**Disponibilidad.** Apunta un monitor externo (el que prefieras) a `https://<DOMAIN>/bus_tracking/health`:

- Cada 5 minutos, y que avise tras **2 fallos seguidos** (un 503 aislado puede ser un bus en un túnel).
- **Pausa el monitor fuera del horario de servicio.** Sin buses reportando, `health` responde 503 de noche y el monitor avisaría todas las noches. Alternativa: sube *Informar caída tras (minutos)* en Ajustes, o ponlo en 0 para desactivar el control.
- Avisa por correo o mensaje a más de una persona.

**Errores de las tabletas.** Una falla de la propia app llega al registro de Odoo (si hay señal) como una línea `Tablet error`, con chofer, bus, versión de la app, pantalla y mensaje:

```bash
docker compose --env-file .env.prod -f docker-compose.prod.yml logs --since 24h odoo | grep "Tablet error"
```

Revísalo cada día mientras la app sea nueva, y siempre que un chofer diga que "se cerró sola". Si el mismo error se repite en varios choferes, es un defecto de la app. En la tableta, *Estado del GPS* muestra la última falla de la app de los últimos 7 días.

**Lo que el monitor no ve.** Un bus que no envía no apaga `health` si otro sí envía; en el mapa del personal aparece como alerta de "sin señal". Sólo un bus con turno activo (o en modo demo) abre esa alerta; al terminar el turno se cierra sola.

## 4. Respaldos

- **Diario:** `scripts/backup.sh` por cron (ver `PRODUCCION.md`). Revisa `backups/backup.log` cada semana: una línea de error es un respaldo que no existe.
- **Copia fuera del servidor:** los respaldos viven en el mismo servidor; sin una copia externa, perder el servidor es perder todo. Programa la copia de `backups/` a otro lugar y comprueba cada mes que llegó.
- **Ensayo mensual de restauración** (hazlo y anótalo, un respaldo sin ensayo no se sabe si sirve):

  ```bash
  ./scripts/restore.sh backups/<fecha> --target-db buses_check
  ```

  Abre la base restaurada, mira que tenga buses y turnos recientes y bórrala. Anota la fecha y el resultado en la bitácora.

## 5. Versiones y reversión

Cada versión desplegada lleva una etiqueta de Git (`v<mayor>.<menor>`; `-preview` mientras no haya pasado una jornada real). Así se sabe qué corre y a qué volver.

**Publicar**

1. CI en verde en `develop` (incluye las pruebas de Odoo y el análisis de secretos).
2. `./scripts/backup.sh`.
3. Fusiona `develop` en `main` con `--no-ff` y etiqueta: `git tag -a v0.9-preview -m "..."` y `git push origin main --tags`.
4. Despliega siguiendo *Actualizar* de `PRODUCCION.md`.
5. Abre `/bus_tracking/health` con la sesión de Odoo iniciada: la `version` es la esperada (sin sesión sólo se ve el estado).
6. Anota en la bitácora la etiqueta, la fecha y quién lo hizo.

**Volver atrás.** Odoo no baja la versión de un módulo: si el despliegue ejecutó una migración, la reversión es **restaurar el respaldo del paso 2** y volver a la etiqueta anterior.

```bash
git checkout v<anterior>
./scripts/restore.sh backups/<fecha-antes-del-despliegue> --yes
docker compose --env-file .env.prod -f docker-compose.prod.yml build odoo
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d
```

Las posiciones que llegaron después del respaldo se pierden: decide con la universidad si compensa. Si el despliegue no migró nada, basta con volver a la etiqueta y reiniciar.

## 6. Secretos y claves

- Los secretos reales viven en `.env.prod` y `config/odoo.prod.conf` (no se versionan, tampoco se respaldan: guárdalos aparte).
- **Análisis de secretos en el CI** (`gitleaks`, `.gitleaks.toml`): lee el árbol y falla si encuentra una clave o contraseña escrita. Si falla: **cambia el secreto** (ver *Cambiar secretos* en `PRODUCCION.md`; borrarlo del historial no basta), quítalo del código y vuelve a probar.
- **La única clave permitida** es la de las teselas del mapa (CARTO): viaja en la dirección de cada tesela, así que cualquier navegador la ve; no es un secreto. Si la universidad tiene una clave propia, se pone en *Ajustes > Teselas del mapa*.
- Si un secreto salió en un repositorio público, hay que **rotarlo aunque se reescriba el historial**: la copia pública ya pudo haberse leído.

## 7. Mantenimiento

Una vez al mes (30 minutos):

| Qué | Cómo |
|---|---|
| Dependencias de la app | `cd apps/conductor-tablet && npm audit --omit=dev`, `npx expo-doctor` y `npx expo install --check`. Los avisos de `glob`, `minimatch` y `@expo/*` vienen de las herramientas de compilación de Expo y no viajan en la app; no se arreglan bajando Expo. |
| Imágenes de Docker | Fija y actualiza `ODOO_IMAGE`, `POSTGRES_IMAGE` y `TRACCAR_IMAGE` en `.env.prod`; prueba en desarrollo antes. |
| Versión de Odoo | El sistema usa Odoo 16 (y Python 3.9 de su imagen). Según el ciclo de soporte de Odoo, esa versión ya no recibe correcciones oficiales: confirma el estado actual y decide por escrito migrar o aceptar el riesgo. |
| Datos personales | Revisa los plazos de *Ajustes* contra `docs/diseno/PRIVACIDAD.md`. |
| Respaldo | Ensayo de restauración (sección 4). |

## 8. Reportes, flota y notificaciones en Odoo

- **Reportes > Tablero**: indicadores de transporte y de calidad del sistema, por línea y por día. **Descargar PDF** baja el reporte de operación del periodo y la línea que muestra el tablero.
- **Reportes > Descargar reporte**: el mismo PDF con otro periodo (hasta un año), otras líneas o sólo datos simulados. Compara cada indicador con el periodo anterior de igual duración.
- **Notificaciones**: alertas, incidencias y mensajes de pasajeros (antes se llamaba *Reportes*).
- **Flota**: tres columnas fijas. *En ruta* mientras el bus tiene un turno abierto en la tableta; *Estacionados (no en ruta)* el resto; *Dados de baja* si el vehículo está archivado o en el estado *Dado de baja* de Flota. Las columnas no se arrastran: siguen a los turnos. El formulario del vehículo no muestra la pestaña *Información fiscal* (impuestos, contrato, valor de compra y residual): la universidad no lleva esos datos en el sistema.
- **Llegada en el portal de pasajeros**: al tocar su parada, el pasajero ve «El bus está a 2 paradas de tu parada. Llega en unos 5 minutos aproximadamente.». Los minutos salen de los *Minutos planificados* de las paradas de la línea; si todas están en 0, se estiman con la distancia por el recorrido a 20 km/h. Para llenarlos sin escribirlos, en la línea hay dos botones, y cada uno pide confirmar antes de cambiar nada: **Minutos por distancia** (el recorrido a esa velocidad) y **Minutos por recorridos reales** (la media de lo que tardaron los buses en llegar a cada parada en los recorridos terminados que no son simulados; una parada sin datos toma el valor por distancia). Los dos dejan la primera parada en 0 y nunca bajan a lo largo de la línea. Esa velocidad se cambia con el parámetro del sistema `bus_tracking.eta_speed_kmh`. El mensaje ya no nombra el bus.
- **Multas** (*Buses > Multas*): un kanban con las columnas *Nueva*, *En revisión*, *Multada*, *Apelada* y *Descartada*. El sistema propone cada multa a partir de una alerta cerrada (exceso de velocidad sobre 70 km/h por al menos 30 s, desvío de más de 300 m por 3 minutos, parada de más de 20 minutos lejos de las paradas, parada omitida, salida con más de 10 minutos de retraso y recorrido incompleto). Al abrirla se ve **por qué** la propone, las **comprobaciones** (chofer identificado, sin incidentes, señal GPS suficiente) y la **evidencia**: mapa con la ruta, el corredor y el tramo de la infracción, y para la velocidad o la parada larga un gráfico de velocidad en el tiempo. Botones: *Iniciar revisión*, *Confirmar multa* (empieza el plazo del descargo del chofer), *Descartar* (pide un motivo), *Reabrir*, y con un descargo, *Aceptar el descargo* (la multa se anula) o *Rechazarlo* (queda multada y no se puede volver a apelar). Arrastrar una tarjeta sigue las mismas reglas. Si falla una comprobación, la multa nace en *Descartada* con el motivo *Descartada por el sistema*.
- **Multas > Tipos de multa** (gestores): umbral, duración mínima, gravedad, monto, reincidencia (días y factor) y días para el descargo de cada regla. Archivar un tipo deja de proponer esas multas.
- **Configuración > Simular recorridos > Escenarios de multas (7 recorridos)**: elige una línea y un chofer y crea en días pasados un recorrido por regla, más un exceso dentro de la tolerancia (no genera multa) y un recorrido sin GPS (la multa nace descartada por el sistema). Las multas aparecen al instante en el kanban, marcadas como *Simulada*. La línea necesita un tramo de varios minutos (con las paradas de ejemplo, L2, L3 o L4): en una línea de tramos cortos como L1 no cabe un desvío de 3 minutos, y el asistente lo avisa y nombra las líneas que sirven.
- **Reportes > Tablero > Multas**: multas propuestas, pendientes, monto multado, precisión del detector (multas confirmadas sobre las que decidió una persona) y descargos; gráficos por chofer, por tipo, por semana y de precisión por tipo, y el mapa de dónde ocurrieron. El PDF de operación incluye las multas por chofer y por tipo.
- Grafana se retiró el 17-nov-2026 (versión 16.0.1.9.0); los reportes de Odoo lo reemplazan. La app *Conversaciones* de Odoo está oculta: el sistema no la usa.

## 9. Pruebas en el equipo de desarrollo

La suite de Odoo se corre como el CI: con `docker run` y una base nueva, no con `docker compose run`. Con `compose run`, `TestHttp` falló de forma intermitente (`Session expired` tras `authenticate('admin')`, o el inicio sin redirección): 2 de 4 corridas sobre nuestra rama y 2 de 4 sobre `develop` sin ningún cambio nuestro. Con el comando del CI pasó 5 de 5.

Se probó qué diferencia lo causa, con el comando del CI y una sola variable cada vez: `--proxy-mode` (6 de 6 pasan) y montar el volumen de datos compartido con el Odoo de desarrollo (6 de 6 pasan). **Ninguna de las dos es la causa.** Quedan sin probar el resto del `odoo.conf` del compose y el montaje de `addons` con escritura. Mientras no se sepa, el veredicto de las pruebas es el del CI, y una falla aislada de `TestHttp` en `compose run` se repite con el comando del CI antes de darla por real. Comando exacto en `.github/workflows/ci.yml`, trabajo `odoo-tests`.
