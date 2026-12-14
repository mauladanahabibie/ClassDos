#!/bin/bash
set -euo pipefail
exec > /var/log/classdos-iso-build.log 2>&1

echo "=== [1/4] Running eggs produce -keep-work ==="
rm -rf /home/eggs/isodir /home/eggs/class-dos-raw.iso /home/eggs/class-dos-1.0.0-ijen-amd64.iso*
mkdir -p /home/eggs

DEBIAN_FRONTEND=noninteractive eggs produce -y -keep-work --anonymous \
  --compression zstd \
  --user classdos --password classdos \
  --label CLASS_DOS_1_0_0_IJEN \
  --output /home/eggs/class-dos-raw.iso

rm -f /home/eggs/class-dos-raw.iso

echo "=== [2/4] Injecting Custom Class DOS BIOS + UEFI Boot Menu ==="
ISODIR="/home/eggs/isodir"
ASSETS="/usr/share/class-dos/iso-boot"

# 2A. Custom ISOLINUX (Legacy BIOS)
cp -f "$ASSETS/splash_bios.png" "$ISODIR/isolinux/splash.png"
cat << 'EOF' > "$ISODIR/isolinux/isolinux.cfg"
UI vesamenu.c32
DEFAULT live
TIMEOUT 100
PROMPT 0

MENU BACKGROUND splash.png
MENU TITLE 
MENU RESOLUTION 640 480
MENU WIDTH 56
MENU MARGIN 0
MENU ROWS 6
MENU VSHIFT 11
MENU HSHIFT 3
MENU TABMSGROW 26
MENU CMDLINEROW 26
MENU TIMEOUTROW 20

MENU COLOR screen      37;40 #00000000 #00000000 none
MENU COLOR border      30;44 #00000000 #00000000 none
MENU COLOR title       37;40 #00000000 #00000000 none
MENU COLOR unsel       37;40 #D8C8D0E4 #00000000 none
MENU COLOR sel         37;44 #FFFFFFFF #A04E58A8 none
MENU COLOR hotkey      37;40 #FF9AA6F8 #00000000 none
MENU COLOR hotsel      37;44 #FFFFFFFF #A04E58A8 none
MENU COLOR timeout_msg 37;40 #AA9AA4BE #00000000 none
MENU COLOR timeout     37;40 #FFDDE2F5 #00000000 none
MENU COLOR tabmsg      37;40 #00000000 #00000000 none
MENU COLOR cmdmark     37;40 #FF9AA6F8 #00000000 none
MENU COLOR cmdline     37;40 #FFEAEFF8 #00000000 none

LABEL live
    MENU LABEL   Class DOS (Live)
    LINUX /casper/vmlinuz
    APPEND boot=casper noprompt fsck.mode=skip quiet splash audit=0 loglevel=3 systemd.show_status=auto udev.log_priority=3
    INITRD /casper/initrd.img

LABEL ram
    MENU LABEL   Class DOS (RAM mode)
    LINUX /casper/vmlinuz
    APPEND boot=casper noprompt fsck.mode=skip quiet splash audit=0 loglevel=3 systemd.show_status=auto udev.log_priority=3 toram
    INITRD /casper/initrd.img

LABEL install
    MENU LABEL   Pasang Class DOS ke Disk (Graphical Installer)
    LINUX /casper/vmlinuz
    APPEND boot=casper noprompt fsck.mode=skip quiet splash audit=0 loglevel=3 classdos.installer=1
    INITRD /casper/initrd.img

LABEL safe
    MENU LABEL   Class DOS (Safe Graphics)
    LINUX /casper/vmlinuz
    APPEND boot=casper noprompt fsck.mode=skip nomodeset quiet splash audit=0 loglevel=3
    INITRD /casper/initrd.img

LABEL local
    MENU LABEL   Boot dari Hard Disk Lokal
    LOCALBOOT 0x80
EOF

# 2B. Custom UEFI GRUB2 Theme
mkdir -p "$ISODIR/boot/grub/theme"
cp -f "$ASSETS/splash_uefi.png" "$ISODIR/boot/grub/theme/splash_uefi.png"
cp -f "$ASSETS/select_c.png" "$ISODIR/boot/grub/theme/select_c.png"
cp -f "$ASSETS/classdos-16.pf2" "$ISODIR/boot/grub/theme/classdos-16.pf2"

cat << 'EOF' > "$ISODIR/boot/grub/theme/theme.txt"
title-text: ""
desktop-image: "splash_uefi.png"
desktop-color: "#0b0e18"
terminal-font: "IBM Plex Sans Regular 16"
terminal-left: "4%"
terminal-top: "40%"
terminal-width: "92%"
terminal-height: "52%"

+ boot_menu {
    left = 5%
    top = 42%
    width = 48%
    height = 42%
    item_font = "IBM Plex Sans Regular 16"
    item_color = "#C8D0E4"
    selected_item_color = "#FFFFFF"
    selected_item_pixmap_style = "select_*.png"
    item_height = 38
    item_padding = 12
    item_spacing = 6
    icon_width = 0
    icon_height = 0
    scrollbar = false
}

+ label {
    id = "__timeout__"
    left = 5%
    top = 86%
    width = 48%
    align = "left"
    font = "IBM Plex Sans Regular 16"
    color = "#9AA4BE"
    text = "Opsi terpilih dimulai otomatis dalam %d detik"
}
EOF

DISK_ID=$(ls "$ISODIR/.disk/id/" 2>/dev/null | head -n 1 || true)
SEARCH_LINE=""
if [ -n "$DISK_ID" ]; then
    SEARCH_LINE="search --no-floppy --file --set=root /.disk/id/$DISK_ID"
fi

cat << EOF > "$ISODIR/boot/grub/grub.cfg"
set timeout=10
set default=0

insmod efi_gop
insmod efi_uga
insmod all_video
insmod gfxterm
insmod png
insmod part_gpt
insmod part_msdos
insmod fat
insmod iso9660
insmod search
insmod search_fs_file

$SEARCH_LINE

loadfont /boot/grub/theme/classdos-16.pf2
loadfont /boot/grub/font.pf2
set gfxmode=1280x800,1024x768,auto
set gfxpayload=keep
terminal_output gfxterm
set theme=/boot/grub/theme/theme.txt

menuentry "Class DOS (Live)" {
    linux /casper/vmlinuz boot=casper noprompt fsck.mode=skip quiet splash audit=0 loglevel=3 systemd.show_status=auto udev.log_priority=3
    initrd /casper/initrd.img
}

menuentry "Class DOS (RAM mode)" {
    linux /casper/vmlinuz boot=casper noprompt fsck.mode=skip quiet splash audit=0 loglevel=3 systemd.show_status=auto udev.log_priority=3 toram
    initrd /casper/initrd.img
}

menuentry "Pasang Class DOS ke Disk (Graphical Installer)" {
    linux /casper/vmlinuz boot=casper noprompt fsck.mode=skip quiet splash audit=0 loglevel=3 classdos.installer=1
    initrd /casper/initrd.img
}

menuentry "Class DOS (Safe Graphics)" {
    linux /casper/vmlinuz boot=casper noprompt fsck.mode=skip nomodeset quiet splash audit=0 loglevel=3
    initrd /casper/initrd.img
}

menuentry "Boot dari Hard Disk Lokal" {
    exit
}
EOF

# Also update embedded EFI grub.cfg if present
if [ -f "$ISODIR/EFI/BOOT/grub.cfg" ]; then
    cp -f "$ISODIR/boot/grub/grub.cfg" "$ISODIR/EFI/BOOT/grub.cfg"
fi

echo "=== [3/4] Repacking Hybrid BIOS + UEFI ISO with xorriso ==="
EFI_IMG=$(cd "$ISODIR" && find . -iname "*efi*.img" | sed 's|^\./||' | head -n 1)
echo "Detected EFI image: ${EFI_IMG:-NONE}"

XORRISO_ARGS=(
  -as mkisofs
  -iso-level 3
  -full-iso9660-filenames
  -volid "CLASS_DOS_1_0_0_IJEN"
  -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin
  -eltorito-boot isolinux/isolinux.bin
  -eltorito-catalog isolinux/boot.cat
  -no-emul-boot -boot-load-size 4 -boot-info-table
)
if [ -n "$EFI_IMG" ]; then
  XORRISO_ARGS+=(
    -eltorito-alt-boot
    -e "$EFI_IMG"
    -no-emul-boot
    -isohybrid-gpt-basdat
  )
fi
XORRISO_ARGS+=(
  -output /home/eggs/class-dos-1.0.0-ijen-amd64.iso
  "$ISODIR"
)

xorriso "${XORRISO_ARGS[@]}"

echo "=== [4/4] Cleaning staging dir, generating SHA-256, and trimming ==="
rm -rf "$ISODIR"
sha256sum /home/eggs/class-dos-1.0.0-ijen-amd64.iso > /home/eggs/class-dos-1.0.0-ijen-amd64.iso.sha256
ls -lh /home/eggs/class-dos-1.0.0-ijen-amd64.iso*
cat /home/eggs/class-dos-1.0.0-ijen-amd64.iso.sha256
fstrim -av || true
echo "CLASSDOS_ISO_BUILD_COMPLETE_OK"
