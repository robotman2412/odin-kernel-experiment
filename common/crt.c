
#include <stddef.h>
#include <stdint.h>



void *memset(void *dest, int val, size_t count) {
    uint64_t val_splat  = (uint8_t)val;
    val_splat          |= val_splat << 8;
    val_splat          |= val_splat << 16;
    val_splat          |= val_splat << 32;
    uint64_t *dest_64   = dest;

    while (count >= 64) {
        dest_64[0]  = val_splat;
        dest_64[1]  = val_splat;
        dest_64[2]  = val_splat;
        dest_64[3]  = val_splat;
        dest_64[4]  = val_splat;
        dest_64[5]  = val_splat;
        dest_64[6]  = val_splat;
        dest_64[7]  = val_splat;
        dest_64    += 8;
        count      -= 64;
    }

    while (count >= 8) {
        *dest_64 = val_splat;
        dest_64++;
        count -= 8;
    }

    uint8_t *dest_8 = (void *)dest_64;
    while (count) {
        *dest_8 = val;
        dest_8++;
        count--;
    }

    return dest;
}

void *memcpy(void *dest, void const *src, size_t count) {
    uint64_t       *dest_64 = dest;
    uint64_t const *src_64  = src;

    while (count >= 64) {
        uint64_t tmp_0  = src_64[0];
        uint64_t tmp_1  = src_64[1];
        uint64_t tmp_2  = src_64[2];
        uint64_t tmp_3  = src_64[3];
        uint64_t tmp_4  = src_64[4];
        uint64_t tmp_5  = src_64[5];
        uint64_t tmp_6  = src_64[6];
        uint64_t tmp_7  = src_64[7];
        dest_64[0]      = tmp_0;
        dest_64[1]      = tmp_1;
        dest_64[2]      = tmp_2;
        dest_64[3]      = tmp_3;
        dest_64[4]      = tmp_4;
        dest_64[5]      = tmp_5;
        dest_64[6]      = tmp_6;
        dest_64[7]      = tmp_7;
        dest_64        += 8;
        src_64         += 8;
        count          -= 64;
    }

    while (count >= 8) {
        *dest_64 = *src_64;
        dest_64++;
        src_64++;
        count -= 8;
    }

    uint8_t       *dest_8 = (void *)dest_64;
    uint8_t const *src_8  = (void *)src_64;
    while (count) {
        *dest_8 = *src_8;
        dest_8++;
        src_8++;
        count--;
    }

    return dest;
}

void *memmove(void *dest, void const *src, size_t count) {
    if (dest == src || count == 0) {
        return dest;
    } else if (dest > src || (uintptr_t)src + count < (uintptr_t)dest) {
        return memcpy(dest, src, count);
    }

    uint8_t       *dest_8 = dest;
    uint8_t const *src_8  = src;
    for (size_t i = count - 1; i != SIZE_MAX; i--) {
        dest_8[i] = src_8[i];
    }

    return dest;
}
