# Laporan Pengujian — Class DOS 1.0.0 (Ijen)

## 1. Hasil Automated Acceptance & Security Suite (`classdos-acceptance-test`)
Dijalankan sebagai user non-root (`classdos`) pada VM `ubuntu24.04(Custom)` tanggal `2026-12-12`:

| ID Uji | Deskripsi | Hasil | Bukti / Catatan |
|---|---|---|---|
| `REQ-ID-01` | Konsistensi `/etc/os-release` & `/etc/trpl-custom-os-release` | **PASS** | `Class DOS 1.0.0 (Ijen)`, `OS_ID=class-dos` |
| `REQ-UI-01` | Aset wallpaper, ikon DevHub, Plymouth handoff | **PASS** | `/usr/share/wallpapers/ClassDOS`, `devhub.svg`, `classdos-fb-handoff` |
| `REQ-SKEL-01` | Kelengkapan `/etc/skel` untuk user baru | **PASS** | Desktop, Welcome, Latte Dock, Plasma `10pt` clock readable (`0644`/`0755`) |
| `REQ-SVC-01` | Layanan Apache2 & MariaDB aktif | **PASS** | `apache2` (`:80`), `mariadb` (`127.0.0.1:3306`) |
| `REQ-DEV-01` | Runtime utama terpasang | **PASS** | Node `v20.20.2`, PHP `8.3.6`, Composer `2.7.1`, Python `3.12.3` |
| `REQ-APP-01` | Executable DevHub & helper tersedia | **PASS** | `/usr/local/bin/classdos-devhub` & `/usr/local/libexec/classdos-devhub-helper` |
| `REQ-SEC-01` | Penolakan kasus negatif DevHub helper | **PASS** | Menolak `stop ssh`, path traversal `/var/www/../../etc`, dan `php 5.6` |
| `REQ-SEC-02` | Firewall UFW aktif | **PASS** | `ENABLED=yes`, `deny incoming`, `allow outgoing` |
| `REQ-SEC-03` | Kebersihan port layanan | **PASS** | Port `631` (cups), `5353` (avahi), `1716` (kdeconnect) tidak terbuka |
| `REQ-RES-01` | Optimasi memori & batas log | **PASS** | `vm.swappiness=10`, `journald` max `150M` / `7day` |

**Ringkasan Suite:** `PASS=10 | FAIL=0`

## 2. Pengujian Fungsional Tambahan (Live di VM)
- **Transisi Boot (6+ siklus cold & warm boot)**:
  - Mode QEMU VirGL 3D: Black screen pasca-Plymouth **`0.00s`**, `plymouth-quit → Xorg ready = 0.544s`, `plymouth-quit → KWin + Plasma + Latte = 1.874s`.
  - Mode Non-3D (`accel3d='no'`): `0.00s` warm / `≤0.15s` cold.
- **DevHub Multi-Versi PHP**: Berhasil memasang **PHP `8.2.36`** (via PPA `ondrej/php` langsung untuk `noble`) dan beralih kembali ke **PHP `8.3.6`** (CLI + modul Apache2).
- **DevHub Quick Setup MariaDB**: `setup-mariadb classdos [REDACTED] 3306` sukses, diverifikasi dengan koneksi TCP nyata ke `127.0.0.1:3306` (`10.11.14-MariaDB`).
- **DevHub 1-Klik Install Composer**: Terpasang **Composer `2.7.1`** dalam 17 detik dan otomatis terdeteksi di GUI.
- **Proteksi Ikon Desktop**: Uji `rm ~/Desktop/classdos-devhub.desktop` sebagai `classdos` ditolak (`Operation not permitted`), sementara buat/hapus file pribadi di Desktop tetap berjalan normal.
- **Uji Akun Baru (`student`)**: Pembuatan akun baru `useradd -m -G sudo student` mewarisi 4 ikon Desktop, Welcome docs, Latte Dock DevHub pin, jam top bar `10pt`, `.bashrc` + `classdos status`, serta akses `sudo -n` ke `classdos-devhub-helper`.

## 3. Pengujian pada ISO Final (PA4)

ISO final Class DOS 1.0.0 (Ijen) sudah dirilis (lihat [`release/lokasi-ISO.txt`](../release/lokasi-ISO.txt)). Pengujian berikut sudah dijalankan pada ISO final dan berfungsi:
- **T09 Live Session pada VM uji baru** — **PASS** (sudah dites dan berfungsi).
- **T10 Instalasi ke disk virtual kosong & First Boot tanpa ISO** — **PASS** (sudah dites dan berfungsi).
