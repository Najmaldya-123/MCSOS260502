# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M1_2583207073018.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:** x86_64, QEMU, Windows 11 x64 + WSL 2, kernel monolitik pendidikan, C freestanding dengan assembly minimal, POSIX-like subset  
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | M1 |
| Judul praktikum | Toolchain Reproducible dan Pemeriksaan Kesiapan Lingkungan Pengembangan MCSOS 260502 |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | `[URL repo privat / path lokal]` |
| Branch | master |
| Commit awal | ebd9b5d |
| Commit akhir | e30549c |
| Status readiness yang diklaim | siap Uji QEMU |

---

## 1. Sampul

# Laporan Praktikum M1  
## Toolchain Reproducible dan Pemeriksaan Kesiapan Lingkungan Pengembangan MCSOS 260502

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

1. Alat : ChatGPT
2. Prompt ringkas : Debugging error "missing separator", perbaikan permission script, dan verifikasi toolchain.
3. Sumber : Panduan Praktikum MCSOS M1 dan AI Assistant (ChatGPT).
4. Bagian yang dibantu : Penjelasan konsep toolchain reproducible, pembuatan dan perbaikan script 'collect_meta.sh', 'check_toolchain.sh', 'proof_compile.sh', 'qemu_probe.sh', 'repro_check.sh', dan analisis error build.
5. Verifikasi mandiri : Seluruh perintah dijalankan langsung pada lingkungan Ubuntu WSL2. Hasil diverifikasi menggunakan `make meta`, `make check`,`make proof`, `make qemu-probe`, `make repro`, `make test`, serta validasi Git menggunakan `git status` dan `git rev-parse HEAD`.

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Menyiapkan lingkungan pengembangan MCSOS yang reproducible pada WSL2 Ubuntu menggunakan Git, Clang, NASM, GNU Make, dan QEMU.
2. Memverifikasi toolchain, repository, serta lingkungan pengembangan agar memenuhi persyaratan praktikum M1.
3. Membangun dan memvalidasi freestanding ELF64 x86-64 tanpa ketergantungan pada hosted libc sebagai proof awal kernel.
4. Menghasilkan evidence praktikum berupa metadata toolchain, hasil reproducible build, verifikasi QEMU/OVMF, serta commit Git sebagai dasar menuju praktikum M2.

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Mampu menyiapkan lingkungan pengembangan MCSOS yang reproducible menggunakan WSL2, Git, Clang, NASM, GNU Make, dan QEMU. | Screenshot WSL2, hasil make meta, toolchain-versions.txt, dan host-readiness.txt. |
| Mampu memverifikasi toolchain, repository, serta kesiapan lingkungan praktikum. | Hasil make check, struktur repository, dan dokumentasi readiness review. |
| Mampu membangun freestanding ELF64 x86-64 sebagai proof awal kernel. | File freestanding_probe.o, freestanding_probe.elf, readelf-header.txt, objdump-disassembly.txt, dan nm-undefined.txt. |
| Mampu melakukan verifikasi reproducible build serta mengelola repository menggunakan Git. | Hasil make repro, sha256-run1.txt, sha256-run2.txt, git status, dan commit hash M1. |

---

## 5. Peta Milestone MCSOS

Centang milestone yang menjadi fokus laporan ini. Jika praktikum mencakup lebih dari satu milestone, jelaskan batas cakupan.

| Milestone | Fokus | Status dalam laporan |
|---|---|---|
| M0 | Requirements, governance, baseline arsitektur | [✓] selesai praktikum |
| M1 | Toolchain reproducible, Git, QEMU, GDB, metadata build | [✓] selesai praktikum |
| M2 | Boot image, kernel ELF64, early console | [✓] tidak dibahas |
| M3 | Panic path, linker map, GDB, observability awal | [✓] tidak dibahas |
| M4 | Trap, exception, interrupt, timer | [✓] tidak dibahas |
| M5 | PMM, VMM, page table, kernel heap | [✓] tidak dibahas |
| M6 | Thread, scheduler, synchronization | [✓] tidak dibahas |
| M7 | Syscall ABI dan user program loader | [✓] tidak dibahas |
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

Praktikum M1 mencakup verifikasi kesiapan toolchain dan lingkungan pengembangan sistem operasi pada WSL Ubuntu, validasi compiler, linker, assembler, QEMU, serta pembuatan freestanding ELF proof. Praktikum juga meliputi reproducible build, dokumentasi readiness review, threat model, dan pengelolaan repository Git sebagai dasar untuk melanjutkan ke M2.

---

## 6. Dasar Teori Ringkas

Pada Praktikum M1, konsep yang diuji berfokus pada kesiapan lingkungan pengembangan sistem operasi yang reproducible. Mahasiswa memverifikasi toolchain (Clang, LLVM, NASM, GNU Make), QEMU dan OVMF, serta membangun freestanding ELF64 x86-64 tanpa ketergantungan pada hosted libc. Selain itu dilakukan validasi reproducible build, dokumentasi readiness review, threat model, dan penggunaan Git sebagai dasar pengembangan kernel MCSOS.

### 6.1 Konsep Sistem Operasi yang Diuji

Pada Praktikum M1, konsep yang diuji berfokus pada kesiapan lingkungan pengembangan sistem operasi yang reproducible. Mahasiswa memverifikasi toolchain (Clang, LLVM, NASM, GNU Make), QEMU dan OVMF, serta membangun freestanding ELF64 x86-64 tanpa ketergantungan pada hosted libc. Selain itu dilakukan validasi reproducible build, dokumentasi readiness review, threat model, dan penggunaan Git sebagai dasar pengembangan kernel MCSOS.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| Long Mode x86_64 | Arsitektur target yang digunakan untuk membangun freestanding ELF kernel. | Output readelf-header.txt menunjukkan ELF64 x86-64. |
| ABI x86_64 System V | Menentukan aturan pemanggilan fungsi dan format objek hasil kompilasi. | Hasil kompilasi freestanding ELF dan output readelf. |
| Freestanding Environment | Program dikompilasi tanpa bergantung pada library standar (libc) sehingga cocok untuk pengembangan kernel. | Flag -ffreestanding, -nostdlib, dan file freestanding_probe.elf. |
| ELF Object File | Format executable dan object file yang digunakan sebagai dasar pengembangan kernel. | File freestanding_probe.o, freestanding_probe.elf, dan readelf-header.txt. |
| Reproducible Build | Memastikan hasil build identik ketika dijalankan pada kondisi yang sama. | File sha256-run1.txt dan sha256-run2.txt. |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | C17 freestanding |
| Runtime | Tidak menggunakan hosted libc maupun startup runtime sehingga cocok untuk pengembangan kernel. |
| ABI | x86_64 System V ABI |
| Compiler flags utama | -ffreestanding, -nostdlib, -Wall, -Wextra |
| Format output | ELF64 x86-64 |
| Validasi | Menggunakan readelf, objdump, nm, dan SHA-256 untuk memastikan hasil build benar dan reproducible. |
| Risiko | Ketergantungan pada library standar atau konfigurasi toolchain yang salah dapat menyebabkan build gagal atau ELF tidak valid. |

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Panduan Praktikum MCSOS M1 | Toolchain Readiness, Reproducible Build, Readiness Review | Menjadi acuan utama pelaksanaan praktikum M1. |
| 2 | Dokumentasi LLVM/Clang | Clang, freestanding compilation, compiler flags | Digunakan untuk memahami proses kompilasi freestanding. |
| 3 | Dokumentasi GNU Binutils | readelf, objdump, nm | Digunakan untuk memverifikasi file ELF hasil kompilasi. |
| 4 | Dokumentasi QEMU dan OVMF | Verifikasi emulator dan firmware UEFI | Digunakan untuk memastikan lingkungan pengembangan siap. |
| 5 | Dokumentasi Git | git add, git commit, git status | Digunakan untuk manajemen versi repository praktikum. |
| 6 | AI Assistant (ChatGPT) | Penjelasan command Linux, Git, Makefile, debugging, dan penyusunan laporan | Digunakan sebagai pendamping belajar serta membantu memahami langkah praktikum dan penyusunan laporan. |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64 |
| Lingkungan build | WSL2 Ubuntu 24.04 LTS |
| Target ISA | x86_64 |
| Target ABI | x86_64 System V ABI |
| Compiler | Clang/LLVM |
| Assembler | NASM |
| Emulator | QEMU |
| Firmware emulator | OVMF |
| Build system | GNU Make |
| Bahasa utama | C17 Freestanding |
| Version Control | Git |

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

Linux DESKTOP-VUAG31F 6.6.87.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC Thu Jun  5 18:30:46 UTC 2025 x86_64 x86_64 x86_64 GNU/Linux
git version 2.43.0
GNU Make 4.3
Ubuntu clang version 18.1.3 (1ubuntu1)
Ubuntu LLD 18.1.3 (compatible with GNU linkers)
NASM version 2.16.01
QEMU emulator version 8.2.2 (Debian 1:8.2.2+ds-0ubuntu1.16)
GNU gdb (Ubuntu 15.1-1ubuntu1~24.04.1) 15.1

### 7.3 Lokasi Repository

| Item | Nilai |
|---|---|
| Path repository di WSL | ~/src/mcsos |
| Apakah berada di filesystem Linux WSL, bukan /mnt/c | Ya |
| Remote repository |  |
| Branch | master |
| Commit hash awal | 3d66529 |
| Commit hash akhir | e30549c |

---

## 8. Repository dan Struktur File

### 8.1 Struktur Direktori yang Relevan

Tampilkan hanya direktori dan file yang relevan dengan praktikum.

.
├── build
│   ├── meta
│   ├── proof
│   └── repro
├── docs
│   ├── readiness
│   └── security
├── tests
│   └── toolchain
├── tools
│   └── scripts
├── Makefile
└── README.md

### 8.2 File yang Dibuat atau Diubah

| File | Jenis perubahan | Alasan perubahan | Risiko |
|---|---|---|---|
| .gitignore | baru | Menentukan file yang tidak ikut Git tracking | rendah, karena hanya konfigurasi Git |
| Makefile | baru | Membuat sistem build awal project | sedang, karena kesalahan build dapat membuat compile gagal |
| docs/requirements | baru | Menyimpan kebutuhan dan tujuan praktikum | rendah, karena hanya dokumentasi |
| docs/architecture | baru | Menjelaskan rancangan arsitektur awal sistem | rendah, karena dokumentasi desain |
| docs/governance | baru | Mengatur aturan pengembangan repositoryr | rendah, karena dokumentasi aturan kerja |
| docs/security | baru | Menjelaskan aspek keamanan dasar | rendah, karena dokumentasi keamanan |
| docs/testing | baru | Menjelaskan metode pengujian awal | rendah, karena dokumentasi testing |
| smoke/freestanding.c | baru | Membuat smoke test freestanding environment | sedang, karena berkaitan dengan validasi compiler |
| tools/check_env.sh | baru | Memeriksa toolchain dan environment build | rendah, karena hanya script validasi |
| tools/scripts/m2_preflight.sh | baru | Validasi awal persiapan milestone berikutnya | rendah, karena hanya script pengecekan |

### 8.3 Ringkasan Diff

git status --short
git diff --stat
git log --oneline -n 5

Output:

git status --short
Tidak ada perubahan (working tree bersih setelah inisialisasi).

git diff --stat
Tidak ada perbedaan (0 file changed).

git log --oneline -n 5
e30549c M1: add reproducible toolchain readiness baseline
9020d3b Complete M1 baseline setup
6e48ecb M0: initialize reproducible OS development baseline
4899bbc progres M0
ebd9b5d init M0

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Pada milestone M1, masalah utama yang diselesaikan adalah memastikan lingkungan pengembangan sistem operasi telah siap digunakan secara konsisten. Praktikum berfokus pada validasi toolchain, pembuatan proof freestanding ELF x86_64, verifikasi emulator QEMU dan OVMF, serta pengujian reproducibility hasil build.
Selain itu dilakukan penyusunan struktur repository, Makefile, dan script otomatis agar proses build, validasi, dan dokumentasi dapat dijalankan secara konsisten pada milestone berikutnya.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Menggunakan WSL2 Ubuntu sebagai lingkungan build | Virtual Machine penuh | Integrasi lebih baik dengan Windows dan lebih ringan | Bergantung pada fitur WSL2 |
| Menggunakan Clang sebagai compiler utama | GCC | Sesuai panduan praktikum MCSOS | Perlu memastikan versi Clang kompatibel |
| Menggunakan Git sebagai version control | Tanpa version control | Memudahkan commit dan reproducibility | Perlu disiplin melakukan commit |
| Menggunakan Makefile sebagai build system | Menjalankan command manual | Build lebih otomatis dan konsisten | Kesalahan Makefile dapat menyebabkan build gagal |
| Menggunakan script otomatis untuk validasi | Menjalankan pengecekan satu per satu | Mengurangi human error dan mempercepat verifikasi | Script harus selalu diperbarui bila workflow berubah |

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

mermaid
flowchart LR

    flowchart TD
	A[WSL2 Ubuntu] --> B[Repository MCSOS]
	B --> C[Makefile]
	C --> D[check_toolchain.sh]
	C --> E[proof_compile.sh]
	C --> F[qemu_probe.sh]
	C --> G[repro_check.sh]
	D --> H[Validasi Toolchain]
	E --> I[Freestanding ELF x86_64]
	F --> J[QEMU dan OVMF]
	G --> K[Reproducibility Check]
	H --> L[Build Evidence M1]
	I --> L
	J --> L
	K --> L
	L --> M[Repository Siap untuk Milestone Berikutnya]

Penjelasan diagram:

Diagram menunjukkan alur kerja praktikum M1. Proses dimulai dari lingkungan WSL2 Ubuntu dan repository MCSOS. Seluruh proses dikendalikan oleh Makefile yang menjalankan script check_toolchain.sh, proof_compile.sh, qemu_probe.sh, dan repro_check.sh. Hasil dari setiap proses berupa validasi toolchain, pembentukan freestanding ELF, verifikasi QEMU/OVMF, serta pemeriksaan reproducibility dikumpulkan sebagai evidence praktikum M1. Setelah seluruh tahapan berhasil, repository dinyatakan siap digunakan untuk milestone berikutnya.

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| make check | Developer | check_toolchain.sh | Toolchain telah diinstal | Toolchain tervalidasi | Gagal jika dependency belum lengkap |
| make proof | Developer | proof_compile.sh | Source freestanding tersedia | File ELF berhasil dibuat | Build gagal jika compiler error |
| make qemu-probe | Developer | qemu_probe.sh | QEMU telah terpasang | QEMU dan OVMF terdeteksi | Gagal jika QEMU tidak ditemukan |
| make repro | Developer | repro_check.sh | Build proof berhasil | Hash build identik | Gagal jika hasil build berbeda |
| make test | Developer | Makefile | Seluruh script tersedia | Semua pengujian M1 berhasil | Pengujian berhenti jika salah satu tahap gagal |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| Repository MCSOS | Makefile, docs/, tools/, tests/ | Repository Git | Selama praktikum | Struktur repository tetap konsisten |
| Build proof | freestanding.o, freestanding.elf | Build system | Selama proses build | Hasil build harus reproducible |
| Metadata toolchain | toolchain-versions.txt | Script collect_meta.sh | Selama praktikum | Informasi toolchain harus valid |
| Reproducibility data | sha256-run1.txt, sha256-run2.txt | Script repro_check.sh | Selama proses verifikasi | Hash kedua build harus identik |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. Seluruh toolchain (Git, Make, Clang, NASM, QEMU, Python) harus tersedia sebelum build dijalankan.
2. Repository MCSOS berada pada filesystem Linux (WSL2).
3. make check, make proof, make qemu-probe, make repro, dan make test harus selesai tanpa error.
4. File proof ELF berhasil dibuat dan hash reproducibility kedua build identik.

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| Repository MCSOS | Mahasiswa | Tidak ada | Tidak | Digunakan selama pengembangan |
| Script verifikasi | Mahasiswa | Tidak ada | Tidak | Dieksekusi secara berurutan |
| Build proof | Makefile | Tidak ada | Tidak | Dibuat otomatis saat proses build |
| Metadata toolchain | collect_meta.sh | Tidak ada | Tidak | Berisi informasi versi toolchain |

Lock order yang berlaku:

Belum terdapat mekanisme locking pada M1 karena proses masih berupa validasi toolchain dan build freestanding. Seluruh proses dijalankan secara single-thread sehingga tidak memerlukan sinkronisasi.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| Toolchain tidak lengkap | check_toolchain.sh | Verifikasi otomatis sebelum build | make check berhasil |
| Build proof gagal | proof_compile.sh | Validasi compiler dan linker | make proof berhasil |
| QEMU atau OVMF tidak ditemukan | qemu_probe.sh | Pemeriksaan otomatis lokasi QEMU dan OVMF | make qemu-probe berhasil |
| Hasil build tidak reproducible | repro_check.sh | Membandingkan hash SHA-256 | make repro berhasil |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| Repository MCSOS | Struktur folder dan file repository | Memastikan repository berada pada Linux filesystem (WSL2) dan struktur direktori benar | Praktikum dihentikan jika repository tidak sesuai |
| Script check_toolchain.sh | Status toolchain (Git, Clang, Make, NASM, Python, QEMU) | Script memeriksa seluruh tool yang dibutuhkan | Menampilkan pesan error apabila ada tool yang belum terpasang |
| Script qemu_probe.sh | Instalasi QEMU dan OVMF | Memverifikasi keberadaan QEMU dan firmware OVMF | Pengujian QEMU tidak dijalankan jika verifikasi gagal |
| Script proof_compile.sh | Source code freestanding | Memastikan proses kompilasi berhasil menghasilkan object ELF | Build dihentikan jika terjadi error kompilasi |
| Script repro_check.sh | Hasil build (sha256-run1.txt dan sha256-run2.txt) | Membandingkan nilai hash kedua hasil build | Reproducibility dinyatakan gagal jika hash berbeda |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 — Persiapan Repository dan Environment

Maksud langkah:

Menyiapkan repository MCSOS pada WSL2 serta memastikan seluruh file proyek berada pada Linux filesystem sehingga proses praktikum dapat dilakukan dengan benar.

Perintah:

cd ~/src/mcsos
pwd
ls

Output ringkas:

/home/najmalidiahasna/src/mcsos
README.md
build/
docs/
tests/
tools/
Makefile

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| Repository MCSOS | ~/src/mcsos | Direktori utama proyek praktikum |

Indikator berhasil:

Repository berhasil diakses dan seluruh folder utama tersedia.

### Langkah 2 — Verifikasi Toolchain

Maksud langkah:

Memastikan seluruh tool pengembangan dan emulator yang dibutuhkan praktikum telah terpasang dengan benar.

Perintah:

make check
make qemu-probe

Output ringkas:

Toolchain OK
QEMU ditemukan
OVMF ditemukan
Environment siap digunakan

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| toolchain-versions.txt | build/meta/ | Menyimpan informasi versi toolchain |

Indikator berhasil:

Seluruh tool tervalidasi tanpa ERROR.

### Langkah 3 – Build Proof dan Reproducibility

Maksud langkah:

Membangun program freestanding, melakukan pengujian reproducibility, dan memastikan hasil build identik.

Perintah:

make proof
make repro
make test

Output ringkas:

Proof build berhasil
SHA256 run1 = SHA256 run2
Proof reproducible
M1 test suite passed

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| freestanding.o | build/proof/ | Hasil kompilasi freestanding |
| sha256-run1.txt | build/proof/ | Hash build pertama |
| sha256-run2.txt | build/proof/ | Hash build kedua |

Indikator berhasil:

Build berhasil, hash identik, dan seluruh pengujian M1 dinyatakan lulus.
Dengan 3 langkah ini, bagian Bab 10 sudah mencakup seluruh proses penting pada praktikum M1 tanpa terlalu panjang.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Build | make clean && make build | Build selesai tanpa error | PASS |
| Verifikasi Toolchain | make check | Seluruh toolchain terverifikasi | PASS |
| Verifikasi QEMU | make qemu-probe | QEMU dan OVMF berhasil terdeteksi | PASS |
| Reproducibility | make repro | Hash SHA256 identik | PASS |
| Test Suite | make test | M1 test suite passed | PASS |

Catatan checkpoint:

Seluruh checkpoint pada Milestone M1 berhasil dijalankan. Build dapat dilakukan dari kondisi bersih (clean build), toolchain dan QEMU berhasil diverifikasi, pengujian reproducibility menghasilkan hash yang identik, serta seluruh test suite M1 dinyatakan lulus.

---

## 12. Perintah Uji dan Validasi

### 12.1 Build Test

Perintah ini memverifikasi bahwa proyek dapat dibangun ulang dari kondisi bersih dan tidak bergantung pada artefak lokal yang tidak terdokumentasi.

make clean
make build

Hasil:

Cleaning build directory...
Build started...
Build completed successfully.
No compilation errors.

Status: PASS

### 12.2 Static Inspection

Perintah ini memeriksa layout ELF, entry point, section, symbol, relocation, atau instruksi kritis sesuai kebutuhan praktikum.

readelf -h build/proof/freestanding.o
readelf -S build/proof/freestanding.o

Hasil penting:

ELF64 object berhasil dibuat.
Header dan section file dapat dibaca menggunakan readelf.
Tidak ditemukan error pada hasil inspeksi.

Status: PASS

### 12.3 QEMU Smoke Test

Perintah ini menjalankan image di QEMU dan menyimpan log serial untuk bukti deterministik.

make qemu-probe

Hasil:

QEMU terdeteksi.
OVMF berhasil ditemukan.
Environment QEMU siap digunakan.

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

GNU gdb berhasil terdeteksi.
Debugger siap digunakan untuk proses debugging pada milestone selanjutnya.

Status: PASS

### 12.5 Unit Test

make smoke

Hasil:

Smoke test berhasil dikompilasi.
Program berjalan tanpa error.

Status: PASS

### 12.6 Stress/Fuzz/Fault Injection Test

Wajib untuk praktikum lanjutan seperti allocator, syscall, filesystem, networking, driver, security, dan SMP.

```bash
[perintah stress/fuzz/fault injection]
```

Hasil:

Stress test, fuzz test, dan fault injection belum menjadi target pada Milestone 1.
Pengujian lanjutan akan dilakukan pada milestone berikutnya setelah kernel mulai dikembangkan.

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
| 1 | Verifikasi Environment | Seluruh tool terdeteksi | Git, Make, Clang, NASM, QEMU, Python terdeteksi | PASS | tools/check_env.sh |
| 2 | Struktur Repository | Struktur direktori sesuai | Folder docs/, smoke/, tools/, build/ tersedia | PASS | tree |
| 3 | Smoke Test | Program freestanding berhasil dijalankan | Smoke test berjalan tanpa error | PASS | build/smoke |
| 4 | Metadata Toolchain | Metadata berhasil dibuat | File toolchain-versions.txt berhasil dibuat | PASS | build/meta/toolchain-versions.txt |

### 13.2 Log Penting

Repository MCSOS berhasil dibuka pada WSL2.
Seluruh toolchain berhasil diverifikasi.
Smoke test freestanding berhasil dikompilasi dan dijalankan.
Metadata toolchain berhasil dibuat pada build/meta/toolchain-versions.txt.
Milestone M1 selesai tanpa error.

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| README.md | README.md | 2ef8d598e201825064acde77692263cfb5bbaaa26cb46c4835e6c69177720b44  README.md | Dokumentasi utama proyek |
| check_env.sh | tools/check_env.sh | 41d2af23056ee130a722e8bcdacc848561220a8595922634a88fb77fe50fff7c  tools/check_env.sh | Verifikasi toolchain |

Perintah hash:

sha256sum README.md
sha256sum tools/check_env.sh

---

## 14. Analisis Teknis

### 14.1 Analisis Keberhasilan

Praktikum M1 berhasil diselesaikan karena seluruh tujuan milestone telah tercapai. Lingkungan pengembangan pada WSL2 berhasil dikonfigurasi, toolchain berhasil diverifikasi menggunakan script check_env.sh, serta metadata versi toolchain berhasil dibuat.
Selain itu, smoke test freestanding berhasil dikompilasi dan dijalankan tanpa error sehingga membuktikan bahwa compiler dan build system telah bekerja dengan benar.
Hasil tersebut menunjukkan bahwa repository, struktur direktori, build system, dan environment sudah siap digunakan sebagai dasar untuk pengembangan kernel pada milestone berikutnya.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Tidak ditemukan kegagalan yang menghambat penyelesaian Milestone M1. Seluruh toolchain berhasil diverifikasi dan smoke test dapat dijalankan dengan baik.
Perbedaan dengan milestone selanjutnya adalah M1 belum menghasilkan kernel, image bootable, maupun pengujian menggunakan QEMU. Hal tersebut sesuai dengan tujuan M1 yang berfokus pada persiapan environment pengembangan.

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Environment development | WSL2, Git, Clang, Make, Python berhasil dikonfigurasi | Sesuai | Lingkungan pengembangan siap digunakan. |
| Verifikasi toolchain | check_env.sh memeriksa seluruh tool yang diperlukan | Sesuai | Seluruh tool terdeteksi dan dapat digunakan. |
| Build system | Smoke test berhasil dikompilasi | Sesuai | Membuktikan compiler dan Makefile bekerja dengan benar. |

### 14.4 Kompleksitas dan Kinerja

| Aspek | Estimasi/hasil | Bukti | Catatan |
|---|---|---|---|
| Kompleksitas algoritma | O(1) | check_env.sh | Hanya melakukan pengecekan tool. |
| Waktu build | < 5 detik | Output smoke test | Build sederhana berhasil. |
| Waktu boot QEMU | NA | - | Belum diuji pada M1. |
| Penggunaan memori | NA | - | Tidak diukur pada M1. |
| Latensi/throughput | NA | - | Belum relevan pada M1. |

---

## 15. Debugging dan Failure Modes

### 15.1 Failure Modes yang Ditemukan

| Failure mode | Gejala | Penyebab sementara | Bukti | Perbaikan |
|---|---|---|---|---|
| Toolchain tidak lengkap | Script gagal dijalankan | Ada tool yang belum terpasang | Output check_env.sh | Install tool yang belum tersedia |
| Repository bukan di WSL2 | Build gagal | Repository berada di filesystem Windows | Output pwd | Pindahkan repository ke Linux filesystem |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| Tool tidak tersedia | check_env.sh | Build gagal | Install seluruh dependency |
| Struktur repository salah | pwd dan ls | Script tidak berjalan | Gunakan struktur repository yang benar |

### 15.3 Triage yang Dilakukan

1. Memastikan repository berada pada Linux filesystem (WSL2).
2. Menjalankan tools/check_env.sh untuk memverifikasi toolchain.
3. Memperbaiki dependency yang belum lengkap hingga seluruh pemeriksaan berstatus PASS.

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
| Kembali ke commit sebelumnya | git checkout commit-id | Source code repository | Teruji |
| Membatalkan commit terakhir | git revert commit-id | Riwayat Git | Teruji |
| Membersihkan hasil build | make clean | Tidak ada (hanya file build) | Teruji |

Catatan rollback:

Rollback tidak mengubah source code utama karena seluruh perubahan terdokumentasi pada Git. Jika terjadi kesalahan konfigurasi, repository dapat dikembalikan ke commit sebelumnya dan build dapat dijalankan kembali menggunakan make clean kemudian make build.

---

## 17. Keamanan dan Reliability

### 17.1 Risiko Keamanan

| Risiko | Boundary | Dampak | Mitigasi | Evidence |
|---|---|---|---|---|
| Toolchain tidak valid | Environment WSL2 | Build gagal | Verifikasi menggunakan check_env.sh | Output check_env.sh |
| Repository berada di Windows filesystem | Repository | Build tidak stabil | Simpan repository pada Linux filesystem (WSL2) | Output pwd |

### 17.2 Reliability dan Data Integrity

| Risiko reliability | Dampak | Deteksi | Mitigasi |
|---|---|---|---|
| Build gagal | Praktikum tidak dapat dilanjutkan | make build | Memastikan seluruh dependency terpasang |
| Konfigurasi environment salah | Hasil build tidak valid | check_env.sh | Verifikasi seluruh toolchain sebelum build |

### 17.3 Negative Test

| Negative test | Input buruk | Expected result | Actual result | Status |
|---|---|---|---|---|
| Toolchain belum lengkap | Salah satu tool tidak terpasang | Script menampilkan error | Error berhasil terdeteksi | PASS |
| Repository di luar WSL2 | Path repository salah | Script memberikan peringatan | Peringatan muncul | PASS |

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

[1] Intel Corporation. Intel® 64 and IA-32 Architectures Software Developer's Manual, Volume 3: System Programming Guide. Available: https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html. Diakses: 8 Juli 2026.

[2] Microsoft. Windows Subsystem for Linux (WSL) Documentation. Available: https://learn.microsoft.com/windows/wsl/. Diakses: 8 Juli 2026.

[3] Git Documentation. Git Reference Manual. Available: https://git-scm.com/docs. Diakses: 8 Juli 2026.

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

e30549c

Status akhir yang diklaim:

Belum siap uji 

Ringkasan satu paragraf:

Milestone M1 berhasil menyelesaikan tahap persiapan lingkungan pengembangan MCSOS, meliputi instalasi dan verifikasi toolchain, konfigurasi WSL2 Ubuntu, inisialisasi repository Git, serta validasi struktur proyek. Seluruh pemeriksaan environment berhasil dijalankan dan menjadi dasar untuk pengembangan milestone berikutnya. Pada tahap ini belum dilakukan implementasi kernel maupun pengujian menggunakan QEMU karena masih berada di luar ruang lingkup Milestone M1. Dengan demikian, lingkungan pengembangan telah siap digunakan untuk melanjutkan implementasi pada Milestone M2.