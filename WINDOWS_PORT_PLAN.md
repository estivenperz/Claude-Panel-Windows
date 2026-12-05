# Plan de port nativo — Claude Panel para Windows

## Objetivo de esta fase

Reproducir primero el Claude Panel original en una aplicación Windows x64 nativa, sin WSL. La expansión multiagente queda fuera de alcance hasta alcanzar paridad funcional suficiente con el panel original.

Repositorio de origen: https://github.com/lukpednoi/Claude-Panel  
Repositorio de trabajo: https://github.com/estivenperz/Claude-Panel-Windows  
Rama: `windows-port`

## Hallazgos de la auditoría

### Componentes QML candidatos a reutilización

Estos archivos usan principalmente Qt Quick estándar y no muestran imports directos de Quickshell:

- `ClaudeExperience.qml`
- `ClaudeStudioView.qml`
- `ClaudeLoginView.qml`
- `ClaudeLogo.qml`
- `ClawdMascot.qml`
- `LaunchBullet.qml`
- `LoginLinkBar.qml`
- `StudioRightRail.qml`
- `StudioCommandsPane.qml`
- `StudioFilesPane.qml`
- `StudioFunctionsPane.qml`
- `StudioModelEffortAccordion.qml`
- `StudioSessionsPane.qml`
- `StudioCenterEditor.qml`
- `WelcomeBackdrop.qml`
- `WelcomeHero.qml`

La reutilización no se considera aprobada hasta compilar cada módulo en el host Windows y verificar visualmente sus estados, animaciones, fuentes, shaders y recursos.

### Componentes que necesitan adaptación

| Componente original | Dependencia / problema | Sustitución prevista |
|---|---|---|
| `qml/shell.qml` | `ShellRoot`, `Quickshell.screens`, `Quickshell.env`, `IpcHandler` | Entrada Qt propia, controlador Rust y servicio de monitores |
| `ClaudeWelcomeOverlay.qml` | `PanelWindow`, `WlrLayershell`, foco y máscara de entrada Wayland | Ventana Qt Quick fullscreen con fondo transparente y captura de entrada en toda su superficie; las zonas transparentes no permiten interacción con el escritorio |
| `ClaudeStore.qml` | `FileView`, `Process`, XDG, rutas POSIX, Bash y Python | Backend Rust para configuración, archivos, procesos, eventos y sesiones |
| `ClaudeTerminalView.qml` / `ClaudeTerminal.qml` | QMLTermWidget y Bash | ConPTY más una capa visual de terminal compatible con Qt |
| `ClaudeUpdater.qml` | Bash, curl, Python, git, notify-send y XDG | Servicio de actualización Windows y notificaciones nativas |
| `PanelSfx.qml` | `pw-play` y rutas Linux | Qt Multimedia o API de audio Windows |
| `scripts/launch.sh` | Launcher Bash | Ciclo de vida y lanzamiento de procesos desde Rust |
| `scripts/bridge.py` | Directorio runtime y rutas de sesiones Linux | Adaptación Windows del runtime; conservar el contrato JSON de eventos cuando sea posible |

## Arquitectura objetivo

1. **Host Rust + Qt:** crea la aplicación, registra objetos CXX-Qt, carga módulos QML, administra el cierre y centraliza el logging.
2. **Controlador de panel:** expone a QML las operaciones open, close, toggle y el estado de visibilidad.
3. **Servicio de ventanas:** encapsula geometría, activación y comportamiento overlay. Windows gestiona la colocación normal en pantallas; la integración Win32 se mantiene fuera de los componentes visuales.
4. **Servicios de datos:** configuración y preferencias en rutas Windows conocidas; lectura de estado y eventos; observación de archivos; lanzamiento y supervisión de procesos.
5. **Interfaz QML:** reutiliza primero los componentes visuales estándar y recibe estado/acciones mediante propiedades, señales e invocables del backend.
6. **Terminal:** proceso Claude Code mediante ConPTY; la elección del componente visual se hará con una prueba técnica separada.
7. **Distribución:** despliegue Qt/QML y dependencias nativas con una instalación limpia de Windows.

## Orden de implementación

### Hito 3 — Host de aplicación

- Separar el entry point del prototipo de la futura aplicación.
- Añadir logging visible en consola y archivo.
- Centralizar carga QML y errores de inicialización.
- Definir configuración y rutas de usuario Windows.
- Crear el controlador Rust de open/close/toggle.
- Mantener una ventana de prueba sencilla hasta validar el ciclo de vida.

### Hito 4 — Ventana y monitores

Estado: primera prueba de ventana nativa publicada; validación manual pendiente.

- [x] Crear ventana Qt sin bordes.
- [x] Validar visualmente en Windows que la ventana aparece sin marco.
- [x] Retirar Always on Top y el selector de monitores; usar comportamiento estándar de ventana Windows.
- [ ] Recompilar y validar que otras ventanas pueden quedar por encima del panel.
- [x] Definir overlay fullscreen transparente que captura entrada en toda su superficie; las zonas transparentes son solo visuales y bloquean el escritorio.
- [ ] Validar foco, activación, transparencia, cambios de resolución y desconexión de monitores.
- [ ] Validar foco, activación, transparencia, cambios de resolución y desconexión de monitores.

### Hito 5 — Integración de la UI

- Portar por grupos los componentes QML estándar.
- Mantener el diseño original y reemplazar solo las APIs de plataforma.
- Comparar estados visuales y corregir diferencias.

### Hito 6 — Estado, sesiones y hooks

- Definir rutas Windows para preferencias, runtime y caché.
- Portar el contrato de eventos `events.jsonl` y `status.json`.
- Conectar las vistas Studio al backend.
- Validar descubrimiento y reanudación de sesiones Claude Code.

### Hito 7 — Terminal

- Crear una prueba independiente de ConPTY.
- Validar entrada/salida, resize, Ctrl+C, colores, Unicode, scrollback y cierre.
- Seleccionar e integrar la capa visual Qt tras medir el resultado.

### Hito 8 — Funciones auxiliares y paridad

- Actualizador, notificaciones, audio, atajos y preferencias.
- Pruebas funcionales y visuales de extremo a extremo.

### Hito 9 — Empaquetado

- Despliegue con `windeployqt`.
- Instalación limpia y ejecución sin Qt instalado globalmente.
- Instalador y documentación de uso.

## Reglas de trabajo

- Todo cambio del port se hace en `windows-port`; `main` permanece intacta.
- No eliminar funcionalidades originales sin una alternativa implementada y probada.
- No declarar una fase completada sin evidencia de compilación y prueba en Windows.
- Mantener AGPL-3.0 y avisos de copyright del proyecto original.
- El prototipo mínimo existente se conserva como referencia hasta que el host nuevo lo sustituya con pruebas equivalentes.
