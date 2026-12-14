# Arsitektur Sistem — Class DOS 1.0.0 (Ijen)

## 1. Tujuan Produk
**Class DOS 1.0.0 (Ijen)** adalah distribusi Linux berbasis Ubuntu 24.04 LTS (`noble`) yang dirancang khusus untuk mahasiswa dan pengembang web lokal agar dapat langsung bekerja secara cepat (termasuk mode luring) tanpa konfigurasi manual berulang.

## 2. Lapisan Arsitektur
1. **Boot & Display Pipeline**
   - **GRUB**: Tema kustom Class DOS tanpa pergeseran layout.
   - **Plymouth**: Animasi boot & shutdown khas Class DOS.
   - **Zero-Black-Screen Handoff**: `classdos-fb-handoff` mengisi `/dev/fb0` dengan warna latar Plymouth (`#E9EEEF`) sebelum `plymouth quit --retain-splash`, sehingga transisi ke SDDM/Xorg berjalan tanpa layar hitam (`0.00s` pada VirGL 3D) dan bebas bug Y-flip.
   - **Desktop Settling**: `classdos-boot-backdrop` menahan tirai wallpaper hingga `plasmashell` dan `latte-dock` siap, lalu memudar mulus (220ms).
2. **Desktop & User Experience**
   - **KDE Plasma 5.27.12 (X11)** dengan top bar `32px` bertipografi seragam (`10pt IBM Plex Sans`), **Latte Dock** di bagian bawah, serta **Class DOS Control Panel** untuk kendali cepat Wi-Fi, Mode Pesawat, DND, Night Color, Performa, Volume, Brightness, dan Web Stack.
   - **Pemisahan Aset & Template User (`/etc/skel`)**: Seluruh aset sistem disimpan di `/usr/share/` dan `/usr/local/`, sementara default user baru (Desktop, Latte Dock, Plasma top bar, `.bashrc`, Welcome docs) disimpan di `/etc/skel/`.
3. **Local Development Stack & Class DOS DevHub**
   - **Stack Bawaan**: Node.js `v20.20.2` + npm `10.8.2`, PHP `8.3.6` (beserta dukungan multi-versi `7.4`–`8.4`), Composer `2.7.1`, Python `3.12.3`, Apache2 `2.4.58` (`:80`), MariaDB `10.11.14` (`:3306`), dan Git `2.43.0`.
   - **Class DOS DevHub (`/usr/local/bin/classdos-devhub`)**: Aplikasi desktop PyQt5 dengan pengelompokan *Layanan Berjalan*, *Terpasang*, *Tersedia untuk Diinstal*, dan *Pengaturan*.
   - **Privilege Separation**: GUI berjalan sepenuhnya sebagai **user biasa**; operasi root didelegasikan hanya ke `/usr/local/libexec/classdos-devhub-helper` melalui `sudo -n` dengan whitelist ketat (tanpa shell interpolation).
4. **Keamanan & Efisiensi Resource**
   - **UFW Aktif**: `deny incoming`, `allow outgoing`.
   - **Port Minimal**: Layanan VM tidak perlu (`cups`, `avahi-daemon`, `kdeconnectd`, `apt-daily.timer`) dinonaktifkan. Hanya `systemd-resolve`, `mariadbd` (`127.0.0.1:3306`), dan `apache2` (`:80`) yang aktif.
   - **Proteksi Ikon Sistem**: Direktori `Desktop` memakai POSIX sticky bit (`1775`) dengan 4 ikon bawaan dimiliki `root:root`, sehingga tidak dapat dihapus tidak sengaja oleh user biasa namun user tetap bebas membuat/menghapus file pribadinya.
   - **Batas Resource**: `vm.swappiness=10` dan `journald` dibatasi maksimal `150M` (`7day`).
