# Centro de Documentación: Buses UTA

Portal central de documentación técnica, operativa, de diseño y de aseguramiento de calidad del **Sistema de Rastreo de Buses en Tiempo Real** (Odoo 16 + Traccar + App Móvil Expo).

Esta documentación también está publicada, organizada por secciones, en [Notion](https://youthful-postage-ee8.notion.site/Sistema-de-rastreo-de-buses-UTA-documentaci-n-420c4ab8616d81bbb7e7d230d5a783db). Esa copia se generó el 21-nov-2026 desde esta carpeta; la fuente de verdad es este repositorio.

---

## Estructura de la Documentación

```
docs/
├── README.md                      # Este portal de documentación y mapa de navegación
│
├── arquitectura/                  # Planes maestros, especificaciones y diseño técnico
│   ├── ROADMAP.md                 # Vista única de lo hecho y lo pendiente, con hitos de versión
│   ├── PLAN.md                    # Plan maestro del sistema (fases 0 a 15: backend, mapa y portal)
│   ├── PLAN-APP-CHOFER.md         # Plan de implementación de la app móvil (fases 16 a 22, 25 e iOS)
│   ├── PLAN-UX.md                 # Plan de rediseño de experiencia de usuario y cabina
│   ├── PLAN-UI-MOVIL.md           # Plan de adaptabilidad responsiva y ergonomía móvil
│   ├── PLAN-AUDITORIA.md          # Primera auditoría integral (2-nov) y su remediación, cerrada
│   ├── PLAN-AUDITORIA-2.md        # Segunda auditoría integral (17-nov) y plan de las fases 38 a 47
│   ├── PLAN-RUBRICA.md            # Plan para cubrir la rúbrica del proyecto final (fases R1 a R12) y su estado final
│   ├── PLAN-MULTAS.md             # Control de multas de demostración (fases M1 a M6): reglas, evidencia, kanban y descargo
│   ├── PLAN-MULTAS-REALES.md      # Multas como reales y cierre previo a main: retiro del modo demostración
│   ├── REQUISITOS.md              # Análisis del problema y requisitos funcionales y no funcionales con criterio de aceptación
│   ├── ARQUITECTURA-Y-DATOS.md    # Arquitectura, flujo de un dato y modelo de datos
│   └── FLEET.md                   # Integración con Odoo Fleet: decisión, reglas y migración
│
├── guias/                         # Manuales operativos y guías de puesta en marcha
│   ├── GUIA-CHOFER.md             # Manual de usuario para choferes en tableta o teléfono (Android/iOS)
│   ├── OPERACION.md               # Guía diaria de operación y despacho en consola de Odoo
│   ├── PRODUCCION.md              # Guía de despliegue en un servidor con IP pública (Azure VM), Caddy HTTPS y backups
│   ├── DESPLIEGUE-HOMELAB.md      # Despliegue vigente: homelab, túnel de Cloudflare y despliegue continuo desde main
│   ├── GLOSARIO-KICHWA.md         # Términos en kichwa usados en la interfaz (borrador sin revisión)
│   ├── DEMO-TRACCAR-CLIENT.md     # Demostración con un celular y Traccar Client, evidencias y la comparación entre Azure y Cloudflare (decisión original)
│   └── PERSONALIZACION.md         # Parámetros institucionales UTA, mapa en Ambato y límites
│
├── diseno/                        # Identidad visual, tokens y marco normativo
│   ├── DISENO.md                  # Sistema de diseño, tokens de color, contrastes AAA y tipografía
│   └── PRIVACIDAD.md              # Política de protección de datos personales y retención (LOPDP)
│
├── calidad/                       # Sistema de Aseguramiento de la Calidad (SQA)
│   ├── README.md                  # Índice y política de mantenimiento del área de calidad
│   ├── 01-politica-y-alcance.md   # Política de calidad, objetivos y alcance del sistema
│   ├── 02-estandares-y-reglas.md  # Estándares de codificación, convenciones y buenas prácticas
│   ├── 03-plan-y-casos-de-prueba.md # Plan maestro de pruebas y matriz de casos de verificación
│   ├── 04-resultados-y-metricas.md # Resultados de ejecución, cobertura y métricas de complejidad
│   ├── 05-registro-de-defectos.md # Defectos DEF-001 a DEF-096 con causa raíz y estado (2 abiertos)
│   ├── 06-lluvia-de-ideas.md      # Lluvia de ideas estructurada y matriz de priorización
│   ├── 07-pareto.md               # Diagramas y análisis de Pareto (80/20) para defectos y fallos
│   ├── 08-ishikawa.md             # Diagramas de causa y efecto (espina de pescado)
│   ├── 09-cumplimiento-iso.md     # Evaluación de cumplimiento ISO/IEC 25010 y CMMI Nivel 2/3
│   ├── 10-evidencias-y-reproduccion.md # Instrucciones para reproducir pruebas y verificar evidencias
│   ├── 11-elementos-acs.md        # Administración de la Configuración del Software (SCM/ACS)
│   ├── 12-validacion-ux.md        # Protocolo de evaluación heurística y usabilidad con usuarios
│   ├── 13-recorridos-de-prueba.md # 12 recorridos simulados y la comparación entre lo esperado y lo detectado
│   ├── 14-metricas-de-transporte.md # Los 12 indicadores con fórmula, fuente, umbrales, SQL y resultado (generado del código)
│   ├── 16-sonarqube.md            # Análisis estático con SonarQube: antes y después, interpretación y evidencia
│   ├── 17-rendimiento-por-volumen.md # Tiempos de cada pantalla hasta 1 000 000 de posiciones
│   ├── 18-mejora-continua-pdca.md # Ishikawa, Pareto y seis ciclos PDCA (la etapa de la rúbrica, la revisión de seguridad del 23-nov y la del homelab del 30-nov)
│   ├── 19-matriz-de-trazabilidad.md # Cada actividad, entregable y criterio con su evidencia
│   ├── Informe_final_proyecto_rastreo_buses.pdf # Informe final del proyecto con las evidencias actuales
│   ├── Informe_calidad_rastreo_buses.pdf # Informe de la evaluación del 28-oct-2026 (histórico)
│   ├── evidencias/                # Registros crudos en JSON y logs de pruebas y auditorías
│   └── figuras/                   # Gráficos de cobertura, Pareto e Ishikawa generados
│
└── academico/                     # Registro de sesiones de trabajo y material de titulación
    ├── BITACORA.md                # Bitácora cronológica exhaustiva de desarrollo e incidencias
    └── GUION_DEFENSA.md           # Estructura temática y guion para sustentación del proyecto
```

---

## Rutas de Lectura por Rol

Para optimizar la consulta según el perfil del lector, se recomiendan los siguientes itinerarios de lectura:

Para saber en qué punto está el proyecto, empieza por [`arquitectura/ROADMAP.md`](arquitectura/ROADMAP.md).

### 1. Desarrollador Backend (Odoo / Traccar / Infraestructura)
1. [`arquitectura/PLAN.md`](arquitectura/PLAN.md): Arquitectura base, modelos relacionales y crons.
2. [`arquitectura/PLAN-APP-CHOFER.md`](arquitectura/PLAN-APP-CHOFER.md): API REST y autenticación de choferes.
3. [`guias/PRODUCCION.md`](guias/PRODUCCION.md): Configuración de contenedores Docker, proxy Caddy y pooler PostgreSQL.
4. [`calidad/02-estandares-y-reglas.md`](calidad/02-estandares-y-reglas.md): Estándares de código PEP 8, Linters y SQL Seguro.

### 2. Desarrollador Móvil (Expo / React Native / TypeScript)
1. [`arquitectura/PLAN-APP-CHOFER.md`](arquitectura/PLAN-APP-CHOFER.md): Requisitos de geolocalización, sincronización y cola local.
2. [`arquitectura/PLAN-UI-MOVIL.md`](arquitectura/PLAN-UI-MOVIL.md): Layouts adaptables a diferentes pantallas y factores de forma.
3. [`diseno/DISENO.md`](diseno/DISENO.md): Tokens de color, espaciados y temas claro/oscuro.
4. [`guias/GUIA-CHOFER.md`](guias/GUIA-CHOFER.md): Casos de uso de los conductores en cabina.

### 3. Operador de Transporte y Chofer
1. [`guias/GUIA-CHOFER.md`](guias/GUIA-CHOFER.md): Guía rápida ilustrada para iniciar turnos, escaneo QR y emergencias SOS.
2. [`guias/OPERACION.md`](guias/OPERACION.md): Procedimiento de monitoreo, atención de incidentes y control de despachos.
3. [`diseno/PRIVACIDAD.md`](diseno/PRIVACIDAD.md): Alcance del rastreo y derechos sobre la privacidad de la ubicación.

### 4. Administrador de Sistemas / DevOps
1. [`guias/PRODUCCION.md`](guias/PRODUCCION.md): Puesta en marcha en un servidor con IP pública, certificados Let's Encrypt y crons de respaldo.
2. [`guias/DESPLIEGUE-HOMELAB.md`](guias/DESPLIEGUE-HOMELAB.md): Cómo corre hoy la demostración: túnel de Cloudflare, despliegue continuo desde `main`, respaldos y datos de demostración.
3. [`guias/PERSONALIZACION.md`](guias/PERSONALIZACION.md): Configuración de dominios, teselas de mapa y parámetros institucionales.
4. [`../scripts/README.md`](../scripts/README.md): Catálogo de scripts de mantenimiento, restauración y semillas.

### 5. Auditor de Calidad / Evaluador Académico
1. [`academico/GUION_DEFENSA.md`](academico/GUION_DEFENSA.md): Guion resumen de la solución, justificación y valor técnico.
2. [`calidad/01-politica-y-alcance.md`](calidad/01-politica-y-alcance.md) y [`calidad/09-cumplimiento-iso.md`](calidad/09-cumplimiento-iso.md): Cumplimiento de estándares de calidad de software.
3. [`calidad/05-registro-de-defectos.md`](calidad/05-registro-de-defectos.md): Trazabilidad de defectos encontrados y solucionados.
4. [`academico/BITACORA.md`](academico/BITACORA.md): Registro histórico de evolución del proyecto día a día.

---

## Matriz de Áreas y Documentos

| Área | Documento | Propósito Principal | Audiencia Clave |
|---|---|---|---|
| **Arquitectura** | [`ROADMAP.md`](arquitectura/ROADMAP.md) | Lo hecho, lo pendiente y los hitos de versión | Todo el equipo |
| **Arquitectura** | [`PLAN.md`](arquitectura/PLAN.md) | Plan maestro de fases 0 a 15 | Desarrolladores, Arquitectos |
| **Arquitectura** | [`PLAN-APP-CHOFER.md`](arquitectura/PLAN-APP-CHOFER.md) | Diseño de la app del conductor | Desarrolladores móviles |
| **Arquitectura** | [`PLAN-MULTAS.md`](arquitectura/PLAN-MULTAS.md) | Reglas, detector y revisión de las multas | Desarrolladores y oficina de transporte |
| **Arquitectura** | [`PLAN-MULTAS-REALES.md`](arquitectura/PLAN-MULTAS-REALES.md) | Plan para tratar las multas como reales y cerrar hacia `main` | Desarrolladores |
| **Arquitectura** | [`PLAN-UX.md`](arquitectura/PLAN-UX.md) | Decisiones de interacción y flujo | Diseñadores, Frontend |
| **Arquitectura** | [`PLAN-RUBRICA.md`](arquitectura/PLAN-RUBRICA.md) | Plan de implementación para cubrir la rúbrica del proyecto final | Equipo, docente |
| **Arquitectura** | [`PLAN-UI-MOVIL.md`](arquitectura/PLAN-UI-MOVIL.md) | Accesibilidad y ergonomía táctil | Desarrolladores móviles |
| **Arquitectura** | [`PLAN-AUDITORIA.md`](arquitectura/PLAN-AUDITORIA.md) | Primera auditoría y su remediación (cerrada) | Líderes técnicos, Seguridad |
| **Arquitectura** | [`PLAN-AUDITORIA-2.md`](arquitectura/PLAN-AUDITORIA-2.md) | Segunda auditoría y plan de las fases 38 a 47 | Líderes técnicos, Seguridad, DevOps |
| **Guías** | [`GUIA-CHOFER.md`](guias/GUIA-CHOFER.md) | Manual operativo de cabina | Choferes de autobús |
| **Guías** | [`OPERACION.md`](guias/OPERACION.md) | Gestión de tráfico y alertas | Supervisores de flota |
| **Guías** | [`PRODUCCION.md`](guias/PRODUCCION.md) | Manual de administración de servidores | Administradores de sistemas |
| **Guías** | [`DESPLIEGUE-HOMELAB.md`](guias/DESPLIEGUE-HOMELAB.md) | Despliegue vigente y despliegue continuo | Administradores de sistemas |
| **Guías** | [`PERSONALIZACION.md`](guias/PERSONALIZACION.md) | Parámetros específicos de la UTA | Administradores de Odoo |
| **Guías** | [`DEMO-TRACCAR-CLIENT.md`](guias/DEMO-TRACCAR-CLIENT.md) | Demostración con celular y Traccar Client | Equipo del proyecto, defensa |
| **Diseño** | [`DISENO.md`](diseno/DISENO.md) | Tokens, colores y componentes UI | Diseñadores, Frontend |
| **Diseño** | [`PRIVACIDAD.md`](diseno/PRIVACIDAD.md) | Tratamiento de datos y retención | Oficial de privacidad, Jurídico |
| **Calidad** | [`calidad/`](calidad/) | Carpeta completa de calidad ISO 25010 | Auditores, QA Engineers |
| **Académico** | [`BITACORA.md`](academico/BITACORA.md) | Bitácora de trabajo de ingeniería | Docentes, Evaluadores, Equipo |
| **Académico** | [`GUION_DEFENSA.md`](academico/GUION_DEFENSA.md) | Guion para tribunal de grado | Estudiantes, Evaluadores |

---

## Cómo se mantiene esta documentación

La fuente de verdad es este repositorio. La copia de [Notion](https://youthful-postage-ee8.notion.site/Sistema-de-rastreo-de-buses-UTA-documentaci-n-420c4ab8616d81bbb7e7d230d5a783db) es una foto del 21-nov-2026: no se actualiza sola, así que cuando se vuelva a publicar hay que decir de qué fecha es.

### Reglas generales

- Todo en español; los nombres técnicos, comandos y rutas van en `código`. Las fechas, como `30-nov-2026`.
- Las cifras (pruebas, defectos, cobertura, versiones, tamaños) salen del código, de git o de `docs/calidad/evidencias/`: no se escriben de memoria. Si algo no se pudo comprobar, se dice.
- Los secretos nunca entran al repositorio. Lo que vive solo en el servidor (Caddyfile del homelab, `deploy.sh`, `backup.sh`, cron) se describe en [`guias/DESPLIEGUE-HOMELAB.md`](guias/DESPLIEGUE-HOMELAB.md), con la copia `*.bak-<fecha>` que se deja antes de cambiarlo.
- Los cambios de documentación van en una rama `docs/*`, con commits `docs:` (Conventional Commits, en inglés), y entran a `develop` con `git merge --no-ff`, como el resto del trabajo (ver `CLAUDE.md` en la raíz). Si el mismo cambio toca código o scripts, ese commit va aparte, en su rama `feature/*`, `fix/*` o `chore/*`.

### Documentos generados (no se editan a mano)

| Documento | Se genera con | A partir de |
|---|---|---|
| `calidad/03`, `04`, `05` y `07` y `calidad/figuras/` | `python -X utf8 qa/generar_docs.py` | `qa/datos_calidad.py` (defectos, problemas, Ishikawa) y `calidad/evidencias/` |
| `calidad/14-metricas-de-transporte.md` | `scripts/doc_metricas.py` | El código de los indicadores |
| `calidad/Informe_final_proyecto_rastreo_buses.pdf` | `python -X utf8 qa/generar_informe_final.py` (necesita `reportlab` y `matplotlib`) | Lo mismo, más el texto de `qa/generar_informe_final.py` |
| `calidad/evidencias/` | `sh qa/ejecutar_todo.sh` (o `qa/ejecutar_todo.py`) | Una corrida completa de las pruebas, la suite en vivo y la auditoría |
| `calidad/Informe_calidad_rastreo_buses.pdf` | — | Foto del 28-oct-2026; no se regenera |

Para registrar un defecto se agrega su tupla al final de `DEFECTOS` en `qa/datos_calidad.py` (ID, fecha, cómo apareció, fallo, archivos, causa raíz, categoría, estado y prueba que lo protege) y se vuelven a correr los generadores. Un defecto de operación (algo que se arregla en el servidor o con un script) se cierra cuando se comprueba **en el servidor y desde fuera**, no cuando se corrige el script (ciclo 6 de [`calidad/18-mejora-continua-pdca.md`](calidad/18-mejora-continua-pdca.md)).

### Qué se actualiza según el cambio

| Cambio | Documentos |
|---|---|
| Cualquier sesión de trabajo | Una entrada en [`academico/BITACORA.md`](academico/BITACORA.md) con fecha y título, y las secciones *Qué se hizo*, *Qué se verificó* (tabla de prueba y resultado), *Problemas encontrados* y *Pendiente o sin confirmar* |
| Una etapa o revisión terminada | Fila en *Lo hecho* de [`arquitectura/ROADMAP.md`](arquitectura/ROADMAP.md), su línea de cifras, *Pendientes que no son código* y la fecha de actualización |
| Defectos nuevos o un cambio de estado | `qa/datos_calidad.py` y los generadores; si salen de una revisión, un ciclo en `calidad/18-mejora-continua-pdca.md` (Planificar, Hacer, Verificar, Actuar y tabla de antes y después) |
| Algo cambia en el servidor del homelab | `guias/DESPLIEGUE-HOMELAB.md` (incluye la fecha en que se tomaron los datos y *Lo que no está resuelto*) |
| Un script nuevo | `scripts/README.md` y, si cambia la estructura, el árbol del `README.md` de la raíz |
| Un endpoint, una migración o una regla de negocio | Las tablas del `README.md` de la raíz y el documento técnico del área |
| Una versión nueva (etiqueta) | El aviso de la demo y el roadmap del `README.md` de la raíz, la línea de estado y la fila de la etapa en `arquitectura/ROADMAP.md`, y la bitácora |
| La retención de datos o de respaldos | `diseno/PRIVACIDAD.md` y `BACKUP_DAYS` en `addons/bus_tracking/models/privacy_text.py`, que es lo que promete la página pública |

### Revisión antes de integrar

```bash
python -X utf8 qa/revisar_docs.py   # enlaces rotos y catálogos incompletos (scripts/, qa/, docs/)
```

El script no puede revisar lo que se escribe a mano: cifras, fechas, versiones y descripciones de lo que hace cada pieza. Eso se compara con el código, con git y con el servidor, en especial al publicar una versión: el aviso de la demo del `README.md` de la raíz, la línea de estado del ROADMAP y una entrada en la bitácora.

### Cifras repetidas a mano

El total de defectos, cuántos están abiertos, el número de ciclos PDCA y el de pruebas se repiten fuera de los documentos generados. Al cambiarlos hay que revisar: el `README.md` de la raíz (sección de calidad y roadmap), la línea de `05-registro-de-defectos.md` en este índice, `calidad/README.md` (índice y estado resumido), `academico/GUION_DEFENSA.md` (preguntas, sección de defectos y cifras finales), `calidad/19-matriz-de-trazabilidad.md`, `arquitectura/ROADMAP.md` y el texto de `qa/generar_informe_final.py`. Para encontrar las que quedaron viejas:

```bash
grep -rn "93 defectos\|92 cerrados\|cinco ciclos" README.md docs --include=*.md   # con las cifras anteriores
```
