# Panduan Pengguna — Class DOS 1.0.0 (Ijen)

## 1. Spesifikasi Minimum VM / Perangkat
- **Arsitektur**: AMD64 (`x86_64`) dengan firmware **UEFI**
- **CPU**: 2 vCPU (disarankan 4 vCPU)
- **RAM**: 4 GB (disarankan 6 GB; pemakaian idle terukur ~1.1–1.2 GB)
- **Disk**: 25 GB kosong (disarankan 40 GB+)
- **Grafis**: VirtIO-GPU dengan VirGL 3D (tetap kompatibel dengan mode software tanpa 3D)

## 2. Verifikasi Integritas File ISO
Sebelum memasang ISO ke VM uji, pastikan checksum SHA-256 cocok:
```bash
sha256sum -c class-dos-1.0.0-ijen-amd64.iso.sha256
```

## 3. Memulai & Menemukan Fitur Utama
1. **Halaman Sambutan (`Class DOS Welcome`)**: Klik ikon `DS` paling kiri pada Dock bawah untuk membuka ringkasan stack lokal dan panduan kerja luring.
2. **Class DOS DevHub**: Buka melalui ikon **Class DOS DevHub** di Desktop, Dock bawah, atau menu Applications.
   - **Nyalakan / Matikan Web Stack**: Gunakan kartu *Web Stack* di kiri bawah sidebar untuk mengontrol Apache2 & MariaDB sekaligus.
   - **Konfigurasi Cepat Database (MariaDB/PostgreSQL/Redis) & Web Server (Apache2/Nginx)**: Klik tombol **`Atur`** pada layanan yang diinginkan, isi *Username*, *Password*, *Database*, dan *Port*, lalu klik **Simpan & Terapkan**.
   - **Install 1-Klik**: Pada bagian *Tersedia untuk Diinstal*, klik **`Install 1-Klik`** untuk memasang Docker & Compose, Nginx, PostgreSQL, Redis, Go, OpenJDK, GitHub CLI, atau Adminer.
   - **Multi-Versi Runtime**: Klik tombol **`Versi`** pada PHP (`7.4`–`8.4`), Node.js (`18`–`24`), OpenJDK (`8`–`21`), Go (`1.22`–`1.24`), atau Python (`3.11`–`3.13`) untuk memasang atau mengganti versi aktif.
3. **Class DOS Control Panel**: Klik ikon slider di pojok kanan atas panel untuk kendali cepat Wi-Fi, Mode Pesawat, DND, Night Color, Mode Performa, Volume, Kecerahan, dan Web Stack.
4. **Terminal & CLI Cepat**: Buka Konsole dan jalankan `classdos status` untuk melihat ringkasan layanan, runtime, dan resource sistem.

## 4. Pemecahan Masalah Umum (Troubleshooting)
1. **Port 80 bentrok saat mengaktifkan Nginx bersama Apache2**
   - *Solusi*: Class DOS DevHub otomatis mengatur Nginx ke port `8080`. Jika ingin mengubah port, buka **DevHub → Server Web → Nginx → Atur**, lalu masukkan port kosong (mis. `8081`).
2. **Gagal install 1-klik modul tambahan dari DevHub**
   - *Solusi*: Pastikan koneksi internet VM aktif (`NAT`) dan tidak ada proses `apt` lain yang sedang berjalan, lalu klik **Segarkan Status** dan ulangi instalasi.
3. **Perintah `docker` meminta `sudo` setelah baru dipasang**
   - *Solusi*: DevHub otomatis menambahkan user aktif ke grup `docker`. Lakukan **Logout → Login** ulang (atau jalankan `newgrp docker` di Konsole) agar keanggotaan grup langsung aktif.
