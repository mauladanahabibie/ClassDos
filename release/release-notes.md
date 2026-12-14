# Release Notes — Class DOS 1.0.0 (Ijen)

**Tanggal:** 14 Desember 2026  
**Tim Pengembang:** TRPL 1D — Kelompok 4 (Mauladana Habibie, Ahmad Dwi Alfin Husydan, Delima Ullaya Wardani, Nazila Dwi Aulia Wulansari, Tiva Oya Anggraini)  
**Base OS:** Ubuntu 24.04 LTS (`noble`, Kernel `7.0.0-44-generic`, AMD64)  
**Citra ISO:** `class-dos-1.0.0-ijen-amd64.iso` (**4.1 GB**, Hybrid BIOS + UEFI, `zstd`)  
**SHA-256:** `dbbc4aa7842ce2c0535b1c20da84d4dda785bd48b2dc71448c204fa47c86e467`

## Unduh ISO

- **SourceForge:** [class-dos-1.0.0-ijen-amd64.iso](https://sourceforge.net/projects/classdos/files/1.0.0-ijen/class-dos-1.0.0-ijen-amd64.iso/download)
- **Mirror Google Drive:** [class-dos-1.0.0-ijen-amd64.iso](https://drive.google.com/uc?export=download&id=1KQX9TqpxhtPzvajevDFdioGLAOFoFRcq)
- **Website resmi:** [classdos.cv/download](https://classdos.cv/download)

Verifikasi checksum SHA-256 di atas setelah mengunduh (lihat juga [`lokasi-ISO.txt`](lokasi-ISO.txt)).

## Fitur Utama Rilis 1.0.0 (Ijen)
- **Class DOS DevHub**: Aplikasi manajemen stack lokal dengan System Tray, pengelompokan *Layanan Berjalan*, *Terpasang*, *Tersedia untuk Diinstal*, *Pengaturan*, 1-klik install/uninstall 15 modul (Docker, Nginx, PostgreSQL, Redis, Go, OpenJDK, GitHub CLI, phpMyAdmin, dll.), Quick Setup DB/Web, serta manajemen multi-versi side-by-side (PHP 7.4–8.4, Node.js 18–24, OpenJDK 8–21, Go 1.22–1.24, Python 3.11–3.13) dengan perpindahan tab halus (`~11 ms`).
- **Editor & Browser Native Siap Pakai**: **Visual Studio Code `1.150.0`** resmi Microsoft (terpin di Dock dengan tema gelap & font `IBM Plex Mono`) dan **Mozilla Firefox `162.0`** paket `.deb` native (tanpa Snap, siap luring di mode Live maupun pasca-install).
- **Stack Bawaan Siap Luring**: Node.js `v20.20.2` & npm `10.8.2`, PHP `8.3` (+ multi-versi), Composer `2.7.1`, Python `3.12.3`, Apache2 `2.4.58`, MariaDB `10.11.14`, dan Git `2.43.0`.
- **Class DOS Welcome In-App**: Navigasi instan di dalam aplikasi (tanpa membuka browser) untuk buka starter `~/workspace/classdos-web` di VS Code/Terminal, cek status live layanan & tools, serta panduan tim TRPL 1D — Kelompok 4.
- **Installer GUI Calamares & Boot Menu Kustom**: Mendukung Live Boot & instalasi ke disk (BIOS & UEFI) dengan pembersihan otomatis seluruh artefak live/installer pasca-install.
- **Desktop KDE Plasma Ringkas & Konsisten**: Top bar seragam `10pt IBM Plex Sans`, Latte Dock dengan ikon Class DOS DevHub 3D squircle, Class DOS Control Panel, Lock/Sleep screen dark glass, dan Konsole 1 tab bersih.
- **Keamanan & Efisiensi Terukur**: `classdos-acceptance-test` **10/10 PASS**, UFW aktif (`deny incoming`), port layanan tak perlu dimatikan (`cups`, `avahi`, `kdeconnectd`), `vm.swappiness=10`, batas log `journald` `150M`, dan penggunaan RAM idle terukur **`~1.1–1.3 GB`**.

## Known Issues & Batasan
- **Instalasi Modul Tambahan di DevHub**: Modul yang belum terpasang (mis. Docker, PostgreSQL, Redis, Go, OpenJDK, atau versi PHP tambahan) memerlukan koneksi internet aktif saat diklik *Install 1-Klik*.
- **Grup Docker**: Setelah memasang Docker lewat DevHub, pengguna perlu logout/login ulang agar perintah `docker` dapat dijalankan tanpa `sudo`.
- **Deteksi OS di VM Manager (`virt-manager` / VirtualBox)**: Karena ISO menggunakan label branding sendiri (`CLASS_DOS_1_0_0_IJEN`), pilih manual `Ubuntu 24.04 LTS` saat membuat VM baru.

## Lisensi & Atribusi
- Sistem dasar menggunakan paket open-source Ubuntu 24.04 LTS & KDE Plasma (GPL/LGPL/MIT sesuai masing-masing paket).
- Visual Studio Code & Mozilla Firefox berasal dari repositori APT resmi masing-masing vendor.
- Skrip, aplikasi Class DOS DevHub, Welcome, Control Panel, tema Plymouth/GRUB/Calamares, dan dokumentasi dibuat oleh Tim Class DOS (TRPL 1D — Kelompok 4).
