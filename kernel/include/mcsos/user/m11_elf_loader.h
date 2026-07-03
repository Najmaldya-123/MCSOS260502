#ifndef MCSOS_USER_M11_ELF_LOADER_H
#define MCSOS_USER_M11_ELF_LOADER_H

#include <stdint.h>
#include <stddef.h>

typedef struct {
    uint64_t entry;
    uint64_t phoff;
    uint16_t phnum;
} m11_elf_info_t;

int m11_elf_validate(const void *image, size_t size);
int m11_elf_parse(const void *image, size_t size, m11_elf_info_t *info);

#endif
