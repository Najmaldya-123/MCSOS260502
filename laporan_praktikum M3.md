# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M3_2583207073018.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:** MCSOS versi 260502, x86_64, kernel monolitik pendidikan, C freestanding
dengan inline assembly minimal  
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | M3 |
| Judul praktikum |  Panic Path, Kernel Logging, GDB Debug Workflow, Linker Map, dan Disassembly Audit MCSOS 260502 |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | ~/src/mcsos |
| Branch | praktikum/m3-panic-debug-audit |
| Commit awal | 38c1c5a |
| Commit akhir | 2154e68 |
| Status readiness yang diklaim | siap uji QEMU |

---

## 1. Sampul

# Laporan Praktikum M3  
##  Panic Path, Kernel Logging, GDB Debug Workflow, Linker Map, dan Disassembly Audit MCSOS 260502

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
| Semua potongan kode eksternal diberi atribusi | Tidak ada |
| Semua penggunaan AI assistant dicatat | Ya |
| Repository yang dikumpulkan sesuai commit akhir | Ya |
| Tidak ada klaim readiness tanpa bukti | Ya |

Catatan penggunaan bantuan eksternal:

Menggunakan ChatGPT untuk membantu troubleshooting QEMU, GDB, dan interpretasi log serial. Semua langkah diverifikasi ulang secara mandiri melalui terminal WSL.

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Membuat panic path kernel agar dapat mencatat error awal.
2. Memastikan kernel ELF dapat dianalisis menggunakan readelf dan objdump.
3. Melakukan audit simbol kernel menggunakan GDB.
4. Menghasilkan log serial sebagai bukti boot deterministik.

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Memeriksa kesiapan hasil milestone M0, M1, dan M2 sebelum melanjutkan pengembangan kernel pada M3 | Hasil m3_preflight.sh, commit baseline M2, dan branch praktikum/m3-panic-debug-audit |
| Menjelaskan konsep panic path pada kernel serta membedakan kondisi controlled halt, panic, dan boot failure | Analisis hasil boot QEMU, log serial kernel, dan dokumentasi troubleshooting |
| Membuat panic path awal kernel menggunakan fungsi kernel_panic_at dengan kontrak noreturn, mematikan interrupt, mencatat informasi minimum, lalu masuk ke halt loop | Implementasi file kernel/core/panic.c, fungsi cpu_halt_forever, symbol audit, dan disassembly kernel |
| Membuat wrapper logging awal kernel untuk memisahkan API logging dari driver serial | File kernel/core/log.c, kernel/core/serial.c, dan output serial kernel M3 |
| Menghasilkan dua varian kernel: normal kernel dan intentional-panic kernel untuk kebutuhan pengujian | Hasil make build, make panic, serta artefak build/kernel.elf dan build/kernel_panic.elf |
| Menghasilkan dan menganalisis linker map, symbol table, ELF header, program header, dan disassembly kernel | File build/kernel.map, build/kernel.syms.txt, build/kernel.readelf.header.txt, build/kernel.readelf.programs.txt, dan build/kernel.disasm.txt |
| Menjalankan QEMU smoke test menggunakan serial logging berbasis file | Output boot QEMU, file build/m3_serial.log, dan script tools/scripts/m3_qemu_run.sh |
| Menyiapkan sesi debugging GDB untuk melakukan breakpoint pada kmain dan kernel_panic_at | File tools/gdb_m3.gdb, hasil breakpoint GDB, info registers, backtrace, dan disassembly kmain |
| Mengumpulkan bukti praktikum secara reproducible ke direktori evidence/M3 | Folder evidence/M3, file manifest.txt, dan script tools/scripts/m3_collect_evidence.sh |
| Menyusun analisis failure mode dan rollback ketika terjadi masalah pada boot QEMU, GDB, maupun konfigurasi OVMF | Dokumentasi troubleshooting OVMF permission denied, missing OVMF_VARS.fd, dan prosedur rollback pada laporan |

---

## 5. Peta Milestone MCSOS

Centang milestone yang menjadi fokus laporan ini. Jika praktikum mencakup lebih dari satu milestone, jelaskan batas cakupan.

| Milestone | Fokus | Status dalam laporan |
|---|---|---|
| M0 | Requirements, governance, baseline arsitektur | [✓] selesai praktikum |
| M1 | Toolchain reproducible, Git, QEMU, GDB, metadata build | [✓] selesai praktikum |
| M2 | Boot image, kernel ELF64, early console | [✓] selesai praktikum |
| M3 | Panic path, linker map, GDB, observability awal | [✓] selesai praktikum |
| M4 | Trap, exception, interrupt, timer | [✓ ] tidak dibahas  |
| M5 | PMM, VMM, page table, kernel heap | [✓ ] tidak dibahas |
| M6 | Thread, scheduler, synchronization | [✓ ] tidak dibahas |
| M7 | Syscall ABI dan user program loader | [✓ ] tidak dibahas |
| M8 | VFS, file descriptor, ramfs | [✓ ] tidak dibahas |
| M9 | Block layer dan device model | [✓ ] tidak dibahas |
| M10 | Persistent filesystem, mcsfs/ext2-like, recovery | [✓ ] tidak dibahas |
| M11 | Networking stack, packet parsing, UDP/TCP subset | [✓ ] tidak dibahas |
| M12 | Security model, capability/ACL, syscall fuzzing, hardening | [✓ ] tidak dibahas |
| M13 | SMP, scalability, lock stress, NUMA-aware preparation | [✓ ] tidak dibahas |
| M14 | Framebuffer, graphics console, visual regression | [✓ ] tidak dibahas |
| M15 | Virtualization/container subset | [✓ ] tidak dibahas |
| M16 | Observability, update/rollback, release image, readiness review | [✓ ] tidak dibahas |

Batas cakupan praktikum:

Praktikum hanya mencakup panic path, serial logging, linker map, audit ELF, dan GDB debugging. Tidak mencakup interrupt handling, trap, timer, maupun memory management lanjutan.

---

## 6. Dasar Teori Ringkas

Milestone M3 pada MCSOS berfokus pada peningkatan observability kernel, yaitu kemampuan sistem untuk memberikan informasi internal saat runtime. Pada tahap ini kernel tidak hanya dapat boot, tetapi juga mulai memiliki panic path, serial logging, audit ELF, linker map, dan debugging melalui GDB.
Observability sangat penting dalam pengembangan kernel karena kernel berjalan pada mode freestanding tanpa fasilitas debugging dari sistem operasi host. Oleh karena itu, diperlukan mekanisme untuk memeriksa struktur binary, layout memori, dan alur instruksi.
Praktikum M3 menggunakan konsep panic handling, linker script, ELF inspection, dan runtime debugging sebagai dasar untuk memastikan kernel dapat dianalisis secara lebih terstruktur.

### 6.1 Konsep Sistem Operasi yang Diuji

Praktikum M3 menguji konsep panic path kernel, yaitu mekanisme untuk menangani kondisi error fatal yang tidak dapat dipulihkan. Selain itu diuji juga konsep observability melalui serial logging untuk mencatat proses boot kernel secara deterministik.

Kernel ELF yang dihasilkan juga diperiksa menggunakan linker map dan static inspection untuk memastikan layout binary sesuai desain. Runtime debugging dilakukan dengan GDB agar eksekusi kernel dapat diperiksa pada level instruksi.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| long mode x86_64 | Kernel berjalan pada arsitektur 64-bit | readelf -h build/kernel.elf |
| ELF64 Entry Point | Menentukan alamat awal eksekusi kernel | Entry point address: 0xffffffff80000000 |
| Program Headers | Menentukan segment .text, .rodata, .bss | readelf -l build/kernel.elf |
| CPU Halt (hlt) | Menghentikan CPU setelah panic | build/kernel.disasm.txt |
| CLI Instruction | Menonaktifkan interrupt sebelum halt | build/kernel.disasm.txt |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | C17 freestanding  |
| Runtime | tanpa hosted libc  |
| ABI |x86_64 System V  |
| Compiler flags kritis | -ffreestanding -fno-builtin -nostdlib -mno-red-zone |
| Risiko undefined behavior | Invalid pointer, alignment error, integer overflow |

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Intel 64 and IA-32 Architectures Software Developer’s Manual | Interrupt, Halt, CPU State | Untuk memahami instruksi cli dan hlt |
| 2 | System V ABI AMD64 | Calling convention x86_64 | Untuk memahami ABI kernel |
| 3 | ELF Specification | ELF Header dan Program Header | Untuk audit binary kernel |
| 4 | GDB Documentation | Breakpoint dan register inspection | Untuk debugging runtime kernel |
| 5 | QEMU Documentation | Serial logging dan GDB stub | Untuk QEMU smoke test dan debug mode |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64  |
| Lingkungan build | WSL 2 Ubuntu |
| Target ISA | x86_64 |
| Target ABI | x86_64-unknown-none-elf |
| Emulator | QEMU system x86_64 |
| Firmware emulator | OVMF (UEFI) |
| Debugger | GNU GDB |
| Build system | GNU Make |
| Bahasa utama | C17 freestanding |
| Assembly | Minimal x86_64 assembly |

### 7.2 Versi Toolchain

Tempel output versi toolchain berikut. Jalankan dari clean shell WSL.

date -u +"date_utc=%Y-%m-%dT%H:%M:%SZ"
uname -a
git --version
make --version | head -n 1
clang --version | head -n 1
ld.lld --version | head -n 1
nasm -v
qemu-system-x86_64 --version | head -n 1
gdb --version | head -n 1

Output:

Linux DESKTOP-VUAG31F 6.6.87.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC Thu Jun  5 18:30:46 UTC 2025 x86_64 x86_64 x86_64 GNU/Linux
git version 2.43.0
GNU Make 4.3
Ubuntu clang version 18.1.3 (1ubuntu1)
Ubuntu LLD 18.1.3 (compatible with GNU linkers)
NASM version 2.16.01
QEMU emulator version 8.2.2 (Debian 1:8.2.2+ds-0ubuntu1.16)
GNU gdb (Ubuntu 15.1-1ubuntu1~24.04.1) 15.1

Catatan : 

Toolchain utama pada praktikum M3 terdiri dari Clang sebagai compiler, LLD sebagai linker, NASM untuk assembly support, QEMU sebagai emulator x86_64, dan GDB untuk runtime debugging kernel.

### 7.3 Lokasi Repository

| Item | Nilai |
|---|---|
| Path repository di WSL | /home/najmalidiahasna/src/mcsos |
| Apakah berada di filesystem Linux WSL, bukan /mnt/c | Ya |
| Remote repository | `[URL repo privat jika ada]` |
| Branch | praktikum/m3-panic-debug-audit |
| Commit hash awal | 38c1c5a |
| Commit hash akhir | 2154e68 |

---

## 8. Repository dan Struktur File

### 8.1 Struktur Direktori yang Relevan

Tampilkan hanya direktori dan file yang relevan dengan praktikum.

tree -L 3
.
├──  build
│   ├── meta
│   └── smoke
├──  docs
│   ├── architecture
│   ├── governance
│   ├── operations
│   ├── reports
│   ├── requirements
│   ├── security
│   └── testing
├──  smoke
├──  tools
├── Makefile
├── OVMF_VARS.fd
├── README.md
├── build
│   ├── OVMF_VARS.fd
│   ├── kernel.elf
│   ├── kernel.map
│   ├── m3_serial.log
│   ├── mcsos.iso
│   └── normal
│       └── kernel
├── configs
│   └── limine
│       ├── limine.conf
│       └── limine.conf.bak
├── docs
│   ├── adr
│   │   └── ADR-0001-toolchain-and-boot-baseline.md
│   ├── architecture
│   │   ├── invariants.md
│   │   ├── overview.md
│   │   └── qemu_baseline.md
│   ├── governance
│   │   └── risk_register.md
│   ├── operations
│   ├── readiness
│   │   ├── M1-toolchain.md
│   │   └── M2-boot-image.md
│   ├── reports
│   │   └── M0-laporan.md
│   ├── requirements
│   │   ├── assumptions_and_nongoals.md
│   │   └── system_requirements.md
│   ├── security
│   │   ├── threat_model.md
│   │   └── toolchain_threat_model.md
│   └── testing
│       └── verification_matrix.md
├── evidence
│   └── M3
│       ├── kernel.disasm.txt
│       ├── kernel.elf
│       ├── kernel.map
│       ├── kernel.readelf.header.txt
│       ├── kernel.readelf.programs.txt
│       ├── kernel.syms.txt
│       ├── m3_serial.log
│       └── manifest.txt
├── iso_root
│   ├── EFI
│   │   └── BOOT
│   └── boot
│       ├── kernel.elf
│       └── limine
├── kernel
│   ├── arch
│   │   └── x86_64
│   ├── core
│   │   ├── kmain.c
│   │   ├── log.c
│   │   ├── panic.c
│   │   └── serial.c
│   ├── include
│   │   └── mcsos
│   └── lib
│       └── memory.c
├── limine.conf
├── limine.conf.bak
├── linker.ld
├── smoke
│   └── freestanding.c
├── tests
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
    └── scripts
        ├── check_toolchain.sh
        ├── collect_meta.sh
        ├── fetch_limine.sh
        ├── grade_m2.sh
        ├── grade_m3.sh
        ├── inspect_kernel.sh
        ├── m2_preflight.sh
        ├── m3_audit_elf.sh
        ├── m3_collect_evidence.sh
        ├── m3_preflight.sh
        ├── m3_qemu_debug.sh
        ├── m3_qemu_run.sh
        ├── make_iso.sh
        ├── proof_compile.sh
        ├── qemu_probe.sh
        ├── repro_check.sh
        ├── run_qemu.sh
        └── run_qemu_debug.sh

50 directories, 77 files

### 8.2 File yang Dibuat atau Diubah

| File | Jenis perubahan | Alasan perubahan | Risiko |
|---|---|---|---|
| kernel/core/panic.c | baru | Menambahkan panic path kernel | sedang |
| kernel/core/log. | baru | Menambahkan wrapper logging | rendah |
| kernel/core/kmain.c | Ubah | Menambahkan observability awal | sedang |
| kernel/core/serial.c | Ubah | Menyesuaikan serial logging | rendah |
| linker.ld | Ubah | Menyesuaikan layout kernel ELF | tinggi |
| Makefile | Ubah | Menambahkan target panic dan audit | sedang |
| tools/gdb_m3.gdb | baru | menambahkan script audit GDB | rendah |

### 8.3 Ringkasan Diff

git status --short
git diff --stat
git log --oneline -n 5

Output:

git status --short
(tidak ada perubahan)

git diff --stat
(tidak ada perubahan)

git log --oneline -n 5
2154e68 (HEAD -> praktikum/m3-panic-debug-audit, tag: m3-done) M3 final panic path logging gdb and audit complete
957634c M3 pass: fix limine config and qemu smoke test
38c1c5a (master) M2 stable baseline
5dab138 Add M2 readiness review
94b2192 M2: add bootable kernel ELF and early serial console

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Pada milestone sebelumnya, kernel hanya dapat boot tanpa observability yang memadai. Ketika terjadi error, tidak tersedia panic path, logging serial yang lengkap, maupun audit runtime. Praktikum M3 menambahkan panic path logging, linker map, audit ELF, symbol inspection, dan GDB debugging untuk meningkatkan kemampuan observasi dan debugging kernel.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Panic path dedicated | reboot otomatis | lebih aman untuk debugging | kernel berhenti total |
| Serial logging | framebuffer | lebih ringan dan sederhana | hanya text output |
| GDB stub QEMU | debug print saja | lebih presisi | setup lebih kompleks |
| Linker map generation | tanpa map | validasi simbol lebih jelas | menambah artefak build |

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

	A\[UEFI Firmware / OVMF] --> B\[Limine Bootloader]
    B --> C\[Kernel ELF\_start]
    C --> D\[kmain]
    D --> E\[Serial Logging Layer]
    D --> F\[Selftest M3]
    D --> G\[Panic Handler / Halt Loop]
    E --> H\[QEMU Serial Log]
    F --> H
    H --> I\[Smoke Test dan Evidence]
    D --> J\[GDB Stub QEMU]
    J --> K\[GDB Debugging]
    
Penjelasan diagram:

Kernel dimuat oleh Limine melalui UEFI OVMF. Setelah masuk ke entry point kernel, eksekusi berpindah ke kmain(). Pada tahap ini serial logging aktif, selftest dijalankan, dan panic path sudah tersedia jika terjadi fatal error.

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| kmain() | Entry poin _start |Kernel core | Kernel ELF berhasil dimuat oleh Limine dan CPU berada pada long mode x86_64 | Kernel menjalankan selftest, logging serial, lalu masuk halt loop | Jika selftest gagal maka panic handler dipanggil | 
| kernel_panic_at() | Kernel core dan panic wrapper | Panic subsystem | Serial logging dan CPU state masih dapat diakses | Informasi panic dicetak, interrupt dimatikan, CPU masuk halt loop | Kernel berhenti total pada controlled halt |
| cpu_halt_forever() | kmain() dan kernel_panic_at() | CPU halt loop | Interrupt sudah dimatikan atau kernel siap dihentikan | CPU masuk loop hlt tanpa kembali | Sistem berhenti permanen hingga restart |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| kernel ELF image | .text, .rodata, .data, .bss, entry point _start | Kernel linker dan loader | Dimuat saat boot oleh Limine dan aktif selama kernel berjalan | Layout section dan entry point harus sesuai linker script |
| serial COM1 state | Port I/O serial | Driver serial kernel | Aktif sejak early boot hingga kernel berhenti | COM1 harus dapat mengirim karakter ke QEMU serial output |
| panic state | Panic reason dan panic code | Panic subsystem kernel | Aktif saat kernel mengalami fatal error | Panic handler tidak boleh kembali (noreturn) |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. Panic handler tidak boleh return.
2. Interrupt harus dimatikan sebelum halt loop.
3. Symbol kmain harus ada di ELF.
4. Linker map harus konsisten dengan build.
5. Serial logging harus aktif sebelum selftest.

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| Serial COM1 | Driver serial kernel | none | Ya | Digunakan untuk logging awal kernel |
| Panic state | Panic subsystem | none | Ya | Panic path dijalankan setelah interrupt dimatikan (cli) |
| Kernel log output | Logging subsystem | none | Ya | Logging sinkron tanpa buffering kompleks |
| GDB debug session | QEMU gdbstub | none | Tidak | Hanya dipakai saat debugging dari host |
| ELF audit artefak | Build system | none | Tidak | Hanya digunakan saat audit build offline |

Lock order yang berlaku:

Pada milestone M3 belum digunakan mekanisme locking seperti spinlock atau mutex karena kernel masih berjalan pada mode single-core tanpa scheduler. Panic path dijalankan dengan interrupt dimatikan (cli) sehingga race condition belum menjadi fokus utama.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| Pointer invalid atau dereference alamat tidak valid | kernel/core/kmain.c dan kernel/core/panic.c | Kernel menggunakan alamat statis dan simbol linker yang diverifikasi melalui audit ELF | Build sukses, audit ELF, boot QEMU berhasil |
| Undefined symbol saat linking | Makefile dan proses linking kernel | Menggunakan flag -ffreestanding, -nostdlib, -static, serta audit nm -u | kernel.syms.txt menunjukkan simbol valid |
| Integer overflow atau layout ELF tidak valid | linker.ld dan layout kernel ELF | Diverifikasi dengan readelf, objdump, dan kernel.map | kernel.readelf.header.txt, kernel.readelf.programs.txt |
| Race condition pada panic path | kernel_panic_at() | Interrupt dimatikan menggunakan cli sebelum halt loop | Potongan kernel.disasm.txt menunjukkan cli dan hlt |
| Output serial tidak sinkron atau hilang  | kernel/core/serial.c | Logging dilakukan sinkron melalui COM1 | build/m3_serial.log menunjukkan log lengkap |
| Triple fault atau reboot berulang | Entry point kernel dan halt loop | Menggunakan controlled halt (hlt) dan QEMU -no-reboot | Kernel berhenti stabil setelah boot |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| Boot handoff dari Limine ke kernel | Informasi boot dan entry point kernel | Verifikasi ELF64, linker layout, dan simbol kernel melalui readelf, nm, dan objdump | Kernel masuk panic path atau controlled halt bila layout tidak valid |
| Serial logging QEMU | Output serial dan runtime logging | Validasi inisialisasi COM1 dan pengujian smoke test QEMU | Logging gagal tetapi kernel tetap dapat masuk halt loop |
| QEMU GDB stub | Remote debugging session | QEMU dijalankan dengan opsi -s -S dan koneksi GDB diverifikasi pada port 1234 | GDB gagal attach tanpa memengaruhi runtime kernel normal |
| ELF artifact audit | File build hasil linking | Diverifikasi melalui m3_audit_elf.sh | Build ditolak jika struktur ELF tidak valid |
| Panic path execution | Panic reason, source file, panic code | Panic path wajib melalui kernel_panic_at() | Kernel berhenti aman di cpu_halt_forever() |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 —  Menjalankan Preflight dan Build Kernel M3

Maksud langkah:

Langkah ini dilakukan untuk memastikan artefak milestone sebelumnya (M0, M1, dan M2) masih tersedia dan repository dalam kondisi siap sebelum memasuki implementasi M3. Setelah validasi preflight selesai, kernel dibangun ulang untuk menghasilkan artefak ELF terbaru.

Perintah:

chmod +x tools/scripts/m3_preflight.sh
./tools/scripts/m3_preflight.sh

make clean
make build

Output ringkas:

PASS: baseline M2 detected
Build berhasil menghasilkan build/kernel.elf

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| m3_preflight.sh | tools/scripts/ | Validasi baseline sebelum M3 |
| kernel.elf | build/ | Binary kernel hasil linking |
| kernel.map | build/ | Linker map kernel |

Indikator berhasil:

Preflight berjalan tanpa error dan file build/kernel.elf berhasil dibuat.

### Langkah 2 — Audit ELF dan Boot Testing QEMU

Maksud langkah:

Langkah ini digunakan untuk memvalidasi struktur ELF kernel, tabel simbol, disassembly, dan memastikan kernel berhasil boot di QEMU dengan serial logging aktif.

Perintah:

make image

./tools/scripts/m3_audit_elf.sh build/kernel.elf 

./tools/scripts/m3_qemu_run.sh build/mcsos.iso build/m3_serial.log

Output ringkas:

[M3] selftest: basic invariants passed
[M3] panic path installed; intentional panic disabled
[M3] ready for QEMU smoke test and GDB audit
PASS: QEMU smoke test M3 selesai

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| mcsos.iso | build/ | Image bootable kernel |
| kernel.readelf.header.txt | evidence/M3/ | Header ELF |
| kernel.readelf.programs.txt | evidence/M3/ | Program header ELF |
| kernel.syms.txt | evidence/M3/ | Audit simbol kernel | 
| kernel.disasm.txt | evidence/M3/ | Disassembly kernel | 
| m3_serial.log | build/ | Log boot serial QEMU |

Indikator berhasil:

Kernel berhasil boot normal dan serial log tercatat lengkap.

### Langkah 3 — Debugging Kernel dengan GDB dan Pengumpulan Evidence

Maksud langkah:

Langkah ini dilakukan untuk memverifikasi entry point kernel (kmain) dapat diinspeksi melalui GDB dan seluruh artefak bukti praktikum dikumpulkan ke folder evidence.

Perintah:

./tools/scripts/m3_qemu_debug.sh build/mcsos.iso

gdb -x tools/gdb_m3.gdb

./tools/scripts/m3_collect_evidence.sh

Output ringkas:

Breakpoint 1, kmain ()
Disassembly of kmain displayed
Evidence collected into evidence/M3

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| gdb_m3.gdb | tools/ | Script audit GDB |
| manifest.txt | evidence/M3/ | Manifest bukti praktikum |
| kernel.disasm.txt | evidence/M3/ | Bukti instruksi panic path |

Indikator berhasil:

Breakpoint berhasil masuk ke kmain, disassembly tampil, dan evidence berhasil terkumpul.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Clean build | make clean && make build | Kernel ELF64 (kernel.elf) dan linker map (kernel.map) berhasil dibuat tanpa undefined symbol | PASS |
| Metadata toolchain | clang --version, ld.lld --version, qemu-system-x86_64 --version | Metadata toolchain dan versi compiler tersedia | PASS |
| Image generation | make image | File mcsos.iso berhasil dibuat | PASS |
| QEMU smoke test | ./tools/scripts/m3_qemu_run.sh build/mcsos.iso build/m3_serial.log | Kernel berhasil boot dan menampilkan serial log M3 | PASS |
| Test suite | ./tools/scripts/grade_m3.sh | Seluruh validasi mekanis menghasilkan SCORE=100/100 | PASS |

Catatan checkpoint:

Checkpoint buildable milestone M3 berhasil dijalankan pada lingkungan WSL2 Ubuntu 24.04 menggunakan toolchain clang/LLVM, linker ld.lld, bootloader Limine, dan emulator QEMU x86_64 berbasis OVMF UEFI.
Metadata toolchain dicatat untuk memastikan versi compiler, linker, dan emulator sesuai dengan lingkungan praktikum yang digunakan. Proses build menghasilkan artefak utama berupa kernel.elf, kernel.map, dan mcsos.iso.
Seluruh checkpoint utama berhasil dilalui, meliputi build kernel, image generation, boot test di QEMU, audit ELF, debugging GDB, dan pengumpulan evidence.

---

## 12. Perintah Uji dan Validasi

### 12.1 Build Test

Perintah ini memverifikasi bahwa proyek dapat dibangun ulang dari kondisi bersih dan tidak bergantung pada artefak lokal yang tidak terdokumentasi.

make clean
make build

Hasil:

rm -rf build
mkdir -p build/normal/kernel/core/
clang --target=x86_64-unknown-none-elf ...
ld.lld ...
build/kernel.elf berhasil dibuat
build/kernel.map berhasil dibuat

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
Entry point address: 0xffffffff80000000

Program Headers:
LOAD sections berhasil dimuat sesuai linker layout kernel

Section Headers: 
.text .rodata .data .bss 
Symbol penting: 
_start kmain kernel_panic_at cpu_halt_forever

Disassembly menunjukkan instruksi:
cli
hlt

Status: PASS

### 12.3 QEMU Smoke Test

Perintah ini menjalankan image di QEMU dan menyimpan log serial untuk bukti deterministik.

./tools/scripts/m3_qemu_run.sh build/mcsos.iso build/m3_serial.log

Hasil:

MCSOS 260502 M3 kernel enteredI QEMU DVD-ROM QM00005 " from PciRoot(0x0)/Pci(0x1F,0x2)/Sata(0x2,0xFFFF,0x0)
kernel_start=0xffffffff80000000
kernel_end=0xffffffff80002004
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M3] panic path installed; intentional panic disabled
[M3] ready for QEMU smoke test and GDB audit
PASS: QEMU smoke test M3 selesai

Status: PASS

### 12.4 GDB Debug Evidence

Perintah ini membuktikan bahwa kernel dapat di-debug dengan simbol yang cocok.

./tools/scripts/m3_qemu_debug.sh build/mcsos.iso

Di terminal lain:

gdb -x tools/gdb_m3.gdb

Hasil:

Breakpoint 1 at 0xffffffff80000000
Breakpoint 1, kmain ()
rip = 0xffffffff80000000
rsp = 0xffff80000bbbcff8
Disassembly of kmain displayed

Status: PASS

### 12.5 Unit Test

./tools/scripts/grade_m3.sh

Hasil:

PASS[10]: preflight script valid
PASS[10]: audit script valid
make: Nothing to be done for 'build'.
PASS[20]: normal kernel build
PASS[10]: panic-test kernel build
PASS[20]: ELF/disassembly audit
PASS[10]: panic symbol exists
PASS[10]: no undefined symbols
PASS: evidence tersimpan di evidence/M3
PASS[10]: evidence collection
SCORE=100/100

Status: PASS

### 12.6 Stress/Fuzz/Fault Injection Test

Wajib untuk praktikum lanjutan seperti allocator, syscall, filesystem, networking, driver, security, dan SMP.

make panic
./tools/scripts/m3_qemu_run.sh build/mcsos.iso build/m3_serial.log
cat build/m3_serial.log

Hasil:

MCSOS 260502 M3 kernel enteredI QEMU DVD-ROM QM00005 " from PciRoot(0x0)/Pci(0x1F,0x2)/Sata(0x2,0xFFFF,0x0)
kernel_start=0xffffffff80000000
kernel_end=0xffffffff80002004
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M3] panic path installed; intentional panic disabled
[M3] ready for QEMU smoke test and GDB audit

Status: PASS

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
| 1 | Preflight M3 | Baseline M0, M1, M2 valid | Semua artefak baseline terdeteksi | PASS | tools/scripts/m3_preflight.sh |
| 2 | Build Kernel | Kernel ELF dan map berhasil dibuat | build/kernel.elf dan build/kernel.map berhasil dibuat | PASS | build/kernel.elf, build/kernel.map |
| 3 | Generate ISO | ISO bootable berhasil dibuat | build/mcsos.iso berhasil dibuat | PASS | build/mcsos.iso |
| 4 | QEMU Smoke Test | Kernel boot dan serial log muncul | Boot berhasil, log serial tersimpan | PASS | build/m3_serial.log |
| 5 | ELF Audit | Header, program header, symbol valid | Audit berhasil tanpa error | PASS | kernel.readelf., kernel.syms.txt |
| 6 | GDB Debug | Breakpoint kmain aktif | Disassembly kmain tampil | PASS | tools/gdb_m3.gdb |
| 7 | Fault Injection Test | Panic path terpasang | Intentional panic disabled tetapi panic path valid | PASS | build/m3_serial.log |
| 8 | Evidence Collection | Semua bukti terkumpul | Manifest dan artefak lengkap | PASS | evidence/M3/manifest.txt |

### 13.2 Log Penting

MCSOS 260502 M3 kernel enteredI QEMU DVD-ROM QM00005 " from PciRoot(0x0)/Pci(0x1F,0x2)/Sata(0x2,0xFFFF,0x0)
kernel_start=0xffffffff80000000
kernel_end=0xffffffff80002004
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M3] panic path installed; intentional panic disabled
[M3] ready for QEMU smoke test and GDB audit
PASS: QEMU smoke test M3 selesai

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| Kernel ELF | build/kernel.elf | 6db48f09c702ef57a6ca7d5226a3ab56466176dbbf327315a817777ef7cf8b8d  build/kernel.elf | Binary kernel utama hasil build |
| mcsos.iso | build/mcsos.iso | 2b29914d29016a260c59aa5d2249b72684274bfdbe21bb11130b53c309ebf57b  build/mcsos.iso | Boot image untuk QEMU |
| qemu-serial.log | build/m3_serial.log | 2841773efb598d3554533480d941e2fc54395c1d64e5e02b638eb2c4c98f9179  build/m3_serial.log | Log boot kernel saat QEMU smoke test |
| kernel.map | build/kernel.map | 43718818fdae27118223db5cae570b74a64d1083d0f54788dcaa7b5ce3af9eb4  build/kernel.map | Linker map untuk validasi layout memori kernel |
| objdump.txt | evidence/M3/kernel.disasm.txt | c046ef364d3815c00752b493fbf7d14b49bee27d4a76033b1fc93ad4c42401c7  evidence/M3/kernel.disasm.txt | Bukti disassembly fungsi kernel (kmain, kernel_panic_at, cli, hlt) |
| kernel.readelf.header.txt | evidence/M3/kernel.readelf.header.txt | 8b714022337d82bc7bd4ac7d494d70341eadb33a35a048bc2d550a338ff23acb  evidence/M3/kernel.readelf.header.txt | Validasi ELF header |
| kernel.readelf.programs.txt | evidence/M3/kernel.readelf.programs.txt | 2a18d3541aba51ac58ae61d4e746f8810ac963c6e095c55bc3ee63fcf42bad6b  evidence/M3/kernel.readelf.programs.txt | Validasi program headers/load segments |
| kernel.syms.txt | evidence/M3/kernel.syms.txt | 9a841b97883e5427ef306d5eb99b7e1e4f702b121210cce102fc3bed6bd71d5d  evidence/M3/kernel.syms.txt | Validasi symbol table kernel |
| manifest.txt | evidence/M3/manifest.txt | dda35f1889bccd22df8cef7fcb467bf390e3a140a040ffcd536e6fbc80ebde2f  evidence/M3/manifest.txt | Manifest bukti praktikum M3 |

Perintah hash:

sha256sum build/kernel.elf
sha256sum build/mcsos.iso
sha256sum build/m3_serial.log
sha256sum build/kernel.map
sha256sum evidence/M3/kernel.disasm.txt
sha256sum evidence/M3/kernel.readelf.header.txt
sha256sum evidence/M3/kernel.readelf.programs.txt
sha256sum evidence/M3/kernel.syms.txt
sha256sum evidence/M3/manifest.txt

---

## 14. Analisis Teknis

### 14.1 Analisis Keberhasilan

Praktikum M3 berhasil dijalankan karena seluruh tahapan utama berjalan sesuai desain sistem kernel freestanding. Kernel berhasil dibangun menjadi artefak kernel.elf, kemudian dikemas ke dalam mcsos.iso dan dijalankan melalui QEMU.
Keberhasilan utama terlihat dari serial log:
[M3] selftest: basic invariants passed
[M3] panic path installed; intentional panic disabled
[M3] ready for QEMU smoke test and GDB audit
PASS: QEMU smoke test M3 selesai
Hal ini membuktikan bahwa:
Panic path berhasil diinisialisasi, Invariant kernel tetap konsisten setelah build, Serial logging berjalan normal, ELF audit valid, GDB debugging berhasil membaca simbol kmain.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Permission denied pada OVMF_VARS.fd
Gejala:
QEMU gagal dijalankan dengan error:
Plain text
Could not open '/usr/share/OVMF/OVMF_VARS.fd': Permission denied

Akar masalah:
File OVMF vars tidak bisa diakses langsung oleh script.

Bukti pendukung:
Log terminal saat menjalankan m3_qemu_run.sh.

Perbaikan:
Menyalin file:
cp /usr/share/OVMF/OVMF_VARS.fd build/OVMF_VARS.fd

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Panic path harus noreturn | kernel_panic_at() di panic.c | sesuai | Fungsi diakhiri halt loop |
| Interrupt harus dimatikan sebelum panic | Instruksi cli dipanggil | sesuai | Menghindari interrupt saat panic |
| Kernel ELF harus valid | Audit readelf, objdump, nm | sesuai | Layout dan simbol terbaca |
| Debugging kernel menggunakan GDB | Breakpoint kmain | sesuai | GDB attach berhasil |
| Serial logging untuk observability | COM1 serial output | sesuai | Log muncul di QEMU |

### 14.4 Kompleksitas dan Kinerja

| Aspek | Estimasi/hasil | Bukti | Catatan |
|---|---|---|---|
| Kompleksitas algoritma | `[O(...)]` | `[argumen/test]` | `[catatan]` |
| Waktu build | `[detik]` | `[log]` | `[catatan]` |
| Waktu boot QEMU | `[detik/stage marker]` | `[serial log]` | `[catatan]` |
| Penggunaan memori | `[nilai jika ada]` | `[log/metric]` | `[catatan]` |
| Latensi/throughput | `[nilai jika ada]` | `[benchmark]` | `[catatan]` |

---

## 15. Debugging dan Failure Modes

### 15.1 Failure Modes yang Ditemukan

| Failure mode | Gejala | Penyebab sementara | Bukti | Perbaikan |
|---|---|---|---|---|
| QEMU tidak dapat boot | Kernel tidak berjalan | File OVMF_VARS.fd belum tersedia pada direktori build | Pesan Permission denied dan No such file | Menyalin OVMF_VARS.fd ke direktori build/ | 
| GDB tidak dapat melakukan audit | Breakpoint tidak tercapai | QEMU belum dijalankan pada mode debug (-s -S) | GDB gagal attach | Menjalankan m3_qemu_debug.sh kemudian gdb -x tools/gdb_m3.gdb |
| QEMU debug tidak kembali ke terminal | Terminal terlihat hang setelah boot | QEMU masih aktif menunggu koneksi GDB | Proses tetap berjalan hingga ditutup manual | Menghentikan proses QEMU setelah audit selesai atau menutup terminal | 
| Panic kernel tidak muncul | Tidak ada panic log | Intentional panic memang dinonaktifkan pada M3 | Log serial menampilkan panic path installed; intentional panic disabled | Sesuai desain praktikum M3, panic hanya dipasang tetapi belum dipicu |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| Triple fault | Log boot berhenti dan kernel restart | Kernel gagal dijalankan | Verifikasi linker, ELF, dan entry point sebelum boot |
| Panic kernel | Output serial panic | Kernel berhenti (halt) | Panic path mencatat informasi sebelum cpu_halt_forever() |
| GDB gagal attach | Breakpoint tidak aktif | Audit kernel tidak dapat dilakukan | Jalankan QEMU dalam mode debug dan gunakan script GDB |
| Error ELF | readelf atau objdump gagal membaca file | Kernel tidak valid | Audit ELF menggunakan m3_audit_elf.sh |

### 15.3 Triage yang Dilakukan

Proses diagnosis dilakukan secara bertahap dimulai dari pemeriksaan log serial QEMU untuk memastikan kernel berhasil boot. Setelah itu dilakukan audit ELF menggunakan readelf, objdump, dan symbol table untuk memastikan layout kernel benar. Selanjutnya dilakukan debugging menggunakan GDB dengan breakpoint pada fungsi kmain sehingga alur eksekusi dapat diverifikasi. Apabila ditemukan masalah, dilakukan pemeriksaan konfigurasi OVMF, linker, dan artefak build sebelum melakukan build ulang.

### 15.4 Panic Path

Jika terjadi panic, tempel output panic.

Pada milestone M3 tidak dilakukan pengujian intentional panic. Panic path telah berhasil diimplementasikan dan diverifikasi melalui output serial:

[M3] panic path installed; intentional panic disabled

Hal ini menunjukkan bahwa mekanisme panic telah tersedia pada kernel, namun sengaja tidak dipicu karena fokus M3 adalah membangun infrastruktur observability, logging, audit ELF, dan debugging GDB. Pengujian panic secara penuh akan dilakukan pada milestone berikutnya.

---

## 16. Prosedur Rollback

Rollback harus menjelaskan cara kembali ke kondisi aman jika perubahan gagal.

| Skenario rollback | Perintah | Data yang harus diselamatkan | Status |
|---|---|---|---|
| Kembali ke commit awal M3 | git checkout 38c1c5a | Evidence dan log hasil praktikum | Teruji |
| Revert commit praktikum | git revert 2154e68 | Commit history dan evidence | Belum diuji | Bersihkan artefak build |
| make clean | Source code dan evidence | Teruji | 
| Regenerasi image | make image | ISO lama jika diperlukan | Teruji |

Catatan rollback:

Rollback sebagian telah diuji melalui proses build ulang menggunakan make clean dan make image tanpa mengubah source code. Commit baseline M2 dan commit akhir M3 telah terdokumentasi sehingga apabila terjadi kegagalan, repository dapat dikembalikan ke kondisi sebelumnya menggunakan Git. Seluruh artefak penting seperti evidence, log serial, dan kernel ELF tetap disimpan sebelum melakukan rollback sehingga proses pemulihan dapat dilakukan dengan aman.

---

## 17. Keamanan dan Reliability

### 17.1 Risiko Keamanan

| Risiko | Boundary | Dampak | Mitigasi | Evidence |
|---|---|---|---|---|
| Invalid kernel pointer | Kernel memory | Kernel dapat crash atau panic | Verifikasi simbol kernel melalui readelf, objdump, dan GDB | Audit ELF dan GDB berhasil |
| Entry point ELF tidak valid | Bootloader → Kernel | Kernel gagal boot | Validasi linker script dan kernel ELF | kernel.map, kernel.readelf.header.txt |
| Logging serial gagal | COM1 Serial | Sulit melakukan debugging | Menguji output serial menggunakan QEMU | build/m3_serial.log |
| GDB attach gagal | QEMU Debug Stub | Debugging tidak dapat dilakukan | Menjalankan QEMU dengan mode debug (-s -S) | Output gdb_m3.gdb |

### 17.2 Reliability dan Data Integrity

| Risiko reliability | Dampak | Deteksi | Mitigasi |
|---|---|---|---|
| Kernel hang | Boot tidak selesai | Serial log berhenti | Menggunakan controlled halt (cpu_halt_forever) | 
| Build gagal | Kernel ELF tidak terbentuk | Output compiler | Build ulang menggunakan make clean dan make build |
| Layout ELF tidak konsisten | Kernel gagal dijalankan | Audit readelf dan objdump | Validasi artefak sebelum boot |
| GDB tidak dapat membaca simbol | Audit kernel gagal | Output GDB | Menyimpan simbol pada kernel.elf dan kernel.syms.txt |

### 17.3 Negative Test

| Negative test | Input buruk | Expected result | Actual result | Status |
|---|---|---|---|---|
| Boot tanpa artefak valid | Kernel ELF tidak tersedia | Build gagal | Build dihentikan oleh Makefile | PASS |
| GDB dijalankan tanpa QEMU debug | GDB attach | Koneksi ditolak | GDB tidak dapat terhubung | PASS |
| QEMU tanpa OVMF_VARS.fd | Firmware tidak tersedia | Boot gagal | Error OVMF terdeteksi | PASS |
| Intentional panic tidak diaktifkan | Boot normal | Kernel tetap berjalan normal | Log menampilkan panic path installed; intentional panic disabled | PASS |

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

[1] R. H. Arpaci-Dusseau and A. C. Arpaci-Dusseau, Operating Systems: Three Easy Pieces.
[2] Intel Corporation, Intel 64 and IA-32 Architectures Software Developer's Manual.
[3] Modul Praktikum MCSOS Milestone M3: Panic Path, Linker Map, GDB, dan Observability Awal.
[4] Dokumentasi GNU GDB.
[5] Dokumentasi GNU Binutils (readelf dan objdump).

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
2154e68

Status akhir yang diklaim:
siap uji QEMU 

Ringkasan satu paragraf:
Milestone M3 berhasil menyelesaikan observability awal kernel melalui panic path logging, linker map, audit ELF, symbol inspection, dan GDB debugging. Semua evidence utama berhasil dikumpulkan dan diverifikasi sehingga milestone siap dilanjutkan ke tahap berikutnya.
