# Arquitectura técnica — Claude Panel para Windows

## Objetivo

Portar Claude Panel a una aplicación de escritorio nativa de Windows, conservando en lo posible la experiencia visual y funcional del proyecto original. Esta fase no incluye todavía el sistema multiagente.

## Plataforma de referencia inicial

- Windows x64.
- Compatibilidad objetivo: Windows 10 versión 1809 o posterior y Windows 11.
- Qt 6.12.
- MSVC 2022.
- Rust stable para target `x86_64-pc-windows-msvc`.

Qt 6.12 documenta soporte para Windows 10 1809+ y Windows 11 x64 con MSVC 2022. Qt 6.12 será la última versión de Qt con soporte para Windows 10; esta limitación debe tenerse en cuenta si el proyecto actualiza Qt en el futuro.

## Capas

### 1. Interfaz

- Qt Quick/QML para las vistas, animaciones, componentes y shaders.
- Reutilizar componentes QML del original cuando no dependan de APIs de Quickshell o Wayland.
- Crear un host Qt Quick independiente que cargue el QML.
- No mantener imports de Quickshell en los componentes Windows.

### 2. Backend

- Rust para estado, configuración, procesos, eventos, sistema de archivos y lógica de aplicación.
- CXX-Qt para exponer objetos Qt/QObject, propiedades, señales e invocables al QML.
- Tokio para operaciones asíncronas cuando sea necesario.
- Serde para configuración y mensajes JSON.
- notify para observación de archivos, si las pruebas confirman que cubre los eventos requeridos.

### 3. Integración con Windows

- Qt Quick fullscreen transparente para el overlay. Toda la superficie conserva la captura de entrada; las zonas visualmente transparentes no son click-through. La ventana no fuerza Always on Top.
- ConPTY para la terminal integrada; requiere Windows 10 1809 o posterior.
- Rutas de configuración y datos derivadas de las carpetas conocidas de Windows, no de XDG.
- Procesos iniciados directamente desde Rust, sin Bash como dependencia.

## Sistema de compilación

Para el prototipo inicial se eligió Cargo-only + CXX-Qt, porque la guía oficial de CXX-Qt lo recomienda como el camino más sencillo para empezar. CMake queda como opción para la fase de integración si el proyecto necesita un host C++ o una composición de build más compleja.

CXX-Qt documenta integración con Cargo y CMake. Para el prototipo Cargo-only se requieren Rust, compilador C/C++ y Qt; CMake 3.24+ será necesario solo si adoptamos la integración CMake. Su guía de integración para MSVC advierte que los runtimes deben ser consistentes: usar el runtime Release (/MD) también para las configuraciones de depuración y mapear los componentes Qt a sus DLL Release cuando corresponda. Esta regla debe implementarse en la configuración de build y verificarse en el prototipo.

## Distribución

- Usar `windeployqt` para recopilar bibliotecas Qt, plugins y módulos QML.
- Comprobar las dependencias nativas adicionales que `windeployqt` no detecta.
- El empaquetado/instalador queda para una fase posterior.

## Riesgos y validaciones pendientes

1. Confirmar instalación local de Qt 6.12 MSVC 2022 y toolchain Rust.
2. Compilar un QObject Rust con CXX-Qt en Windows.
3. Cargar un QML mínimo desde el ejecutable.
4. Verificar resolución de imports QML y despliegue con `windeployqt`.
5. Confirmar el comportamiento real de la ventana estándar y del overlay transparente en Windows.
6. Elegir e integrar una capa visual de terminal sobre ConPTY; ConPTY proporciona el pseudoterminal, no el widget visual.
7. Verificar los paths reales de Claude Code en Windows antes de implementar migración de sesiones/configuración.

## Referencias técnicas

- Qt for Windows: https://doc.qt.io/qt-6/windows.html
- Qt for Windows deployment: https://doc.qt.io/qt-6/windows-deployment.html
- CXX-Qt getting started: https://kdab.github.io/cxx-qt/book/getting-started/index.html
- CXX-Qt CMake integration: https://kdab.github.io/cxx-qt/book/getting-started/5-cmake-integration.html
- CXX-Qt build systems: https://kdab.github.io/cxx-qt/book/concepts/build_systems.html
- Microsoft ConPTY: https://learn.microsoft.com/en-us/windows/console/createpseudoconsole

## Estado

Esta arquitectura es una base documentada. El prototipo mínimo Rust + CXX-Qt + Qt Quick/QML ya fue compilado y ejecutado manualmente en Windows. La primera capa del host (identidad Qt, rutas por usuario, logging y controlador Rust/QML) está compilada y validada manualmente en Windows. La ventana sin bordes ya fue validada visualmente. Se retiraron Always on Top y la selección manual de monitores para mantener el comportamiento estándar de Windows; estos últimos cambios están pendientes de recompilación y prueba. El overlay fullscreen transparente que captura entrada en toda su superficie y el port de la interfaz original siguen pendientes.
