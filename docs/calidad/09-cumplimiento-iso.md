# Cumplimiento de ISO/IEC 25010, ISO/IEC/IEEE 12207, CMMI e ISO/IEC/IEEE 29119-3

Cómo se cumple (o no) cada estándar, con la evidencia. Es una **autoevaluación del equipo**, no una auditoría ni una certificación. Niveles: **Cumple** (hay evidencia directa), **Parcial** (hay evidencia pero falta algo), **No evaluado** (no se midió) y **No aplica**; en CMMI, **No cumple** es que no hay evidencia. Las cifras son las de la ejecución completa del 23-nov-2026 (`04-resultados-y-metricas.md`); la revisión del homelab del 30-nov se refleja donde aplica.

## 1. ISO/IEC 25010: calidad del producto

Ocho características y sus subcaracterísticas.

| Característica | Subcaracterística | Nivel | Evidencia |
|---|---|---|---|
| Adecuación funcional | Completitud funcional | Cumple | Mapa, portal, quejas, push, turnos y app del chofer, **horarios y asignación, recorridos programados, reglas de incumplimiento, 12 indicadores, tablero en Odoo con reporte en PDF, multas y Fleet** (`docs/calidad/19-matriz-de-trazabilidad.md`); el kichwa está sin revisión de una persona hablante |
| | Corrección funcional | Parcial | 639 pruebas de Odoo, 197 de la app y 47 casos en vivo pasan; los 12 recorridos simulados dan lo esperado (12 de 12). Los 12 defectos de la segunda auditoría (17-nov, DEF-051 a DEF-062), entre ellos la pérdida de un SOS en cola, de posiciones al cerrar el turno y una falsa alerta tras cada turno, están cerrados (`docs/arquitectura/PLAN-AUDITORIA-2.md`). Falta una jornada real con tabletas |
| | Pertinencia funcional | Parcial | Recorridos automáticos y pasajero sin login, como pidió el cliente; sin validar con personas usuarias |
| Eficiencia de desempeño | Comportamiento temporal | Cumple | Media de 0,036 s en la auditoría; p95 de cada pantalla menor que 160 ms hasta 100 000 posiciones y 5 000 recorridos y de 704 ms con 1 000 000 y 50 000 (`17-rendimiento-por-volumen.md`); P7 (un bus, 20 hilos) está en el límite de 2 s |
| | Uso de recursos | No evaluado | No se midió CPU ni memoria |
| | Capacidad | Cumple | 35 a 40 req/s con 20 hilos en un proceso (se necesitan 10) y el volumen de 30 días (1 000 000 de posiciones) medido; falta probar varios procesos y la concurrencia de varios gestores |
| Compatibilidad | Coexistencia | Parcial | Convive con otros contenedores (`ODOO_PORT` resolvió el conflicto del puerto 8069) |
| | Interoperabilidad | Parcial | Traccar 6 por webhook y REST verificado con GPS simulado y con prueba de integración que compara las dos bases (`test_traccar_consistency.py`); Odoo Fleet integrado. Falta la prueba con un celular real y Traccar Client (guía lista) |
| Usabilidad | Reconocimiento de la adecuación | Parcial | Landing y portal con textos claros; sin prueba con personas |
| | Capacidad de aprendizaje | Parcial | `docs/guias/GUIA-CHOFER.md`; sin medir |
| | Operabilidad | Parcial | Panel de Odoo y mapa; portal revisado a 390 px |
| | Protección ante errores del usuario | Cumple | U1: 7 de 7 mensajes de rechazo claros, sin SQL ni trazas; el formulario conserva lo escrito |
| | Estética de la interfaz | Parcial | Diseño pulido el 28-oct; fotos provisionales |
| | Accesibilidad | Parcial | Tipografía legible, foco visible, `prefers-reduced-motion`; sin auditoría formal |
| Fiabilidad | Madurez | Cumple | 0 fallos en 639 pruebas de Odoo y 197 de la app; 1 000 de 1 000 peticiones de la auditoría correctas, sin respuestas 5xx |
| | Disponibilidad | No evaluado | Hay `/health` y healthchecks; no se midió en un servidor real |
| | Tolerancia a fallos | Parcial | Cron de respaldo del webhook; sobrevive a errores de Traccar (`test_cron_survives_traccar_errors`); falla ante datos mal formados |
| | Capacidad de recuperación | Cumple | Respaldo y restauración (en base paralela y completa) probados; en el homelab, respaldo diario con copia a un PC desde el 30-nov y restauración automática si falla un despliegue que ya migró la base |
| Seguridad | Confidencialidad | Parcial | Privacidad por diseño, contacto restringido y borrado a 90 días, límite de login de la tableta, choferes de portal sin acceso al panel, credencial QR legible sólo por administradores y token de la tableta sólo en el almacén seguro (auditoría del 2-nov). La contraseña que quedó en el historial se rotó y el historial se reescribió (DEF-013, cerrado), y gitleaks revisa cada integración en el CI. Lo que halló la auditoría del 17-nov está cerrado: XSS en el portal (DEF-051), panel de Traccar público (DEF-055), login del panel sin límite (DEF-056) y credencial QR en claro (se muestra una vez y solo se guarda su hash, versión 16.0.1.8.0). En contra: el segundo factor del panel es opcional (imponerlo exige correo saliente) y en el homelab dos choferes de demostración tienen su usuario como contraseña (DEF-092, abierto) |
| | Integridad | Parcial | Restricciones únicas (también nombre del bus), `@api.constrains` en quejas, paradas, color y posiciones; duplicados concurrentes sin error (DEF-019); posiciones de buses sin turno descartadas (DEF-017). Corregido en la segunda auditoría: la carrera que perdía un SOS en cola (DEF-052), las posiciones guardadas sin señal al cerrar el turno (DEF-058) y la purga en una instalación nueva (DEF-053) |
| | No repudio | No evaluado | |
| | Responsabilidad (accountability) | No evaluado | Odoo guarda autor y fecha de cada registro; no se evaluó como control |
| | Autenticidad | Parcial | Secreto del webhook en tiempo constante (por URL, obsoleto), login de Odoo, permisos comprobados en el método y no sólo en la vista (DEF-011), credencial QR separada de la sesión (DEF-015) y la app sólo acepta servidores https o confirma el cambio; el identificador del celular sigue siendo la única credencial del GPS |
| Mantenibilidad | Modularidad | Cumple | Un modelo y un controlador por responsabilidad |
| | Reusabilidad | Parcial | `RateLimiter`, `TtlCache` y `geo` compartidos entre portal y quejas |
| | Analizabilidad | Parcial | Bitácora y pruebas con nombres descriptivos; flake8 con todas las reglas en el CI y chequeo de traducciones; SonarQube con Quality Gate aprobado y 0 bugs (`16-sonarqube.md`); sin pylint-odoo |
| | Modificabilidad | Cumple | Umbrales, marca, mapa y retención se cambian en Ajustes; cobertura de 94,3 % en Python al 23-nov (78,4 % en todo el código según SonarQube) protege los cambios |
| | Capacidad de ser probado | Cumple | 639 + 197 pruebas, 47 casos en vivo y la auditoría; los límites en memoria exigen reiniciar para medir |
| Portabilidad | Adaptabilidad | Parcial | Configurable por Ajustes e idiomas por diccionario |
| | Instalabilidad | Parcial | `docker compose up` y `scripts/init-prod.sh`, repetidos desde cero; la base de producción vuelve a arrancar tras un `down` y `up -d` (DEF-054, cerrado); instalado en el homelab (Linux) detrás del túnel de Cloudflare, pero nunca con Let's Encrypt |
| | Capacidad de reemplazo | No evaluado | |

**Resumen:** de 31 subcaracterísticas, 19 parcial, 7 cumple, 5 no evaluado.

## 2. ISO/IEC/IEEE 12207: procesos del ciclo de vida del software

Los 30 procesos de la norma (2017), agrupados como en ella.

| Grupo | Proceso | Nivel | Evidencia |
|---|---|---|---|
| Acuerdo | Adquisición | No aplica | Proyecto propio; el cliente pide, no hay proveedor |
| | Suministro | Parcial | Se entrega a la UTA sin acuerdo formal escrito |
| Habilitación del proyecto | Gestión del modelo de ciclo de vida | Parcial | Fases en `docs/arquitectura/PLAN.md` |
| | Gestión de la infraestructura | Cumple | Docker Compose, proxy Caddy, scripts |
| | Gestión del portafolio | No aplica | Un solo proyecto |
| | Gestión de recursos humanos | Parcial | RACI propuesto en `01-politica-y-alcance.md` |
| | Gestión de la calidad | Parcial | Esta carpeta; sin auditor externo |
| | Gestión del conocimiento | Cumple | `docs/` y bitácora al día |
| Gestión técnica | Planificación del proyecto | Cumple | `docs/arquitectura/PLAN.md` |
| | Evaluación y control del proyecto | Cumple | Bitácora con pendientes y estados |
| | Gestión de decisiones | Cumple | Fase 0 y simplificación documentadas |
| | Gestión de riesgos | Parcial | Riesgos listados; sin plan formal de mitigación |
| | Gestión de la configuración | Cumple | Git con `main`, `develop` y ramas; Conventional Commits |
| | Gestión de la información | Cumple | Documentos versionados |
| | Medición | Cumple | `qa/metricas.py` y `04-resultados-y-metricas.md` |
| | Aseguramiento de la calidad | Parcial | Política y pruebas; sin evaluación independiente |
| Técnicos | Análisis del negocio o la misión | Parcial | Fase 0; sin estudio de uso de pasajeros |
| | Definición de necesidades de los interesados | Parcial | Respuestas del cliente; sin entrevistas a pasajeros ni choferes |
| | Definición de requisitos | Parcial | `docs/arquitectura/REQUISITOS.md`, con criterio de aceptación y prueba por requisito; sin aprobación de la universidad |
| | Definición de la arquitectura | Cumple | Esquema del README y decisiones del plan |
| | Definición del diseño | Cumple | `docs/diseno/DISENO.md`, modelos y vistas |
| | Análisis del sistema | Parcial | Volumen estimado de posiciones; capacidad medida solo en un proceso |
| | Implementación | Cumple | Módulo `bus_tracking` |
| | Integración | Cumple | Celular simulado, Traccar, webhook y Odoo probados de punta a punta |
| | Verificación | Cumple | 639 pruebas de Odoo, 197 de la tableta, 47 casos en vivo, auditoría de 1 000 peticiones y cobertura |
| | Transición | Parcial | Demostración desplegada en un homelab con despliegue continuo desde `main` (21-nov-2026); la jornada real con tabletas (fase 46) está pendiente |
| | Validación | Parcial | Sin celular real ni usuarios reales |
| | Operación | Parcial | `docs/guias/PRODUCCION.md` y `docs/guias/GUIA-CHOFER.md`; sin operación real |
| | Mantenimiento | Parcial | Actualización documentada; etiquetas semánticas (`v1.0.0`, `v1.0.1`) y versión del módulo con migraciones; sin un registro de cambios por versión |
| | Disposición | No aplica | |

**Resumen:** de 30 procesos, 3 no aplica, 14 parcial, 13 cumple.

## 3. CMMI para Desarrollo v1.3: áreas de proceso

Autoevaluación contra las 22 áreas de proceso. **No es una evaluación SCAMPI.**

| Nivel | Área de proceso | Valoración | Evidencia |
|---|---|---|---|
| 2 | REQM, gestión de requisitos | Parcial | Cada requisito tiene criterio de aceptación y prueba (`docs/arquitectura/REQUISITOS.md`, `19-matriz-de-trazabilidad.md`), pero la universidad no ha confirmado los requisitos ni aprobado sus cambios: horarios simulados, días y coordenadas supuestos (`docs/arquitectura/PLAN.md`) |
| 2 | PP, planificación del proyecto | Cumple | `docs/arquitectura/PLAN.md` por fases |
| 2 | PMC, seguimiento y control | Cumple | Bitácora con estado y pendientes |
| 2 | MA, medición y análisis | Cumple | `qa/metricas.py` y cuadro de mando |
| 2 | PPQA, aseguramiento de la calidad del proceso y del producto | Parcial | Política y pruebas; sin evaluación objetiva independiente |
| 2 | CM, gestión de la configuración | Cumple | Git flow y versionado de documentos |
| 2 | SAM, gestión de acuerdos con proveedores | No aplica | Odoo y Traccar son de código abierto, sin proveedor contratado |
| 3 | RD, desarrollo de requisitos | Parcial | Sin especificación formal |
| 3 | TS, solución técnica | Cumple | Diseño y arquitectura documentados |
| 3 | PI, integración del producto | Cumple | Integración Traccar, Odoo y proxy probada |
| 3 | VER, verificación | Cumple | Pruebas y cobertura |
| 3 | VAL, validación | Parcial | Sin usuarios reales |
| 3 | OPF, enfoque en el proceso de la organización | No cumple | |
| 3 | OPD, definición del proceso | Parcial | `CLAUDE.md` define el flujo Git; no hay proceso de calidad estándar |
| 3 | OT, formación | No cumple | |
| 3 | IPM, gestión integrada del proyecto | Parcial | |
| 3 | RSKM, gestión de riesgos | Parcial | Riesgos listados sin plan de mitigación |
| 3 | DAR, análisis de decisiones y resolución | Parcial | Decisiones registradas sin método formal |
| 4 | OPP, desempeño del proceso | Parcial | Corridas completas medidas el 28-oct y el 23-nov; sin serie histórica ni límites de control |
| 4 | QPM, gestión cuantitativa | No cumple | |
| 5 | OID, innovación y despliegue | No cumple | |
| 5 | CAR, análisis causal y resolución | Parcial | Pareto e Ishikawa de esta carpeta |

**Nivel resultante: 2 en consolidación.** De las seis áreas del nivel 2 que aplican, cuatro se cumplen (PP, PMC, MA, CM) y dos son parciales (REQM y PPQA). Para cerrar el nivel 2 hacen falta que la universidad confirme los requisitos y apruebe cada cambio, y una evaluación de calidad hecha por una persona distinta de quien desarrolla. El nivel 3 y superiores no se alcanzan: no hay proceso estándar de calidad ni gestión cuantitativa.

## 4. ISO/IEC/IEEE 29119-3: documentación de pruebas

| Documento de la norma | Dónde está |
|---|---|
| Plan de pruebas | `03-plan-y-casos-de-prueba.md`, secciones 1 y 2 |
| Especificación del diseño de pruebas | `03-plan-y-casos-de-prueba.md` |
| Especificación de casos de prueba | `03-plan-y-casos-de-prueba.md`, secciones 3 a 5 |
| Procedimiento de pruebas | `10-evidencias-y-reproduccion.md` |
| Requisitos de datos de prueba | `qa/common.py` (función `prepare`), `qa/auditoria.py` (semilla fija) |
| Requisitos del entorno de pruebas | `10-evidencias-y-reproduccion.md` |
| Registro de ejecución | `evidencias/suite.log`, `evidencias/odoo_test.log`, `evidencias/auditoria.log` |
| Informe de incidencias | `05-registro-de-defectos.md` |
| Informe de estado y cierre | `04-resultados-y-metricas.md` y `Informe_calidad_rastreo_buses.pdf` |

## 5. Qué hace falta para subir de nivel

1. Cerrar DEF-092 y hacer obligatorio el segundo factor del panel, que exige configurar el correo saliente (Confidencialidad).
2. Medir uso de CPU y memoria, y repetir la carga con varios procesos (Eficiencia).
3. Probar un celular y un Traccar reales y hacer pruebas de usabilidad con pasajeros (Validación, Usabilidad, Compatibilidad).
4. Sumar pylint-odoo al CI y correr SonarQube en cada integración; hoy se corrió a mano el 5-nov (Analizabilidad).
5. Pedir a la universidad que confirme los requisitos y apruebe cada cambio, y nombrar a una persona de QA independiente (REQM y PPQA de CMMI).
6. Plan de mitigación de riesgos (RSKM) y un registro de cambios por versión (Mantenimiento).
