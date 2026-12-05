# Registro de avances — Claude Panel para Windows

> Registro acumulativo del port nativo de Claude Panel. Actualizar este archivo al cerrar cada hito técnico.

## Estado actual

- **Repositorio:** `estivenperz/Claude-Panel-Windows`
- **Rama de trabajo:** `windows-port`
- **Proyecto de origen:** `lukpednoi/Claude-Panel`
- **Objetivo de la primera fase:** réplica funcional y visual del Claude Panel original en Windows; la expansión a múltiples agentes queda para una fase posterior.
- **Arquitectura elegida:** Rust + Qt 6/QML.
- **Plataforma:** aplicación nativa Windows 10/11, sin WSL.
- **Estado de implementación:** host nativo Windows compilado y ejecutado; rutas, logging y comunicación Rust ↔ QML verificadas manualmente. Primera ventana sin bordes validada visualmente; ajustes de ventana estándar publicados, pendientes de nueva prueba.
- **Última actualización:** 2026-12-05.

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
- [x] **Hito 3 — Host de aplicación:** compilación y ejecución verificadas en Windows; identidad de aplicación, rutas por usuario, logging, propiedades QML y acciones del controlador comprobadas manualmente.
- [ ] **Hito 4 — Port de ventanas:** ventana sin bordes validada visualmente; se retiraron Always on Top y el selector de monitores por decisión de producto. Los últimos ajustes están publicados y pendientes de recompilación. El overlay fullscreen transparente se ha redefinido para capturar entrada en toda su superficie; pendiente validación en Windows.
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


### 2026-12-05 — Auditoría ampliada del código original y plan de port

- Inspeccionado el README y el árbol real de `qml/`, `scripts/` y `assets/` del repositorio original `lukpednoi/Claude-Panel`.
- Confirmado que la mayoría de las vistas visuales usan Qt Quick estándar: `ClaudeExperience.qml`, `ClaudeStudioView.qml`, `ClaudeLoginView.qml`, las vistas de panes Studio, `ClawdMascot.qml`, `WelcomeBackdrop.qml` y `WelcomeHero.qml`. Son candidatas a reutilización, sujetas a pruebas de imports, shaders, fuentes y comportamiento.
- Confirmado que `shell.qml` depende de `ShellRoot`, `Quickshell.screens`, `Quickshell.env`, `IpcHandler` y `Loader`; se necesita un host propio y un controlador de aplicación.
- Confirmado que `ClaudeWelcomeOverlay.qml` depende de `PanelWindow` y `Quickshell.Wayland/WlrLayershell`; el overlay requiere implementación específica de Qt/Win32, no una sustitución textual.
- `ClaudeStore.qml` mezcla estado de UI con `FileView`, `Process`, rutas XDG/Linux y llamadas a Bash/Python. Se separará la lógica visual del acceso al sistema y se expondrá mediante backend Rust.
- `ClaudeTerminalView.qml` depende de `QMLTermWidget` y Bash. La terminal Windows requiere ConPTY y una capa visual compatible; ConPTY por sí solo no proporciona el widget.
- `ClaudeUpdater.qml` y `PanelSfx.qml` tienen dependencias de shell Linux, curl/Python, notify-send y pw-play; quedan para fases posteriores con APIs Windows/Qt.
- `scripts/bridge.py` conserva un esquema de eventos JSON reutilizable, pero su directorio runtime predeterminado y el descubrimiento de sesiones/rutas deben adaptarse y probarse en Windows.
- Creado `WINDOWS_PORT_PLAN.md` con el mapa de reutilización, sustituciones y orden de implementación.
- **Resultado:** auditoría estática ampliada; todavía no se ha portado ni ejecutado ningún componente visual original. El prototipo mínimo sigue siendo el único código probado en Windows.



### 2026-12-05 — Hito 3: host nativo Windows validado

- Sincronizada la rama local con los 13 commits pendientes de `origin/windows-port`.
- Corregida la declaración del tipo `QString` en el puente CXX-Qt.
- Corregidos los nombres expuestos a QML: propiedades `appStatus`, `dataDir`, `logFile` y método `resetCounter`.
- En el equipo Windows, `cargo run` compiló y ejecutó correctamente el host. La consola confirmó el inicio, la inicialización del motor QML y el cierre limpio del event loop (código 0), sin errores QML.
- Confirmación manual del usuario: la ventana muestra las rutas de datos y registro; el contador incrementa y Reset lo devuelve a cero.
- **Resultado:** Hito 3 completado. Se valida el host de aplicación y el puente Rust ↔ QML; todavía no se ha portado la interfaz original.
- **Siguiente paso:** iniciar el Hito 4 con un inventario de la ventana/panel original y definir la estrategia Windows para ventana flotante, topmost, overlay y monitores antes de portar vistas.

### 2026-12-05 — Inicio del Hito 4: ventana nativa Windows

- Reemplazada la ventana de diagnóstico básica por una primera ventana de panel Qt sin bordes, con `WindowStaysOnTopHint` y estilo `Tool`.
- Añadida selección entre las pantallas expuestas por `Qt.application.screens`; la ventana se centra en el monitor elegido y muestra su nombre y resolución.
- Añadido control para volver a centrar la ventana en el monitor actual.
- Conservados los datos del host, el registro y los controles de prueba Rust ↔ QML para no perder las verificaciones anteriores.
- **Estado:** implementación publicada en `windows-port`; pendiente de `cargo run` y validación visual/funcional del usuario en Windows. No se marca el hito como completado.
- **Límite conocido:** esta primera ventana no implementa todavía la capa fullscreen transparente ni el hit-testing selectivo del overlay original. Se resolverá con una capa Win32 separada, después de validar la ventana base.

### 2026-12-05 — Primera implementación del host Windows

- Añadido `windows-prototype/src/host.rs` para resolver el directorio de datos por usuario (`%LOCALAPPDATA%\\ClaudePanel`, con fallback) y registrar eventos en `claude-panel.log` además de stderr.
- Sustituido el objeto de prueba `PanelBackend` por `PanelController`, con propiedades de estado, rutas de datos y log, y acciones Rust para incrementar/restablecer el contador.
- El host establece el nombre de aplicación Qt (`ClaudePanel` / `Claude Panel`), registra inicio, entrada al event loop y salida, y devuelve el código de salida del loop.
- Actualizada la ventana QML para mostrar las rutas, comprobar el controlador Rust y cerrar mediante `Qt.quit()`.
- Actualizado el README con comandos CMD y ruta de log esperada.
- **Estado:** cambios publicados en `windows-port`; no se dispone de ejecución Windows desde esta sesión. La compilación, carga QML, creación del log y cierre limpio siguen pendientes de validación en el equipo Windows. No se marca el Hito 3 como completado.


### 2026-12-05 — Ajuste de comportamiento de ventana para Windows

- Confirmación visual del usuario: la ventana aparece sin bordes y el host funciona.
- Decisión de producto: no mantener la ventana siempre encima de otras aplicaciones.
- Decisión de producto: no mostrar un selector de monitores; Windows gestionará la pantalla de apertura de la ventana.
- Actualizado `main.qml`: retirado `Qt.WindowStaysOnTopHint`, retirado `Qt.Tool`, eliminado el selector y la información de monitor; se conserva el centrado inicial en la pantalla principal.
- Se conserva la ventana sin bordes, el botón Exit y las pruebas del controlador Rust ↔ QML.
- **Commit:** `6cf7b44a12c0faaba6adc9c7e710c4716c22ee44`.
- **Pendiente:** ejecutar de nuevo `cargo run` y confirmar que la ventana se comporta como una ventana normal, sin quedarse encima de otras aplicaciones. El Hito 4 sigue abierto.


### 2026-12-05 — Primer experimento de overlay transparente

- Añadida en `windows-prototype/qml/main.qml` una segunda ventana Qt independiente, fullscreen, transparente y con `Qt.WindowTransparentForInput`.
- La ventana de panel existente se mantiene separada e interactiva; el overlay no dibuja contenido ni debe consumir eventos de ratón/teclado.
- El experimento busca validar el paso de entrada a través de una superficie fullscreen antes de implementar hit-testing selectivo Win32.
- **Commit:** `51f51bab0d8ee83574477f0b5e5d0be0ee4998c8`.
- **Estado:** implementación publicada; pendiente compilar y probar en Windows. No se declara todavía validado el click-through ni la interacción de la tarjeta.
- **Limitación:** esta primera capa deja pasar todos los eventos. La siguiente iteración deberá permitir capturar únicamente la región de la tarjeta/icono, reproduciendo el comportamiento del `mask` del overlay original.


### 2026-12-05 — Corrección del modelo de interacción del overlay

- Aclaración de producto: las zonas transparentes son transparentes únicamente en lo visual; no deben permitir interacción con el escritorio.
- Se elimina la ventana secundaria `WindowTransparentForInput`, que era contraria al comportamiento solicitado.
- La ventana raíz pasa a ocupar toda la pantalla, con fondo transparente y captura normal de entrada en toda su superficie.
- La tarjeta visible se conserva como un rectángulo independiente centrado dentro de la superficie fullscreen.
- Se actualizan el plan y la arquitectura para descartar click-through y regiones de entrada selectivas.
- **Commit QML:** `d00ec1d1e7dd775455a0cd79e242db7b20265f9b`.
- **Estado:** cambios publicados en `windows-port`; falta recompilar y verificar en Windows que la tarjeta se ve igual y que las zonas transparentes bloquean la interacción con el escritorio.
