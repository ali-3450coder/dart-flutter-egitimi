#include <stddef.h>
#include <stdint.h>

typedef void (*lab_callback)(int32_t);

int32_t lab_apply(int32_t value, lab_callback callback) {
    if (value < 0 || value > 1000 || callback == NULL) {
        return -1;
    }
    const int32_t result = value + 7;
    callback(result);
    return result;
}
