# Sistema de Aseguramiento de la Calidad (QA)

Entorno automatizado para pruebas unitarias, de integración, auditoría estática, accesibilidad visual, métricas de complejidad y generación determinista de informes de calidad.

---

## Módulos y Herramientas

| Script / Módulo | Propósito | Salida principal |
|---|---|---|
| [`qa_suite.py`](qa_suite.py) | Suite en vivo: 47 casos de integración contra el servidor `qa-odoo` (base `buses_qa`). | `docs/calidad/evidencias/suite.json` |
| [`common.py`](common.py) | Funciones compartidas por la suite, la auditoría y las métricas: conexión HTTP y XML-RPC, datos de prueba y consultas SQL. | — |
| [`ejecutar_todo.py`](ejecutar_todo.py) | Orquestador general del ciclo completo de verificación. | Ejecuta suite, auditoría, métricas y docs. |
| [`ejecutar_todo.sh`](ejecutar_todo.sh) | Envoltura Bash para entornos CI/CD y servidores Linux. | Retorno con código de salida 0/1. |
| [`auditoria.py`](auditoria.py) | 1 000 peticiones aleatorias sobre 15 áreas del módulo, con semilla fija; cada una con el resultado esperado decidido antes de enviarla. | `docs/calidad/evidencias/auditoria.json` |
| [`metricas.py`](metricas.py) | Análisis cuantitativo de complejidad, líneas de código y cobertura. | `docs/calidad/evidencias/metricas.json` |
| [`accesibilidad.py`](accesibilidad.py) | Auditoría de accesibilidad WCAG 2.1 sobre el portal con `axe-core`. | Reporte de violaciones de accesibilidad. |
| [`contraste.py`](contraste.py) | Medición de contraste de tokens de color según estándar WCAG AAA (7:1). | Verificación de legibilidad en cabina y web. |
| [`capturas_ui.py`](capturas_ui.py) | Capturas automatizadas del portal web y panel con Playwright. | `docs/calidad/evidencias/ux/` |
| [`capturas_movil.py`](capturas_movil.py) | Capturas del layout móvil y tablet en diferentes orientaciones. | `docs/calidad/evidencias/ux/` |
| [`capturas_tablet.py`](capturas_tablet.py) | Capturas de la pantalla de cabina en modo diurno y nocturno. | `docs/calidad/evidencias/ux/` |
| [`capturas_android.py`](capturas_android.py) | Capturas de la app del chofer en un emulador Android (LDPlayer o cualquier dispositivo `adb`), recorriendo el flujo real contra `mock_driver_api.py`. | Capturas del emulador |
| [`tablet_dispositivos.py`](tablet_dispositivos.py) | La app del chofer (versión web) en 16 tamaños y orientaciones: iPhone 16, Pixel Fold exterior, interior y pantalla dividida, tabletas, teléfonos pequeños. Avisa de lo que falte, quede cortado o fuera de alcance. | Informe en consola y capturas en `qa/salida/tablet/`. |
| [`tablet_errores_humanos.py`](tablet_errores_humanos.py) | Errores humanos en la app del chofer: doble toque, clave mala, SOS sin querer, alertas, pérdida de señal. 34 comprobaciones. | PASS/FAIL por comprobación. |
| [`tablet_datos_prueba.py`](tablet_datos_prueba.py) | Prepara y limpia en el Odoo de desarrollo lo que necesitan las dos pruebas anteriores (alertas abiertas, dirección GPS de prueba). | Se pasa a `odoo shell`. |
| [`datos_calidad.py`](datos_calidad.py) | Registro de defectos (DEF-001 a DEF-096), problemas de la construcción e Ishikawa. Es la fuente: para registrar un defecto se agrega aquí y se corre `generar_docs.py`. | Fuente del registro de defectos, el Pareto y el Ishikawa. |
| [`generar_docs.py`](generar_docs.py) | Regenera los documentos 03, 04, 05 y 07 de `docs/calidad/` y gráficos PNG. | Documentación y figuras en `docs/calidad/`. |
| [`graficos.py`](graficos.py) | Figuras de los informes, dibujadas con matplotlib desde las evidencias. | `docs/calidad/figuras/` |
| [`informe_lib.py`](informe_lib.py) | Diseño compartido de los PDF (ReportLab): encabezado UTA, estilos, tablas y figuras. | — |
| [`generar_informe.py`](generar_informe.py) | Compilador del PDF de la evaluación del 28-oct-2026 (histórico; ya no reproducible con las evidencias nuevas). | `docs/calidad/Informe_calidad_rastreo_buses.pdf` |
| [`generar_informe_final.py`](generar_informe_final.py) | Informe final del proyecto con ReportLab: pruebas, indicadores, SonarQube, rendimiento y defectos, desde las evidencias actuales. | `docs/calidad/Informe_final_proyecto_rastreo_buses.pdf` |
| [`rendimiento_volumen.py`](rendimiento_volumen.py) | Mide cada pantalla con 1 000 a 1 000 000 de posiciones y hasta 50 000 recorridos (p50 y p95). | `docs/calidad/evidencias/rendimiento*.json` |
| [`rendimiento_volumen.sql`](rendimiento_volumen.sql) | Carga los datos de volumen para el script anterior. **Vacía** las posiciones, recorridos y alertas: solo en una base desechable. | — |
| [`mock_driver_api.py`](mock_driver_api.py) | Servidor mock de Odoo para pruebas de interfaz de la app del chofer. | Emula endpoints `/driver/*`. |
| [`traducciones.py`](traducciones.py) | Verifica que no existan cadenas sin traducir en el archivo `i18n/es.po`. | Validación de internacionalización. |
| [`revisar_docs.py`](revisar_docs.py) | Revisa que la documentación siga al repositorio: enlaces a archivos que no existen y scripts o documentos que faltan en `scripts/README.md`, `qa/README.md`, `docs/README.md` y `docs/calidad/README.md`. | `python -X utf8 qa/revisar_docs.py` (0 problemas) |
| [`xss_tooltips.js`](xss_tooltips.js) | Comprueba que el nombre de una parada con HTML se muestre como texto en el mapa público (DEF-051). Corre en el CI. | `node qa/xss_tooltips.js` |

---

## Cómo ejecutar la suite de calidad

### 1. Ejecución completa determinista
Para correr todas las pruebas y regenerar gráficos y documentos de calidad:
```bash
python -X utf8 qa/ejecutar_todo.py
```

### 2. Generar únicamente documentación y figuras
Si se agregaron defectos o métricas a `qa/datos_calidad.py`:
```bash
python -X utf8 qa/generar_docs.py
```

### 3. Compilar el informe en PDF
```bash
python -X utf8 qa/generar_informe_final.py
```
Escribe [`../docs/calidad/Informe_final_proyecto_rastreo_buses.pdf`](../docs/calidad/Informe_final_proyecto_rastreo_buses.pdf). Necesita `reportlab` y `matplotlib`. `qa/generar_informe.py` es el del informe del 28-oct-2026, que se conserva tal cual y ya no se puede reproducir con las evidencias actuales.
