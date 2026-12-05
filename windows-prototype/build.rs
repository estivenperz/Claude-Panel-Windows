use cxx_qt_build::{CxxQtBuilder, QmlModule};

fn main() {
    CxxQtBuilder::new_qml_module(
        QmlModule::new("com.claude.panel.prototype").qml_file("qml/main.qml"),
    )
    .files(["src/backend.rs"])
    .build();
}
