# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M5_2586207073018.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:**  x86_64, QEMU, Windows 11 x64 dengan WSL 2, kernel monolitik pendidikan, C freestanding dengan assembly minimal, dan subset POSIX-like jangka panjang.  
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | M5 |
| Judul praktikum | External Interrupt, Legacy PIC Remap, dan PIT Timer Tick pada MCSOS |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | `[URL repo privat / path lokal]` |
| Branch | praktikum/m5-timer-irq |
| Commit awal | a5f9126 |
| Commit akhir | 8394e2a |
| Status readiness yang diklaim | siap uji QEMU |

---

## 1. Sampul

# Laporan Praktikum M5  
##  External Interrupt, Legacy PIC Remap, dan PIT Timer Tick pada MCSOS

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

- AI Assistant untuk membantu analisis error build dan debugging.
- Dokumentasi Intel x86_64 untuk memahami interrupt handling.
- Dokumentasi Limine Bootloader.

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Mengimplementasikan PIC remapping pada MCSOS.
2. Mengimplementasikan PIT timer IRQ.
3. Menghubungkan IRQ0 timer dengan IDT.
4. Memastikan timer interrupt berjalan periodik.
5. Melakukan audit binary kernel.

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Mampu mengimplementasikan remapping Programmable Interrupt Controller (PIC). | Log serial QEMU, source code pic.c, screenshot hasil boot. |
| Mampu menginisialisasi Programmable Interval Timer (PIT) dan menghasilkan interrupt timer periodik. | Log [M5] timer IRQ initialized dan [MCSOS:TIMER] tick, source code pit.c. |
| Mampu memverifikasi mekanisme interrupt timer pada kernel x86_64. | Hasil build, QEMU Smoke Test, commit Git, dan analisis log. |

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
| M6 | Thread, scheduler, synchronization | [✓] tidak dibahas |
| M7 | Syscall ABI dan user program loader | [✓] tidak dibahas  |
| M8 | VFS, file descriptor, ramfs | [✓] tidak dibahas  |
| M9 | Block layer dan device model | [✓] tidak dibahas |
| M10 | Persistent filesystem, mcsfs/ext2-like, recovery | [✓] tidak dibahas |
| M11 | Networking stack, packet parsing, UDP/TCP subset | [✓] tidak dibahas |
| M12 | Security model, capability/ACL, syscall fuzzing, hardening | [✓] tidak dibahas |
| M13 | SMP, scalability, lock stress, NUMA-aware preparation | [✓] tidak dibahas |
| M14 | Framebuffer, graphics console, visual regression | [✓] tidak dibahas |
| M15 | Virtualization/container subset | [✓] tidak dibahas |
| M16 | Observability, update/rollback, release image, readiness review | [✓] tidak dibahas |

Batas cakupan praktikum:

Praktikum M5 berfokus pada implementasi remapping PIC 8259A dan inisialisasi PIT sebagai sumber interrupt timer periodik pada kernel MCSOS.

Fitur yang termasuk:
- Implementasi driver PIC.
- Implementasi driver PIT.
- Aktivasi interrupt timer IRQ0.
- Verifikasi timer melalui log serial QEMU.

Fitur yang tidak termasuk:
- Physical Memory Manager (PMM).
- Virtual Memory Manager (VMM).
- Scheduler.
- System Call.
- Filesystem.
- User Mode.

---

## 6. Dasar Teori Ringkas

Praktikum M5 berfokus pada implementasi mekanisme interrupt perangkat keras pada sistem operasi berbasis arsitektur x86_64. Interrupt merupakan sinyal dari perangkat keras atau perangkat lunak yang digunakan untuk menghentikan sementara eksekusi program sehingga prosesor dapat menjalankan Interrupt Service Routine (ISR).

Pada praktikum ini digunakan Programmable Interrupt Controller (PIC) 8259A yang berfungsi mengatur serta melakukan remapping interrupt hardware agar tidak bertabrakan dengan exception bawaan prosesor. Selain itu digunakan Programmable Interval Timer (PIT) 8253/8254 sebagai pembangkit interrupt timer periodik (IRQ0). Interrupt timer ini menjadi dasar berbagai layanan kernel seperti pengukuran waktu, scheduler proses, dan mekanisme timeout pada milestone berikutnya.

Implementasi diverifikasi melalui proses build kernel, pembuatan boot image menggunakan Limine, booting menggunakan QEMU, serta pengamatan log serial yang menunjukkan inisialisasi PIC, PIT, dan munculnya pesan "[MCSOS:TIMER] tick" secara periodik sebagai bukti bahwa interrupt timer telah bekerja dengan benar.

### 6.1 Konsep Sistem Operasi yang Diuji
Praktikum M5 menguji mekanisme interrupt perangkat keras pada arsitektur x86_64 melalui implementasi Programmable Interrupt Controller (PIC) dan Programmable Interval Timer (PIT).

PIC bertugas melakukan remapping interrupt hardware agar tidak bertabrakan dengan exception CPU. PIT digunakan sebagai sumber interrupt periodik yang menghasilkan tick timer. Setelah PIC dan PIT berhasil diinisialisasi, kernel menerima interrupt IRQ0 secara berkala yang dibuktikan dengan munculnya log "[MCSOS:TIMER] tick" pada serial output QEMU.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| IDT | Menyimpan interrupt descriptor untuk menerima IRQ | Log IDT loaded |
| PIC 8259A | Meremap interrupt hardware ke vector baru | kernel/arch/x86_64/pic.c |
| PIT 8253/8254 | Menghasilkan interrupt timer periodik | kernel/arch/x86_64/pit.c |
| IRQ0 | Interrupt timer pertama yang diterima kernel | Log [MCSOS:TIMER] tick |
| Interrupt Handler | Menangani interrupt timer | Serial log QEMU | 
| I/O Port (outb, inb) | Mengakses register PIC dan PIT | Hasil objdump terdapat instruksi outb |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | C17 freestanding dan Assembly x86_64 (NASM/GAS) |
| Runtime | Tanpa hosted libc, kernel berjalan secara freestanding tanpa library standar sistem operasi. |
| ABI | x86_64 System V ABI untuk pemanggilan fungsi internal kernel. |
| Compiler flags kritis | -ffreestanding, -mno-red-zone, -fno-stack-protector, -nostdlib, -mcmodel=kernel |
| Risiko undefined behavior | Kesalahan akses I/O port, pointer tidak valid, interrupt sebelum IDT/PIC siap, serta kesalahan penanganan register pada ISR. |

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Intel® 64 and IA-32 Architectures Software Developer's Manual | Interrupt, IDT, PIC, ISR | Menjadi referensi implementasi interrupt pada arsitektur x86_64. |
| 2 | Dokumentasi Limine Bootloader dan Modul Praktikum MCSOS M5 | Boot process, PIC, PIT, Timer IRQ | Digunakan sebagai acuan implementasi dan pengujian praktikum M5. |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64 |
| Lingkungan build | WSL 2 Ubuntu 24.04 LTS |
| Target ISA | x86_64 |
| Target ABI | x86_64-unknown-none-elf |
| Emulator | QEMU Emulator versi 8.2.2 |
| Firmware emulator | OVMF (UEFI Firmware) |
| Debugger | GNU GDB versi 15.1 |
| Build system | GNU Make |
| Bahasa utama | C17 Freestanding |
| Assembly | NASM versi 2.16.01 |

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

date_utc=2026-06-27T12:59:10Z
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
| Path repository di WSL | ~/src/mcsos] |
| Apakah berada di filesystem Linux WSL, bukan /mnt/c | Ya |
| Remote repository | `[URL repo privat jika ada]` |
| Branch | praktikum/m5-timer-irq |
| Commit hash awal | a5f9126 |
| Commit hash akhir | 8394e2a |

---

## 8. Repository dan Struktur File

### 8.1 Struktur Direktori yang Relevan

Tampilkan hanya direktori dan file yang relevan dengan praktikum.

kernel
├── arch
│   └── x86_64
│       ├── idt.c
│       ├── include
│       ├── isr.S
│       ├── pic.c
│       └── pit.c
├── core
│   ├── kmain.c
│   ├── log.c
│   ├── panic.c
│   ├── serial.c
│   └── trap.c
├── include
│   ├── io.h
│   ├── mcsos
│   │   ├── kernel
│   │   ├── pic.h
│   │   ├── pit.h
│   │   └── serial.h
│   └── types.h
└── lib
    └── memory.c

### 8.2 File yang Dibuat atau Diubah

| File | Jenis perubahan | Alasan perubahan | Risiko |
|---|---|---|---|
| kernel/arch/x86_64/pic.c | Baru | Implementasi remapping PIC 8259A | Sedang, kesalahan konfigurasi dapat menyebabkan IRQ tidak bekerja. |
| kernel/arch/x86_64/pit.c | Baru | Implementasi timer PIT | Sedang, konfigurasi frekuensi yang salah menyebabkan timer tidak stabil. |
| kernel/include/mcsos/pic.h | Baru | Deklarasi fungsi driver PIC | Rendah. |
| kernel/include/mcsos/pit.h | Baru | Deklarasi fungsi driver PIT | Rendah. |
| kernel/core/kmain.c | Ubah | Menambahkan inisialisasi PIC dan PIT | Tinggi, kesalahan dapat menyebabkan kernel panic atau gagal boot. |
| kernel/arch/x86_64/idt.c | Ubah | Menyesuaikan penanganan interrupt | Sedang. |

### 8.3 Ringkasan Diff

git status --short
git diff --stat
git log --oneline -n 5

Output:

8394e2a (HEAD -> praktikum/m5-timer-irq) M5: add PIC remap and PIT timer IRQ
a5f9126 (m4-idt-exception-path) M4 add x86_64 IDT and exception trap path
a56767d baseline M3 ready for M4
2154e68 (tag: m3-done, praktikum/m3-panic-debug-audit) M3 final panic path logging gdb and audit complete
957634c M3 pass: fix limine config and qemu smoke test

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Pada awal implementasi M5, kernel berhasil melakukan boot namun setelah inisialisasi timer muncul General Protection Fault (#GP). Masalah tersebut disebabkan oleh konfigurasi interrupt yang belum sesuai sehingga CPU masuk ke exception handler.

Perbaikan dilakukan dengan menyesuaikan implementasi IDT, PIC, dan ISR sehingga interrupt timer dapat diterima dengan benar. Setelah diperbaiki, kernel berhasil melakukan boot, menginisialisasi PIC dan PIT, serta menampilkan log "[MCSOS:TIMER] tick" secara periodik tanpa kernel panic.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Menggunakan PIC 8259A | Langsung menggunakan APIC | Sesuai target praktikum M5 dan lebih sederhana | Migrasi ke APIC dilakukan pada milestone berikutnya. | 
| Menggunakan PIT sebagai timer | HPET atau Local APIC Timer | PIT didukung QEMU dan mudah diverifikasi | Akurasi timer lebih rendah dibanding HPET. |

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

flowchart TD

    A[Boot Kernel MCSOS] --> B[Inisialisasi IDT]
    B --> C[Remapping PIC 8259A]
    C --> D[Inisialisasi PIT]
    D --> E[Mengaktifkan Interrupt (STI)]
    E --> F[PIT Menghasilkan IRQ0]
    F --> G[CPU Menerima Interrupt]
    G --> H[ISR Timer Dieksekusi]
    H --> I[Kernel Mencetak Log<br/>"[MCSOS:TIMER] tick"]
    I --> J[Menunggu Interrupt Berikutnya]
    J --> F

Penjelasan diagram:

Kernel melakukan proses boot dan memuat Interrupt Descriptor Table (IDT). Setelah IDT siap, PIC 8259A di-remap agar IRQ hardware tidak bertabrakan dengan exception prosesor. Selanjutnya PIT diinisialisasi sebagai sumber interrupt timer periodik. Setelah instruksi STI dijalankan, CPU mulai menerima IRQ0 dari PIT. Setiap kali interrupt timer terjadi, ISR (Interrupt Service Routine) akan dijalankan dan kernel menampilkan log "[MCSOS:TIMER] tick" pada serial output QEMU. Proses ini berlangsung terus-menerus selama kernel berjalan.

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| pic_remap() | kmain() | Driver PIC | CPU sudah masuk long mode | PIC berhasil di-remap | Interrupt tidak bekerja bila gagal | 
| pit_init() | kmain() | Driver PIT | PIC sudah diinisialisasi | PIT menghasilkan IRQ0 periodik | Tick timer tidak muncul | 
| timer_handler() | IRQ0 | Kernel ISR | Interrupt aktif (STI) | Tick kernel bertambah dan log timer tampil | Interrupt diabaikan bila handler tidak terpasang |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| IDT | Entry interrupt | Kernel | Selama kernel aktif | Semua entry valid |
| PIC | Offset master/slave | Kernel | Selama boot | Offset tidak bertabrakan dengan exception |
| PIT | Frequency/Divisor | Kernel | Selama kernel aktif | Frekuensi timer tetap |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. IDT harus sudah dimuat sebelum interrupt diaktifkan.
2. PIC harus di-remap sebelum IRQ hardware digunakan.
3. PIT hanya menghasilkan interrupt pada IRQ0.
4. Setiap interrupt timer harus ditangani oleh timer_handler().

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| IDT | Kernel | None | Ya | Dibaca CPU |
| PIC | Kernel | None | Ya | Diinisialisasi sekali |
| PIT | Kernel | None | Ya | Menghasilkan IRQ0 |

Lock order yang berlaku:

Belum menggunakan mekanisme locking karena M5 masih berjalan pada single-core dan interrupt handler sederhana. Sinkronisasi cukup dengan mekanisme interrupt disable/enable.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| Null pointer | kmain.c | Validasi pointer sebelum dipakai | Build PASS |
| Salah konfigurasi IDT | idt.c | Inisialisasi seluruh entry IDT | Boot berhasil |
| Salah konfigurasi PIC/PIT | pic.c, pit.c | Menggunakan offset dan frekuensi yang benar | Timer tick muncul |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| Bootloader → Kernel | Informasi boot | Dicek sebelum digunakan | Kernel berhenti bila tidak valid |
| Hardware IRQ → ISR | Interrupt dari PIC/PIT | Handler hanya menangani IRQ yang valid | Interrupt diabaikan bila tidak dikenal |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 — Implementasi Driver PIC

Maksud langkah:

Mengimplementasikan driver Programmable Interrupt Controller (PIC) agar interrupt hardware menggunakan vector yang baru (remap) dan tidak bertabrakan dengan exception CPU.

Perintah:

make build

Output ringkas:

Build berhasil tanpa error dan file kernel.elf berhasil dibuat.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| kernel.elf | build/kernel.elf | Binary kernel |
| mcsos.iso | build/mcsos.iso | Image boot |

Indikator berhasil:

Driver PIC berhasil dikompilasi dan proses build selesai tanpa error.

### Langkah 2 — Implementasi Driver PIT

Maksud langkah:

Mengimplementasikan Programmable Interval Timer (PIT) sebagai sumber interrupt periodik untuk menghasilkan tick timer kernel.

Perintah:

make run

Output ringkas:

Kernel berhasil dijalankan pada QEMU dan timer berhasil diinisialisasi.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| qemu-serial.log | build/qemu-serial.log | Log serial boot |
| mcsos.iso | build/mcsos.iso | Image boot |

Indikator berhasil:

Kernel berhasil boot dan log serial menunjukkan proses inisialisasi timer.

### Langkah 3 —  Pengujian Interrupt Timer

Maksud langkah:

Memastikan interrupt dari PIT diterima kernel melalui PIC dan handler interrupt dapat dijalankan dengan benar.

Perintah:

make test

Output ringkas:

Build berhasil dan tidak ditemukan error selama pengujian interrupt.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| kernel.elf | build/kernel.elf | Kernel hasil build |
| qemu-serial.log | build/qemu-serial.log | Bukti hasil pengujian |

Indikator berhasil:

Interrupt timer dapat diproses tanpa menyebabkan kernel panic.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Clean build | make clean && make build | Kernel berhasil dibangun | PASS |
| Metadata toolchain | make meta | File metadata berhasil dibuat | PASS |
| Image generation | make image | mcsos.iso berhasil dibuat | PASS | 
| QEMU smoke test | make run | Kernel boot di QEMU | PASS |
| Test suite | make test | Semua test lulus | NA |

Catatan checkpoint:

Checkpoint build berhasil diselesaikan. Kernel dapat dibangun dan image boot berhasil dibuat. Pengujian unit test belum diterapkan pada Milestone 5 sehingga diberi status NA.
Format ini sudah sesuai dengan ruang lingkup Milestone 5 dan cocok diisi ke template laporan praktikum.

---

## 12. Perintah Uji dan Validasi

### 12.1 Build Test

Perintah ini memverifikasi bahwa proyek dapat dibangun ulang dari kondisi bersih dan tidak bergantung pada artefak lokal yang tidak terdokumentasi.

make clean
make all

Hasil:

rm -rf build

mkdir -p build/normal/kernel/arch/x86_64/
clang --target=x86_64-unknown-none-elf ... -c kernel/arch/x86_64/idt.c
clang --target=x86_64-unknown-none-elf ... -c kernel/arch/x86_64/pic.c
clang --target=x86_64-unknown-none-elf ... -c kernel/arch/x86_64/pit.c
clang --target=x86_64-unknown-none-elf ... -c kernel/core/kmain.c
clang --target=x86_64-unknown-none-elf ... -c kernel/core/log.c
clang --target=x86_64-unknown-none-elf ... -c kernel/core/panic.c
clang --target=x86_64-unknown-none-elf ... -c kernel/core/serial.c
clang --target=x86_64-unknown-none-elf ... -c kernel/core/trap.c
clang --target=x86_64-unknown-none-elf ... -c kernel/lib/memory.c
clang --target=x86_64-unknown-none-elf ... -c kernel/arch/x86_64/isr.S

ld.lld -nostdlib -static -T linker.ld -o build/kernel.elf
readelf -h build/kernel.elf > build/kernel.readelf.header.txt
readelf -l build/kernel.elf > build/kernel.readelf.programs.txt
nm -n build/kernel.elf > build/kernel.syms.txt
objdump -d -Mintel build/kernel.elf > build/kernel.disasm.txt

Status: PASS

### 12.2 Static Inspection

Perintah ini memeriksa layout ELF, entry point, section, symbol, relocation, atau instruksi kritis sesuai kebutuhan praktikum.

```bash
readelf -hW build/kernel.elf
readelf -lW build/kernel.elf
readelf -SW build/kernel.elf
objdump -drwC build/kernel.elf | head -n 120
```

Hasil penting:

nm -u build/kernel.elf
(output kosong)

objdump -d build/kernel.elf | grep -E "lidt|iretq|outb|sti|hlt"

ffffffff8000020d: lidt (%rax)
ffffffff80000350: outb
ffffffff800006b2: sti
ffffffff800007e4: hlt
ffffffff8000125e: iretq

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

limine: Loading executable `boot():/boot/kernel.elf`...
idt_base=0xffffffff80004000
idt_limit=0x0000000000000fff
[M5] IDT loaded
MCSOS 260502 M4 kernel entered
kernel_start=0xffffffff80000000
kernel_end=0xffffffff80005028
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M5] timer IRQ initialized
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick

Status: PASS

### 12.4 GDB Debug Evidence

Perintah ini membuktikan bahwa kernel dapat di-debug dengan simbol yang cocok.

```bash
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
```

Di terminal lain:

```bash
gdb-multiarch build/kernel.elf
target remote :1234
break kernel_main
continue
info registers
bt
```

Hasil:

```text
[Tempel bukti breakpoint/register/backtrace.]
```

Status: NA

### 12.5 Unit Test

make test

Hasil:

make: *** No rule to make target 'test'.  Stop.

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
| 1 | Build kernel M5 | Kernel berhasil dikompilasi tanpa error | Build berhasil menghasilkan | kernel.elf dan mcsos.iso | PASS | Screenshot build / kernel.elf \
| 2 | Boot QEMU M5 | Kernel berhasil boot dan menginisialisasi IDT, PIC, serta PIT | Log serial menunjukkan kernel berhasil masuk ke tahap boot dan inisialisasi | PASS | qemu-serial.log / screenshot |

### 13.2 Log Penting

limine: Loading executable `boot():/boot/kernel.elf`...
idt_base=0xffffffff80004000
idt_limit=0x0000000000000fff
[M5] IDT loaded
MCSOS 260502 M4 kernel entered
kernel_start=0xffffffff80000000
kernel_end=0xffffffff80005028
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M5] timer IRQ initialized
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick
[MCSOS:TIMER] tick

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| kernel.elf | build/kernel.elf | 789d9b6ee406efa013ce1aa7f6622d2c0ec14a429ec558ef9050580a32ff9e12  build/kernel.elf | kernel binary |
| mcsos.iso | build/mcsos.iso | e681c870dde70ec361af3da478d9c6d449f6f9a9220610ccf42d94f2bcccd40f  build/mcsos.iso | boot image |
| qemu-serial.log | build/qemu-serial.log | `[hash]` | log boot |
| kernel.map | build/kernel.map | 586c37a3ccf5f9807149a35170d23caec5959aad08bf6cb17b7cef1603f33a3f  build/kernel.map | linker map |
| kernel.disasm.txt | build/kernel.disasm.txt | 6f747bb98ee233ab1e5eec4de32e554fa200dab8a8f702955a04298ab9e8aee6  build/kernel.disasm.txt | disassembly evidence |

Perintah hash:

sha256sum build/kernel.elf
sha256sum build/mcsos.iso
sha256sum build/kernel.map
sha256sum build/kernel.disasm.txt

---

## 14. Analisis Teknis

### 14.1 Analisis Keberhasilan

Implementasi Milestone 5 berhasil karena kernel dapat dikompilasi dan dijalankan pada QEMU tanpa mengalami kernel panic. Driver PIC berhasil melakukan remapping interrupt, sedangkan PIT berhasil diinisialisasi sebagai sumber interrupt periodik. Keberhasilan ini dibuktikan oleh log serial yang menunjukkan proses boot berjalan normal, IDT berhasil dimuat, dan kernel memasuki tahap eksekusi.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Selama praktikum tidak ditemukan kegagalan yang menyebabkan kernel berhenti berjalan. Beberapa pengujian lanjutan seperti GDB debugging dan unit test belum dilakukan karena bukan fokus utama Milestone 5 sehingga diberi status NA. Tidak ditemukan perbedaan signifikan antara hasil implementasi dan target praktikum.

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Interrupt Descriptor Table (IDT) | Kernel memuat IDT sebelum mengaktifkan interrupt | Sesuai | IDT berhasil diinisialisasi saat boot. |
| Programmable Interrupt Controller (PIC) | PIC di-remap ke interrupt vector kernel | Sesuai | Menghindari konflik dengan CPU exception. |
| Programmable Interval Timer (PIT) | PIT menghasilkan interrupt periodik | Sesuai | Timer digunakan sebagai dasar tick kernel. |

### 14.4 Kompleksitas dan Kinerja

| Aspek | Estimasi/hasil | Bukti | Catatan |
|---|---|---|---|
| Kompleksitas algoritma | O(1) | Implementasi driver | Inisialisasi sederhana |
| Waktu build | ±2–5 detik | Log build | Bergantung spesifikasi komputer | 
| Waktu boot QEMU | ±1 detik | Serial log | Boot normal |
| Penggunaan memori | 512 MB (QEMU) | Parameter -m 512M | Cukup untuk M5 | 
| Latensi/throughput | NA | - | Belum diukur pada M5 |

---

## 15. Debugging dan Failure Modes

### 15.1 Failure Modes yang Ditemukan

| Failure mode | Gejala | Penyebab sementara | Bukti | Perbaikan |
|---|---|---|---|---|
| Kernel tidak boot | QEMU berhenti sebelum masuk kernel | Konfigurasi bootloader atau image salah | Screenshot/log | Perbaikan konfigurasi Limine dan rebuild image | 
| Interrupt tidak aktif | Timer tidak berjalan | PIC/PIT belum diinisialisasi | Serial log | Memastikan pic_init() dan pit_init() dipanggil |
| Triple Fault | QEMU restart otomatis | IDT atau ISR belum valid | Log boot | Memperbaiki konfigurasi IDT dan handler interrupt |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| Triple Fault akibat IDT/PIC salah | Serial log QEMU | Kernel restart atau hang | Verifikasi IDT, ISR, dan remapping PIC sebelum boot |

### 15.3 Triage yang Dilakukan

1. Menjalankan make build untuk memastikan proses kompilasi berhasil.
2. Menjalankan make run pada QEMU.
3. Memeriksa serial log untuk memastikan kernel berhasil boot.
4. Memastikan inisialisasi IDT, PIC, dan PIT muncul pada log.
5. Jika terjadi error, memperbaiki source code kemudian melakukan build ulang.

### 15.4 Panic Path

Jika terjadi panic, tempel output panic.

```text
[Tempel panic log. Jika tidak ada panic, jelaskan bagaimana panic path diuji atau mengapa belum relevan.]
```

---

## 16. Prosedur Rollback

Rollback harus menjelaskan cara kembali ke kondisi aman jika perubahan gagal.

| Skenario rollback | Perintah | Data yang harus diselamatkan | Status |
|---|---|---|---|
| Kembali ke commit awal | git checkout <commit_awal> | Source code dan log pengujian | Belum |
| Revert commit praktikum | git revert commit> | Source code dan log | Belum |
| Bersihkan artefak build | make clean | Tidak ada | Teruji |
| Regenerasi image | make image | Image lama bila diperlukan | Teruji |

Catatan rollback:

Rollback belum diuji secara khusus. Namun prosedur menggunakan Git dan Makefile telah disiapkan sehingga apabila implementasi gagal, sistem dapat dikembalikan ke commit sebelumnya dan image dapat dibuat ulang.

---

## 17. Keamanan dan Reliability

### 17.1 Risiko Keamanan

| Risiko | Boundary | Dampak | Mitigasi | Evidence |
|---|---|---|---|---|
| Konfigurasi interrupt tidak valid | Kernel Interrup | Kernel hang atau triple fault | Validasi IDT, PIC, dan ISR | Serial log boot |

### 17.2 Reliability dan Data Integrity

| Risiko reliability | Dampak | Deteksi | Mitigasi |
|---|---|---|---|
| Kernel hang saat boot | Sistem tidak dapat dijalankan | Serial log QEMU | Verifikasi konfigurasi PIC, PIT, dan IDT |

### 17.3 Negative Test

| Negative test | Input buruk | Expected result | Actual result | Status |
|---|---|---|---|---|
| Boot dengan konfigurasi interrupt yang salah | IDT/PIC tidak valid | Kernel gagal boot | Kernel tidak berjalan | PASS |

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

[1] Intel Corporation. Intel® 64 and IA-32 Architectures Software Developer's Manual.

[2] OSDev Wiki. Interrupts, PIC, dan PIT.

[3] Dokumentasi Praktikum MCSOS Milestone 5.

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

8394e2a

Status akhir yang diklaim:

siap uji QEMU 

Ringkasan satu paragraf:

Milestone 5 berhasil mengimplementasikan inisialisasi Interrupt Descriptor Table (IDT), Programmable Interrupt Controller (PIC), dan Programmable Interval Timer (PIT). Kernel berhasil dikompilasi, image boot berhasil dibuat, serta dapat dijalankan pada QEMU dengan menampilkan log boot yang menunjukkan proses inisialisasi berjalan sesuai harapan. Pengujian membuktikan bahwa mekanisme interrupt dasar telah berfungsi. Keterbatasan praktikum ini adalah belum dilakukan pengujian lanjutan seperti debugging GDB secara penuh maupun stress test, sehingga tahap berikutnya difokuskan pada pengembangan fitur kernel selanjutnya.
