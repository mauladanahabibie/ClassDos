# Component Register — Class DOS 1.0.0 (Ijen)

**Tim Pengembang:** TRPL 1D — Kelompok 4  
**Base OS:** Ubuntu 24.04 LTS (`noble`, kernel `7.0.0-43-generic`, AMD64)  
**Desktop Environment:** KDE Plasma `5.27.12` + KWin `5.27.11` (X11) + Latte Dock + SDDM

| Area | Target Path di OS | Mode | Pemilik | Fungsi | Cara Verifikasi |
|---|---|---|---|---|---|
| Identitas OS | `/etc/os-release`, `/etc/lsb-release` | `0644` | `root:root` | Identitas distribusi Class DOS 1.0.0 (Ijen) | `cat /etc/os-release` |
| Identitas TRPL | `/etc/trpl-custom-os-release` | `0644` | `root:root` | Metadata build standar praktikum | `cat /etc/trpl-custom-os-release` |
| Splash Handoff | `/usr/local/bin/classdos-fb-handoff` | `0755` | `root:root` | Isi `/dev/fb0` `#E9EEEF` sebelum `plymouth quit` (0s black screen) | `systemctl cat plymouth-quit.service` |
| Plymouth Override | `/etc/systemd/system/plymouth-quit.service.d/override.conf` | `0644` | `root:root` | Menjalankan `classdos-fb-handoff` saat transisi ke Xorg | `test -f ...` |
| Boot Curtain | `/usr/local/bin/classdos-boot-backdrop` | `0755` | `root:root` | Transisi mulus tanpa flicker pop-in saat Plasma & Latte load | Uji boot VM |
| Wallpaper | `/usr/share/wallpapers/ClassDOS/` | `0755`/`0644` | `root:root` | Paket wallpaper multi-resolusi baseline JPEG (1280×800 s.d. 3840×2400) | `ls /usr/share/wallpapers/ClassDOS/contents/images/` |
| DevHub GUI | `/usr/local/bin/classdos-devhub` | `0755` | `root:root` | Local Dev Stack Manager (1-klik install, service, quick setup, multi-versi) | Jalankan dari Desktop/Dock |
| DevHub Helper | `/usr/local/libexec/classdos-devhub-helper` | `0755` | `root:root` | Privileged helper tervalidasi ketat (whitelist service, port, docroot, PPA) | `classdos-acceptance-test` |
| Sudoers DevHub | `/etc/sudoers.d/classdos-devhub` | `0440` | `root:root` | Akses `%sudo` tanpa password khusus `classdos-devhub-helper` | `visudo -cf /etc/sudoers.d/classdos-devhub` |
| Sudoers Services | `/etc/sudoers.d/classdos-services` | `0440` | `root:root` | Akses `%sudo` untuk Control Panel (Apache2, MariaDB, Bluetooth) | `visudo -cf /etc/sudoers.d/classdos-services` |
| Launcher & Ikon | `/usr/share/applications/classdos-devhub.desktop`, `/usr/share/class-dos/icons/devhub.svg` | `0644` | `root:root` | Menu aplikasi & ikon squircle tema Class DOS | Cek menu Applications & Dock |
| Control Panel | `/usr/local/bin/classdos-quicksettings`, `/usr/local/bin/classdos-confirm` | `0755` | `root:root` | Quick settings glassmorphism & dialog konfirmasi layanan | Klik ikon Control Panel di top bar |
| CLI & Status | `/usr/local/bin/classdos`, `/usr/local/bin/classdos-tool` | `0755` | `root:root` | Banner terminal & status stack lokal | `classdos status` |
| Acceptance Test | `/usr/local/bin/classdos-acceptance-test` | `0755` | `root:root` | Pengujian otomatis 10 kriteria (identitas, skel, layanan, keamanan) | `classdos-acceptance-test` |
| Proteksi Desktop | `/home/classdos/Desktop` & `/etc/skel/Desktop` | `1775` | `root:classdos` / `root:root` | Sticky bit melindungi 4 ikon bawaan agar tidak terhapus user biasa | `rm ~/Desktop/classdos-devhub.desktop` (ditolak) |
| Default User | `/etc/skel/.config/`, `/etc/skel/.bashrc`, `/etc/skel/Class-DOS-Welcome/` | `0755`/`0644` | `root:root` | Profil otomatis untuk akun baru (`student` / Calamares) | `useradd -m -G sudo student` |
| Optimasi Memori | `/etc/sysctl.d/99-classdos.conf` | `0644` | `root:root` | `vm.swappiness=10` | `sysctl vm.swappiness` |
| Batas Log | `/etc/systemd/journald.conf.d/99-classdos.conf` | `0644` | `root:root` | `SystemMaxUse=150M`, `RuntimeMaxUse=64M`, `MaxRetentionSec=7day` | `journalctl --disk-usage` |
| Firewall | `/etc/ufw/ufw.conf` | `0644` | `root:root` | `ENABLED=yes`, default `deny incoming`, `allow outgoing` | `sudo ufw status verbose` |
