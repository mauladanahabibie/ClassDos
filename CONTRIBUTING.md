# Berkontribusi ke Class DOS

Terima kasih sudah ingin membantu mengembangkan Class DOS! Panduan singkat ini menjelaskan cara melaporkan bug, mengusulkan fitur, dan mengirim perubahan.

## Melaporkan bug & mengusulkan fitur

- Gunakan template issue yang tersedia (bug report / feature request) agar laporan lengkap dan mudah ditindaklanjuti.
- Untuk kerentanan keamanan, jangan buka issue publik — ikuti panduan di [SECURITY.md](SECURITY.md).
- Sertakan versi Class DOS, cara reproduksi, dan hasil yang diharapkan vs. yang terjadi.

## Mengirim perubahan (pull request)

1. Fork repositori ini, lalu buat branch dari `main` dengan nama deskriptif, misalnya `fix/devhub-php-install` atau `feat/control-panel-search`.
2. Buat perubahan sekecil dan sefokus mungkin; satu PR untuk satu topik.
3. Uji perubahanmu. Untuk perubahan sistem/ISO, jalankan acceptance test di `tests/classdos-acceptance-test.sh` pada sistem Class DOS (lihat [docs/testing.md](docs/testing.md)).
4. Perbarui dokumentasi terkait bila perilaku berubah (`README.md`, `docs/`).
5. Buka pull request ke `main` dan isi template PR yang tersedia.

## Konvensi

- Pesan commit mengikuti Conventional Commits: `feat:`, `fix:`, `docs:`, `chore:`, dan sebagainya.
- Skrip shell: gunakan `#!/usr/bin/env bash` dan `set -euo pipefail` bila sesuai; jaga agar lolos `shellcheck` bila memungkinkan.
- Jangan commit file ISO, artefak build, log, atau kredensial/secret apa pun (`.env`, `*.key`, `*.pem`). `.gitignore` sudah menutup pola-pola tersebut — jangan menimpanya dengan `git add -f`.
- Bahasa dokumentasi utama adalah Bahasa Indonesia; istilah teknis boleh tetap dalam Bahasa Inggris.

## Struktur repositori

Lihat bagian Struktur Repositori di [README.md](README.md) dan [docs/architecture.md](docs/architecture.md).

## Lisensi

Dengan berkontribusi, kamu menyetujui bahwa kontribusimu dilisensikan di bawah [MIT License](LICENSE) yang sama dengan proyek ini.
