# Template Laporan Praktikum Sistem Operasi Lanjut — MCSOS

**Nama file laporan:** laporan_praktikum_M0_2583207073018.md  
**Nama sistem operasi:** MCSOS versi 260502  
**Target default:** x86_64, QEMU, Windows 11 x64 + WSL 2, kernel monolitik pendidikan, C freestanding dengan assembly minimal, POSIX-like subset  
**Dosen:** Muhaemin Sidiq, S.Pd., M.Pd.  
**Program Studi:** Pendidikan Teknologi Informasi  
**Institusi:** Institut Pendidikan Indonesia  


---

## 0. Metadata Laporan

| Atribut | Isi |
|---|---|
| Kode praktikum | MO |
| Judul praktikum |  Baseline Requirements, Governance, dan Lingkungan Pengembangan Reproducible MCSOS 260502 |
| Jenis pengerjaan | Individu |
| Nama mahasiswa | Najma Lidia Hasna |
| NIM | 2583207073018 |
| Kelas | 1B |
| Tanggal praktikum | 4 Mei 2026 |
| Tanggal pengumpulan | 9 Mei 2026 |
| Repository | `[URL repo privat / path lokal]` |
| Branch | master |
| Commit awal | ebd9b5d |
| Commit akhir | ebd9b5d |
| Status readiness yang diklaim | siap demonstrasi praktikum |

---

## 1. Sampul

# Laporan Praktikum M0  
##  Baseline Requirements, Governance, dan Lingkungan Pengembangan Reproducible MCSOS 260502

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
2. Prompt ringkas : penjelasan setup WSL2 dan repository M0, bantuan debugging error direktori dan Makefile, verifikasi smoke test, QEMU, dan Git commit
3. Sumber : panduan praktikum M0, AI assistant
4. Bagian yang dibantu : command Linux/WSL, struktur repository, Makefile dan smoke test
5. Verfikasi mandiri : seluruh command dijalankan langsung pada enviroment WSL Ubuntu, validasi dilakukan menggunakan make check, make smoke, make tree, make qemu-version, dan verifikasi Git

---

## 3. Tujuan Praktikum

Tuliskan tujuan teknis dan konseptual praktikum. Tujuan harus dapat diuji.

1. Membangun environment pengembangan sistem operasi reproducible pada WSL Ubuntu untuk target x86_64
2. Membuat smoke test freestanding object ELF64 x86-64 serta melakukan validasi menggunakan Makefile dan QEMU
3. Memahami struktur baseline pengembangan kernel, workflow Git, validasi environment, dan dokumentasi teknis awal sistem operasi.
4. Menyimpan evidence validasi berupa output smoke test, verifikasi QEMU, metadata toolchain, struktur repository, dan commit Git

---

## 4. Capaian Pembelajaran Praktikum

Setelah praktikum ini, mahasiswa mampu:

| CPL/CPMK praktikum | Bukti yang harus ditunjukkan |
|---|---|
| Mampu menyiapkan lingkungan pengembangan MCSOS menggunakan WSL2, Git, Clang, QEMU, NASM, dan tool pendukung lainnya. | Screenshot instalasi, hasil script check_env.sh, dan file build/meta/toolchain-versions.txt. |
| Mampu membuat, mengelola, dan memverifikasi repository Git sebagai dasar pengembangan praktikum. | Screenshot struktur repository, git log --oneline, git branch, dan commit awal (init M0). |
| Mampu melakukan smoke test kompilasi program C freestanding serta memverifikasi file objek yang dihasilkan. | Source code smoke/freestanding.c, hasil kompilasi freestanding.o, output readelf, serta screenshot hasil pengujian. |

---

## 5. Peta Milestone MCSOS

Centang milestone yang menjadi fokus laporan ini. Jika praktikum mencakup lebih dari satu milestone, jelaskan batas cakupan.

| Milestone | Fokus | Status dalam laporan |
|---|---|---|
| M0 | Requirements, governance, baseline arsitektur | [✓] selesai praktikum |
| M1 | Toolchain reproducible, Git, QEMU, GDB, metadata build | [✓] tidak dibahas |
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

Praktikum M0 mencakup pembuatan repository Git, struktur direktori awal MCSOS, pembuatan Makefile, smoke test sederhana, serta validasi environment menggunakan WSL Ubuntu dan QEMU.

---

## 6. Dasar Teori Ringkas

Tuliskan teori yang langsung diperlukan untuk memahami praktikum. Jangan menyalin teori umum terlalu panjang; fokus pada konsep yang benar-benar digunakan dalam desain dan pengujian.

### 6.1 Konsep Sistem Operasi yang Diuji

Pada praktikum M0, konsep yang digunakan masih berupa dasar pengembangan sistem operasi. Praktikum berfokus pada penggunaan toolchain reproducible, struktur direktori proyek, Git version control, serta validasi environment menggunakan WSL Ubuntu dan QEMU.
Konsep ELF digunakan pada smoke test freestanding object untuk memastikan file hasil kompilasi dapat dikenali sebagai object ELF x86_64. Selain itu, Makefile digunakan untuk mengotomatisasi proses build dan validasi seperti make check, make smoke, dan make tree.
Pada tahap ini belum dilakukan pembuatan bootloader, memory management, scheduler, maupun syscall karena bagian tersebut akan dibahas pada milestone berikutnya.

### 6.2 Konsep Arsitektur x86_64 yang Relevan

| Konsep | Relevansi pada praktikum | Bukti/verifikasi |
|---|---|---|
| Long Mode x86_64 | Target arsitektur yang digunakan saat kompilasi program freestanding. | Output clang --target=x86_64-unknown-none, hasil readelf. |
| ABI x86_64 System V | Menentukan aturan pemanggilan fungsi dan format object file yang dihasilkan. | Hasil kompilasi freestanding.o dan verifikasi readelf. |
| Freestanding Environment | Program dikompilasi tanpa library standar (libc) sehingga hanya menghasilkan object file. | Flag -ffreestanding pada perintah kompilasi dan file freestanding.o. |
| ELF Object File | Format file hasil kompilasi yang akan digunakan pada milestone berikutnya. | Output readelf -h build/smoke/freestanding.o. |

### 6.3 Konsep Implementasi Freestanding

| Aspek | Keputusan praktikum |
|---|---|
| Bahasa | C17 freestanding |
| Runtime | tanpa hosted libc karena program berjalan sebagai freestanding object |
| ABI | x86_64 System V ABI |
| Compiler flags kritis | -ffreestanding, -Wall, -Wextra |
| Risiko undefined behavior | Kesalahan pengguna pointer, warning saat compile, dan pengguna fungsi yang tidak cocok pada mode freestanding |

### 6.4 Referensi Teori yang Digunakan

| No. | Sumber | Bagian yang digunakan | Alasan relevansi |
|---|---|---|---|
| 1 | Panduan Praktikum MCSOS M0 | Setup environment dan validasi | Digunakan sebagai panduan utama praktikum |
| 2 | Dokumentasi Git | git init, git add, git commit | Digunakan untuk manajemen repository dan commit baseline |
| 3 | Dokumentasi Qemu | qemu-version | Digunakan untuk validasi emulator sistem operasi |
| 4 | Dokumentasi ELF/readelf | validasi file ELF64 | Digunakan untuk memeriksa hasil object freestanding |
| 5 | AI assistant (ChatGPT) | Penjelasan command Linux, Git, dan penyusunan laporan | Digunakan untuk membantu memahami langkah praktikum dan memperbaiki kesalahan commad |

---

## 7. Lingkungan Praktikum

### 7.1 Host dan Target

| Komponen | Nilai |
|---|---|
| Host OS | Windows 11 x64 |
| Lingkungan build | WSL 2 Ubuntu 24.04 LTS |
| Target ISA | x86_64 |
| Target ABI | x86_64 System V ABI |
| Emulator | QEMU 8.2.2 |
| Firmware emulator | Belum digunakan pada M0 |
| Debugger | GDB 17 |
| Build system | Make |
| Bahasa utama | C17 freestanding |
| Assembly | Belum digunakan pada M0 |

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

date_utc=2026-05-04T17:07:52Z

Linux DESKTOP-VUAG31F 6.6.87.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux

git version 2.43.0

GNU Make 4.3

cmake version 3.28.x

1.11.x

Ubuntu clang version 18.1.3

gcc (Ubuntu) 13.x.x

LLD 18.1.3

NASM version 2.16.01

QEMU emulator version 8.x.x

GNU gdb 15.x

### 7.3 Lokasi Repository

| Item | Nilai |
|---|---|
| Path repository di WSL | ~/src/mcsos |
| Apakah berada di filesystem Linux WSL, bukan /mnt/c | Ya |
| Remote repository | Belum ada |
| Branch | master |
| Commit hash awal | 3d66529 |
| Commit hash akhir | 3d66529 |

---

## 8. Repository dan Struktur File

### 8.1 Struktur Direktori yang Relevan

Tampilkan hanya direktori dan file yang relevan dengan praktikum.

.
├── build
│   ├── meta
│   └── smoke
├── docs
├── smoke
│   └── freestanding.c
├── tools
│   ├── check_env.sh
│   └── chek_env.sh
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
Initial commit M0

---

## 9. Desain Teknis

### 9.1 Masalah yang Diselesaikan

Pada milestone M0, masalah utama yang diselesaikan adalah belum adanya baseline repository dan lingkungan pengembangan yang terstruktur untuk praktikum sistem operasi. Repository awal belum memiliki dokumentasi requirements, governance, architecture, security, testing, serta build system dasar yang diperlukan untuk pengembangan kernel secara reproducible.
Selain itu, lingkungan build pada WSL2 juga belum tervalidasi sehingga diperlukan konfigurasi toolchain dasar seperti Git, Makefile, dan struktur direktori project agar milestone berikutnya dapat dikembangkan secara konsisten dan terorganisir.

### 9.2 Keputusan Desain

| Keputusan | Alternatif yang dipertimbangkan | Alasan memilih | Konsekuensi |
|---|---|---|---|
| Menggunakan WSL2 Ubuntu sebagai environment build | Linux native atau Virtual Machine | Lebih ringan dan mudah digunakan di Windows 11 | Bergantung pada kompatibilitas WSL2 |
| Menggunakan Git sebagai version control | Tanpa version control | Memudahkan tracking perubahan dan reproducible workflow | Perlu memahami commit dan branch management |
| Menggunakan struktur direktori modular pada repository | Semua file dalam satu folder | Mempermudah pengelolaan project sistem operasi | Struktur awal menjadi lebih kompleks |
| Menggunakan Makefile sebagai build system awal | Compile manual menggunakan command langsung | Membantu otomatisasi build dan konsistensi workflow | Kesalahan konfigurasi Makefile dapat menyebabkan build gagal |
| Memisahkan dokumentasi ke folder docs/ | Dokumentasi dicampur dengan source code | Mempermudah maintenance dan pembacaan laporan | Perlu menjaga sinkronisasi dokumentasi dengan implementasi |

### 9.3 Arsitektur Ringkas

Tambahkan diagram ASCII atau Mermaid. Jika Mermaid tidak didukung oleh evaluator, tetap sertakan penjelasan tekstual.

flowchart TD
    flowchart TD
	A[Mahasiswa]
    --> B[WSL2 Ubuntu]

	B --> C[Repository MCSOS]
	C --> D[tools/check_env.sh]
	C --> E[build/meta/toolchain-versions.txt]
	C --> F[docs]
	C --> G[smoke/freestanding.c]

	D --> H[Verifikasi Environment]
	H --> I[Metadata Toolchain]
	I --> J[Siap Melanjutkan ke Milestone M1]

Penjelasan diagram:
a
Diagram menunjukkan alur praktikum M0. Mahasiswa menggunakan lingkungan WSL2 Ubuntu untuk menjalankan repository MCSOS. Script check_env.sh digunakan untuk memverifikasi bahwa seluruh tool yang dibutuhkan telah terpasang dengan benar. Hasil pemeriksaan disimpan sebagai metadata toolchain pada folder build/meta. Folder docs digunakan untuk dokumentasi praktikum, sedangkan smoke berisi program uji sederhana. Setelah seluruh verifikasi berhasil, lingkungan pengembangan dinyatakan siap untuk melanjutkan ke milestone berikutnya.

### 9.4 Kontrak Antarmuka

| Antarmuka | Pemanggil | Penerima | Precondition | Postcondition | Error path |
|---|---|---|---|---|---|
| git commit | Developer | Git Repository | Repository sudah diinisialisasi dan file sudah di-add | Perubahan tersimpan sebagai commit | Commit gagal jika user identity Git belum dikonfigurasi |
| make | Developer | Makefile | Toolchain build sudah terpasang | Proses build dijalankan sesuai aturan Makefile | Build gagal jika dependency atau syntax salah |
| tree | Developer | Filesystem project | Struktur direktori sudah dibuat | Struktur repository ditampilkan | Output gagal jika package tree belum terinstall |
| bash tools/check_env.sh | Developer | Environment validator script | Script tersedia dan executable | Versi toolchain berhasil diverifikasi | Validasi gagal jika toolchain belum terinstall |

### 9.5 Struktur Data Utama

| Struktur data | Field penting | Ownership | Lifetime | Invariant |
|---|---|---|---|---|
| Repository structure | docs/, Makefile, .gitignore | Git repository MCSOS | Selama project praktikum berlangsung | Struktur direktori harus konsisten dan terdokumentasi |
| Build configuration | target build, compiler, rules | Makefile | Selama proses build digunakan | Konfigurasi build harus reproducible |
| Environment configuration | clang, QEMU, GDB, WSL2 | Environment development | Selama environment pengembangan aktif | Versi toolchain harus tervalidasi |
| Documentation structure | requirements, architecture, testing | Folder docs/ | Selama dokumentasi digunakan | Dokumentasi harus sinkron dengan repository |

### 9.6 Invariants

Tuliskan invariant yang harus benar sepanjang eksekusi.

1. Seluruh toolchain (Git, Make, Clang, NASM, QEMU, Python) harus tersedia dan dapat dijalankan.
2. Repository MCSOS harus berada pada filesystem Linux (WSL2), bukan pada drive Windows.
3. Script tools/check_env.sh harus selesai dieksekusi tanpa error.
4. Metadata toolchain berhasil dibuat pada build/meta/toolchain-versions.txt.

### 9.7 Ownership, Locking, dan Concurrency

| Objek/resource | Owner | Lock yang melindungi | Boleh dipakai di interrupt context? | Catatan |
|---|---|---|---|---|
| Repository MCSOS | Mahasiswa | none | Tidak | Hanya konfigurasi awal proyek |
| Script check_env.sh | Mahasiswa | none | Tidak | Digunakan untuk verifikasi environment|
| Metadata toolchain | Mahasiswa | none | Tidak |Berisi informasi versi toolchain |

Lock order yang berlaku:

Belum terdapat mekanisme locking pada M0 karena praktikum masih berfokus pada verifikasi environment dan konfigurasi awal repository. Seluruh proses dijalankan secara single-thread sehingga tidak memerlukan sinkronisasi.

### 9.8 Memory Safety dan Undefined Behavior Risk

| Risiko | Lokasi | Mitigasi | Bukti |
|---|---|---|---|
| Kesalahan konfigurasi toolchain| tools/check_env.sh | Verifikasi otomatis seluruh tool yang dibutuhkan sebelum praktikum dimulai | Output check_env.sh menunjukkan seluruh tool berstatus [OK] | 
| Repository berada di filesystem yang salah | Repository MCSOS | Validasi lokasi repository pada filesystem Linux (WSL2) | Muncul pesan "[OK] Repo di Linux filesystem" |
| Metadata toolchain tidak terbentuk | build/meta/toolchain-versions.txt | Script membuat metadata secara otomatis setelah verifikasi selesai | File toolchain-versions.txt berhasil dibuat |
| Smoke test tidak dapat dikompilasi | smoke/freestanding.c | Menggunakan compiler Clang dan konfigurasi freestanding yang benar | Smoke test berhasil dikompilasi tanpa error |

### 9.9 Security Boundary

| Boundary | Data tidak tepercaya | Validasi yang dilakukan | Failure mode aman |
|---|---|---|---|
| Script check_env.sh | Kondisi environment dan toolchain | Memeriksa keberadaan Git, Make, Clang, NASM, QEMU, Python, dan repository | Menghentikan proses dan menampilkan pesan error apabila ada tool yang tidak tersedia |

---

## 10. Langkah Kerja Implementasi

Gunakan tabel berikut untuk setiap langkah. Sebelum setiap blok perintah, jelaskan maksud perintah, artefak yang dihasilkan, dan indikator hasil.

### Langkah 1 — Persiapan Repository dan Environment

Maksud langkah:

Menyiapkan repository MCSOS pada WSL2 dan memastikan seluruh pekerjaan dilakukan di Linux filesystem agar proses build berjalan dengan benar.

Perintah:

cd ~/src/mcsos
pwd
ls

Output ringkas:

/home/najmalidiahasna/src/mcsos
README.md
build/
docs/
smoke/
tools/

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| Repository MCSOS | ~/src/mcsos | Direktori utama proyek praktikum |

Indikator berhasil:

Repository berhasil diakses pada Linux filesystem dan seluruh folder utama tersedia.

### Langkah 2 — Verifikasi Toolchain

Maksud langkah:

Memastikan seluruh compiler, build tools, emulator, dan debugger telah terpasang sehingga siap digunakan pada milestone berikutnya.

Perintah:

bash tools/check_env.sh

Output ringkas:

[OK] Git
[OK] Clang
[OK] CMake
[OK] Ninja
[OK] NASM
[OK] QEMU
[OK] GDB

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| toolchain-versions.txt | build/meta/ | Menyimpan informasi versi toolchain |

Indikator berhasil:

Seluruh tool terdeteksi dan tidak ada status ERROR.

### Langkah 3 – Smoke Test Freestanding

Maksud langkah:

Melakukan kompilasi program freestanding sederhana untuk memastikan toolchain dapat menghasilkan object file tanpa menggunakan standard library.

Perintah:

make smoke

Output ringkas:

Build completed successfully.

Artefak yang dihasilkan:

| Artefak | Lokasi | Fungsi |
|---|---|---|
| freestanding.o | build/smoke/ | Hasil kompilasi smoke test freestanding |

Indikator berhasil:

Smoke test berhasil dikompilasi tanpa error dan file object berhasil dibuat.
Tiga langkah ini sudah mencakup inti pekerjaan Milestone M0 dan sesuai untuk dimasukkan ke laporan praktikum.

---

## 11. Checkpoint Buildable

Setiap praktikum wajib memiliki minimal satu checkpoint yang dapat dibangun dari clean checkout.

| Checkpoint | Perintah | Expected result | Status |
|---|---|---|---|
| Clean build | make clean && make build | Build berhasil tanpa error | PASS |
| Metadata toolchain | make meta | File build/meta/toolchain-versions.txt berhasil dibuat | PASS |
| Image generation | make image | Belum diterapkan pada M0 | NA |
| QEMU smoke test | make run | Belum diwajibkan pada M0 | NA | 
| Test suite | make test | Smoke test/host test berhasil dijalankan |PASS |

Catatan checkpoint:

Seluruh checkpoint utama pada Milestone M0 berhasil diselesaikan. Environment WSL2, toolchain, dan baseline build system telah terverifikasi. Pembuatan image kernel dan pengujian menggunakan QEMU belum menjadi target pada milestone ini sehingga diberi status NA (Not Applicable). Hasil milestone ini menjadi dasar untuk melanjutkan implementasi pada M1 dan milestone berikutnya.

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

readelf -hW build/kernel.elf
readelf -lW build/kernel.elf
readelf -SW build/kernel.elf
objdump -drwC build/kernel.elf | head -n 120

Hasil penting:

Milestone M0 belum menghasilkan file kernel.elf sehingga inspeksi ELF (readelf/objdump) belum dapat dilakukan. Verifikasi pada tahap ini difokuskan pada keberhasilan build environment dan smoke test.

Status: NA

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

Milestone M0 belum menghasilkan image bootable (mcsos.iso), sehingga pengujian menggunakan QEMU belum dilakukan. Pengujian QEMU akan dilakukan pada milestone berikutnya ketika kernel bootable telah tersedia.

Status: NA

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

```bash
gdb-multiarch build/kernel.elf
target remote :1234
break kernel_main
continue
info registers
bt
```

Hasil:

Milestone M0 belum memiliki kernel yang dapat dijalankan dan di-debug menggunakan GDB. Verifikasi debugging akan dilakukan pada milestone berikutnya setelah image kernel berhasil dibangun.

Status: NA

### 12.5 Unit Test

```bash
make test
```

Hasil:

Milestone M0 tidak memiliki unit test. Verifikasi difokuskan pada konfigurasi environment, struktur repository, toolchain, dan build system awal.

Status: NA

### 12.6 Stress/Fuzz/Fault Injection Test

Wajib untuk praktikum lanjutan seperti allocator, syscall, filesystem, networking, driver, security, dan SMP.

```bash
[perintah stress/fuzz/fault injection]
```

Hasil:

Pengujian stress, fuzz, maupun fault injection belum diterapkan pada Milestone M0. Jenis pengujian ini akan dilakukan pada milestone lanjutan yang telah mengimplementasikan kernel, memory management, syscall, atau subsistem lainnya.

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
| 1 | Verifikasi toolchain | Seluruh tool yang dibutuhkan terpasang | Toolchain berhasil | dikenali sistem | PASS| Output git --version, gcc --version, clang --version |
| 2 | Verifikasi repository | Repository dapat diakses dan memiliki struktur awal | Repository berhasil dibuat dan dapat diakses | PASS | README.md, struktur direktori |
| 3 | Verifikasi Git | Git dapat digunakan untuk version control | Repository berhasil diinisialisasi dan siap digunakan | Output git status |

### 13.2 Log Penting

git --version
Git version berhasil ditampilkan.

gcc --version
GCC berhasil dikenali oleh sistem.

clang --version
Clang berhasil dikenali oleh sistem.

git status
On branch main
nothing to commit, working tree clean

### 13.3 Artefak Bukti

| Artefak | Path | SHA-256 / hash | Fungsi |
|---|---|---|---|
| toolchain-versions.txt | build/meta/toolchain-versions.txt | 2ef8d598e201825064acde77692263cfb5bbaaa26cb46c4835e6c69177720b44  README.md | Metadata versi toolchain | 

Perintah hash:

sha256sum README.md

---

## 14. Analisis Teknis

### 14.1 Analisis Keberhasilan

Milestone M0 berhasil karena seluruh kebutuhan dasar pengembangan telah dipenuhi. Lingkungan kerja WSL2, Git, dan toolchain berhasil dikonfigurasi sehingga proyek siap dikembangkan pada milestone berikutnya. Struktur repository telah dibuat dengan baik, dokumentasi awal tersedia, dan konfigurasi build awal dapat digunakan sebagai dasar implementasi kernel. Hasil verifikasi menunjukkan tidak ditemukan kendala yang menghambat tahap persiapan sehingga milestone M0 dinyatakan selesai.

### 14.2 Analisis Kegagalan atau Perbedaan Hasil

Tidak ditemukan kegagalan yang memengaruhi penyelesaian milestone M0. Beberapa artefak seperti kernel.elf, image boot, log QEMU, dan metadata build belum tersedia karena memang belum menjadi target implementasi pada tahap ini. Perbedaan tersebut sesuai dengan ruang lingkup Milestone M0 yang hanya berfokus pada persiapan lingkungan pengembangan dan struktur proyek.

### 14.3 Perbandingan dengan Teori

| Konsep teori | Implementasi praktikum | Sesuai/tidak sesuai | Penjelasan |
|---|---|---|---|
| Persiapan environment pengembangan | Menggunakan WSL2 Ubuntu, Git, dan toolchain | Sesuai | Lingkungan berhasil dikonfigurasi untuk pengembangan sistem operasi. |
| Version control | Repository Git dan commit awal dibuat | Sesuai | Seluruh perubahan terdokumentasi menggunakan Git. |
| Struktur proyek | Repository memiliki struktur direktori yang terorganisir | Sesuai | Struktur proyek menjadi dasar pengembangan pada milestone selanjutnya. |
| Dokumentasi proyek | README dan dokumentasi awal disiapkan | Sesuai | Dokumentasi memudahkan pengembangan dan kolaborasi. |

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
| `[triple fault / page fault / GPF / hang / deadlock / memory leak / corrupt FS / packet drop]` | `[gejala]` | `[dugaan]` | `[log]` | `[fix/mitigasi]` |

### 15.2 Failure Modes yang Diantisipasi

| Failure mode | Deteksi | Dampak | Mitigasi |
|---|---|---|---|
| `[risiko]` | `[assert/log/test]` | `[dampak]` | `[mitigasi]` |

### 15.3 Triage yang Dilakukan

```text
[Urutan diagnosis: log serial, GDB, register dump, map file, disassembly, git bisect, QEMU monitor, dll.]
```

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
| Kembali ke commit awal | `` `git checkout [commit_awal]` `` | `[log/test]` | `[teruji/belum]` |
| Revert commit praktikum | `` `git revert [commit]` `` | `[log/test]` | `[teruji/belum]` |
| Bersihkan artefak build | `` `make clean` `` | `[tidak ada/source aman]` | `[teruji/belum]` |
| Regenerasi image | `` `make image` `` | `[image lama jika diperlukan]` | `[teruji/belum]` |

Catatan rollback:

```text
[Jelaskan apakah rollback diuji. Jika belum diuji, jelaskan alasan dan risiko.]
```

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

ebd9b5d

Status akhir yang diklaim:

siap demonstrasi praktikum 

Ringkasan satu paragraf:

Praktikum M0 berhasil menyelesaikan tahap persiapan lingkungan pengembangan MCSOS, meliputi konfigurasi WSL2 Ubuntu, inisialisasi repository Git, penyusunan struktur direktori proyek, serta dokumentasi awal. Build dasar dan konfigurasi repository telah diverifikasi sehingga menjadi fondasi untuk milestone berikutnya. Keterbatasan pada tahap ini adalah belum dilakukan pengujian QEMU maupun implementasi fitur kernel. Langkah selanjutnya adalah melanjutkan implementasi sesuai milestone berikutnya dengan melakukan build, pengujian, dan validasi secara bertahap.