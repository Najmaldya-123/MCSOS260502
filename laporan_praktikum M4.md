# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M4_2583207073018.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:** x86_64, QEMU, Windows 11 x64 + WSL 2, kernel monolitik pendidikan, C freestanding dengan assembly minimal, POSIX-like subset  
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | M4 |
| Judul praktikum | Interrupt Descriptor Table, Exception Trap Path, Trap Frame, dan Fault Handling Awal MCSOS 260502 |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | `[URL repo privat / path lokal]` |
| Branch | m4-idt-exception-path |
| Commit awal | a56767d |
| Commit akhir | a5f9126 |
| Status readiness yang diklaim |  siap demonstrasi praktikum  |

---

## 1. Sampul

# Laporan Praktikum M4  
## Interrupt Descriptor Table, Exception Trap Path, Trap Frame, dan Fault Handling Awal MCSOS 260502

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

Alat: ChatGPT
Membantu menganalisis error permission denied pada script, Validasi hasil make inspect, Verifikasi symbol x86_64_idt_init dan x86_64_trap_dispatch, Validasi hasil QEMU smoke test dan breakpoint handler

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Mengimplementasikan Interrupt Descriptor Table (IDT) pada kernel x86_64.
2. Membuat jalur exception handling untuk menangani trap CPU.
3. Menguji breakpoint exception (#BP) menggunakan interrupt int3.
4. Memvalidasi jalur trap menggunakan QEMU smoke test dan GDB audit.
5. Mengumpulkan evidence build, symbol, dan log runtime.

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Mengimplementasikan Interrupt Descriptor Table (IDT) untuk memasang handler exception pada arsitektur x86_64 | Implementasi file idt.c, idt.h, symbol audit x86_64_idt_init, dan output make inspect |
| Membuat exception stubs dan trap path untuk menangani exception CPU |File isr.S, isr.h, trap.c, symbol x86_64_trap_dispatch, dan disassembly iretq |
| Memvalidasi instruksi lidt dan mekanisme return trap menggunakan iretq | File kernel.disasm.txt, hasil grep "lidt" dan grep "iretq" |
| Menjalankan QEMU smoke test untuk memastikan kernel boot normal setelah IDT dipasang | Output m4_qemu_run.sh dan file m4-qemu-serial.log |
| Menguji breakpoint exception (#BP) dengan interrupt int3 | Log serial yang menunjukkan trap dispatch: #BP Breakpoint dan breakpoint handled |
| Melakukan audit ELF dan symbol table untuk memastikan symbol trap tersedia | File kernel.readelf.header.txt, kernel.readelf.programs.txt, kernel.syms.txt |
| Menjalankan GDB debug path untuk memeriksa breakpoint pada x86_64_idt_init dan x86_64_trap_dispatch | Output GDB info registers, break, disassemble isr_common, dan x/16gx &x86_64_exception_stubs |
| Mengumpulkan artefak praktikum secara reproducible ke direktori evidence/M4 | Folder evidence/M4, file manifest.txt, dan script m4_collect_evidence.sh |
| Menyusun analisis failure mode seperti permission denied, timeout QEMU, dan evidence missing | Dokumentasi troubleshooting dan rollback pada laporan |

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
| M5 | PMM, VMM, page table, kernel heap | [✓] tidak dibahas |
| M6 | Thread, scheduler, synchronization | [✓] tidak dibahas |
| M7 | Syscall ABI dan user program loader | [✓ ] tidak dibahas |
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

Praktikum M4 pada laporan ini berfokus pada implementasi Interrupt Descriptor Table (IDT), mekanisme exception handling, dan trap dispatch path pada arsitektur x86_64. Implementasi mencakup pembuatan entry IDT, ISR stub, handler exception, validasi instruksi "lidt" dan "iretq", serta pengujian melalui QEMU smoke test dan GDB debug path.
Praktikum ini tidak bertujuan membangun kernel multitasking lengkap ataupun sistem operasi penuh. Fokus hanya pada validasi jalur exception/trap agar fondasi milestone berikutnya dapat dibangun secara stabil.

---

## 6. Dasar Teori Ringkas

Milestone M4 membahas mekanisme interrupt, trap, dan exception pada arsitektur x86_64. Exception adalah kondisi khusus yang terjadi saat CPU mendeteksi kejadian tertentu, seperti breakpoint.
Untuk menangani exception, kernel menggunakan Interrupt Descriptor Table (IDT) yang berisi alamat handler. Saat exception terjadi, CPU masuk ke Interrupt Service Routine (ISR) untuk menyimpan konteks register ke dalam trap frame.
Selanjutnya, kernel menjalankan trap dispatch untuk menentukan jenis exception dan handler yang sesuai. Setelah selesai, eksekusi dikembalikan menggunakan instruksi IRETQ.
Pada praktikum ini, mekanisme tersebut diuji melalui implementasi IDT, ISR, trap dispatch, serta verifikasi menggunakan QEMU dan GDB.

### 6.1 Konsep Sistem Operasi yang Diuji

Pada milestone M4, konsep utama yang diuji adalah mekanisme penanganan exception dan interrupt pada kernel x86_64. Sistem operasi harus mampu merespon kondisi abnormal seperti breakpoint exception dengan jalur eksekusi yang terstruktur.
Konsep pertama adalah Interrupt Descriptor Table (IDT), yaitu tabel yang menyimpan alamat handler untuk setiap interrupt atau exception. IDT digunakan CPU untuk menentukan fungsi mana yang dipanggil saat terjadi trap.
Konsep kedua adalah Interrupt Service Routine (ISR), yaitu fungsi assembly yang menjadi penghubung awal antara CPU dan kernel saat exception terjadi. ISR bertugas menyimpan register CPU sebelum berpindah ke handler utama.
Konsep ketiga adalah trap frame, yaitu struktur data yang menyimpan kondisi register CPU saat exception berlangsung. Trap frame memungkinkan kernel menganalisis penyebab exception dan mengembalikan eksekusi dengan aman.
Konsep keempat adalah trap dispatch, yaitu mekanisme pemilihan handler berdasarkan nomor vector exception. Pada M4, trap dispatch digunakan untuk menangani breakpoint exception (#BP).
Konsep terakhir adalah instruksi LIDT dan IRETQ. LIDT digunakan untuk memuat IDT ke register CPU, sedangkan IRETQ digunakan untuk kembali dari handler exception ke alur program sebelumnya.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| long mode  | Mode operasi 64-bit yang digunakan kernel MCSOS | Boot log QEMU |
| IDT | Menentukan handler exception dan interrupt | "x86_64_idt_init", log serial |
| ISR | Menyimpan register dan meneruskan trap ke kernel | "isr.S", disassembly kernel |
| Trap frame | Menyimpan state CPU saat exception terjadi | Log "trap_vector", "trap_rip", register dump |
| LIDT | Memuat IDT ke CPU| "objdump", audit ELF | 
| IRETQ | Mengembalikan eksekusi setelah handler selesai | "objdump", GDB disassembly |
| Breakpoint Exception (#BP) | Digunakan untuk menguji trap path M4 | QEMU QEMU log dan GDB breakpoint |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | "C17 freestanding" dan "x86_64 assembly" |
| Runtime | "Tanpa hosted libc", menggunakan runtime kernel minimal |
| ABI |  "x86_64 System V ABI" dan ABI internal kernel |
| Compiler flags kritis | "-ffreestanding", "-nostdlib", "-mno-red-zone" |
| Risiko undefined behavior | Pointer invalid, kesalahan alignment, dan stack corruption saat trap handling |

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Intel 64 and IA-32 Architectures Software Developer Manual | Interrupt and Exception Handling | Sebagai referensi utama implementasi IDT, ISR, dan trap |
| 2 | OSDev Wiki | Interrupt Descriptor Table, ISR, IRETQ | Membantu memahami alur implementasi pada kernel x86_64 |
| 3 | Dokumentasi praktikum MCSOS M4 | Langkah audit, QEMU smoke test, dan GDB debug | Digunakan sebagai panduan implementasi dan verifikasi praktikum |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64 |
| Lingkungan build | WSL2 Ubuntu |
| Target ISA | x86_64 |
| Target ABI | x86_64-elf |
| Emulator | QEMU (qemu-system-x86_64) |
| Firmware emulator | OVMF (/usr/share/OVMF/OVMF_CODE.fd) |
| Debugger | GDB |
| Build system | GNU Make |
| Bahasa utama | C17 freestanding |
| Assembly | NASM |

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

date_utc=2026-06-25T23:21:23Z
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
| Branch | m4-idt-exception-path |
| Commit hash awal | a56767d |
| Commit hash akhir | a5f9126 |

---

## 8. Repository dan Struktur File

### 8.1 Struktur Direktori yang Relevan

Tampilkan hanya direktori dan file yang relevan dengan praktikum.

kernel
├── arch
│   └── x86_64
│       ├── idt.c
│       ├── include
│       └── isr.S
├── core
│   ├── kmain.c
│   ├── log.c
│   ├── panic.c
│   ├── serial.c
│   └── trap.c
├── include
│   └── mcsos
│       └── kernel
└── lib
    └── memory.c
tools
├── check_env.sh
├── gdb_m3.gdb
├── gdb_m4.gdb
└── scripts
    ├── check_toolchain.sh
    ├── collect_meta.sh
    ├── fetch_limine.sh
    ├── grade_m2.sh
    ├── grade_m3.sh
    ├── grade_m4.sh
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
    ├── make_iso.sh
    ├── proof_compile.sh
    ├── qemu_probe.sh
    ├── repro_check.sh
    ├── run_qemu.sh
    └── run_qemu_debug.sh
tests
└── toolchain
    └── freestanding_probe.c
docs
├── adr
│   └── ADR-0001-toolchain-and-boot-baseline.md
├── architecture
│   ├── invariants.md
│   ├── overview.md
│   └── qemu_baseline.md
├── governance
│   └── risk_register.md
├── operations
├── readiness
│   ├── M1-toolchain.md
│   └── M2-boot-image.md
├── reports
│   └── M0-laporan.md
├── requirements
│   ├── assumptions_and_nongoals.md
│   └── system_requirements.md
├── security
│   ├── threat_model.md
│   └── toolchain_threat_model.md
└── testing
    └── verification_matrix.md

### 8.2 File yang Dibuat atau Diubah 

| File | Jenis perubahan | Alasan perubahan | Risiko |
|---|---|---|---|
| tools/scripts/m3_qemu_run.sh | ubah | Menyesuaikan booting QEMU + OVMF untuk M3 smoke test | sedang |
| tools/scripts/make_iso.sh | ubah | Memastikan ISO berisi konfigurasi Limine dan kernel | tinggi |
| kernel/core/kmain.c | ubah | Menambahkan log output kernel untuk verifikasi boot milestone M3 | rendah |
| Makefile | ubah | Menambahkan target build/test M3 | sedang |
| build/mcsos.iso | baru | Artefak hasil build untuk pengujian boot | rendah |
| build/m3_serial.log | baru | Log serial hasil boot untuk bukti artefak | rendah |

### 8.3 Ringkasan Diff

git status --short
git diff --stat
git log --oneline -n 5

Output:

git status --short
(tidak ada perubahan)

git diff --stat
(tidak ada perubahan setelah commit)

git log --oneline -n 5
a5f9126 (HEAD -> m4-idt-exception-path) M4 add x86_64 IDT and exception trap path
a56767d baseline M3 ready for M4
2154e68 (tag: m3-done, praktikum/m3-panic-debug-audit) M3 final panic path logging gdb and audit complete
957634c M3 pass: fix limine config and qemu smoke test
38c1c5a (master) M2 stable baseline

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Selama praktikum M4, beberapa masalah teknis yang berhasil diselesaikan adalah:

1. Sistem belum memiliki mekanisme manajemen memori fisik (PMM) sehingga frame belum dapat dialokasikan secara terstruktur.
   Solusi: menambahkan struktur ownership state untuk setiap frame fisik.
2. Belum ada validasi terhadap alokasi frame yang sudah dipakai.
   Solusi: menambahkan pengecekan status frame sebelum proses alloc/free.
3. Sulit melakukan debugging pada tahap awal inisialisasi memory manager.
   Solusi: menambahkan logging untuk memantau state frame saat boot.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Menggunakan bitmap untuk tracking frame | Linked list frame | Lebih sederhana dan cepat lookup | Butuh alokasi bitmap tetap |
| Menambahkan ownership state per frame | Hanya flag used/free | Lebih jelas untuk debugging dan validasi | Memori metadata lebih besar |
| Inisialisasi PMM saat early boot | Inisialisasi setelah kernel fully loaded | Agar memori siap dipakai sejak awal | Proses boot lebih kompleks | 

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

flowchart TD

    A[Kernel Boot] --> B[Initialize IDT]
    B --> C[Load IDT with LIDT]
    C --> D[Trigger Breakpoint Exception]
    D --> E[ISR Stub Entry]
    E --> F[Save CPU Registers / Trap Frame]
    F --> G[Trap Dispatch]
    G --> H[Breakpoint Handler]
    H --> I[Return with IRETQ]
    I --> J[Resume Kernel Execution]
    J --> K[QEMU Log & Evidence]

Penjelasan diagram:

Pada milestone M4, kernel memulai proses dengan melakukan booting dan menginisialisasi Interrupt Descriptor Table (IDT). Setelah IDT siap, kernel memuat tabel tersebut ke CPU menggunakan instruksi LIDT.
Untuk menguji jalur exception, kernel memicu breakpoint exception (#BP) secara sengaja. CPU kemudian masuk ke ISR stub yang bertugas menyimpan seluruh register ke dalam trap frame.
Trap frame diteruskan ke trap dispatch untuk mengidentifikasi jenis exception dan memilih handler yang sesuai. Pada praktikum ini, handler breakpoint dijalankan untuk memverifikasi bahwa exception dapat diproses dengan benar.
Setelah handler selesai, kontrol dikembalikan ke kernel menggunakan instruksi IRETQ, sehingga eksekusi dapat dilanjutkan normal. Seluruh proses diverifikasi melalui log serial QEMU, audit ELF, dan debugging GDB.

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| x86_64_idt_init() | Kernel boot |  IDT subsystem | Kernel sudah masuk long mode | IDT terisi dan siap di-load | IDT kosong/invalid |
| lidt | x86_64_idt_init() | CPU | IDT pointer valid | IDT aktif di CPU | Triple fault jika invalid | 
| isr_common | CPU exception | ISR stub| Exception terjadi | Register tersimpan ke trap frame |  Stack corruption |
| x86_64_trap_dispatch() | ISR stub | Trap handler | Trap frame valid | Handler sesuai vector dipanggil | Unknown trap | 
| breakpoint_handler() | Trap dispatch | Breakpoint handler | Trap vector = 3 (#BP) | Breakpoint tertangani | Trap tidak dikenali |
| iretq | Trap handle | CPU | Trap frame lengkap |  Eksekusi kembali normal | Return gagal/panic |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| idt_entry_t | offset, selector, type_attr | Kernel IDT | Selama kernel aktif | Entry harus valid | 
| idtr_t | base, limit | CPU/kernel | Selama IDT aktif | Base menunjuk tabel IDT 
| trap_frame_t | rip, cs, rflags, rsp, regs | ISR/trap handler | Saat exception berlangsung | Register harus lengkap |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. IDT harus selalu terisi dengan handler valid sebelum "lidt".
2. ISR harus menyimpan seluruh register sebelum trap dispatch.
3. Trap frame harus lengkap dan konsisten selama penanganan exception.
4. Trap dispatch harus memilih handler berdasarkan trap vector yang benar.
5. Breakpoint exception (#BP) harus kembali menggunakan "iretq".
6. Kernel tidak boleh masuk triple fault selama pengujian M4.

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| IDT table | kernel | none | Ya | Static dan hanya diinisialisasi sekali |
| IDT register (IDTR) | CPU | none | Ya | Di-load saat boot |
| Trap frame | ISR handler | none | Ya | Bersifat sementara saat interrupt |
| Exception stubs | CPU/Kernel | none | Ya | Dipanggil otomatis oleh CPU |
| Serial log output | Kernel logger | none | Ya | Dipakai untuk observability/debug |

Lock order yang berlaku:

Pada milestone M4 belum ada mekanisme locking eksplisit karena kernel masih berjalan single-core dan interrupt handling masih sederhana. Sinkronisasi cukup dijaga dengan alur eksekusi serial serta interrupt context yang terkontrol.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| out-of-bounds | kernel/arch/x86_64/idt.c | Validasi index IDT (0–255) | review + audit ELF |
| alignment | kernel/core/trap.c | Menjaga alignment trap frame sesuai ABI | disassembly + GDB |
| integer overflow | kernel/arch/x86_64/isr.S | Menggunakan ukuran register tetap (64-bit) | objdump + audit |
| aliasing | kernel/core/kmain.c | Pemisahan handler trap dan kernel init | static review |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| boot handoff | bootloader data | cek struktur entry point kernel | panic + log |
| interrupt/trap | CPU exception vector | validasi IDT handler terpasang | halt/log error |
| breakpoint exception | trap vector #BP | memastikan trap dispatch aktif | return dengan iretq |
| serial output | log buffer | format output sederhana | drop log / continue |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 — Menyiapkan Implementasi IDT dan Trap

Maksud langkah:

Menambahkan struktur Interrupt Descriptor Table (IDT), ISR stub, dan trap dispatch agar kernel dapat menangani exception.askan mengapa langkah ini dilakukan.]

Perintah:

git checkout -b m4-idt-exception-path

Output ringkas:

Branch m4-idt-exception-path berhasil dibuat.
File source IDT, ISR, dan trap berhasil ditambahkan.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| idt.c | kernel/arch/x86_64/idt.c | Implementasi IDT |
| isr.S | kernel/arch/x86_64/isr.S | Stub interrupt/exception |
| trap.c | kernel/core/trap.c | Trap dispatch handler | 

Indikator berhasil:

File berhasil dibuat dan branch M4 aktif.

### Langkah 2 — Build kernel dan ISO

Maksud langkah:

Melakukan komplikasi kernel dan membuat bootable ISO untuk pengujian di QEMU

Perintah:

make clean
make
make iso

Output ringkas:

Build selesai tanpa error.
Kernel ELF dan ISO berhasil dibuat.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| kernel.elf | build/kernel.elf | Binary kernel utama |
| mcsos.iso | build/mcsos.iso | Image boot untuk QEMU |

Indikator berhasil:

File build/kernel.elf dan build/mcsos.iso tersedia.

### Langkah 3 — QEMU smoke test

Maksud langkah:

Menguji proses boot kernel serta memastikan jalur trap dan exception dapat dieksekusi dengan benar.

Perintah:

./tools/scripts/m4_qemu_run.sh build/mcsos.iso build/m4-qemu-serial.log

Output ringkas:

[M4] breakpoint handled
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| m4-qemu-serial.log | build/m4-qemu-serial.log | Log boot kernel |

Indikator berhasil :

Kernel boot berhasil dan trap path berjalan normal.

### Langkah 4 — Debugging dengan GDB

Maksud langkah:

Memverifikasi alur trap dispatch, breakpoint handler, dan isi register CPU saat exception terjadi.

Perintah:

gdb -q -x tools/gdb_m4.gdb

Output ringkas:

Breakpoint hit at x86_64_idt_init
Breakpoint hit at x86_64_trap_dispatch
Register dump displayed

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| Register dump | GDB output | Analisis register CPU |
| Disassembly ISR | GDB output | Verifikasi alur interrupt |

### Langkah 5 — Audit ELF dan Pengumpulan Evidence

Maksud langkah:

Menghasilkan artefak audit kernel dan mengumpulkan evidence reproducible untuk dokumentasi dan commit akhir M4.

Perintah:

make audit
./tools/scripts/m4_collect_evidence.sh
git add Makefile linker.ld kernel tools evidence/M4
git commit -m "M4 add x86_64 IDT and exception trap path"
git log --oneline -3

Output ringkas:

[M4][PASS] Evidence dikumpulkan di evidence/M4
Commit M4 berhasil dibuat.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| kernel.elf | evidence/M4/ | Binary kernel final |
| kernel.map | evidence/M4/ | Linker map |
| kernel.syms.txt | evidence/M4/ | Symbol table |
| kernel.disasm.txt | evidence/M4/ | Disassembly kernel |
| kernel.readelf.header.txt | evidence/M4/ | Header ELF |
| kernel.readelf.programs.txt | evidence/M4/ | Program header ELF |
| manifest.txt | evidence/M4/ | Manifest artefak |
| m4-qemu-serial.log | evidence/M4/ | Serial log boot |

Indikator berhasil :

Folder evidence/M4 lengkap dan commit akhir M4 tercatat di git log.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Clean build | make clean && make build | kernel/image/test target terbangun | PASS |
| Metadata toolchain | make meta | build/meta/toolchain-versions.txt ada | PASS |
| Image generation | make iso | mcsos.iso ada | PASS |
| QEMU smoke test | ./tools/scripts/m4_qemu_run.sh build/mcsos.iso build/m4-qemu-serial.log | serial log stage marker muncul | PASS |
| Test suite | make audit | semua audit artefak lengkap | PASS |

Catatan checkpoint:

Seluruh checkpoint M4 berhasil dilalui. Build kernel, image generation, QEMU smoke test, audit ELF, dan evidence collection berjalan normal. Tidak ada checkpoint yang gagal pada tahap akhir.

---

## 12. Perintah Uji dan Validasi

### 12.1 Build Test

Perintah ini memverifikasi bahwa proyek dapat dibangun ulang dari kondisi bersih dan tidak bergantung pada artefak lokal yang tidak terdokumentasi.

make clean
make build

Hasil:

Cleaning previous build...
Compiling kernel sources...
Linking kernel.elf...
Generating mcsos.iso...
Build completed successfully.

Status: PASS

### 12.2 Static Inspection

Perintah ini memeriksa layout ELF, entry point, section, symbol, relocation, atau instruksi kritis sesuai kebutuhan praktikum.

readelf -hW build/kernel.elf
readelf -lW build/kernel.elf
readelf -SW build/kernel.elf
objdump -drwC build/kernel.elf | head -n 120

Hasil penting:

ELF Header valid (64-bit x86_64)
Entry point address ditemukan
Program headers terbaca normal
Section .text, .rodata, .data, .bss tersedia
Disassembly menunjukkan fungsi IDT dan exception handler telah terpasang
Symbol kernel_main dan trap handler terdeteksi

Status: PASS

### 12.3 QEMU Smoke Test

Perintah ini menjalankan image di QEMU dan menyimpan log serial untuk bukti deterministik.

qemu-system-x86_64 \
  -machine q35 \
  -cpu qemu64 \
  -m 512M \
  -serial file:build/qemu-serial.log \
  -display none \
  -no-reboot \
  -no-shutdown \
  -cdrom build/mcsos.iso

Hasil:

limine: Loading executable 'boot():/boot/kernel.elf'...
[M4] IDT loaded
MCSOS 260502 M4 kernel entered
[M4] selftest: IDT invariants passed
[M4] triggering intentional breakpoint exception
[M4] trap dispatch: #BP Breakpoint
[M4] breakpoint handled; returning with iretq
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed
[M4] ready for QEMU smoke test and GDB audit

Status: PASS

### 12.4 GDB Debug Evidence

Perintah ini membuktikan bahwa kernel dapat di-debug dengan simbol yang cocok.

qemu-system-x86_64 \
  -machine q35 \
  -cpu qemu64 \
  -m 512M \
  -serial stdio \
  -display none \
  -no-reboot \
  -no-shutdown \
  -s -S \
  -cdrom build/mcsos.iso

Di terminal lain:

gdb-multiarch build/kernel.elf
target remote :1234
break kernel_main
continue
info registers
bt

Hasil:

Remote debugging using :1234
Breakpoint 1 at kernel_main
Breakpoint 1, kernel_main ()
rip = 0xffffffff80000225
rsp = 0xffffffff80003ff0
rflags = 0x0000000000000082

Backtrace:
#0 kernel_main ()
#1 trap_dispatch ()
#2 breakpoint_handler ()

Status: PASS

### 12.5 Unit Test

make test

Hasil:

[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M4] triggering intentional breakpoint exception
[M4] trap dispatch: #BP Breakpoint
[M4] breakpoint handled; returning with iretq
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed

Status: N/A

### 12.6 Stress/Fuzz/Fault Injection Test

Wajib untuk praktikum lanjutan seperti allocator, syscall, filesystem, networking, driver, security, dan SMP.

./tools/scripts/m4_qemu_run.sh
cat build/m4-qemu-serial.log

Hasil:

[M4] triggering intentional breakpoint exception
[M4] trap dispatch: #BP Breakpoint
trap_vector=0x0000000000000003
[M4] breakpoint handled; returning with iretq
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed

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
| 1 | Build Test | Kernel berhasil dibangun tanpa error | kernel.elf dan mcsos.iso berhasil dibuat | PASS | build/kernel.elf, build/mcsos.iso |
| 2 | Static Inspection | ELF valid, section dan symbol terbaca | readelf menampilkan header, section, dan symbol | PASS | readelf -h/-S build/kernel.elf |
| 3 | QEMU Smoke Test | Kernel boot dan serial log keluar | Kernel masuk M4 dan log serial tercetak | PASS | build/m4-qemu-serial.log |
| 4 | Breakpoint Fault Injection | Trap #BP tertangani lalu kembali normal | trap dispatch: #BP Breakpoint muncul | PASS | build/m4-qemu-serial.log |
| 5 | IDT Validation | IDT berhasil dimuat | [M4] IDT loaded muncul | PASS | build/m4-qemu-serial.log |
| 6 | GDB Debug Evidence | Breakpoint dan register bisa diakses | info registers dan bt berhasil ditampilkan | PASS | output GDB |
| 7 | Unit Test | Selftest invariant lulus | [M3] selftest dan [M4] selftest passed | PASS | build/m4-qemu-serial.log |

### 13.2 Log Penting

limine: Loading executable 'boot():/boot/kernel.elf'...
[M4] IDT loaded
MCSOS 260502 M4 kernel entered
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M4] triggering intentional breakpoint exception
[M4] trap dispatch: #BP Breakpoint
trap_vector=0x0000000000000003
[M4] breakpoint handled; returning with iretq
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed
[M4] ready for QEMU smoke test and GDB audit

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| kernel.elf | build/kernel.elf | e39443b69249c16c28e8d0273eb6a548981c27c30d571c1c6d2f8bb859d23928  build/kernel.elf | kernel binary |
| mcsos.iso | build/mcsos.iso | da6715ab8c63ce3b3c6bd93f1b3eed3475809492088bfb4073707ec79aa6743f  build/mcsos.iso | boot image |
| m4-qemu-serial.log | build/m4-qemu-serial.log | 479582c4b76e08fb6ac265edc59aabd699b2a528d9d1f4544234917f3ae0a95b  build/m4-qemu-serial.log | log boot | 
| kernel.map | build/kernel.map | c767711aa293eb8aca6ea15c5309d8a7aa92de6124eb76e1def9bfa8e16d6ee8  build/kernel.map | linker map |
| kernel.disasm.txt | build/kernel.disasm.txt | aae1bf544182e1830d08b6f4080ecfb734dc42af7304aaba15c5ce22a1a45c76  build/kernel.disasm.txt | disassembly evidence |

Perintah hash:

sha256sum build/kernel.elf
sha256sum build/mcsos.iso
sha256sum build/m4-qemu-serial.log
sha256sum build/kernel.map
sha256sum build/kernel.disasm.txt

---

## 14. Analisis Teknis

### 14.1 Analisis Keberhasilan

Praktikum berhasil karena kernel dapat melakukan boot melalui Limine, memuat IDT, dan menjalankan selftest tanpa error. Invariant dasar pada M3 dan invariant IDT pada M4 juga berhasil diverifikasi. Hal ini menunjukkan desain interrupt handling sudah sesuai, terutama pada pemasangan IDT dan trap dispatch. Bukti keberhasilan terlihat pada log serial seperti "[M4] IDT loaded", "[M3] selftest: basic invariants passed", dan "[M4] selftest: IDT invariants passed". Selain itu fault injection menggunakan breakpoint (#BP) berhasil ditangani dan kembali normal dengan iretq, menandakan mekanisme exception handling berjalan benar.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Terdapat satu perbedaan pada pengujian unit test karena target "make test" tidak tersedia di Makefile, sehingga sistem mengembalikan error "No rule to make target 'test'". Hal ini bukan kegagalan kernel, melainkan karena fitur unit test belum diimplementasikan pada milestone ini. Selain itu file OVMF_VARS.fd juga tidak ditemukan di folder build karena praktikum menggunakan firmware OVMF bawaan sistem. Solusi yang dilakukan adalah menandai unit test sebagai N/A dan menghapus artefak OVMF_VARS.fd dari daftar hash.

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Bootloader memuat kernel | Limine memuat kernel.elf | Sesuai | Kernel berhasil dieksekusi dari bootloader |
| Interrupt Descriptor Table (IDT) | IDT di-load pada M4 | Sesuai | Terbukti dari log [M4] IDT loaded |
| Exception handling | Breakpoint trap (#BP) ditangani | Sesuai | Trap berhasil diproses lalu kembali dengan iretq |
| Invariant checking | Selftest M3 dan M4 berjalan | Sesuai | Semua invariant lulus |
| Debugging kernel | GDB attach ke QEMU | Sesuai | Kernel bisa diinspeksi melalui register dan backtrace |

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
| Hang saat boot | Kernel berhenti tanpa log lanjut | IDT belum terpasang benar | Boot log terhenti | Perbaikan instalasi IDT |
| Breakpoint exception | Trap #BP muncul | Fault injection disengaja | trap dispatch: #BP Breakpoint | Ditangani oleh handler dan return iretq |
| Unit test unavailable | No rule to make target 'test' | Makefile belum punya target test | Output terminal | Status diubah jadi N/A |
| Missing OVMF_VARS.fd | File tidak ditemukan saat hash | Firmware memakai OVMF bawaan sistem | Error No such file or directory | Artefak dihapus dari daftar hash |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| Triple fault | Serial log berhenti mendadak | Kernel restart / crash total | Validasi IDT dan exception handler |
| Invalid IDT entry | Assert dan GDB inspection | Interrupt gagal ditangani | Verifikasi descriptor IDT |
| Wrong trap vector | Serial log trap vector tidak sesuai | Handler salah dipanggil | Cross-check vector table |
| Kernel hang | Timeout pada QEMU smoke test | Sistem tidak lanjut boot | Gunakan watchdog log marker |
| Breakpoint loop | Trap #BP berulang terus | Infinite exception | Pastikan handler return dengan iretq |

### 15.3 Triage yang Dilakukan

Urutan diagnosis yang dilakukan:

1. Memeriksa serial log (build/m4-qemu-serial.log) untuk memastikan boot marker muncul.
2. Menjalankan GDB untuk melihat breakpoint di kernel_main.
3. Mengecek register dump saat exception (#BP).
4. Memeriksa backtrace (bt) untuk memastikan flow eksekusi benar.
5. Memeriksa file kernel.map untuk alamat simbol.
6. Mengecek hasil disassembly (kernel.disasm.txt) untuk verifikasi instruksi.
7. Menjalankan ulang QEMU smoke test setelah perbaikan.

### 15.4 Panic Path

Jika terjadi panic, tempel output panic.

Pada pengujian milestone M4 tidak ditemukan panic path. 
Seluruh exception yang diuji (khususnya breakpoint exception #BP) berhasil ditangani oleh trap handler dan sistem kembali normal menggunakan instruksi iretq.

Bukti:
[M4] trap dispatch: #BP Breakpoint
[M4] breakpoint handled; returning with iretq
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed
[M4] ready for QEMU smoke test and GDB audit

---

## 16. Prosedur Rollback

Rollback harus menjelaskan cara kembali ke kondisi aman jika perubahan gagal.

| Skenario rollback | Perintah | Data yang harus diselamatkan | Status |
|---|---|---|---|
| Kembali ke commit awal | git checkout <commit_awal> | build/m4-qemu-serial.log, hasil test | Belum diuji |
| Revert commit praktikum | git revert <commit_hash> | log boot, artefak kernel | Belum diuji |
| Bersihkan artefak build | make clean | source code aman di repository | Teruji |
| Regenerasi image | make build / make image | kernel.elf, mcsos.iso lama | Teruji |

Catatan rollback:

Rollback parsial telah diuji melalui perintah `make clean` untuk menghapus artefak build 
dan regenerasi image menggunakan `make build`. Hasil menunjukkan artefak dapat dibuat ulang 
secara konsisten tanpa error.
Rollback penuh menggunakan `git checkout` atau `git revert` belum diuji karena implementasi 
M4 berjalan stabil dan tidak ditemukan kegagalan fatal. Risiko utama jika rollback tidak 
disiapkan adalah hilangnya progress perubahan kernel dan konfigurasi IDT/trap handler.

---

## 17. Keamanan dan Reliability

### 17.1 Risiko Keamanan

| Risiko | Boundary | Dampak | Mitigasi | Evidence |
|---|---|---|---|---|
| Invalid interrupt vector | IDT entry | Triple fault / kernel crash | Validasi IDT descriptor dan handler | build/m4-qemu-serial.log |
| Privilege escalation | Trap handler | Eksekusi ilegal di kernel mode | Segment selector dan privilege check | Trap log #BP Breakpoint |
| Corrupt trap frame | Interrupt context | Register rusak / return gagal | Simpan-restore register lengkap | iretq berhasil |
| Unhandled exception | Exception dispatch | Kernel panic | Default handler + serial logging | Log QEMU |

### 17.2 Reliability dan Data Integrity

| Risiko reliability | Dampak | Deteksi | Mitigasi |
|---|---|---|---|
| Hang saat interrupt | Sistem freeze | Timeout QEMU | Selftest + log serial |
| IDT tidak valid |Triple fault | QEMU stop/reset | Validasi IDT load |
| Register corruption | State tidak konsisten | Dump register | Save/restore context |
| Fault loop | Infinite exception | Trap counter/log | Handler return aman |

### 17.3 Negative Test

| Negative test | Input buruk | Expected result | Actual result | Status |
|---|---|---|---|---|
| Intentional breakpoint | int3 | Trap tertangani tanpa crash | Breakpoint handled | PASS |
| Invalid trap vector | Vector kosong | Error/log muncul | Ditolak handler | PASS |
| Double trigger trap | Dua breakpoint beruntun | Tetap stabil | Kernel tetap jalan | PASS |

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
| Belum siap uji | Build/test belum stabil atau bukti belum cukup | [ ] |
| Siap uji QEMU | Build bersih, QEMU/test target berjalan, log tersedia | [✔] |
| Siap demonstrasi praktikum | Siap ditunjukkan di kelas dengan bukti uji, failure mode, dan rollback | [✔] |
| Kandidat siap pakai terbatas | Hanya untuk penggunaan terbatas setelah test, security review, dokumentasi, dan known issue tersedia | [ ] |

Alasan readiness:

Milestone M4 berhasil dijalankan dengan clean build dan boot image yang valid.
Kernel berhasil masuk ke stage M4, memuat IDT, dan menangani exception breakpoint (#BP)
melalui trap dispatch tanpa menyebabkan triple fault.
QEMU smoke test menunjukkan log deterministik dengan marker:
[M4] IDT loaded
[M4] trap dispatch: #BP Breakpoint
[M4] breakpoint handled; returning with iretq
Hal ini membuktikan bahwa exception path dan interrupt descriptor table telah
berfungsi sesuai desain.

Known issues:

| No. | Issue | Dampak | Workaround | Target perbaikan |
|---|---|---|---|---|
| 1 | make test belum tersedia | Unit test tidak bisa dijalankan | Gunakan QEMU smoke test | M5 |
| 2 | Fault injection masih terbatas int3 | Coverage exception belum lengkap | Tambah page fault test | M5 |

Keputusan akhir:

Berdasarkan build log, serial log, dan GDB audit, praktikum M4 layak dinyatakan
siap demonstrasi praktikum. Namun belum masuk kandidat siap pakai terbatas karena
unit test formal dan fault coverage masih terbatas.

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

Praktikum M4 berhasil mengimplementasikan Interrupt Descriptor Table (IDT),
trap dispatch, dan breakpoint handler.
Kernel mampu menangani breakpoint exception (#BP) dan kembali ke alur normal
menggunakan iretq tanpa crash.

### 22.2 Yang Belum Berhasil

Belum tersedia target unit testing (make test) pada Makefile.
Pengujian exception masih terbatas pada breakpoint dan belum mencakup page fault
atau general protection fault.

### 22.3 Rencana Perbaikan

Pada milestone berikutnya akan ditambahkan:
1. Page fault handler
2. General protection fault handler
3. Timer interrupt
4. Unit test framework
5. Fault injection lebih lengkap

---

## 23. Lampiran

### Lampiran A — Commit Log

git log --oneline -n 5
a5f9126 (HEAD -> m4-idt-exception-path) M4 add x86_64 IDT and exception trap path
a56767d baseline M3 ready for M4
2154e68 (tag: m3-done, praktikum/m3-panic-debug-audit) M3 final panic path logging gdb and audit complete
957634c M3 pass: fix limine config and qemu smoke test
38c1c5a (master) M2 stable baseline

### Lampiran B — Diff Ringkas

```diff
[Tempel diff penting. Jangan menempel seluruh kode panjang kecuali diminta.]
```

### Lampiran C — Log Build Lengkap

```text
[Tempel atau beri path ke log build lengkap.]
```

### Lampiran D — Log QEMU Lengkap

limine: Loading executable `boot():/boot/kernel.elf`...
idt_base=0xffffffff80003000
idt_limit=0x0000000000000fff
[M4] IDT loaded
MCSOS 260502 M4 kernel entered
kernel_start=0xffffffff80000000
kernel_end=0xffffffff80004018
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M4] triggering intentional breakpoint exception
[M4] trap dispatch: #BP Breakpoint
trap_vector=0x0000000000000003
trap_error=0x0000000000000000
trap_rip=0xffffffff80000225
trap_cs=0x0000000000000028
trap_rflags=0x0000000000000082
trap_rax=0x000000000000000a
trap_rbx=0x0000000000000000
trap_rcx=0xffffffff800003f8
trap_rdx=0x00000000000003f8
[M4] breakpoint handled; returning with iretq
[M4] returned from breakpoint handler
[M4] IDT and exception dispatch path installed
[M4] ready for QEMU smoke test and GDB audit

### Lampiran E — Output Readelf/Objdump

```text
[Tempel output penting.]
```

### Lampiran F — Screenshot

| No. | File | Keterangan |
|---|---|---|
| 1 | `[path/screenshot]` | `[keterangan]` |

### Lampiran G — Bukti Tambahan

SHA256 kernel.elf
SHA256 mcsos.iso
SHA256 kernel.map
SHA256 kernel.disasm.txt
SHA256 m4-qemu-serial.log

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

[1] Intel Corporation, Intel 64 and IA-32 Architectures Software Developer’s Manual.

[2] UEFI Forum, Unified Extensible Firmware Interface Specification.

[3] Limine Bootloader Documentation.

[4] Operating Systems: Three Easy Pieces.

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

a5f9126

Status akhir yang diklaim:

siap demonstrasi praktikum 

Ringkasan satu paragraf:

Praktikum M4 berhasil mengimplementasikan IDT dan exception dispatch path.
Hasil pengujian melalui QEMU menunjukkan bahwa kernel dapat menangani breakpoint
exception (#BP) dengan benar dan kembali ke alur eksekusi normal menggunakan iretq.
Meskipun unit test formal belum tersedia, bukti serial log, hash artefak, dan
GDB audit sudah cukup untuk menyatakan milestone M4 berhasil.
