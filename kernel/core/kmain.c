#include <stdint.h>
#include <stdbool.h>

#include <mcsos/arch/cpu.h>
#include <mcsos/arch/idt.h>
#include <mcsos/kernel/log.h>
#include <mcsos/kernel/panic.h>
#include <mcsos/kernel/version.h>
#include "mcsos/pic.h"
#include "mcsos/pit.h"
#include "mcsos/pmm.h"

extern char __kernel_start[];
extern char __kernel_end[];

static struct pmm_state kernel_pmm;
static uint8_t kernel_pmm_bitmap[PMM_BITMAP_BYTES];

static void m3_selftest(void) {
    KERNEL_ASSERT(__kernel_end > __kernel_start);
    KERNEL_ASSERT(sizeof(uintptr_t) == 8u);

    log_writeln("[M3] selftest: basic invariants passed");
}

static void m4_selftest(void) {
    KERNEL_ASSERT(sizeof(x86_64_idt_entry_t) == 16u);
    KERNEL_ASSERT(x86_64_idt_base_for_test() != 0u);
    KERNEL_ASSERT(x86_64_idt_limit_for_test() == 4095u);

    log_writeln("[M4] selftest: IDT invariants passed");
}

static void kernel_memory_init(void) {
    struct boot_mem_region regions[] = {
        { .base = 0x00100000ULL, .length = 0x00300000ULL, .type = BOOT_MEM_USABLE },
        { .base = 0x00400000ULL, .length = 0x00100000ULL, .type = BOOT_MEM_KERNEL_AND_MODULES },
        { .base = 0x00500000ULL, .length = 0x00400000ULL, .type = BOOT_MEM_USABLE },
    };

    bool ok = pmm_init_from_map(
        &kernel_pmm,
        regions,
        sizeof(regions) / sizeof(regions[0]),
        kernel_pmm_bitmap,
        sizeof(kernel_pmm_bitmap),
        PMM_MAX_PHYS_BYTES
    );

    KERNEL_ASSERT(ok);
    log_writeln("[M6] PMM initialized");
}

void kmain(void) {
    cpu_cli();

    log_init();
    x86_64_idt_init();
    kernel_memory_init();

    pic_remap(PIC_MASTER_OFFSET, PIC_SLAVE_OFFSET);
    pic_mask_all();
    pic_unmask_irq(0);

    pit_configure_hz(100u);

    log_write(MCSOS_NAME);
    log_write(" ");
    log_write(MCSOS_VERSION);
    log_write(" ");
    log_write(MCSOS_MILESTONE);
    log_writeln(" kernel entered");

    log_key_value_hex64(
        "kernel_start",
        (uint64_t)(uintptr_t)__kernel_start
    );

    log_key_value_hex64(
        "kernel_end",
        (uint64_t)(uintptr_t)__kernel_end
    );

    log_key_value_hex64(
        "rflags",
        cpu_read_rflags()
    );

    m3_selftest();
    m4_selftest();

    log_writeln("[M5] timer IRQ initialized");

    __asm__ volatile ("sti");

    while (1) {
        cpu_hlt();
    }
}
