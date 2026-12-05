#include "alpha_buffer.h"
#include <QQuickWindow>

extern "C" void enable_quick_alpha_buffer() {
    QQuickWindow::setDefaultAlphaBuffer(true);
}
