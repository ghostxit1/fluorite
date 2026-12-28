#include <cstdint>
#include <cstring>
#include <mach-o/dyld.h>
#include <mach/mach.h>

extern "C" uint64_t find_libloader_base() {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, "libloader")) {
            return (uint64_t)_dyld_get_image_header(i);
        }
    }
    return 0;
}

extern "C" uint64_t pattern_scan(uint64_t start, size_t size, const char *pattern, const char *mask) {
    size_t plen = strlen(mask);
    uint8_t *p = (uint8_t *)start;
    for (size_t i = 0; i <= size - plen; i++) {
        bool ok = true;
        for (size_t j = 0; j < plen; j++) {
            if (mask[j] != '?' && p[i + j] != (uint8_t)pattern[j]) {
                ok = false;
                break;
            }
        }
        if (ok) return (uint64_t)(p + i);
    }
    return 0;
}
