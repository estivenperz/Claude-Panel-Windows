mod backend;
mod host;

#[cxx::bridge]
mod qt_setup {
    unsafe extern "C++" {
        include!("alpha_buffer.h");
        fn enable_quick_alpha_buffer();
    }
}

use cxx_qt_lib::{QGuiApplication, QQmlApplicationEngine, QString, QUrl};

fn main() {
    let paths = host::resolve_paths();
    host::log(&paths, "INFO", "Claude Panel host starting");

    // Must run before the first QQuickWindow is constructed by the QML engine.
    qt_setup::enable_quick_alpha_buffer();
    host::log(&paths, "INFO", "Qt Quick default alpha buffer enabled");

    let mut app = QGuiApplication::new();
    let Some(mut app) = app.as_mut() else {
        host::log(&paths, "ERROR", "Could not create QGuiApplication");
        return;
    };

    app.as_mut().set_application_name(&QString::from("ClaudePanel"));
    app.as_mut().set_application_display_name(&QString::from("Claude Panel"));

    let mut engine = QQmlApplicationEngine::new();
    if let Some(mut engine) = engine.as_mut() {
        engine.as_mut().load(&QUrl::from(
            "qrc:/qt/qml/com/claude/panel/prototype/qml/main.qml",
        ));
    } else {
        host::log(&paths, "ERROR", "Could not create QQmlApplicationEngine");
        return;
    }

    host::log(&paths, "INFO", "QML engine initialized; entering Qt event loop");
    let exit_code = app.as_mut().exec();
    host::log(
        &paths,
        "INFO",
        &format!("Qt event loop finished with exit code {exit_code}"),
    );
}
