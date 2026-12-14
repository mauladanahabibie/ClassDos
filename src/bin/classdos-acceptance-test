#!/usr/bin/env bash
# Class DOS 1.0.0 (Ijen) — Automated Acceptance & Security Test Suite (PA3/PA4)
# Can be executed as a normal user (e.g., classdos or student) in Live or Installed VM.
set -u

PASS=0
FAIL=0

pass() { printf "  [PASS] %s\n" "$1"; PASS=$((PASS + 1)); }
fail() { printf "  [FAIL] %s\n" "$1"; FAIL=$((FAIL + 1)); }

echo "============================================================"
echo "  Class DOS 1.0.0 (Ijen) — Acceptance & Security Test Suite"
echo "  User: $(whoami) | Host: $(hostname) | Date: $(date -Iseconds)"
echo "============================================================"

# 1. OS Identity consistency
if grep -q '^PRETTY_NAME="Class DOS 1.0.0 (Ijen)"' /etc/os-release && \
   grep -q '^OS_VERSION=1.0.0$' /etc/trpl-custom-os-release && \
   grep -q '^OS_ID=class-dos$' /etc/trpl-custom-os-release; then
  pass "REQ-ID-01 Identitas /etc/os-release & /etc/trpl-custom-os-release konsisten (1.0.0)"
else
  fail "REQ-ID-01 Identitas OS tidak konsisten"
fi

# 2. Desktop & Branding Assets
if [ -f /usr/share/wallpapers/ClassDOS/metadata.json ] && \
   [ -f /usr/share/class-dos/icons/devhub.svg ] && \
   [ -x /usr/local/bin/classdos-fb-handoff ] && \
   [ -f /etc/systemd/system/plymouth-quit.service.d/override.conf ]; then
  pass "REQ-UI-01 Aset wallpaper, ikon DevHub, dan Plymouth handoff tersedia"
else
  fail "REQ-UI-01 Aset branding/splash belum lengkap"
fi

# 3. /etc/skel completeness for new accounts
if [ -f /etc/skel/Desktop/classdos-devhub.desktop ] && \
   [ -f /etc/skel/Class-DOS-Welcome/welcome.html ] && \
   grep -q "classdos-devhub" "/etc/skel/.config/latte/My Layout.layout.latte" && \
   grep -q "fontSize=10" /etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc; then
  pass "REQ-SKEL-01 Template /etc/skel lengkap untuk akun baru"
else
  fail "REQ-SKEL-01 Template /etc/skel belum lengkap"
fi

# 4. Core Dev Stack & Services
if systemctl is-active --quiet apache2 && systemctl is-active --quiet mariadb; then
  pass "REQ-SVC-01 Layanan web stack Apache2 & MariaDB aktif"
else
  fail "REQ-SVC-01 Apache2 atau MariaDB tidak aktif"
fi

if command -v node >/dev/null && command -v php >/dev/null && command -v composer >/dev/null && command -v python3 >/dev/null; then
  pass "REQ-DEV-01 Runtime utama tersedia (Node $(node -v), PHP $(php -r 'echo PHP_VERSION;'), Composer, Python3)"
else
  fail "REQ-DEV-01 Salah satu runtime utama tidak ditemukan"
fi

# 5. Class DOS DevHub & Security Negative Tests
if [ -x /usr/local/bin/classdos-devhub ] && [ -x /usr/local/libexec/classdos-devhub-helper ]; then
  pass "REQ-APP-01 Executable Class DOS DevHub & privileged helper tersedia"
else
  fail "REQ-APP-01 Executable DevHub tidak ditemukan"
fi

if ! sudo -n /usr/local/libexec/classdos-devhub-helper service stop ssh >/dev/null 2>&1 && \
   ! sudo -n /usr/local/libexec/classdos-devhub-helper setup-apache 80 /var/www/../../etc >/dev/null 2>&1 && \
   ! sudo -n /usr/local/libexec/classdos-devhub-helper install-version php 5.6 >/dev/null 2>&1; then
  pass "REQ-SEC-01 Kasus negatif DevHub helper ditolak dengan benar (service tak sah, path traversal, versi ilegal)"
else
  fail "REQ-SEC-01 Kasus negatif DevHub helper tidak ditolak"
fi

# 6. Firewall & Port Hygiene
if systemctl is-enabled --quiet ufw && sudo -n true 2>/dev/null || [ -f /etc/ufw/ufw.conf ]; then
  if grep -q '^ENABLED=yes' /etc/ufw/ufw.conf; then
    pass "REQ-SEC-02 Firewall UFW diaktifkan (ENABLED=yes)"
  else
    fail "REQ-SEC-02 UFW belum ENABLED=yes"
  fi
fi

if ! ss -lntup 2>/dev/null | grep -Eq ':(631|5353|1716)\b'; then
  pass "REQ-SEC-03 Tidak ada port layanan tak perlu (cupsd/avahi/kdeconnectd)"
else
  fail "REQ-SEC-03 Masih ada port layanan tak perlu terbuka"
fi

# 7. Resource & Log limits
if [ "$(sysctl -n vm.swappiness 2>/dev/null)" = "10" ] && \
   [ -f /etc/systemd/journald.conf.d/99-classdos.conf ]; then
  pass "REQ-RES-01 Optimasi memori (vm.swappiness=10) & batas ukuran journald aktif"
else
  fail "REQ-RES-01 Konfigurasi swappiness/journald belum sesuai"
fi

echo "------------------------------------------------------------"
echo "  RINGKASAN: PASS=${PASS} | FAIL=${FAIL}"
echo "------------------------------------------------------------"
[ "$FAIL" -eq 0 ]
