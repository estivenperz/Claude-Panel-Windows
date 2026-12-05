# Windows prototype — Rust + Qt Quick

This folder contains the first native Windows host slice for the Claude Panel port. It does not yet include the original panel UI, overlay behavior, terminal, or multi-agent features.

## Implemented in this slice

- Native Qt Quick window hosted by Rust.
- QML module registration through CXX-Qt.
- Rust-backed `PanelController` QObject exposed to QML.
- Rust/QML counter actions (`increment` and `reset_counter`).
- Windows application identity set to `ClaudePanel` / `Claude Panel`.
- Per-user application data directory resolved from `%LOCALAPPDATA%\\ClaudePanel`, with a `%USERPROFILE%` fallback.
- File and stderr logging for startup, event-loop entry, and shutdown.
- QML display of the resolved data and log paths.

## Target toolchain

- Windows 10 version 1809 or later, or Windows 11.
- x64 / `x86_64-pc-windows-msvc`.
- Visual Studio 2022 Build Tools with the Desktop development with C++ workload.
- Rust stable via rustup.
- Qt 6.12 for MSVC 2022 64-bit, including Qt Quick and Qt Quick Controls.
- Cargo-only build; CMake is not required for this prototype.

## Build

Open an **x64 Native Tools Command Prompt for VS 2022**, enter this folder from the repository root, and configure Qt:

```cmd
cd windows-prototype
set QMAKE=C:\Qt\6.12.1\msvc2022_64\bin\qmake.exe
set PATH=C:\Qt\6.12.1\msvc2022_64\bin;%PATH%

qmake --version
cargo run
```

Adjust the Qt path if it differs on your machine.

## Expected result

A window titled **Claude Panel — Windows host** appears. It displays the application data and log paths. The counter buttons exercise the Rust controller. **Exit application** closes the Qt event loop.

The log is written to:

`%LOCALAPPDATA%\\ClaudePanel\\claude-panel.log`

If `LOCALAPPDATA` is unavailable, the host falls back to `%USERPROFILE%\\ClaudePanel`, then the system temporary directory.

## Validation status

The original minimal proof of concept was manually built and tested on Windows. This host slice is newly committed and still requires a fresh Windows build and manual verification. Do not treat the host changes as validated until those checks pass.
