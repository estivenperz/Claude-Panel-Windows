# Registro de avances — Claude Panel para Windows

> Registro acumulativo del port nativo de Claude Panel. Actualizar este archivo al cerrar cada hito técnico.

## Estado actual

- **Repositorio:** `estivenperz/Claude-Panel-Windows`
- **Rama de trabajo:** `windows-port`
- **Proyecto de origen:** `lukpednoi/Claude-Panel`
- **Objetivo de la primera fase:** réplica funcional y visual del Claude Panel original en Windows; la expansión a múltiples agentes queda para una fase posterior.
- **Arquitectura elegida:** Rust + Qt 6/QML.
- **Plataforma:** aplicación nativa Windows 10/11, sin WSL.
- **Estado de implementación:** prototipo mínimo compilado y ejecutado en Windows; comunicación Rust ↔ QML verificada manualmente.
- **Última actualización:** 2026-12-04.

## Decisiones confirmadas

1. Usar Rust para el backend y Qt 6/QML para la interfaz.
2. Reutilizar progresivamente la UI QML original, sustituyendo dependencias exclusivas de Quickshell.
3. Mantener `main` intacta; todo el trabajo del port se realiza en `windows-port`.
4. No hacer una migración masiva antes de validar un prototipo mínimo.
5. No eliminar funcionalidades originales sin implementar y probar una alternativa.
6. Mantener la licencia AGPL-3.0 y los avisos de copyright existentes.

## Auditoría técnica del proyecto original

La inspección previa identificó estos componentes y dependencias:

| Componente | Situación para Windows |
|---|---|
| `qml/shell.qml` | La UI puede orientar la migración, pero `ShellRoot`, `Quickshell.screens`, `IpcHandler` y `Quickshell.env` requieren un host Qt propio. |
| `qml/ClaudeStore.qml` | Contiene lógica de estado reutilizable, pero depende de rutas Linux, `Process`, `FileView`, Bash y herramientas Linux. |
| `qml/ClaudeWelcomeOverlay.qml` | Usa `Quickshell.Wayland` y Layer Shell; reemplazar con ventana Qt/Win32. |
| `qml/ClaudeTerminalView.qml` | Usa QMLTermWidget y Bash; requiere una solución de terminal Windows. |
| `qml/ClaudeUpdater.qml` | Depende de Bash, curl, Python, git, notify-send y rutas XDG; rediseñar para Windows. |
| `qml/PanelSfx.qml` | Usa `pw-play`; sustituir por una solución Qt/Windows. |
| `qml/StudioCenterEditor.qml` | El terminal integrado asume Bash; adaptar a ConPTY y shell de Windows. |
| `scripts/launch.sh` | Launcher Linux; reemplazar por el ciclo de vida de la aplicación Windows. |
| `scripts/bridge.py` | Parte de su lógica podría conservarse inicialmente, pero sus rutas y mecanismos de runtime son Linux. |

## Próximos hitos

- [x] **Hito 1 — Validación técnica:** Qt 6, CXX-Qt, Rust y toolchain MSVC comprobados mediante compilación y ejecución local.
- [x] **Hito 2 — Prototipo mínimo:** ventana Qt Quick/QML abierta; botón QML invoca backend Rust y contador incrementa correctamente.
- [ ] **Hito 3 — Host de aplicación:** definir ciclo de vida, carga QML, configuración y logging.
- [ ] **Hito 4 — Port de ventanas:** comportamiento del panel, overlay, topmost y detección de monitores.
- [ ] **Hito 5 — Datos y sesiones:** migrar almacenamiento, rutas, eventos y estado de Claude.
- [ ] **Hito 6 — Terminal:** integrar ConPTY y validar interacción con Claude Code.
- [ ] **Hito 7 — Paridad funcional/visual:** migrar el resto de funciones y ejecutar pruebas comparativas.
- [ ] **Hito 8 — Empaquetado:** generar instalador y validar instalación limpia en Windows.

## Historial

### 2026-12-04 — Prototipo mínimo preparado

- Revisada la guía oficial de CXX-Qt para la ruta Cargo-only y su ejemplo de QObject Rust consumido desde QML.
- Se ajustó la decisión de build: el spike usa Cargo-only para reducir complejidad; CMake queda reservado para cuando sea necesario.
- Creado `windows-prototype/` con Cargo.toml, build.rs, backend Rust, entrada de aplicación Qt y una vista QML mínima.
- La vista de prueba muestra una ventana y un contador cuyo valor se incrementa llamando a un método Rust desde QML.
- Añadido `windows-prototype/README.md` con requisitos y comandos para compilar en Developer PowerShell.
- Añadido `ARCHITECTURE.md` con capas, plataforma objetivo, riesgos y referencias técnicas.
- **Estado:** scaffold de código creado en GitHub; todavía no se ha compilado ni ejecutado. No marcar como prototipo validado hasta obtener salida real de compilación y comprobar la ventana.

- Revisados los archivos del scaffold publicados en la rama y ajustada la guía para ejecutar desde `windows-prototype/`.
- La compilación sigue pendiente porque no se dispone de una sesión de ejecución Windows conectada a este trabajo; no se ha simulado ni declarado una prueba exitosa.


### 2026-12-04 — Hitos 1 y 2: prototipo mínimo validado en Windows

- Instalado Qt 6.12.1 MSVC 2022 x64, Visual Studio 2022 con herramientas C++ y Rust stable en Windows.
- Corregidos dos errores de compilación Rust en `windows-prototype/src/main.rs` (uso de `engine` y binding mutable).
- `cargo run` completó correctamente: `Finished dev profile` y lanzó `target\\debug\\claude-panel-windows-prototype.exe`.
- Confirmada manualmente la apertura de la ventana `Claude Panel — Windows prototype`.
- Confirmada manualmente la comunicación QML → Rust: al pulsar `Call Rust backend`, el contador incrementa correctamente.
- **Resultado:** prototipo mínimo validado en ejecución nativa Windows, sin WSL. Esto valida el camino técnico Rust + Qt Quick/QML, no la migración funcional/visual del panel original.
- **Pendiente:** comprobar el cierre limpio de la aplicación y comenzar el host de aplicación / port de la interfaz original.

### 2026-12-04 — Hito 1: validación documental de arquitectura

- Revisada la documentación oficial de Qt 6.12: Windows 10 1809+ y Windows 11 x64 con MSVC 2022 están soportados.
- Confirmado que Qt 6.12 será la última versión con soporte de Windows 10.
- Revisada la documentación de CXX-Qt: el proyecto se prueba en Windows x64 y ofrece integración con Cargo o CMake.
- Identificada una precaución de ABI/runtime en MSVC: mantener consistente el runtime Release (/MD) entre Rust y Qt, incluso en builds de depuración, siguiendo la guía de CXX-Qt.
- Confirmado que ConPTY requiere Windows 10 1809 o posterior.
- Documentada la arquitectura propuesta en `ARCHITECTURE.md`.
- **Resultado:** validación documental favorable; no equivale a compilación o ejecución real.
- **Pendiente:** validar el prototipo mínimo en el equipo Windows del usuario.

### 2026-12-04 — Inicio del registro y selección de arquitectura

- Confirmada la opción A: Rust + Qt 6/QML.
- Confirmado el objetivo de aplicación nativa Windows, sin WSL.
- Confirmado que la primera fase busca replicar Claude Panel; multiagente se pospone.
- Registrada la auditoría de dependencias Linux/Quickshell como línea base.
- No se han realizado cambios de código ni se ha validado todavía el prototipo.
