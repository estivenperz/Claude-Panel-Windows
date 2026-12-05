use cxx_qt_build::{CxxQtBuilder, QmlModule};

fn main() {
    println!("cargo:rerun-if-changed=include/alpha_buffer.h");
    println!("cargo:rerun-if-changed=src/alpha_buffer.cpp");

    unsafe {
        CxxQtBuilder::new_qml_module(
            QmlModule::new("com.claude.panel.prototype").qml_file("qml/main.qml"),
        )
        .files(["src/backend.rs"])
        .cc_builder(|cc| {
            cc.include("include");
            cc.file("src/alpha_buffer.cpp");
        })
        .build();
    }
}
