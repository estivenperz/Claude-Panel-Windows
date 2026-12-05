use cxx_qt_build::{CxxQtBuilder, QmlModule};
use std::path::PathBuf;

fn main() {
    println!("cargo:rerun-if-changed=include/alpha_buffer.h");
    println!("cargo:rerun-if-changed=src/alpha_buffer.cpp");

    // Resolve Qt's module headers from the same QMAKE installation used by
    // the cxx-qt build. QQuickWindow lives in QtQuick, not QtGui/QtQml.
    let qmake = std::env::var("QMAKE")
        .expect("QMAKE must point to the Qt installation's qmake.exe");
    let qt_bin = PathBuf::from(qmake)
        .parent()
        .expect("QMAKE path must have a parent directory")
        .to_path_buf();
    let qt_root = qt_bin
        .parent()
        .expect("QMAKE bin directory must have a parent directory");
    let qt_quick_include = qt_root.join("include").join("QtQuick");

    unsafe {
        CxxQtBuilder::new_qml_module(
            QmlModule::new("com.claude.panel.prototype").qml_file("qml/main.qml"),
        )
        .files(["src/backend.rs"])
        .cc_builder(|cc| {
            cc.include("include");
            cc.include(qt_quick_include.clone());
            cc.file("src/alpha_buffer.cpp");
        })
        .build();
    }

    // alpha_buffer.cpp calls QQuickWindow::setDefaultAlphaBuffer.
    println!("cargo:rustc-link-lib=Qt6Quick");
}
