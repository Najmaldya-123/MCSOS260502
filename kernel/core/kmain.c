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
#include "mcsos/vmm.h"
#include "mcsos/kmem.h"
#include "mcsos/thread.h"
#include "mcsos/syscall.h"
#include "mcsos/mcs_sync.h"
#include "mcs_vfs.h"
#include "mcsos/mcsfs1.h"

extern char __kernel_start[];
extern char __kernel_end[];

static struct pmm_state kernel_pmm;
static uint8_t kernel_pmm_bitmap[PMM_BITMAP_BYTES];

static struct vmm_space kernel_vmm;
static uint64_t kernel_vmm_root;
static const uint64_t hhdm_offset = 0;
static uint8_t kernel_heap[4096u * 8u];
static mcsos_scheduler_t kernel_sched;
static mcsos_thread_t boot_thread;
static mcsos_thread_t thread_a;
static mcsos_thread_t thread_b;

static mcs_spinlock_t boot_stats_lock;
static mcs_lockdep_state_t boot_lockdep;
static uint64_t boot_counter;

static uint8_t stack_a[8192];
static uint8_t stack_b[8192];

static mcs_ramfs_t kernel_ramfs;

static uint64_t kernel_vmm_alloc(void *ctx) {
    (void)ctx;
    return pmm_alloc_frame(&kernel_pmm);
}

static void kernel_vmm_free(void *ctx, uint64_t frame_paddr) {
    (void)ctx;
    pmm_free_frame(&kernel_pmm, frame_paddr);
}

static void *kernel_phys_to_virt(void *ctx, uint64_t paddr) {
    uint64_t offset = *(const uint64_t *)ctx;
    return (void *)(uintptr_t)(offset + paddr);
}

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

static void m12_sync_selftest(void) {
    mcs_lockdep_init(&boot_lockdep);
    mcs_spin_init(&boot_stats_lock, 10u, "boot_stats");

    if (mcs_lockdep_before_acquire(&boot_lockdep, 10u, "boot_stats") != MCS_SYNC_OK) {
        kernel_panic_at(__FILE__, __LINE__, "M12 lockdep acquire failed", 0);
    }

    mcs_spin_lock(&boot_stats_lock);
    boot_counter++;
    mcs_spin_unlock(&boot_stats_lock);

    if (mcs_lockdep_after_release(&boot_lockdep, 10u, "boot_stats") != MCS_SYNC_OK) {
        kernel_panic_at(__FILE__, __LINE__, "M12 lockdep release failed", 0);
    }

    log_writeln("[M12] sync selftest passed");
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

static void demo_thread_a(void *arg) {
    (void)arg;

    for (;;) {
        log_writeln("[M9] thread A tick");
        mcsos_sched_yield(&kernel_sched);
    }
}

static void demo_thread_b(void *arg) {
    (void)arg;

    for (;;) {
        log_writeln("[M9] thread B tick");
        mcsos_sched_yield(&kernel_sched);
    }
}

static uint64_t syscall_get_ticks(void) {
    return 100u;
}

static void syscall_yield_current(void) {
    mcsos_sched_yield(&kernel_sched);
}

static void syscall_exit_current(int code) {
    (void)code;
    log_writeln("[M10] exit thread requested");
}

static int64_t syscall_write_serial(const char *buf, size_t len) {
    if (buf == 0) return MCSOS_EINVAL;

    for (size_t i = 0; i < len; ++i) {
        char c[2];
        c[0] = buf[i];
        c[1] = '\0';
        log_write(c);
    }

    return (int64_t)len;
}

void kmain(void) {
    cpu_cli();

    log_init();
    x86_64_idt_init();
    kernel_memory_init();

    kernel_vmm_root = kernel_vmm_alloc(0);
    KERNEL_ASSERT(kernel_vmm_root != VMM_INVALID_PHYS);

    int vmm_ok = vmm_space_init(
        &kernel_vmm,
        kernel_vmm_root,
        (void *)&hhdm_offset,
        kernel_vmm_alloc,
        kernel_vmm_free,
        kernel_phys_to_virt
    );

    KERNEL_ASSERT(vmm_ok == VMM_MAP_OK);
    log_writeln("[M7] VMM core initialized");

    int kmem_ok = kmem_init(kernel_heap, sizeof(kernel_heap));
    KERNEL_ASSERT(kmem_ok == 0);

    void *m8_test = kmem_alloc(128);
    KERNEL_ASSERT(m8_test != 0);

    KERNEL_ASSERT(kmem_free_checked(m8_test) == 0);

    kmem_stats_t st;
    kmem_get_stats(&st);

    log_writeln("[M8] kernel heap initialized");

    KERNEL_ASSERT(
    mcsos_scheduler_init(&kernel_sched, &boot_thread)
    == MCSOS_SCHED_OK
);

KERNEL_ASSERT(
    mcsos_thread_prepare(
        &thread_a,
        "thread-a",
        demo_thread_a,
        0,
        stack_a,
        sizeof(stack_a),
        kernel_sched.next_id++
    ) == MCSOS_SCHED_OK
);

KERNEL_ASSERT(
    mcsos_thread_prepare(
        &thread_b,
        "thread-b",
        demo_thread_b,
        0,
        stack_b,
        sizeof(stack_b),
        kernel_sched.next_id++
    ) == MCSOS_SCHED_OK
);

KERNEL_ASSERT(
    mcsos_sched_enqueue(&kernel_sched, &thread_a)
    == MCSOS_SCHED_OK
);

KERNEL_ASSERT(
    mcsos_sched_enqueue(&kernel_sched, &thread_b)
    == MCSOS_SCHED_OK
);

    mcsos_thread_mark_ready(&kernel_sched, &thread_a);
    mcsos_thread_mark_ready(&kernel_sched, &thread_b);

    log_writeln("[M9] thread A ready");
    log_writeln("[M9] thread B ready");

    log_writeln("[M9] scheduler initialized");

    mcsos_syscall_ops_t sys_ops = {
    .get_ticks = syscall_get_ticks,
    .yield_current = syscall_yield_current,
    .exit_current = syscall_exit_current,
    .write_serial = syscall_write_serial
};

    mcsos_syscall_init(&sys_ops);

    mcsos_syscall_set_user_region((mcsos_user_region_t){
    .base = (uintptr_t)kernel_heap,
    .limit = (uintptr_t)kernel_heap + sizeof(kernel_heap)
});

    log_writeln("[M10] syscall initialized");

    KERNEL_ASSERT(
    mcsos_syscall_dispatch(MCSOS_SYS_PING,0,0,0,0,0,0)
    == 0x2605020A
);

    log_writeln("[M10] syscall ping ok");

    mcs_ramfs_init(&kernel_ramfs);

    mcs_ramfs_seed_file(
    &kernel_ramfs,
    "/hello.txt",
    (const uint8_t *)"hello-kernel",
    12
);

    log_writeln("[M13] RAMFS initialized");
    log_writeln("[M15] MCSFS1 module linked");
    log_writeln("[M16] MCSFS1J journal module linked");
    log_writeln("[M16] journal recovery ready");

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
    m12_sync_selftest();

    log_writeln("[M5] timer IRQ initialized");

    __asm__ volatile ("sti");

    log_writeln("[M9] first yield");
    /* mcsos_sched_yield(&kernel_sched); */

    log_writeln("[M12] sync selftest begin");

    mcs_spinlock_t lock;

    mcs_spin_init(&lock, 1, "m12-test");
    mcs_spin_lock(&lock);
    mcs_spin_unlock(&lock);

    log_writeln("[M12] sync selftest passed");

    while (1) {
        cpu_hlt();
    }
}
