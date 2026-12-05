use core::pin::Pin;

#[cxx_qt::bridge]
pub mod qobject {
    extern "RustQt" {
        #[qobject]
        #[qml_element]
        #[qproperty(i32, counter)]
        type PanelBackend = super::PanelBackendRust;

        #[qinvokable]
        fn increment(self: Pin<&mut Self>);
    }
}

#[derive(Default)]
pub struct PanelBackendRust {
    counter: i32,
}

impl qobject::PanelBackend {
    pub fn increment(self: Pin<&mut Self>) {
        let current = *self.counter();
        self.set_counter(current + 1);
    }
}
