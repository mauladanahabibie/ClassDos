# Kebijakan Keamanan

## Versi yang didukung

| Versi | Didukung |
| --- | --- |
| 1.0.x (Ijen) | ✅ |
| < 1.0 | ❌ |

## Melaporkan kerentanan

**Jangan membuka issue publik untuk kerentanan keamanan.**

Laporkan secara privat kepada maintainer melalui salah satu jalur berikut:

- Fitur *private vulnerability reporting* GitHub pada tab **Security** repositori ini (bila tersedia), atau
- Kontak maintainer melalui profil GitHub [@mauladanahabibie](https://github.com/mauladanahabibie) / situs [classdos.cv](https://classdos.cv).

Sertakan dalam laporan:

- Versi Class DOS dan komponen yang terdampak (mis. DevHub, Control Panel, konfigurasi sistem).
- Langkah reproduksi dan dampak yang mungkin terjadi.
- Bukti konsep (proof of concept) bila ada — tanpa menyertakan data pribadi atau kredensial siapa pun.

Kami akan berusaha merespons secepatnya, mengonfirmasi laporan, dan berkoordinasi soal perbaikan serta pengungkapan (disclosure) sebelum detailnya dipublikasikan. Terima kasih sudah membantu menjaga keamanan pengguna Class DOS.

## Catatan keamanan penggunaan

- Selalu unduh ISO dari tautan resmi di [README.md](README.md) / [release/lokasi-ISO.txt](release/lokasi-ISO.txt) dan verifikasi checksum SHA-256 sebelum instalasi.
- Class DOS menyertakan stack pengembangan lokal (Apache, MariaDB, dsb.). Layanan tersebut ditujukan untuk pengembangan lokal — jangan mengeksposnya ke jaringan publik tanpa konfigurasi keamanan tambahan.
