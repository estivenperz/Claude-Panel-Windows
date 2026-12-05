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

Open a **Developer PowerShell for VS 2022**, enter this folder from the repository root, and configure the Qt environment. Adjust the Qt path to the actual installation:

```powershell
cd .\\windows-prototype
$env:QMAKE = "C:\Qt\6.12.0\msvc2022_64\bin\qmake.exe"
$env:PATH = "C:\Qt\6.12.0\msvc2022_64\bin;$env:PATH"

qmake --version
rustup target add x86_64-pc-windows-msvc
cargo run
```

If Qt was installed in a different directory, replace the path above. The Qt kit must match the MSVC toolchain and architecture.

## Expected result

A window titled **Claude Panel — Windows prototype** appears. Its button calls a method implemented in Rust; the counter displayed in QML increments.

## Status

Scaffold created from the CXX-Qt 0.10 getting-started API. Not yet compiled or executed. The first build must be verified on Windows before this scaffold is considered validated.

## References

- https://kdab.github.io/cxx-qt/book/getting-started/index.html
- https://kdab.github.io/cxx-qt/book/getting-started/4-cargo-executable.html
- https://doc.qt.io/qt-6/windows.html
