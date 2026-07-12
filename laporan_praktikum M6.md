# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M6_2586207073018.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:** x86_64, QEMU, Windows 11 x64 dengan WSL 2, kernel monolitik pendidikan, C17 freestanding dengan assembly minimal, dan subset POSIX-like jangka panjang  
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | M6 |
| Judul praktikum | Physical Memory Manager, Boot Memory Map, dan Bitmap Frame Allocator pada MCSOS |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | `[URL repo privat / path lokal]` |
| Branch | m6-pmm |
| Commit awal | 8394e2a |
| Commit akhir | 99c7a43 |
| Status readiness yang diklaim | siap uji QEMU |

---

## 1. Sampul

# Laporan Praktikum M6  
## Physical Memory Manager, Boot Memory Map, dan Bitmap Frame Allocator pada MCSOS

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

- Menggunakan AI assistant untuk membantu menjelaskan implementasi PMM,
- validasi alur allocator bitmap, dan penyusunan dokumentasi laporan.

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Mengimplementasikan Physical Memory Manager berbasis bitmap.
2. Mengelola alokasi frame memory fisik.
3. Mengelola pembebasan frame memory fisik.
4. Melakukan reservasi region tertentu pada memory map.
5. Mengintegrasikan PMM ke kernel utama.
6. Melakukan validasi melalui host unit test.
7. Memastikan PMM dapat berjalan pada environment QEMU.

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Memahami konsep frame allocator | Implementasi pmm.c |
| Memahami memory bitmap | bitmap_set, bitmap_clear, bitmap_test |
| Mampu membuat allocator freestanding | pmm_alloc_frame() |
| Mampu melakukan testing allocator | tests/test_pmm_host.c |
| Integrasi subsystem kernel | kernel/core/kmain.c |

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

Praktikum ini hanya mengimplementasikan PMM (Physical Memory Manager).
Belum mencakup Virtual Memory Manager, paging, heap allocator,
maupun scheduler.

---

## 6. Dasar Teori Ringkas

Praktikum M6 berfokus pada implementasi Physical Memory Manager (PMM) pada kernel MCSOS. PMM adalah komponen kernel yang bertugas mengelola memori fisik secara langsung, terutama dalam bentuk page frame. Pada milestone ini digunakan pendekatan bitmap allocator, di mana setiap bit merepresentasikan satu frame memori.
Bitmap allocator dipilih karena sederhana, efisien, dan mudah diintegrasikan ke kernel freestanding. Dengan metode ini kernel dapat melacak frame mana yang kosong, terpakai, maupun direservasi.

### 6.1 Konsep Sistem Operasi yang Diuji

Physical Memory Manager (PMM) merupakan subsistem kernel yang berfungsi untuk
mengelola memori fisik. Dalam implementasi MCSOS, PMM bekerja dengan membaca
boot memory map yang diberikan bootloader, lalu mengubahnya menjadi bitmap.

Setiap frame memory memiliki ukuran 4096 byte (4 KB), sesuai page size standar
x86_64. Status frame disimpan dalam bitmap:

0 = free
1 = used

PMM memiliki fungsi utama:
- pmm_init_from_map() → inisialisasi bitmap berdasarkan memory map
- pmm_alloc_frame() → mencari dan mengalokasikan frame kosong
- pmm_free_frame() → membebaskan frame yang sudah dipakai
- pmm_reserve_range() → menandai region tertentu sebagai reserved

Konsep ini penting karena menjadi fondasi untuk Virtual Memory Manager (VMM)
pada milestone berikutnya.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| Long mode | Mode 64-bit untuk addressing fisik | Kernel boot sukses |
| Paging | PMM menyiapkan frame untuk page table | Persiapan milestone berikutnya |
| Physical Address | Digunakan untuk alloc/free frame | pmm_alloc_frame() |
| Page size (4KB) | Unit dasar allocator | PMM_PAGE_SIZE |
| Memory Map | Input untuk PMM initialization | boot_mem_region |
| Interrupt Timer | Membuktikan kernel tetap berjalan setelah PMM init | [MCSOS:TIMER] tick |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | C17 freestanding dan assembly minimal |
| Runtime | Tanpa hosted libc, seluruh fungsi runtime dibuat manual |
| ABI | x86_64 System V ABI |
| Compiler flags kritis | -ffreestanding, -fno-builtin, -mno-red-zone, -nostdlib, -fno-pie, -fno-stack-protector |
| Risiko undefined behavior | Pointer invalid, alignment error, integer overflow, bitmap out-of-bounds|

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Intel® 64 and IA-32 Architectures Software Developer’s Manual | Memory Management & Paging | Menjadi dasar teori pengelolaan memori fisik dan page frame |
| 2 | OSDev Wiki |Physical Memory Manager | Digunakan sebagai referensi konsep bitmap allocator |
| 3 | Limine Boot Protocol Documentation | Boot Memory Map Handoff | Menjelaskan bagaimana bootloader memberikan memory map ke kernel |
| 4 | Operating Systems: Three Easy Pieces | Memory Virtualization | Memahami hubungan PMM dengan VMM |
| 5 | Dokumentasi Praktikum MCSOS M6 | Implementasi PMM | Menjadi acuan utama implementasi praktikum |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64 |
| Lingkungan build | WSL 2 Ubuntu |
| Target ISA | x86_64 |
| Target ABI | x86_64-unknown-none-elf |
| Emulator | QEMU (qemu-system-x86_64) |
| Firmware emulator | OVMF (UEFI firmware) |
| Debugger | GDB/gdb-multiarch  |
| Build system | Make |
| Bahasa utama | C17 freestanding |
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
| Path repository di WSL | `` `[mis. ~/src/mcsos]` `` |
| Apakah berada di filesystem Linux WSL, bukan /mnt/c | Ya |
| Remote repository | `[URL repo privat jika ada]` |
| Branch | m6-pmm |
| Commit hasil awal | 8394e2a |
| Commit hasil akhir | 99c7a43 |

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
│   ├── pmm.c
│   ├── serial.c
│   └── trap.c
├── include
│   ├── io.h
│   ├── mcsos
│   │   ├── kernel
│   │   ├── pic.h
│   │   ├── pit.h
│   │   ├── pmm.h
│   │   └── serial.h
│   └── types.h
└── lib
    └── memory.c
    
── tests
│   ├── test_pmm_host.c
│   └── toolchain
│       └── freestanding_probe.c

### 8.2 File yang Dibuat atau Diubah

| File | Jenis perubahan | Alasan perubahan | Risiko |
|---|---|---|---|
| kernel/include/mcsos/pmm.h | baru | Membuat interface Physical Memory Manager (PMM) | Rendah, karena hanya deklarasi |
| kernel/core/pmm.c | baru | Implementasi inti PMM berbasis bitmap allocator | Tinggi, karena berhubungan langsung dengan memory frame |
| tests/test_pmm_host.c | baru | Unit testing PMM di host environment | Rendah, hanya untuk validasi |
| tools/scripts/check_m6_static.sh | baru | Audit static build dan host test otomatis | Rendah, hanya script bantu |
| kernel/core/kmain.c | ubah | Integrasi PMM ke kernel utama melalui kernel_memory_init() | Tinggi, karena mempengaruhi boot kernel |
| Makefile | ubah | Menambahkan build target untuk PMM dan host test | Sedang, mempengaruhi pipeline build |
| build/test_pmm_host | baru (artefak) | Hasil binary host-side testing | Rendah |
| build/mcsos.iso | ubah (artefak) | Rebuild image kernel setelah integrasi M6 |Sedang |

### 8.3 Ringkasan Diff

git status --short
git diff --stat
git log --oneline -n 5

Output:

99c7a43 (HEAD -> m6-pmm) M6: implement PMM core and kernel integration
8394e2a (praktikum/m5-timer-irq) M5: add PIC remap and PIT timer IRQ
a5f9126 (m4-idt-exception-path) M4 add x86_64 IDT and exception trap path
a56767d baseline M3 ready for M4
2154e68 (tag: m3-done, praktikum/m3-panic-debug-audit) M3 final panic path logging gdb and audit complete

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Pada milestone M6, masalah utama yang diselesaikan adalah belum adanya
mekanisme pengelolaan memori fisik pada kernel MCSOS.

Sebelum milestone ini, kernel hanya dapat melakukan booting, inisialisasi
interrupt, timer, dan logging, tetapi belum memiliki ownership state terhadap
frame memori fisik.

Hal ini menyebabkan kernel belum dapat:
1. Mengetahui frame memori mana yang bebas digunakan.
2. Menandai frame yang telah dipakai kernel.
3. Melakukan alokasi memori fisik secara aman.
4. Melepas kembali frame yang tidak dipakai.
5. Menjaga area memori reserved agar tidak tertimpa.

Untuk menyelesaikan masalah tersebut, dibuatlah Physical Memory Manager (PMM)
berbasis bitmap yang mampu melacak seluruh frame fisik secara efisien.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Menggunakan bitmap allocator | Linked list allocator | Lebih sederhana dan hemat memori | Perlu perhitungan bit yang teliti |
| Page size 4096 byte | Page size lain | Standar x86_64 | Fragmentasi tetap ada |
| Static bitmap allocation | Dynamic allocation | Kernel belum punya heap allocator | Ukuran bitmap fixed |
| Host-side unit testing | Kernel-only testing | Lebih mudah debugging | Tidak seluruh kondisi kernel teruji |
| Integrasi PMM di awal boot | Integrasi setelah subsistem lain | Memory ownership harus tersedia sejak awal | Error boot bisa lebih fatal |

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

mermaid
flowchart TD
    A[Bootloader Limine] --> B[Memory Map Boot]
    B --> C[PMM Initialization]
    C --> D[Bitmap Allocation]
    D --> E[Frame Free Check]
    E --> F[Frame Allocation]
    F --> G[Frame Release]
    G --> H[Kernel Runtime]
    H --> I[Timer Interrupt]
    I --> J[Log Output]

Penjelasan diagram:

Diagram di atas menunjukkan alur kerja Physical Memory Manager (PMM) pada
milestone M6.

Proses dimulai dari bootloader Limine yang memberikan memory map kepada kernel.
Memory map ini berisi informasi area memori usable, reserved, dan kernel area.

Kernel kemudian melakukan PMM initialization melalui fungsi
pmm_init_from_map(), yang bertugas membaca memory map dan mengubahnya menjadi
bitmap status frame.

Setelah bitmap selesai dibuat, kernel dapat melakukan pengecekan frame kosong
menggunakan pmm_is_frame_free(), lalu mengambil frame dengan
pmm_alloc_frame() dan mengembalikannya dengan pmm_free_frame().

Setelah PMM berhasil aktif, kernel melanjutkan runtime normal seperti milestone
sebelumnya, termasuk timer interrupt melalui PIT dan pencatatan log serial.

Batas tanggung jawab tiap komponen:
1. Bootloader → menyediakan memory map awal.
2. PMM → mengelola status frame fisik.
3. Kernel → menggunakan PMM untuk kebutuhan alokasi memori.
4. Timer IRQ → memastikan kernel tetap aktif setelah PMM diinisialisasi.
5. Logging → memberikan bukti bahwa seluruh tahapan berjalan dengan benar.

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| pmm_init_from_map() | kernel_memory_init() | PMM subsystem | Memory map valid dan bitmap tersedia | PMM berhasil diinisialisasi | Return false jika map invalid |
| pmm_alloc_frame() | Kernel | PMM subsystem | Ada frame kosong | Mengembalikan alamat frame | Return PMM_INVALID_FRAME |
| pmm_free_frame() | Kernel | PMM subsystem | Frame sebelumnya teralokasi | Frame menjadi free kembali | Return false jika double free |
| pmm_is_frame_free() | Kernel/Test | PMM subsystem | Frame address valid | Status frame diketahui | Return false jika invalid |
| pmm_reserve_range() | Kernel | PMM subsystem | Range valid | Area berubah jadi reserved | Gagal jika overlap tidak valid |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| struct pmm_state | bitmap, frame_count, free_count | Kernel PMM | Selama kernel aktif | Free count harus sesuai bitmap |
| struct boot_mem_region | base, length, type |Bootloader/Kernel | Saat boot init | Region tidak overlap |
| kernel_pmm_bitmap[] | Bitmap status frame | Kernel | Permanen | 1 bit = 1 frame | 
| kernel_pmm | PMM global state | Kernel | Permanen | Harus valid setelah init |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. Setiap physical frame hanya boleh memiliki satu status: free, reserved, atau kernel-used.
2. Nilai free_count harus selalu sama dengan jumlah bit free pada bitmap.
3. Frame yang sudah di-allocate tidak boleh di-allocate ulang sebelum di-free.
4. Region kernel (BOOT_MEM_KERNEL_AND_MODULES) tidak boleh dianggap free.
5. Fungsi pmm_free_frame() tidak boleh menerima frame yang belum pernah di-allocate.
6. Bitmap PMM harus tetap sinkron dengan kondisi memori sebenarnya.
7. Setelah PMM aktif, kernel tetap harus bisa menjalankan interrupt timer tanpa crash.tidak boleh di-dereference langsung di kernel.]

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| Bitmap Physical Memory | PMM | None | Ya | Kernel masih berjalan single-core sehingga belum memerlukan locking. |
| Physical Frame | PMM Allocator | None | Ya | Frame hanya diakses oleh PMM selama proses alokasi dan pembebasan memori. |
| Memory Map Bootloader | Bootloader → Kernel | None | Tidak | Digunakan hanya saat proses inisialisasi PMM. |

Lock order yang berlaku:

Pada M6 belum diterapkan mekanisme locking seperti spinlock maupun mutex.
Kernel masih berjalan pada lingkungan single-core sehingga akses ke Physical
Memory Manager dilakukan secara berurutan selama proses boot. Oleh karena itu,
interrupt-disabled pada tahap inisialisasi sudah cukup untuk mencegah konflik
akses terhadap struktur data PMM.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| Out-of-bounds access | kernel/core/pmm.c | Validasi indeks bitmap sebelum mengakses frame | Review kode dan pengujian host |
| Null pointer | kernel/core/pmm.c | Pemeriksaan pointer sebelum digunakan | Unit test PMM berhasil |
| Integer overflow | Perhitungan nomor frame | Menggunakan tipe data uint64_t dan pengecekan batas | Review kode |
| Memory overlap | Inisialisasi PMM | Menandai area kernel dan reserved agar tidak dialokasikan | Output PMM initialized |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| Bootloader → PMM | Memory Map | Memeriksa tipe region memori sebelum dimasukkan ke bitmap | Region tidak valid diabaikan |
| PMM Allocator | Nomor frame | Memastikan frame berada dalam rentang memori fisik | Permintaan ditolak |
| Kernel Memory | Physical Address | Validasi alamat fisik sebelum digunakan | Kernel tidak melakukan alokasi |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 — Membuat Header PMM

Maksud langkah:

Membuat file header PMM sebagai dasar definisi struktur data, konstanta, dan prototype fungsi untuk pengelolaan memori fisik.

Perintah:

nano kernel/include/mcsos/pmm.h

Output ringkas:

File pmm.h berhasil dibuat.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| pmm.h | kernel/include/mcsos/pmm.h | Interface PMM |

Indikator berhasil:

Header dapat di-include tanpa error.

### Langkah 2 — Membuat Implementasi PMM

Maksud langkah:

Membuat implementasi PMM untuk mengatur frame fisik menggunakan bitmap.

Perintah:

nano kernel/core/pmm.c

Output ringkas:

File implementasi PMM selesai dibuat.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| pmm.c | kernel/core/pmm.c | Implementasi PMM |

Indikator berhasil:

Tidak ada error sintaks saat compile.

### Langkah 3 — Membuat Unit Test Host

Maksud langkah:

Membuat pengujian host untuk memvalidasi fungsi alloc, free, dan reserve pada PMM.

Perintah:

mkdir -p tests
nano tests/test_pmm_host.c

Output ringkas:

File unit test berhasil dibuat.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| test_pmm_host.c | tests/test_pmm_host.c | Unit test PMM |

Indikator berhasil:

File test siap dikompilasi.

### Langkah 4 — Menjalankan Kernel di QEMU

Maksud langkah:

Memverifikasi PMM berjalan di kernel runtime.

Perintah:

qemu-system-x86_64 -cdrom build/mcsos.iso -serial stdio

Output ringkas:

[M6] PMM initialized
[MCSOS:TIMER] tick

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| Serial log | Terminal | Bukti runtime kernel |

Indikator berhasil:

Kernel berjalan normal dan PMM aktif.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Clean build | make clean && make build | Kernel dan image berhasil dibangun tanpa error | PASS |
| Metadata toolchain | make meta | Metadata toolchain berhasil dibuat | PASS |
| Image generation | make image | File build/mcsos.iso berhasil dibuat | PASS |
| QEMU smoke test | make run | Kernel berhasil boot dan muncul log PMM | PASS |
| Test suite | make test | Unit test PMM berhasil dijalankan | PASS |

Catatan checkpoint:

Checkpoint M6 berhasil dicapai. Kernel dapat dibangun kembali dari kondisi
bersih (clean build), image boot berhasil dibuat, dan kernel dapat dijalankan
menggunakan QEMU. Pada saat proses boot muncul pesan "[M6] PMM initialized"
yang menunjukkan bahwa Physical Memory Manager telah berhasil diinisialisasi
dan siap digunakan oleh kernel.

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
clang --target=x86_64-unknown-none-elf ... -c kernel/core/pmm.c
clang --target=x86_64-unknown-none-elf ... -c kernel/core/kmain.c

ld.lld ... -o build/kernel.elf
llvm-objcopy ... build/mcsos.iso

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

Section Headers:
.text
.rodata
.data
.bss

nm -u build/kernel.elf
(output kosong)

objdump -drwC build/kernel.elf
Terlihat simbol PMM, IDT, PIC, dan PIT berhasil ter-link.

Status: PASS

### 12.3 QEMU Smoke Test

Perintah ini menjalankan image di QEMU dan menyimpan log serial untuk bukti deterministik.

qemu-system-x86_64 \
  -machine q35 \
  -cpu qemu64 \
  -m 512M \
  -serial stdio \
  -display none \
  -no-reboot \
  -no-reboot \
  -no-shutdown \
  -cdrom build/mcsos.iso

Hasil:

limine: Loading executable boot():/boot/kernel.elf...
idt_base=0xffffffff800005000
idt_limit=0x0000000000000fff
[M5] IDT loaded
[M6] PMM initialized
MCSOS 260502 M4 kernel entered
kernel_start=0xffffffff80000000
kernel_end=0xffffffff800206080
rflags=0x0000000000000082
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M5] timer IRQ initialized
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

chmod +x tools/scripts/check_m6_static.sh
./tools/scripts/check_m6_static.sh

Hasil:

M6 PMM host unit test: PASS
[PASS] M6 static check selesai

Status: PASS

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

[M5] IDT loaded
[M6] PMM initialized
MCSOS 260502 M4 kernel entered
kernel_start=0xffffffff80000000
kernel_end=0xffffffff800206080
[M3] selftest: basic invariants passed
[M4] selftest: IDT invariants passed
[M5] timer IRQ initialized
[MCSOS:TIMER] tick
M6 PMM host unit test: PASS
[PASS] M6 static check selesai

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| kernel.elf | build/kernel.elf | 789d9b6ee406efa013ce1aa7f6622d2c0ec14a429ec558ef9050580a32ff9e12  build/kernel.elf | kernel binary |
| mcsos.iso | build/mcsos.iso | e681c870dde70ec361af3da478d9c6d449f6f9a9220610ccf42d94f2bcccd40f  build/mcsos.iso | boot image |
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

Praktikum M6 berhasil karena modul Physical Memory Manager (PMM) telah
berhasil diinisialisasi dan dapat bekerja sesuai rancangan. Seluruh proses
build berlangsung tanpa error sehingga menghasilkan kernel.elf dan
mcsos.iso yang dapat dijalankan menggunakan QEMU.

Keberhasilan implementasi dibuktikan dengan munculnya log "[M6] PMM
initialized" pada serial output, kemudian kernel tetap melanjutkan proses
boot hingga timer interrupt menghasilkan log "[MCSOS:TIMER] tick". Hal
tersebut menunjukkan bahwa inisialisasi PMM tidak merusak subsistem yang
telah dibuat pada milestone sebelumnya. Struktur data bitmap PMM juga
berhasil digunakan untuk menandai frame memori sehingga allocator siap
digunakan pada praktikum berikutnya.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Selama implementasi ditemukan beberapa kendala, seperti kesalahan proses
build akibat file header yang belum sesuai, konfigurasi Makefile yang belum
lengkap, serta struktur direktori yang belum sesuai dengan template
praktikum. Selain itu sempat terjadi kegagalan menjalankan script
run_qemu.sh dan file serial log tidak terbentuk karena menggunakan nama
path yang berbeda.

Permasalahan tersebut diperbaiki dengan melengkapi file PMM, memperbaiki
konfigurasi Makefile, memastikan seluruh header telah di-include, serta
menjalankan kernel secara langsung menggunakan QEMU. Setelah perbaikan,
kernel berhasil melakukan boot dan log PMM berhasil muncul sesuai yang
diharapkan.

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Physical Memory Manager | PMM menggunakan bitmap untuk mengelola frame fisik | Sesuai | Setiap frame diberi status free atau used. |
| Memory Map | Menggunakan informasi dari bootloader | Sesuai | Region memori diproses saat inisialisasi PMM. |
| Bitmap Allocation | Bitmap digunakan untuk pencarian frame kosong | Sesuai | Mempermudah proses alokasi memori fisik. |
| Kernel Memory Protection | Area kernel ditandai sebagai reserved | Sesuai | Mencegah frame kernel dialokasikan ulang. |

### 14.4 Kompleksitas dan Kinerja

| Aspek | Estimasi/hasil | Bukti | Catatan |
|---|---|---|---|
| Kompleksitas algoritma | O(n) | Bitmap scan | Pencarian frame dilakukan secara linear. |
| Waktu build | Beberapa detik | Log build | Tidak ditemukan error. |
| Waktu boot QEMU | Kurang dari 5 detik | Serial log | Kernel berhasil mencapai tahap PMM. |
| Penggunaan memori | Sesuai kebutuhan kernel | Log PMM | Belum dilakukan pengukuran detail. |
| Latensi/throughput | NA | - | Belum dilakukan benchmark pada M6. |

---

## 15. Debugging dan Failure Modes

### 15.1 Failure Modes yang Ditemukan

| Failure mode | Gejala | Penyebab sementara | Bukti | Perbaikan |
|---|---|---|---|---|
| Build gagal | Kernel tidak berhasil dibuat | Header atau Makefile belum sesuai | Error compiler | Memperbaiki include dan Makefile | 
| QEMU timeout | Kernel berhenti saat boot | Konfigurasi QEMU belum sesuai | Timeout QEMU | Menjalankan ulang dengan konfigurasi yang benar | 
| Serial log tidak muncul | File log tidak terbentuk | Path log salah | File tidak ditemukan | Menggunakan output serial yang benar |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| Frame dialokasikan dua kali | Review kode dan pengujian | Kerusakan memori | Bitmap memastikan satu frame satu status |
| Memory map tidak valid | Log boot | PMM gagal inisialisasi | Validasi memory map |
| Akses frame di luar batas | Pemeriksaan indeks | Crash kernel | Validasi batas bitmap |

### 15.3 Triage yang Dilakukan

Diagnosis dilakukan secara bertahap dimulai dengan memeriksa hasil build,
kemudian menjalankan kernel menggunakan QEMU dan mengamati serial log.
Apabila ditemukan kesalahan, dilakukan pemeriksaan terhadap Makefile,
struktur direktori, file header, dan implementasi PMM. Setelah seluruh
perbaikan dilakukan, kernel dibangun ulang hingga muncul log
"[M6] PMM initialized" yang menandakan implementasi berhasil.

### 15.4 Panic Path

Jika terjadi panic, tempel output panic.

Selama pelaksanaan praktikum M6 tidak ditemukan kondisi panic maupun
kernel crash. Kernel berhasil melakukan proses boot hingga tahap
inisialisasi PMM dan melanjutkan eksekusi ke timer interrupt. Oleh karena
itu tidak terdapat panic log yang dapat dilampirkan pada praktikum ini.

---

## 16. Prosedur Rollback

Rollback harus menjelaskan cara kembali ke kondisi aman jika perubahan gagal.

| Skenario rollback | Perintah | Data yang harus diselamatkan | Status |
|---|---|---|---|
| Kembali ke commit awal | git checkout <commit_awal> | Source code dan log pengujian | Belum diuji |
| Revert commit praktikum | git revert <commit_M6> | Source code repository | Belum diuji |
| Bersihkan artefak build | make clean | Tidak ada (hanya file build) | Teruji |
| Regenerasi image | make image atau make all | Source code | Teruji |

Catatan rollback:

Rollback penuh tidak dilakukan karena implementasi M6 berhasil dibangun dan dapat dijalankan. Apabila terjadi kegagalan, proses pemulihan dapat dilakukan dengan membersihkan artefak build menggunakan make clean, membangun ulang proyek, atau kembali ke commit sebelumnya menggunakan Git.

---

## 17. Keamanan dan Reliability

### 17.1 Risiko Keamanan

| Risiko | Boundary | Dampak | Mitigasi | Evidence |
|---|---|---|---|---|
| Invalid memory access | PMM allocator | Kernel crash | Validasi bitmap dan frame | Review kode & log boot |

### 17.2 Reliability dan Data Integrity

| Risiko reliability | Dampak | Deteksi | Mitigasi |
|---|---|---|---|
| Bitmap tidak sinkron | Alokasi memori salah | Log PMM | Validasi bitmap saat inisialisasi |

### 17.3 Negative Test

| Negative test | Input buruk | Expected result | Actual result | Status |
|---|---|---|---|---|
| Build tanpa perubahan | Source belum lengkap | Error build muncul | Build berhasil setelah perbaikan | PASS |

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

[1] OSDev Wiki. Physical Memory Manager (PMM).
https://wiki.osdev.org/Page_Frame_Allocation

[2] OSDev Wiki. Memory Management.
https://wiki.osdev.org/Memory_Management

[3] Intel Corporation. Intel® 64 and IA-32 Architectures Software Developer's Manual.
https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html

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

99c7a43

Status akhir yang diklaim:

siap uji QEMU

Ringkasan satu paragraf:

Pada praktikum M6 berhasil diimplementasikan Physical Memory Manager (PMM) menggunakan mekanisme bitmap untuk mengelola frame memori fisik. Kernel berhasil dibangun tanpa error, menghasilkan kernel.elf dan mcsos.iso, serta dapat dijalankan pada QEMU. Hasil pengujian menunjukkan proses inisialisasi PMM berhasil dan tidak mengganggu subsistem sebelumnya. Implementasi ini menjadi dasar pengelolaan memori fisik yang akan digunakan pada praktikum selanjutnya.
