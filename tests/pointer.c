// Feed pointer events only to the temporary headless compositor in center.sh.
#include "pointer.h"
#include <stdio.h>
#include <string.h>
#include <time.h>
static struct zwlr_virtual_pointer_v1 *pointer;
static void global(void *data, struct wl_registry *registry, uint32_t id, const char *name, uint32_t version) {
    if (!strcmp(name, zwlr_virtual_pointer_manager_v1_interface.name)) {
        struct zwlr_virtual_pointer_manager_v1 *manager =
            wl_registry_bind(registry, id, &zwlr_virtual_pointer_manager_v1_interface, 1);
        pointer = zwlr_virtual_pointer_manager_v1_create_virtual_pointer(manager, NULL);
    }
}
static void removed(void *data, struct wl_registry *registry, uint32_t id) {}
int main(void) {
    struct wl_display *display = wl_display_connect(NULL);
    if (!display) return 1;
    struct wl_registry_listener listener = { global, removed };
    wl_registry_add_listener(wl_display_get_registry(display), &listener, NULL);
    wl_display_roundtrip(display);
    if (!pointer) return 1;
    char line[64];
    while (fgets(line,sizeof(line),stdin)) {
        struct timespec ts;
        clock_gettime(CLOCK_MONOTONIC, &ts);
        uint32_t ms = ts.tv_sec * 1000 + ts.tv_nsec / 1000000, x, y;
        if (sscanf(line,"set %u %u",&x,&y)==2)
            zwlr_virtual_pointer_v1_motion_absolute(pointer,ms,x,y,1440,900);
        else
            zwlr_virtual_pointer_v1_button(pointer,ms,strstr(line,"button3") ? 273 : 272,line[0]=='p');
        zwlr_virtual_pointer_v1_frame(pointer);
        if (wl_display_roundtrip(display)<0) return 1;
    }
}
