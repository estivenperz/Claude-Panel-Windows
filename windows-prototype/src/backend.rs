use core::pin::Pin;
use cxx_qt_lib::QString;

#[cxx_qt::bridge]
pub mod qobject {
    unsafe extern "C++" {
        include!("cxx-qt-lib/qstring.h");
        type QString = cxx_qt_lib::QString;
    }

    extern "RustQt" {
        #[qobject]
        #[qml_element]
        #[qproperty(i32, counter)]
        #[qproperty(QString, app_status, cxx_name = "appStatus")]
        #[qproperty(QString, data_dir, cxx_name = "dataDir")]
        #[qproperty(QString, log_file, cxx_name = "logFile")]
        type PanelController = super::PanelControllerRust;

        #[qinvokable]
        fn increment(self: Pin<&mut Self>);

        #[qinvokable]
        #[cxx_name = "resetCounter"]
        fn reset_counter(self: Pin<&mut Self>);
    }
}

pub struct PanelControllerRust {
    counter: i32,
    app_status: QString,
    data_dir: QString,
    log_file: QString,
}

impl Default for PanelControllerRust {
    fn default() -> Self {
        let paths = crate::host::resolve_paths();

        Self {
            counter: 0,
            app_status: QString::from("Host initialized"),
            data_dir: QString::from(paths.data_dir.to_string_lossy().as_ref()),
            log_file: QString::from(paths.log_file.to_string_lossy().as_ref()),
        }
    }
}

impl qobject::PanelController {
    pub fn increment(self: Pin<&mut Self>) {
        let current = *self.counter();
        self.set_counter(current.saturating_add(1));
    }

    pub fn reset_counter(self: Pin<&mut Self>) {
        self.set_counter(0);
    }
}
