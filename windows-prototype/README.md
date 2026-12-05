# Windows prototype — Rust + Qt Quick

This is an isolated proof of concept. It does not modify or replace the original Linux/Quickshell application.

## What it validates

- A native Qt Quick window.
- QML module registration through CXX-Qt.
- A Rust-backed QObject exposed to QML.
- A QML button invoking a Rust method and updating a property.

## Target toolchain

- Windows 10 version 1809 or later, or Windows 11.
- x64 / `x86_64-pc-windows-msvc`.
- Visual Studio 2022 Build Tools with the Desktop development with C++ workload.
- Rust stable via rustup.
- Qt 6.12 for MSVC 2022 64-bit, including Qt Quick and Qt Quick Controls.
- CMake 3.24+ is not required for this Cargo-only prototype.
- Qt's `qmake.exe` must be discoverable through `PATH` or `QMAKE`.

## Build

Open an **x64 Native Tools Command Prompt for VS 2022** (or a CMD with the MSVC x64 environment loaded), enter this folder from the repository root, and configure the Qt environment. Adjust the Qt path to the actual installation:

```cmd
cd windows-prototype
set QMAKE=C:\Qt\6.12.1\msvc2022_64\bin\qmake.exe
set PATH=C:\Qt\6.12.1\msvc2022_64\bin;%PATH%

qmake --version
rustup target add x86_64-pc-windows-msvc
cargo run
```

If Qt was installed in a different directory, replace the path above. The Qt kit must match the MSVC toolchain and architecture.

## Expected result

A window titled **Claude Panel — Windows prototype** appears. Its button calls a method implemented in Rust; the counter displayed in QML increments.

## Status

Validated manually on Windows: Cargo build completed, the Qt Quick window opened, and the QML button successfully invoked the Rust backend and incremented the counter. This validates only the minimal proof of concept, not the original panel port.

## References

- https://kdab.github.io/cxx-qt/book/getting-started/index.html
- https://kdab.github.io/cxx-qt/book/getting-started/4-cargo-executable.html
- https://doc.qt.io/qt-6/windows.html
