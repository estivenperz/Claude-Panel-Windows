#include <QQuickWindow>

void enable_quick_alpha_buffer() {
    QQuickWindow::setDefaultAlphaBuffer(true);
}
