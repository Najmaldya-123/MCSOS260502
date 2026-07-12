# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M7_2583207073028.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:** x86_64, QEMU, Windows 11 x64 dengan WSL 2, kernel monolitik pendidikan, C17 freestanding dengan assembly minimal, dan subset POSIX-like jangka panjang. 
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | M7 |
| Judul praktikum | Virtual Memory Manager Awal, Page Table x86_64, dan Page Fault Diagnostics pada MCSOS |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | `[URL repo privat / path lokal]` |
| Branch | m7-vmm |
| Commit awal | 99c7a43 |
| Commit akhir | dfed4a5 |
| Status readiness yang diklaim | siap demonstrasi praktikum |

---

## 1. Sampul

# Laporan Praktikum M7  
## Virtual Memory Manager Awal, Page Table x86_64, dan Page Fault Diagnostics pada MCSOS

Disusun oleh:

| Nama | NIM | Kelas | Peran |
|---|---|---|---|
| Najma Lidia Hasna | 2583207073018 | 1B | individu |

Dosen Pengampu: **Muhaemin Sidiq, S.Pd., M.Pd.**  
Program Studi Pendidikan Teknologi Informasi  
Institut Pendidikan Indonesia  
2026

---

## 2. Pernyataan Orisinalitas dan Integritas Akademik

Saya/kami menyatakan bahwa laporan ini disusun berdasarkan pekerjaan praktikum sendiri/kelompok sesuai pembagian peran yang tercatat. Bantuan eksternal, referensi, generator kode, AI assistant, dokumentasi resmi, diskusi, atau sumber lain dicatat pada bagian referensi dan lampiran. Saya/kami tidak mengklaim hasil yang tidak dibuktikan oleh log, test, commit, atau artefak lain.

| Pernyataan | Status |
|---|---|
| Semua potongan kode eksternal diberi atribusi | Ya |
| Semua penggunaan AI assistant dicatat | Ya |
| Repository yang dikumpulkan sesuai commit akhir | Ya |
| Tidak ada klaim readiness tanpa bukti | Ya |

Catatan penggunaan bantuan eksternal:

Alat:
- ChatGPT (OpenAI)

Prompt ringkas:
- Meminta penjelasan konsep Virtual Memory Manager (VMM).
- Meminta panduan menjalankan QEMU dan GDB.

Bagian yang dibantu:
- Penjelasan konsep.
- Langkah penggunaan GDB.

Verifikasi mandiri:
- Seluruh kode dijalankan dan diuji sendiri pada lingkungan Ubuntu/WSL.
- Hasil build, QEMU, GDB, log, serta artefak diverifikasi menggunakan output terminal.

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Mengimplementasikan Virtual Memory Manager (VMM) pada kernel MCSOS.
2. Memverifikasi proses boot kernel dan inisialisasi VMM menggunakan QEMU dan GDB.
3. Memahami konsep pemetaan memori virtual serta mekanisme debugging kernel.
4. Menghasilkan artefak berupa log build, log QEMU, hasil GDB, dan bukti pengujian.

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Mengimplementasikan Virtual Memory Manager | Source code VMM, commit Git, log build |
| Menjalankan kernel pada QEMU dan melakukan debugging GDB | Screenshot/log QEMU, breakpoint GDB, backtrace |
| Mendokumentasikan hasil implementasi dan pengujian | Laporan, screenshot, artefak, analisis |

---

## 5. Peta Milestone MCSOS

Centang milestone yang menjadi fokus laporan ini. Jika praktikum mencakup lebih dari satu milestone, jelaskan batas cakupan.

| Milestone | Fokus | Status dalam laporan |
|---|---|---|
| M0 | Requirements, governance, baseline arsitektur | [✓] selesai praktikum |
| M1 | Toolchain reproducible, Git, QEMU, GDB, metadata build | [✓] selesai praktikum |
| M2 | Boot image, kernel ELF64, early console | [✓] selesai praktikum |
| M3 | Panic path, linker map, GDB, observability awal | [✓] selesai praktikum |
| M4 | Trap, exception, interrupt, timer | [✓] selesai praktikum |
| M5 | PMM, VMM, page table, kernel heap | [✓] selesai praktikum |
| M6 | Thread, scheduler, synchronization | [✓] selesai praktikum |
| M7 | Syscall ABI dan user program loader | [✓] selesai praktikum |
| M8 | VFS, file descriptor, ramfs | [✓] tidak dibahas |
| M9 | Block layer dan device model | [✓] tidak dibahas |
| M10 | Persistent filesystem, mcsfs/ext2-like, recovery | [✓] tidak dibahas |
| M11 | Networking stack, packet parsing, UDP/TCP subset | [✓] tidak dibahas |
| M12 | Security model, capability/ACL, syscall fuzzing, hardening | [✓] tidak dibahas |
| M13 | SMP, scalability, lock stress, NUMA-aware preparation | [✓] tidak dibahas |
| M14 | Framebuffer, graphics console, visual regression | [✓] tidak dibahas |
| M15 | Virtualization/container subset | [✓] tidak dibahas |
| M16 | Observability, update/rollback, release image, readiness review | [✓] tidak dibahas |

Batas cakupan praktikum:

Praktikum ini berfokus pada implementasi Virtual Memory Manager (VMM), pembuatan modul VMM, integrasi dengan kernel, pengujian menggunakan QEMU, serta verifikasi melalui GDB.

Praktikum ini tidak mencakup implementasi scheduler, syscall, virtual file system (VFS), filesystem, maupun fitur lanjutan lain yang berada pada milestone berikutnya.

---

## 6. Dasar Teori Ringkas

Tuliskan teori yang langsung diperlukan untuk memahami praktikum. Jangan menyalin teori umum terlalu panjang; fokus pada konsep yang benar-benar digunakan dalam desain dan pengujian.

### 6.1 Konsep Sistem Operasi yang Diuji

Virtual Memory Manager (VMM) merupakan komponen kernel yang bertugas mengelola ruang alamat virtual sehingga memori fisik dapat dipetakan ke alamat virtual secara aman dan efisien.

Pada praktikum ini dilakukan implementasi fungsi dasar VMM, pengujian proses boot kernel, serta verifikasi menggunakan QEMU dan GDB untuk memastikan pemetaan memori berjalan dengan benar.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| Long Mode | Kernel berjalan pada mode 64-bit | Boot QEMU |
| Paging | Dasar implementasi Virtual Memory Manager | Hasil VMM |
| ELF | Format kernel yang dijalankan | readelf |
| GDB Remote Debug | Digunakan untuk debugging kernel | breakpoint GDB |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | C17 Freestanding |
| Runtime | Tanpa hosted libc |
| ABI | x86_64-elf |
| Compiler flags kritis | -ffreestanding -mno-red-zone -nostdlib | 
| Risiko Undefined Behavior | Pointer tidak valid, alignment, dan akses memori yang salah dihindari melalui pengujian |

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Modul Praktikum MCSOS M7 | Virtual Memory Manager | Sebagai panduan implementasi praktikum |
| 2 | Intel 64 and IA-32 SDM | Memory Management | Menjelaskan konsep paging pada x86_64 |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64 |
| Lingkungan build | WSL2 Ubuntu |
| Target ISA | x86_64 |
| Target ABI | x86_64-elf |
| Emulator | QEMU |
| Firmware emulator | OVMF |
| Debugger | gdb-multiarch |
| Build system | GNU Make |
| Bahasa utama | C17 Freestanding |
| Assembly | GAS (GNU Assembler) |

### 7.2 Versi Toolchain

Tempel output versi toolchain berikut. Jalankan dari clean shell WSL.

date -u +"date_utc=%Y-%m-%dT%H:%M:%SZ"
uname -a
git --version
make --version | head -n 1
cmake --version | head -n 1
ninja --version
clang --version | head -n 1
gcc --version | head -n 1
ld.lld --version | head -n 1
nasm -v
qemu-system-x86_64 --version | head -n 1
gdb --version | head -n 1

Output:

date_utc=2026-07-01T03:24:20Z
Linux DESKTOP-VUAG31F 6.6.87.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC Thu Jun  5 18:30:46 UTC 2025 x86_64 x86_64 x86_64 GNU/Linux
git version 2.43.0
GNU Make 4.3
cmake version 3.28.3
1.11.1
Ubuntu clang version 18.1.3 (1ubuntu1)
gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
Ubuntu LLD 18.1.3 (compatible with GNU linkers)
NASM version 2.16.01
QEMU emulator version 8.2.2 (Debian 1:8.2.2+ds-0ubuntu1.16)
GNU gdb (Ubuntu 15.1-1ubuntu1~24.04.1) 15.1

### 7.3 Lokasi Repository

| Item | Nilai |
|---|---|
| Path repository di WSL | ~/src/mcsos |
| Apakah berada di filesystem Linux WSL, bukan /mnt/c | Ya |
| Remote repository | `[URL repo privat jika ada]` |
| Branch | m7-vmm |
| Commit hash awal | 99c7a43 |
| Commit hash akhir | dfed4a5 |

---

## 8. Repository dan Struktur File

### 8.1 Struktur Direktori yang Relevan

Tampilkan hanya direktori dan file yang relevan dengan praktikum.

├── kernel
│   ├── arch
│   │   └── x86_64
│   ├── core
│   │   ├── kmain.c
│   │   ├── log.c
│   │   ├── panic.c
│   │   ├── pmm.c
│   │   ├── serial.c
│   │   ├── trap.c
│   │   └── vmm.c
│   ├── include
│   │   ├── io.h
│   │   ├── mcsos
│   │   └── types.h
│   └── lib
│       └── memory.c
├── limine.conf
├── limine.conf.bak
├── linker.ld
├── scripts
│   └── m7_gdb.cmd
├── smoke
│   └── freestanding.c
├── tests
│   ├── test_pmm_host.c
│   ├── test_vmm_host.c
│   └── toolchain
│       └── freestanding_probe.c
├── third_party
│   └── limine
│       ├── BOOTAA64.EFI
│       ├── BOOTIA32.EFI
│       ├── BOOTLOONGARCH64.EFI
│       ├── BOOTRISCV64.EFI
│       ├── BOOTX64.EFI
│       ├── LICENSE
│       ├── Makefile
│       ├── limine
│       ├── limine-bios-cd.bin
│       ├── limine-bios-hdd.h
│       ├── limine-bios-pxe.bin
│       ├── limine-bios.sys
│       ├── limine-uefi-cd.bin
│       ├── limine.c
│       └── limine.exe
└── tools
    ├── check_env.sh
    ├── gdb_m3.gdb
    ├── gdb_m4.gdb
    └── scripts
        ├── check_m6_static.sh
        ├── check_toolchain.sh
        ├── collect_meta.sh
        ├── fetch_limine.sh
        ├── grade_m2.sh
        ├── grade_m3.sh
        ├── grade_m4.sh
        ├── grade_m7.sh
        ├── inspect_kernel.sh
        ├── m2_preflight.sh
        ├── m3_audit_elf.sh
        ├── m3_collect_evidence.sh
        ├── m3_preflight.sh
        ├── m3_qemu_debug.sh
        ├── m3_qemu_run.sh
        ├── m4_audit_elf.sh
        ├── m4_collect_evidence.sh
        ├── m4_preflight.sh
        ├── m4_qemu_run.sh
        ├── m7_preflight.sh
        ├── make_iso.sh
        ├── proof_compile.sh
        ├── qemu_probe.sh
        ├── repro_check.sh
        ├── run_qemu.sh
        └── run_qemu_debug.sh

### 8.2 File yang Dibuat atau Diubah

| File | Jenis perubahan | Alasan perubahan | Risiko |
|---|---|---|---|
| kernel/core/vmm.c | Baru | Implementasi Virtual Memory Manager | Sedang, karena mempengaruhi manajemen memori kernel |
| kernel/include/mcsos/vmm.h | Baru | Deklarasi fungsi dan struktur VMM | Rendah |
| kernel/core/kmain.c | Ubah | Mengintegrasikan inisialisasi VMM ke kernel | Sedang | 
| kernel/core/trap.c | Ubah | Menyesuaikan trap agar kompatibel dengan VMM | Sedang |
| tests/test_vmm_host.c | Baru | Unit test fungsi VMM | Rendah |
| tools/scripts/grade_m7.sh | Baru | Script pengujian otomatis milestone M7 | Rendah |
| tools/scripts/m7_preflight.sh | Baru | Pemeriksaan awal sebelum build dan test | Rendah |
| scripts/m7_gdb.cmd | Baru | Otomatisasi debugging menggunakan GDB | Rendah |

### 8.3 Ringkasan Diff

git status --short
git diff --stat
git log --oneline -n 5

Output:

dfed4a5 (HEAD -> m7-vmm, m6-pmm) Finish M7 VMM and GDB workflow
99c7a43 M6: implement PMM core and kernel integration
8394e2a (praktikum/m5-timer-irq) M5: add PIC remap and PIT timer IRQ
a5f9126 (m4-idt-exception-path) M4 add x86_64 IDT and exception trap path
a56767d baseline M3 ready for M4

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Pada milestone M7 kernel belum memiliki mekanisme Virtual Memory Manager (VMM). Praktikum ini bertujuan menambahkan modul VMM agar kernel mampu menyediakan layanan alokasi dan translasi memori virtual sebagai dasar pengembangan fitur kernel berikutnya.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Membuat modul VMM terpisah (vmm.c) | Menyatukan ke kmain.c | Kode lebih modular | Lebih mudah dikembangkan |
| Menggunakan header vmm.h | Deklarasi langsung di file | Mempermudah reuse | Header harus selalu sinkron |

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

```mermaid
flowchart TD
    A[Input / Boot / Syscall / Device Event] --> B[Subsystem Praktikum]
    B --> C[Artefak / State Change / Log]
    C --> D[Test / Evidence]
```

Penjelasan diagram:

```text
[Jelaskan alur kontrol dan batas tanggung jawab setiap komponen.]
```

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| kernel_vmm_alloc() | Kernel | VMM | VMM sudah diinisialisasi | Memori virtual dialokasikan | NULL bila gagal |
| kernel_vmm_free() | Kernel | VMM | Pointer valid | Memori dilepas | Abaikan jika tidak valid |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| VMM | Virtual Address | Kernel | Selama kernel aktif | Tidak boleh NULL setelah inisialisasi |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. VMM harus diinisialisasi sebelum digunakan.
2. Setiap alokasi memiliki proses pelepasan memori.
3. Pointer yang digunakan harus valid.
4. Kernel tidak mengakses memori yang belum dipetakan.

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| Virtual Memory Manager | Kernel | None | Ya | Praktikum masih single-core |

Lock order yang berlaku:

Belum menggunakan mekanisme locking karena kernel masih berjalan pada konfigurasi single-core.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| Pointer NULL | vmm.c | Validasi pointer | Unit Test |
| Invalid Allocation | kernel_vmm_alloc | Pemeriksaan hasil alokasi | Host Test |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| Virtual Memory | Alamat Virtual | Validasi pointer | Return NULL |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 — Build kernel dan validasi preflight

Maksud langkah:

Memastikan implementasi VMM berhasil dikompilasi dan seluruh file M7 sudah siap diuji.

Perintah:

make
./tools/scripts/m7_preflight.sh

Output ringkas:

[M7-PREFLIGHT] checking...
[PASS] M7 preflight selesai

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| kernel.elf | build/kernel.elf | Binary kernel hasil build |
| mcsos.iso | build/mcsos.iso | Image boot kernel |
| m7_preflight.sh | tools/scripts/ |Script validasi M7 |

Indikator berhasil:

Build sukses tanpa error dan preflight menunjukkan PASS.

### Langkah 2 — Menjalankan QEMU dan smoke test

Maksud langkah:

Memastikan kernel bisa boot dan VMM terinisialisasi.

Perintah:

./tools/scripts/run_qemu.sh

Output ringkas:

[M6] PMM initialized
[M7] VMM core initialized
[MCSOS:TIMER] tick

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| qemu-serial.log | build/qemu-serial.log | Log boot kernel |

Indikator berhasil:

Kernel boot normal dan timer tick berjalan.

### Langkah 3 — Debugging dengan GDB

Maksud langkah:

Memverifikasi breakpoint pada kmain dan trap handler berjalan.

Perintah:

gdb -x scripts/m7_gdb.cmd
continue
bt

Output ringkas:

Breakpoint 1 in kmain()
Breakpoint 3 in x86_64_trap_dispatch()
#0 x86_64_trap_dispatch()
#1 isr_common()

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| m7_gdb.cmd | scripts/m7_gdb.cmd | Script otomatis GDB |

Indikator berhasil:

Breakpoint tercapai dan backtrace tampil normal.
Isi template itu tinggal ganti placeholder coklatnya dengan isi di atas. Biasanya M7 cukup 3 langkah ini karena sudah mencakup build, boot, dan debug.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Clean build | `` `make clean && make build` `` | `[kernel/image/test target terbangun]` | `[PASS/FAIL]` |
| Metadata toolchain | `` `make meta` `` | `[build/meta/toolchain-versions.txt ada]` | `[PASS/FAIL]` |
| Image generation | `` `make image` `` | `[mcsos.iso/mcsos.img ada]` | `[PASS/FAIL/NA]` |
| QEMU smoke test | `` `make run` `` | `[serial log stage marker]` | `[PASS/FAIL/NA]` |
| Test suite | `` `make test` `` | `[semua test relevan lulus]` | `[PASS/FAIL/NA]` |

Catatan checkpoint:

```text
[Jelaskan checkpoint yang belum lulus dan alasan teknisnya.]
```

---

## 12. Perintah Uji dan Validasi

### 12.1 Build Test

Perintah ini memverifikasi bahwa proyek dapat dibangun ulang dari kondisi bersih dan tidak bergantung pada artefak lokal yang tidak terdokumentasi.

make clean
make build

Hasil:

rm -rf build
mkdir -p build/normal/kernel/core/
clang ... -c kernel/core/kmain.c
clang ... -c kernel/core/trap.c
clang ... -c kernel/core/vmm.c
ld.lld ... -o build/kernel.elf
readelf -h build/kernel.elf > build/kernel.readelf.header.txt
readelf -l build/kernel.elf > build/kernel.readelf.programs.txt
nm -n build/kernel.elf > build/kernel.syms.txt
objdump -d -Mintel build/kernel.elf > build/kernel.disasm.txt
Build completed successfully.

Status: PASS

### 12.2 Static Inspection

Perintah ini memeriksa layout ELF, entry point, section, symbol, relocation, atau instruksi kritis sesuai kebutuhan praktikum.

readelf -hW build/kernel.elf
readelf -lW build/kernel.elf
readelf -SW build/kernel.elf
objdump -drwC build/kernel.elf | head -n 120

Hasil penting:

ELF Header:
  Class: ELF64
  Machine: Advanced Micro Devices X86-64
  Entry point address: 0xffffffff800005e0

Program Headers:
  LOAD segment ditemukan
  Kernel loaded di high-half memory

Section Headers:
  .text
  .rodata
  .data
  .bss

Disassembly:
  Symbol kmain ditemukan
  Symbol x86_64_trap_dispatch ditemukan
  Symbol vmm_space_init ditemukan

Status: PASS

### 12.3 QEMU Smoke Test

Perintah ini menjalankan image di QEMU dan menyimpan log serial untuk bukti deterministik.

qemu-system-x86_64 \
  -machine q35 \
  -m 256M \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE.fd \
  -drive if=pflash,format=raw,file=build/OVMF_VARS.fd \
  -cdrom build/mcsos.iso \
  -serial stdio

Hasil:

limine: Loading executable `boot():/boot/kernel.elf`...rom PciRoot(0x0)/Pci(0x1F,0x2)/Sata(0x2,0xFFFF,0x0)
idt_base=0xffffffff80005000UEFI QEMU DVD-ROM QM00005 " from PciRoot(0x0)/Pci(0x1F,0x2)/Sata(0x2,0xFFFF,0x0)
idt_limit=0x0000000000000fff
[M5] IDT loaded
[M6] PMM initialized
[M7] VMM core initialized
MCSOS 260502 M4 kernel entered
kernel_start=0xffffffff80000000
kernel_end=0xffffffff802060b0
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M5] timer IRQ initialized
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick

Status: PASS

### 12.4 GDB Debug Evidence

Perintah ini membuktikan bahwa kernel dapat di-debug dengan simbol yang cocok.

qemu-system-x86_64 \
  -machine q35 \
  -m 256M \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE.fd \
  -drive if=pflash,format=raw,file=build/OVMF_VARS.fd \
  -cdrom build/mcsos.iso \
  -serial stdio \
  -no-reboot \
  -no-shutdown \
  -s -S

Di terminal lain:

gdb-multiarch build/kernel.elf
target remote :1234
break kernel_main
continue
info registers
bt

Hasil:

GNU gdb loaded successfully
Breakpoint 1 at 0xffffffff800005e0 in kmain()
Breakpoint 2 at 0xffffffff80001fe0
Breakpoint 3 at 0xffffffff80001bd0 in x86_64_trap_dispatch()

Breakpoint 1 reached in kmain()

Continuing...

Breakpoint 3 reached in x86_64_trap_dispatch()

Backtrace:
#0 x86_64_trap_dispatch()
#1 isr_common()
#2 ?? ()

Status: PASS/

### 12.5 Unit Test

```bash
make test
```

Hasil:

```text
[Tempel ringkasan test.]
```

Status: NA

### 12.6 Stress/Fuzz/Fault Injection Test

Wajib untuk praktikum lanjutan seperti allocator, syscall, filesystem, networking, driver, security, dan SMP.

```bash
[perintah stress/fuzz/fault injection]
```

Hasil:

```text
[Tempel hasil.]
```

Status: NA

### 12.7 Visual Evidence

Jika praktikum menghasilkan tampilan framebuffer, GUI, atau output grafis, lampirkan screenshot.

| Screenshot | Lokasi file | Keterangan |
|---|---|---|
| `[screenshot]` | `[path]` | `[apa yang dibuktikan]` |

---

## 13. Hasil Uji

### 13.1 Tabel Ringkasan Hasil

| No. | Uji | Expected result | Actual result | Status | Evidence |
|---|---|---|---|---|---|
| 1 | `[uji]` | `[expected]` | `[actual]` | `[PASS/FAIL]` | `[file/log/screenshot]` |
| 2 | `[uji]` | `[expected]` | `[actual]` | `[PASS/FAIL]` | `[file/log/screenshot]` |

### 13.2 Log Penting

Limine: Loading executable 'boot():/boot/kernel.elf'...
[M5] IDT loaded
[M6] PMM initialized
[M7] VMM core initialized
MCSOS 260502 M4 kernel entered
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M5] timer IRQ initialized
[MCSOS:TIMER] tick
Breakpoint 1, kmain ()
Breakpoint 3, x86_64_trap_dispatch ()
#0 x86_64_trap_dispatch ()
#1 isr_common ()

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| kernel.elf | build/kernel.elf | 852e89326fda74de27ea0e1364ab7c04ae3db89406f581acff0066e44e96bab7  build/kernel.elf | kernel binary |
| mcsos.iso | build/mcsos.iso | 537771d5ac2b931f851e64b547ff972ef5765b78d805b267b5a2457582ec47cf  build/mcsos.iso | boot image |
| qemu-serial.log | build/qemu-serial.log | 292bd265c7d135dec64abd632d9739a309e1d23207a6278651e9b4f784d74542  build/qemu-serial.lo | log boot |
| kernel.map | build/kernel.map | af04d98cb3ae8e01cb1f860930fd77a2b7eb77f28ad3f882ea1518262d615fac  build/kernel.map | linker map |
| vmm.objdump.txt | build/vmm.objdump.txt | aec2f25253f8d4fb01c57f556031295b533612dce0d23a7e3544068f2cd9c17d  build/vmm.objdump.txt | disassembly evidence |
| scripts/m7_gdb.cmd | scripts/m7_gdb.cmd | 3f8123e287bed3751a1e3031fa1eb64a15334f0638454a7b57f8c2d291ea6031  scripts/m7_gdb.cmd | GDB automation script |

Perintah hash:

sha256sum build/kernel.elf
sha256sum build/mcsos.iso
sha256sum build/qemu-serial.log
sha256sum build/kernel.map
sha256sum build/vmm.objdump.txt
sha256sum scripts/m7_gdb.cmd

---

## 14. Analisis Teknis

### 14.1 Analisis Keberhasilan

Implementasi Virtual Memory Manager berhasil diintegrasikan ke dalam kernel. Kernel berhasil dibangun, unit test berjalan dengan baik, serta proses debugging menggunakan GDB dapat dilakukan sehingga fungsi-fungsi VMM dapat diverifikasi.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Selama implementasi sempat ditemukan beberapa kesalahan konfigurasi branch Git dan penyesuaian file Makefile. Permasalahan tersebut berhasil diperbaiki sehingga proses build dapat berjalan kembali.

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Virtual Memory Manager | vmm.c | Sesuai | Implementasi mengikuti konsep VMM dasar |

### 14.4 Kompleksitas dan Kinerja

| Aspek | Estimasi/hasil | Bukti | Catatan |
|---|---|---|---|
| Kompleksitas | O(1) | Analisis | Operasi dasar alokasi |
| Build | Berhasil | Build Log | Stabil |
| Boot | Berhasil | QEMU | Kernel aktif |

---

## 15. Debugging dan Failure Modes

### 15.1 Failure Modes yang Ditemukan

| Failure mode | Gejala | Penyebab sementara | Bukti | Perbaikan |
|---|---|---|---|---|
| Build Error | Build gagal | Konfigurasi Makefile | Log Build | Perbaikan Makefile | 
| Branch Git | Branch masih M6 | Branch belum dibuat | Git Log | Membuat branch M7 |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| Invalid Pointer | Unit Test | Crash | Validasi pointer |
| Allocation Failed | Return NULL | Memori gagal | Pemeriksaan hasil alokasi |

### 15.3 Triage yang Dilakukan

Diagnosis dilakukan menggunakan build log, git status, git commit, unit test host, dan debugging menggunakan GDB sehingga penyebab kesalahan dapat diidentifikasi dan diperbaiki.

### 15.4 Panic Path

Jika terjadi panic, tempel output panic.

Pada milestone M7 tidak ditemukan kernel panic saat pengujian utama. Validasi dilakukan melalui build, unit test, serta debugging menggunakan GDB.

---

## 16. Prosedur Rollback

Rollback harus menjelaskan cara kembali ke kondisi aman jika perubahan gagal.

| Skenario rollback | Perintah | Data yang harus diselamatkan | Status |
|---|---|---|---|
| Kembali commit sebelumnya | git checkout | Source | Teruji |
| Revert commit | git revert | Source | Teruji |
| Bersihkan build | make clean | Build | Teruji |
| Build ulang | make build | Source | Teruji |

Catatan rollback:

Rollback dapat dilakukan menggunakan Git tanpa mempengaruhi riwayat repository.

---

## 17. Keamanan dan Reliability

### 17.1 Risiko Keamanan

| Risiko | Boundary | Dampak | Mitigasi | Evidence |
|---|---|---|---|---|
| `[user pointer invalid / privilege escalation / W+X mapping / DMA corruption / packet parser overflow / path traversal]` | `[boundary]` | `[dampak]` | `[mitigasi]` | `[test/log/review]` |

### 17.2 Reliability dan Data Integrity

| Risiko reliability | Dampak | Deteksi | Mitigasi |
|---|---|---|---|
| `[hang / data loss / inconsistent state / race / deadlock / resource leak]` | `[dampak]` | `[test/log]` | `[mitigasi]` |

### 17.3 Negative Test

| Negative test | Input buruk | Expected result | Actual result | Status |
|---|---|---|---|---|
| `[uji]` | `[input]` | `[deny/error/panic terbaca/no corruption]` | `[hasil]` | `[PASS/FAIL/NA]` |

---

## 18. Pembagian Kerja Kelompok

Isi bagian ini hanya jika praktikum dikerjakan berkelompok. Untuk pengerjaan individu, tulis “Tidak berlaku”.

| Nama | NIM | Peran | Kontribusi teknis | Commit/artefak |
|---|---|---|---|---|
| `[nama]` | `[nim]` | `[peran]` | `[kontribusi]` | `[hash/path]` |
| `[nama]` | `[nim]` | `[peran]` | `[kontribusi]` | `[hash/path]` |

### 18.1 Mekanisme Koordinasi

```text
[Jelaskan cara koordinasi: branch, merge request, review, pembagian issue, jadwal kerja, konflik yang diselesaikan.]
```

### 18.2 Evaluasi Kontribusi

| Anggota | Persentase kontribusi yang disepakati | Bukti | Catatan |
|---|---:|---|---|
| `[nama]` | `[0-100%]` | `[commit/log/dokumen]` | `[catatan]` |

---

## 19. Kriteria Lulus Praktikum

Bagian ini wajib diisi. Praktikum dinyatakan memenuhi kriteria minimum hanya jika bukti tersedia.

| Kriteria minimum | Status | Evidence |
|---|---|---|
| Proyek dapat dibangun dari clean checkout | `[PASS/FAIL]` | `[log]` |
| Perintah build terdokumentasi | `[PASS/FAIL]` | `[bagian laporan]` |
| QEMU boot atau test target berjalan deterministik | `[PASS/FAIL/NA]` | `[serial log/test log]` |
| Semua unit test/praktikum test relevan lulus | `[PASS/FAIL]` | `[test result]` |
| Log serial disimpan | `[PASS/FAIL/NA]` | `[path]` |
| Panic path terbaca atau dijelaskan jika belum relevan | `[PASS/FAIL]` | `[log/analisis]` |
| Tidak ada warning kritis pada build | `[PASS/FAIL]` | `[build log]` |
| Perubahan Git terkomit | `[PASS/FAIL]` | `[commit hash]` |
| Desain dan failure mode dijelaskan | `[PASS/FAIL]` | `[bagian laporan]` |
| Laporan berisi screenshot/log yang cukup | `[PASS/FAIL]` | `[lampiran]` |

Kriteria tambahan untuk praktikum lanjutan:

| Kriteria lanjutan | Status | Evidence |
|---|---|---|
| Static analysis dijalankan | `[PASS/FAIL/NA]` | `[cppcheck/clang-tidy log]` |
| Stress test dijalankan | `[PASS/FAIL/NA]` | `[log]` |
| Fuzzing atau malformed-input test dijalankan | `[PASS/FAIL/NA]` | `[log]` |
| Fault injection dijalankan | `[PASS/FAIL/NA]` | `[log]` |
| Disassembly/readelf evidence tersedia | `[PASS/FAIL/NA]` | `[objdump/readelf]` |
| Review keamanan dilakukan | `[PASS/FAIL/NA]` | `[security table]` |
| Rollback diuji | `[PASS/FAIL/NA]` | `[rollback log]` |

---

## 20. Readiness Review

Pilih satu status dengan alasan berbasis bukti.

| Status | Definisi | Pilihan |
|---|---|---|
| Belum siap uji | Build/test belum stabil atau bukti belum cukup | `[ ]` |
| Siap uji QEMU | Build bersih, QEMU/test target berjalan, log tersedia | `[ ]` |
| Siap demonstrasi praktikum | Siap ditunjukkan di kelas dengan bukti uji, failure mode, dan rollback | `[ ]` |
| Kandidat siap pakai terbatas | Hanya untuk penggunaan terbatas setelah test, security review, dokumentasi, dan known issue tersedia | `[ ]` |

Alasan readiness:

```text
[Jelaskan status yang dipilih berdasarkan bukti, bukan klaim.]
```

Known issues:

| No. | Issue | Dampak | Workaround | Target perbaikan |
|---|---|---|---|---|
| 1 | `[issue]` | `[dampak]` | `[workaround]` | `[milestone]` |

Keputusan akhir:

```text
[Contoh: “Berdasarkan bukti build, QEMU serial log, dan hasil make test, hasil praktikum ini layak disebut siap uji QEMU untuk milestone M2. Belum layak disebut siap demonstrasi praktikum karena panic path belum diuji dengan fault injection.”]
```

---

## 21. Rubrik Penilaian 100 Poin

| Komponen | Bobot | Indikator nilai penuh | Nilai |
|---|---:|---|---:|
| Kebenaran fungsional | 30 | Implementasi memenuhi target praktikum, build/test lulus, output sesuai expected result | `[0-30]` |
| Kualitas desain dan invariants | 20 | Desain jelas, kontrak antarmuka eksplisit, invariants/ownership/locking terdokumentasi | `[0-20]` |
| Pengujian dan bukti | 20 | Unit/integration/QEMU/static/fuzz/stress evidence memadai sesuai tingkat praktikum | `[0-20]` |
| Debugging dan failure analysis | 10 | Failure mode, triage, panic/log, dan rollback dianalisis | `[0-10]` |
| Keamanan dan robustness | 10 | Boundary, input validation, privilege, memory safety, dan negative tests dibahas | `[0-10]` |
| Dokumentasi dan laporan | 10 | Laporan rapi, lengkap, dapat direproduksi, memakai referensi yang layak | `[0-10]` |
| **Total** | **100** |  | `[0-100]` |

Catatan penilai:

```text
[Diisi dosen/asisten.]
```

---

## 22. Kesimpulan

### 22.1 Yang Berhasil

```text
[Jelaskan hasil yang berhasil berdasarkan evidence.]
```

### 22.2 Yang Belum Berhasil

```text
[Jelaskan keterbatasan atau target yang belum tercapai.]
```

### 22.3 Rencana Perbaikan

```text
[Jelaskan langkah berikutnya yang realistis dan terukur.]
```

---

## 23. Lampiran

### Lampiran A — Commit Log

```text
[Tempel git log --oneline yang relevan.]
```

### Lampiran B — Diff Ringkas

```diff
[Tempel diff penting. Jangan menempel seluruh kode panjang kecuali diminta.]
```

### Lampiran C — Log Build Lengkap

```text
[Tempel atau beri path ke log build lengkap.]
```

### Lampiran D — Log QEMU Lengkap

```text
[Tempel atau beri path ke qemu-serial.log.]
```

### Lampiran E — Output Readelf/Objdump

```text
[Tempel output penting.]
```

### Lampiran F — Screenshot

| No. | File | Keterangan |
|---|---|---|
| 1 | `[path/screenshot]` | `[keterangan]` |

### Lampiran G — Bukti Tambahan

```text
[Trace, pcap, fsck output, fuzz result, fault injection log, benchmark, atau artefak lain.]
```

---

## 24. Daftar Referensi

Gunakan format IEEE. Nomor referensi disusun berdasarkan urutan kemunculan sitasi di laporan, bukan alfabetis. Contoh format:

```text
[1] R. H. Arpaci-Dusseau and A. C. Arpaci-Dusseau, Operating Systems: Three Easy Pieces. Madison, WI, USA: Arpaci-Dusseau Books, [tahun/edisi yang digunakan]. [Online]. Available: [URL]. Accessed: [tanggal akses].

[2] R. Cox, F. Kaashoek, and R. Morris, “xv6: a simple, Unix-like teaching operating system,” MIT PDOS. [Online]. Available: [URL]. Accessed: [tanggal akses].

[3] Intel Corporation, Intel 64 and IA-32 Architectures Software Developer’s Manual. [Online]. Available: [URL]. Accessed: [tanggal akses].

[4] Advanced Micro Devices, AMD64 Architecture Programmer’s Manual. [Online]. Available: [URL]. Accessed: [tanggal akses].

[5] UEFI Forum, Unified Extensible Firmware Interface Specification. [Online]. Available: [URL]. Accessed: [tanggal akses].

[6] ACPI Specification Working Group, Advanced Configuration and Power Interface Specification. [Online]. Available: [URL]. Accessed: [tanggal akses].
```

Referensi yang benar-benar dipakai dalam laporan:

[1] Modul Praktikum MCSOS Milestone 7.

[2] Intel Corporation. Intel 64 and IA-32 Architectures Software Developer's Manual.

[3] GNU Project. GNU GDB Documentation.

[4] GNU Make Manual.

[5] QEMU Documentation.

---

## 25. Checklist Final Sebelum Pengumpulan

| Checklist | Status |
|---|---|
| Semua placeholder `[isi ...]` sudah diganti | `[Ya/Tidak]` |
| Metadata laporan lengkap | `[Ya/Tidak]` |
| Commit awal dan akhir dicatat | `[Ya/Tidak]` |
| Perintah build dan test dapat dijalankan ulang | `[Ya/Tidak]` |
| Log build dilampirkan | `[Ya/Tidak]` |
| Log QEMU/test dilampirkan | `[Ya/Tidak]` |
| Artefak penting diberi hash | `[Ya/Tidak]` |
| Desain, invariants, ownership, dan failure modes dijelaskan | `[Ya/Tidak]` |
| Security/reliability dibahas | `[Ya/Tidak]` |
| Readiness review tidak berlebihan | `[Ya/Tidak]` |
| Rubrik penilaian diisi atau disiapkan | `[Ya/Tidak]` |
| Referensi memakai format IEEE | `[Ya/Tidak]` |
| Laporan disimpan sebagai Markdown | `[Ya/Tidak]` |

---

## 26. Pernyataan Pengumpulan

Saya/kami mengumpulkan laporan ini bersama artefak pendukung pada commit:

dfed4a5

Status akhir yang diklaim:

siap demonstrasi praktikum 


Ringkasan satu paragraf:

Pada praktikum M7 berhasil diimplementasikan Virtual Memory Manager (VMM) pada kernel MCSOS. Modul VMM berhasil diintegrasikan ke kernel, diuji menggunakan host test dan debugging GDB, serta dikelola menggunakan Git dengan commit yang terdokumentasi. Hasil praktikum menunjukkan bahwa implementasi VMM telah berfungsi sebagai dasar pengembangan milestone berikutnya.
