# Class DOS 1.0.0 (Ijen)

**Class DOS** adalah distribusi Linux open-source berbasis **Ubuntu 24.04 LTS (`noble`)** dengan **KDE Plasma 5.27** yang dirancang khusus untuk mahasiswa dan pengembang web lokal agar bisa langsung ngoding secara cepat dan siap luring — tanpa repot setup server, database, atau runtime dari nol.

Dikembangkan oleh **Tim Class DOS (TRPL 1D — Kelompok 4)**.

![Class DOS Desktop & FastFetch](assets/screenshots/FastFetch.jpeg)

---

## Fitur Utama

- **Class DOS DevHub (`classdos-devhub`)** — Manajer stack development lokal bergaya desktop utilitarian:
  - Pengelompokan otomatis: **Layanan Berjalan**, **Terpasang**, **Tersedia untuk Diinstal**, dan **Pengaturan**.
  - **Install 1-Klik**: Docker & Compose, Nginx, PostgreSQL, Redis, Go, OpenJDK, GitHub CLI, Ekstensi PHP, dan Adminer.
  - **Konfigurasi Cepat (Quick Setup)**: Atur *username*, *password*, *database*, dan *port* MariaDB/PostgreSQL/Redis serta *port* & *DocumentRoot* Apache2/Nginx dalam satu form.
  - **Multi-Versi Runtime**: Install & switch versi PHP (`7.4`–`8.4` CLI + modul Apache2), Node.js (`18`–`24`), OpenJDK (`8`–`21`), Go (`1.22`–`1.24`), dan Python (`3.11`–`3.13`).
- **Stack Bawaan Siap Luring**: Node.js `v20.20.2` & npm `10.8.2`, PHP `8.3.6`, Composer `2.7.1`, Python `3.12.3`, Apache2 `2.4.58` (`:80`), MariaDB `10.11.14` (`:3306`), dan Git `2.43.0`.
- **Class DOS Control Panel**: Panel cepat glassmorphism untuk Wi-Fi, Mode Pesawat, DND, Night Color, Performa, Volume, Kecerahan, serta tombol cepat Apache2 & MariaDB.
- **Boot Cepat Tanpa Layar Hitam**: Animasi splash Plymouth kustom saat boot & shutdown dengan handoff `0.00s` black screen pada VirtIO-GPU/VirGL.
- **Aman & Hemat Resource**: Firewall **UFW** aktif (`deny incoming`), port layanan tak perlu dimatikan (`cups`, `avahi`, `kdeconnect`), `vm.swappiness=10`, batas log `journald` `150M`, dan penggunaan RAM idle terukur **`~1.1–1.2 GB`**.

---

## Tangkapan Layar

| Control Panel | GRUB Boot Menu | Login Screen (SDDM) |
|---|---|---|
| ![Control Panel](assets/screenshots/ControlPanel.jpeg) | ![GRUB Menu](assets/screenshots/GrubMenu.jpeg) | ![Login Screen](assets/screenshots/LoginMenu.jpeg) |

---

## Unduh ISO Final

File `.iso` final tidak disimpan di dalam repositori Git (karena batas ukuran file GitHub) dan sudah dipublikasikan melalui tautan eksternal (SourceForge / Internet Archive) setelah proses build rilis selesai.

- **SourceForge:** [class-dos-1.0.0-ijen-amd64.iso](https://sourceforge.net/projects/classdos/files/1.0.0-ijen/class-dos-1.0.0-ijen-amd64.iso/download)
- **Mirror Google Drive:** [class-dos-1.0.0-ijen-amd64.iso](https://drive.google.com/uc?export=download&id=1KQX9TqpxhtPzvajevDFdioGLAOFoFRcq)
- **Website resmi:** [classdos.cv/download](https://classdos.cv/download)
- Detail tautan unduh & checksum: [`release/lokasi-ISO.txt`](release/lokasi-ISO.txt)
- Catatan rilis lengkap: [`release/release-notes.md`](release/release-notes.md)

Verifikasi integritas ISO sebelum dipasang:
```bash
sha256sum -c class-dos-1.0.0-ijen-amd64.iso.sha256
```

---

## Struktur Repositori

```text
├── src/
│   ├── bin/          # Aplikasi & skrip Class DOS (DevHub, Control Panel, CLI, FB handoff, acceptance test)
│   ├── control-panel/ # Class DOS Control Panel (HTML/CSS/JS)
│   ├── devhub/       # Class DOS DevHub + privileged helper (classdos-devhub-helper)
│   ├── lib/          # Library bersama (tema)
│   └── tools/        # Skrip build ISO, verifikasi, & screenshot
├── config/           # Konfigurasi sistem (APT, KDE, GRUB, SDDM, Plymouth, systemd, UFW, skel)
├── welcome/          # Halaman sambutan & panduan luring (HTML/CSS)
├── packages/         # Paket .deb classdos-devhub (DEBIAN, polkit, desktop entry)
├── tests/            # Automated acceptance & security test suite
├── docs/             # Arsitektur, component register, panduan pengguna, & laporan pengujian
├── release/          # Release notes & lokasi distribusi ISO
├── theme/            # Tema KDE Plasma (QML)
└── assets/           # Screenshot asli runtime Class DOS
```

---

## Pengujian Otomatis

Di dalam sistem Class DOS (Live maupun Installed), jalankan pengujian otomatis 10 kriteria (identitas, `/etc/skel`, layanan, runtime, kasus negatif keamanan DevHub, UFW, kebersihan port, & optimasi resource):

```bash
classdos-acceptance-test
```

Lihat laporan pengujian lengkap di [`docs/testing.md`](docs/testing.md).

---

## Dokumentasi

- [Arsitektur Sistem](docs/architecture.md)
- [Component Register](docs/component-register.md)
- [Panduan Pengguna & Troubleshooting](docs/user-guide.md)
- [Laporan Pengujian](docs/testing.md)
- [Atribusi Pihak Ketiga](THIRD_PARTY_NOTICES.md)
- [Panduan Berkontribusi](CONTRIBUTING.md)
- [Kebijakan Keamanan](SECURITY.md)

---

## Tim Pengembang (TRPL 1D — Kelompok 4)

- Mauladana Habibie
- Ahmad Dwi Alfin Husydan
- Delima Ullaya Wardani
- Nazila Dwi Aulia Wulansari
- Tiva Oya Anggraini

---

## Lisensi

Kode sumber, skrip, dan dokumentasi buatan Tim Class DOS dirilis di bawah lisensi **MIT** — lihat [`LICENSE`](LICENSE). Komponen sistem dasar dan paket pihak ketiga mengikuti lisensi masing-masing pada [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
