#include <stdint.h>
#include <stdlib.h>
#define API __declspec(dllexport)
static int32_t live = 0;
API uint8_t* buffer_create(uint32_t length) {
    if (length < 1 || length > 16) return NULL;
    uint8_t* data = malloc(length);
    if (data == NULL) return NULL;
    for (uint32_t i = 0; i < length; i++) data[i] = (uint8_t)(i + 1);
    live++;
    return data;
}
API void buffer_destroy(uint8_t* data) {
    if (data != NULL) { free(data); live--; }
}
API int32_t buffer_live(void) { return live; }
