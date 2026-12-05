#pragma once

// Must be called before the first QQuickWindow is created.
#ifdef __cplusplus
extern "C" {
#endif

void enable_quick_alpha_buffer();

#ifdef __cplusplus
}
#endif
