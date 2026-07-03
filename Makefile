.RECIPEPREFIX := >
SHELL := /usr/bin/env bash

BUILD_DIR := build
KERNEL := $(BUILD_DIR)/kernel.elf
BP_KERNEL := $(BUILD_DIR)/kernel.breakpoint.elf
PANIC_KERNEL := $(BUILD_DIR)/kernel.panic.elf

MAP := $(BUILD_DIR)/kernel.map
BP_MAP := $(BUILD_DIR)/kernel.breakpoint.map
PANIC_MAP := $(BUILD_DIR)/kernel.panic.map

DISASM := $(BUILD_DIR)/kernel.disasm.txt
SYMS := $(BUILD_DIR)/kernel.syms.txt

CC := clang
LD := ld.lld
OBJDUMP := objdump
READELF := readelf
NM := nm

all: build inspect
build: $(KERNEL)

COMMON_CFLAGS := \
  --target=x86_64-unknown-none-elf \
  -std=c17 \
  -ffreestanding \
  -fno-builtin \
  -fno-stack-protector \
  -fno-stack-check \
  -fno-pic \
  -fno-pie \
  -fno-lto \
  -m64 \
  -march=x86-64 \
  -mabi=sysv \
  -mno-red-zone \
  -mno-mmx \
  -mno-sse \
  -mno-sse2 \
  -mcmodel=kernel \
  -Wall \
  -Wextra \
  -Werror \
  -Ikernel/arch/x86_64/include \
  -Ikernel/include \
  -Iinclude

COMMON_ASFLAGS := \
  --target=x86_64-unknown-none-elf \
  -ffreestanding \
  -fno-pic \
  -fno-pie \
  -m64 \
  -mno-red-zone \
  -Wall \
  -Wextra \
  -Werror \
  -Ikernel/arch/x86_64/include \
  -Ikernel/include

CFLAGS := $(COMMON_CFLAGS)
ASFLAGS := $(COMMON_ASFLAGS)
BP_CFLAGS := $(COMMON_CFLAGS) -DMCSOS_M4_TRIGGER_BREAKPOINT=1
PANIC_CFLAGS := $(COMMON_CFLAGS) -DMCSOS_M4_TRIGGER_PANIC=1

LDFLAGS := \
  -nostdlib \
  -static \
  -z max-page-size=0x1000 \
  -T linker.ld

SRC_C := $(shell find kernel -name '*.c' ! -path 'kernel/user/m11_elf_loader.c' | LC_ALL=C sort)
SRC_S := $(shell find kernel -name '*.S' | LC_ALL=C sort)

OBJ := $(patsubst %.c,$(BUILD_DIR)/normal/%.o,$(SRC_C)) \
       $(patsubst %.S,$(BUILD_DIR)/normal/%.o,$(SRC_S))

BP_OBJ := $(patsubst %.c,$(BUILD_DIR)/breakpoint/%.o,$(SRC_C)) \
          $(patsubst %.S,$(BUILD_DIR)/breakpoint/%.o,$(SRC_S))

PANIC_OBJ := $(patsubst %.c,$(BUILD_DIR)/panic/%.o,$(SRC_C)) \
             $(patsubst %.S,$(BUILD_DIR)/panic/%.o,$(SRC_S))

.PHONY: all build breakpoint panic inspect audit clean distclean image check hosttest

breakpoint: $(BP_KERNEL)
panic: $(PANIC_KERNEL)

$(BUILD_DIR)/normal/%.o: %.c
>mkdir -p $(dir $@)
>$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/normal/%.o: %.S
>mkdir -p $(dir $@)
>$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD_DIR)/breakpoint/%.o: %.c
>mkdir -p $(dir $@)
>$(CC) $(BP_CFLAGS) -c $< -o $@

$(BUILD_DIR)/breakpoint/%.o: %.S
>mkdir -p $(dir $@)
>$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD_DIR)/panic/%.o: %.c
>mkdir -p $(dir $@)
>$(CC) $(PANIC_CFLAGS) -c $< -o $@

$(BUILD_DIR)/panic/%.o: %.S
>mkdir -p $(dir $@)
>$(CC) $(ASFLAGS) -c $< -o $@

$(KERNEL): $(OBJ) linker.ld
>mkdir -p $(BUILD_DIR)
>$(LD) $(LDFLAGS) -Map=$(MAP) -o $@ $(OBJ)

$(BP_KERNEL): $(BP_OBJ) linker.ld
>mkdir -p $(BUILD_DIR)
>$(LD) $(LDFLAGS) -Map=$(BP_MAP) -o $@ $(BP_OBJ)

$(PANIC_KERNEL): $(PANIC_OBJ) linker.ld
>mkdir -p $(BUILD_DIR)
>$(LD) $(LDFLAGS) -Map=$(PANIC_MAP) -o $@ $(PANIC_OBJ)

inspect: $(KERNEL)
>$(READELF) -h $(KERNEL) > $(BUILD_DIR)/kernel.readelf.header.txt
>$(READELF) -l $(KERNEL) > $(BUILD_DIR)/kernel.readelf.programs.txt
>$(NM) -n $(KERNEL) > $(SYMS)
>$(OBJDUMP) -d -Mintel $(KERNEL) > $(DISASM)

audit: inspect breakpoint panic
>grep -q 'x86_64_idt_init' $(SYMS)
>grep -q 'x86_64_trap_dispatch' $(SYMS)
>grep -q 'iretq' $(DISASM)
>grep -q 'lidt' $(DISASM)

clean:
>rm -rf $(BUILD_DIR)

distclean: clean
>rm -rf iso_root limine
ISO := $(BUILD_DIR)/mcsos.iso

image: $(KERNEL)
>mkdir -p iso_root/boot
>mkdir -p iso_root/boot/limine
>mkdir -p iso_root/EFI/BOOT

>cp third_party/limine/BOOTX64.EFI iso_root/EFI/BOOT/
>cp $(KERNEL) iso_root/boot/kernel.elf
>cp third_party/limine/limine-bios-cd.bin iso_root/boot/limine/
>cp third_party/limine/limine-uefi-cd.bin iso_root/boot/limine/
>cp third_party/limine/limine-bios.sys iso_root/boot/limine/
>cp limine.conf iso_root/boot/limine/limine.conf

>xorriso -as mkisofs \
>-b boot/limine/limine-bios-cd.bin \
>-no-emul-boot \
>-boot-load-size 4 \
>-boot-info-table \
>--efi-boot boot/limine/limine-uefi-cd.bin \
>--efi-boot-part \
>--efi-boot-image \
>-o $(ISO) \
>iso_root

>./third_party/limine/limine bios-install $(ISO)

HOSTCC := cc
HOST_CFLAGS := -std=c17 -Wall -Wextra -Werror -DMCSOS_HOST_TEST -Ikernel/include

VMM_OBJ := $(BUILD_DIR)/vmm.o
VMM_TEST := $(BUILD_DIR)/test_vmm_host

$(VMM_OBJ): kernel/core/vmm.c kernel/include/mcsos/vmm.h
>mkdir -p $(BUILD_DIR)
>$(CC) $(CFLAGS) -c kernel/core/vmm.c -o $(VMM_OBJ)

$(VMM_TEST): kernel/core/vmm.c tests/test_vmm_host.c kernel/include/mcsos/vmm.h
>mkdir -p $(BUILD_DIR)
>$(HOSTCC) $(HOST_CFLAGS) kernel/core/vmm.c tests/test_vmm_host.c -o $(VMM_TEST)

hosttest: $(VMM_TEST)
>./$(VMM_TEST)

check: hosttest $(VMM_OBJ)
>$(NM) -u $(VMM_OBJ) > $(BUILD_DIR)/vmm.undefined.txt || true
>$(OBJDUMP) -dr $(VMM_OBJ) > $(BUILD_DIR)/vmm.objdump.txt
>grep -q "invlpg" $(BUILD_DIR)/vmm.objdump.txt
>grep -q "cr3" $(BUILD_DIR)/vmm.objdump.txt

# ===== M8 =====

M8_BUILD := build/m8

.PHONY: \
	m8-clean \
	m8-kmem-host-test \
	m8-kmem-freestanding \
	m8-audit \
	m8-all

m8-clean:
>rm -rf $(M8_BUILD)

$(M8_BUILD):
>mkdir -p $(M8_BUILD)

m8-kmem-freestanding: $(M8_BUILD)
>clang \
>	-std=c17 \
>	-Wall \
>	-Wextra \
>	-Werror \
>	-ffreestanding \
>	-fno-builtin \
>	-Ikernel/include \
>	-c kernel/core/kmem.c \
>	-o $(M8_BUILD)/kmem.freestanding.o

m8-kmem-host-test: $(M8_BUILD)
>clang \
>	-std=c17 \
>	-Wall \
>	-Wextra \
>	-Werror \
>	-Ikernel/include \
>	tests/test_kmem_host.c \
>	kernel/core/kmem.c \
>	-o $(M8_BUILD)/test_kmem_host

>./$(M8_BUILD)/test_kmem_host | tee $(M8_BUILD)/test_kmem.log

m8-audit: m8-kmem-freestanding
>nm -u $(M8_BUILD)/kmem.freestanding.o \
>	| tee $(M8_BUILD)/nm_u.txt

>test ! -s $(M8_BUILD)/nm_u.txt

>readelf -h $(M8_BUILD)/kmem.freestanding.o \
>	> $(M8_BUILD)/readelf_h.txt

>objdump -dr $(M8_BUILD)/kmem.freestanding.o \
>	> $(M8_BUILD)/kmem.objdump.txt

m8-all: m8-kmem-host-test m8-audit

CC        := clang
LD        := ld.lld
OBJDUMP   ?= objdump
READELF   ?= readelf
NM        ?= nm
SHA256SUM ?= sha256sum

BUILD := build/m9

CFLAGS_HOST := \
    -std=c17 \
    -Wall \
    -Wextra \
    -Werror \
    -DMCSOS_HOST_TEST \
    -Iinclude

CFLAGS_KERNEL := \
    -target x86_64-unknown-none-elf \
    -std=c17 \
    -ffreestanding \
    -fno-stack-protector \
    -fno-pic \
    -mno-red-zone \
    -Wall \
    -Wextra \
    -Werror \
    -Iinclude

ASFLAGS_KERNEL := \
    -target x86_64-unknown-none-elf \
    -ffreestanding \
    -fno-stack-protector \
    -fno-pic \
    -mno-red-zone

.PHONY: \
    m9-all \
    m9-host-test \
    m9-freestanding \
    m9-audit \
    m9-clean

m9-all: m9-host-test m9-freestanding m9-audit

$(BUILD):
>mkdir -p $(BUILD)

m9-host-test: $(BUILD)
>$(CC) $(CFLAGS_HOST) \
>    tests/test_scheduler_host.c \
>    kernel/core/thread.c \
>    -o $(BUILD)/m9_host_test
>$(BUILD)/m9_host_test | tee $(BUILD)/test_scheduler.log

m9-freestanding: $(BUILD)
>$(CC) $(CFLAGS_KERNEL) \
>    -c kernel/core/thread.c \
>    -o $(BUILD)/mcsos_thread.freestanding.o

>$(CC) $(ASFLAGS_KERNEL) \
>    -c kernel/arch/x86_64/context_switch.S \
>    -o $(BUILD)/context_switch.o

>$(LD) -r \
>    $(BUILD)/mcsos_thread.freestanding.o \
>    $(BUILD)/context_switch.o \
>    -o $(BUILD)/m9_scheduler_combined.o

m9-audit: m9-freestanding
>$(NM) -u \
>    $(BUILD)/m9_scheduler_combined.o \
>    | tee $(BUILD)/nm_undefined.log

>$(READELF) -h \
>    $(BUILD)/m9_scheduler_combined.o \
>    | tee $(BUILD)/readelf_header.log

>$(OBJDUMP) -d \
>    $(BUILD)/m9_scheduler_combined.o \
>    | grep -E 'mcsos_context_switch|jmp|ret|hlt' \
>    | tee $(BUILD)/objdump_key.log

>$(SHA256SUM) \
>    $(BUILD)/m9_host_test \
>    $(BUILD)/m9_scheduler_combined.o \
>    | tee $(BUILD)/sha256.log

m9-clean:
>rm -rf $(BUILD)

# ===== M10 =====

M10_BUILD := build

.PHONY: m10-all m10-host m10-audit

m10-all: m10-host m10-audit

m10-host:
>clang \
>-Ikernel/include \
>-Wall -Wextra -Werror \
>-std=c17 \
>tests/test_syscall_host.c \
>kernel/core/syscall.c \
>-o $(M10_BUILD)/test_syscall_host

>./$(M10_BUILD)/test_syscall_host

m10-audit:
>clang --target=x86_64-unknown-none-elf -std=c17 -ffreestanding -fno-stack-protector -fno-pic -mno-red-zone -Wall -Wextra -Werror -Ikernel/include -c kernel/core/syscall.c -o $(M10_BUILD)/syscall.o

>clang --target=x86_64-unknown-none-elf -c kernel/arch/x86_64/syscall_entry.S -o $(M10_BUILD)/syscall_entry.o

>ld -r $(M10_BUILD)/syscall.o $(M10_BUILD)/syscall_entry.o -o $(M10_BUILD)/m10_syscall_combined.o

>nm -u $(M10_BUILD)/m10_syscall_combined.o
>readelf -h $(M10_BUILD)/m10_syscall_combined.o
>objdump -dr $(M10_BUILD)/m10_syscall_combined.o | grep -E "x86_64_syscall_int80_stub|iretq"

# =========================
# M11 — ELF64 User Loader
# =========================

CC ?= clang
OBJDUMP ?= objdump
READELF ?= readelf
NM ?= nm
SHA256SUM ?= sha256sum

HOST_CFLAGS := -std=c17 -Wall -Wextra -Werror -O2 -g

TARGET_CFLAGS := \
	--target=x86_64-unknown-none \
	-std=c17 \
	-Wall -Wextra -Werror \
	-O2 -g \
	-ffreestanding \
	-fno-builtin \
	-fno-stack-protector \
	-fno-pic \
	-mno-red-zone \
	-c

.PHONY: m11-all m11-host-test m11-freestanding m11-audit m11-clean

m11-all: m11-host-test m11-freestanding m11-audit

m11-host-test: build/test_m11_loader_host
>./build/test_m11_loader_host

build/test_m11_loader_host: \
	kernel/user/m11_elf_loader.c \
	include/mcsos/user/m11_elf_loader.h \
	tests/m11/test_m11_loader_host.c
>mkdir -p build
>$(CC) $(HOST_CFLAGS) \
>	-Iinclude \
>	-Ikernel/include \
>	kernel/user/m11_elf_loader.c \
>	tests/m11/test_m11_loader_host.c \
>	-o build/test_m11_loader_host

m11-freestanding: build/m11_elf_loader.o

build/m11_elf_loader.o: \
	kernel/user/m11_elf_loader.c \
	include/mcsos/user/m11_elf_loader.h
>mkdir -p build
>$(CC) $(TARGET_CFLAGS) \
>	-Iinclude \
>	-Ikernel/include \
>	kernel/user/m11_elf_loader.c \
>	-o build/m11_elf_loader.o

m11-audit: build/m11_elf_loader.o
>$(NM) -u build/m11_elf_loader.o > build/m11_nm_undefined.txt
>test ! -s build/m11_nm_undefined.txt
>$(READELF) -h build/m11_elf_loader.o > build/m11_readelf_header.txt
>$(OBJDUMP) -dr build/m11_elf_loader.o > build/m11_objdump.txt
>$(SHA256SUM) \
>	build/m11_elf_loader.o \
>	kernel/user/m11_elf_loader.c \
>	include/mcsos/user/m11_elf_loader.h \
>	tests/m11/test_m11_loader_host.c > build/m11_sha256.txt

>grep -q 'ELF64' build/m11_readelf_header.txt
>grep -q 'm11_elf64_plan_load' build/m11_objdump.txt

m11-clean:
>rm -f build/test_m11_loader_host
>rm -f build/m11_elf_loader.o
>rm -f build/m11_nm_undefined.txt
>rm -f build/m11_readelf_header.txt
>rm -f build/m11_objdump.txt
>rm -f build/m11_sha256.txt
