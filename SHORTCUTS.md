# Shortcut nvim (custom)

`<leader>` = Spasi, `<localleader>` = `\`. Lupa? **`Spasi h`** = popup ini (Tab / 1-5 ganti
tab, `/` cari, `q` tutup). Lainnya: tekan **Spasi** lalu tunggu (which-key), **`Spasi s k`**
cari semua keymap, **`Spasi ?`** keymap buffer ini.

## LaTeX (`.tex`) — `lua/plugins/latex.lua`

| Tombol | Fungsi |
|---|---|
| `Spasi m p` | compile-on-save + PDF zathura di kanan (terminal kiri); tekan lagi = tutup |
| `Spasi m f` | PDF layar penuh (laptop); tekan lagi = tutup |
| `Spasi u m` | conceal on/off (lihat source mentah) |
| `\lv` | forward search: PDF lompat ke posisi kursor |
| Ctrl+klik di PDF | inverse search: balik ke baris di nvim |
| di zathura: `s` / `a` | pas lebar (bawaan, `~/.config/zathura/zathurarc`) / pas satu halaman |
| di zathura: `zI` / `zO` / `z0` | zoom masuk / keluar / ukuran asli |
| di zathura: `J` / `K` / `Tab` | halaman berikut / sebelumnya / daftar isi |
| `\ll` | compile on/off (latexmk continuous) |
| `\lk` / `\lc` | stop compile / bersihkan berkas bantu |
| `\le` | daftar error/warning |
| `\lt` | daftar isi (TOC) |

Di Mac: `Spasi m p` dan `Spasi m f` membuka PDF di Skim (tutup dari Skim). Tanpa LaTeX lokal,
PDF-nya hasil build di server yang ikut tersinkron; `\ll` dan `\lv` tidak dipakai.

Output PDF ke `output/` (sama dengan Makefile laporan). Satu preview dipakai bersama
antar projek: pindah dari proposal ke buku-pa lalu `Spasi m p` = PDF lama diganti.

## Tampilan (semua berkas, bawaan LazyVim)

| Tombol | Fungsi |
|---|---|
| `Spasi u w` | wrap on/off: baris panjang dilipat ke bawah (dipotong di batas kata) |
| `j` / `k` saat wrap | turun/naik per baris tampilan; `5j` tetap per baris asli |
| `Spasi u z` / `Spasi w m` | zen mode / zoom window |
| `Ctrl+←` / `Ctrl+→` | perkecil / perbesar lebar window (`Ctrl+↑/↓` dipakai multi cursor) |

## Multi cursor — `lua/plugins/multicursor.lua` (vim-visual-multi)

| Tombol | Fungsi |
|---|---|
| `Ctrl+n` | pilih kata di kursor; tekan lagi = tambah kemunculan berikutnya |
| `Ctrl+↓` / `Ctrl+↑` | tambah kursor di baris bawah / atas (menggantikan resize window bawaan LazyVim) |
| `\\A` | pilih semua kemunculan kata di kursor |
| `\\/` | mulai multi cursor dari pencarian regex |
| saat aktif: `n` / `N` | kemunculan berikutnya / sebelumnya |
| saat aktif: `q` / `Q` | lewati yang ini / hapus kursor ini |
| saat aktif: `Tab` | ganti mode kursor ↔ seleksi |
| saat aktif: `i` `a` `c` `I` `A` | edit di semua kursor sekaligus |
| `Esc` | keluar multi cursor |

## Dashboard — `lua/plugins/logo.lua` (alpha, extra `ui.alpha`)

Muncul saat `nvim` dibuka tanpa berkas. Tombol: `f` cari berkas, `n` berkas baru, `r` berkas
terakhir, `p` projek, `g` cari teks, `c` config, `s` pulihkan sesi, `x` Lazy Extras, `l` Lazy, `q` keluar.

## Tab & buffer — `lua/plugins/scope.lua` (scope.nvim)

Buffer = isi berkas, window = jendela tampilan, tab = susunan window. Dengan scope.nvim,
bufferline, `Shift+h/l`, dan `Spasi ,` hanya menampilkan buffer yang dibuka di tab ini.

| Tombol | Fungsi |
|---|---|
| `Spasi Tab Tab` | tab baru |
| `Spasi Tab ]` / `Spasi Tab [` (atau `gt` / `gT`) | tab berikutnya / sebelumnya |
| `Spasi Tab d` / `Spasi Tab o` | tutup tab ini / tutup tab lain |
| `Shift+h` / `Shift+l` | buffer sebelumnya / berikutnya (di tab ini) |
| `Spasi b d` | tutup buffer |
| `Spasi w m` | zoom window (layar penuh sementara) |
| `:ScopeMoveBuf N` | pindahkan buffer ini ke tab N |

## Grep / picker (Snacks)

Membuka grep:

| Tombol | Cari di |
|---|---|
| `Spasi /` atau `Spasi s g` | isi semua berkas projek (root: folder .git) |
| `Spasi s G` | isi berkas di folder kerja (cwd) |
| `Spasi s w` / `Spasi s W` | kata di kursor / teks yang diseleksi (root / cwd) |
| `Spasi s b` | baris di buffer ini |
| `Spasi s B` | isi semua buffer yang terbuka |
| `Spasi f f` | nama berkas |

Mode, ditekan sambil picker terbuka:

| Tombol | Mode |
|---|---|
| `Ctrl+g` | live ↔ saring. Live (bawaan): tiap ketikan menjalankan ripgrep ulang. Saring: hasil dikunci, ketikan berikutnya menyaring hasil itu (fuzzy) |
| `Alt+r` | regex ↔ teks persis (bawaan regex; pakai teks persis untuk `\section{` dll.) |
| `Alt+h` | ikut cari berkas tersembunyi (`.namaberkas`) |
| `Alt+i` | ikut cari berkas yang di-gitignore (`output/`, `.venv/`, …) |
| `Alt+c` | ganti cakupan root ↔ cwd |
| `Alt+p` / `Alt+m` | preview on/off / picker layar penuh |
| `Tab` / `Ctrl+a` | pilih satu-satu / pilih semua |
| `Ctrl+q` | kirim hasil (atau pilihan) ke quickfix (`]q` / `[q` untuk lompat) |
| `Ctrl+v` / `Ctrl+s` / `Ctrl+t` | buka di split kanan / bawah / tab baru |
| `?` | daftar semua tombol picker |

Sintaks di kotak ketik:

| Ketik | Arti |
|---|---|
| `buffer -- -g *.tex` | cari "buffer" hanya di berkas `.tex` (argumen sesudah `--` diteruskan ke ripgrep) |
| `buffer -- -t tex` | sama, pakai tipe ripgrep (`tex` = .tex .bib .sty .cls …) |
| `'kata` `^awal` `akhir$` `!bukan` `a \| b` | sintaks fzf, berlaku di mode saring (`Ctrl+g`) dan `Spasi f f` |

## Explorer (panel berkas kiri, `Spasi e`)

| Tombol | Fungsi |
|---|---|
| `l` / `Enter` | buka berkas / buka folder |
| `h` / `Backspace` | tutup folder / naik ke folder induk |
| `Ctrl+v` / `Ctrl+s` / `Ctrl+t` | buka di split kanan / bawah / tab baru |
| `o` | buka dengan aplikasi sistem (xdg-open): jendela Hyprland terpisah, bukan split nvim |
| `a` | buat berkas baru (akhiri `/` untuk folder) |
| `r` / `d` | ganti nama / hapus |
| `y` / `p` | salin / tempel berkas |
| `c` / `m` | salin / pindahkan berkas |
| `P` | preview on/off |
| `H` / `I` | tampilkan berkas tersembunyi / yang di-gitignore |
| `Z` | tutup semua folder |
| `.` | jadikan folder ini root |
| `]g` / `[g` | berkas berubah (git) berikutnya / sebelumnya |
| `]d` / `[d` | berkas ber-diagnostic berikutnya / sebelumnya |
| `Spasi /` | grep di folder ini |

## Git blame (bawaan LazyVim)

Cukup taruh kursor di baris, tidak perlu diseleksi.

| Tombol | Fungsi |
|---|---|
| `Spasi g h b` | popup: siapa terakhir mengubah baris ini, kapan, commit, dan diff-nya (gitsigns) |
| `Spasi g b` | riwayat semua commit yang pernah menyentuh baris ini (picker Snacks) |
| `Spasi g h B` | panel blame di samping: penulis + tanggal tiap baris di berkas |

## Diff ala MR — `lua/plugins/diffview.lua` (diffview.nvim)

Bandingkan branch sekarang dengan branch utama (`origin/HEAD`, kalau tidak ada pakai `main`), dihitung dari merge-base seperti MR di GitLab.

| Tombol | Fungsi |
|---|---|
| `Spasi g m` | buka / tutup diff MR: daftar berkas di kiri, diff side-by-side di kanan |
| `Spasi g M` | riwayat commit berkas ini, tiap commit bisa dilihat diff-nya |
| `Tab` / `Shift+Tab` | berkas berikutnya / sebelumnya (di dalam diffview) |
| `]c` / `[c` | perubahan berikutnya / sebelumnya di berkas |
| `g f` | buka berkas itu di tab sebelumnya untuk diedit |
| `Spasi b` | sembunyikan / tampilkan panel daftar berkas |
| `g ?` | bantuan semua tombol diffview |

Branch lain: `:DiffviewOpen develop...HEAD`.

## Markdown (`.md`) — `lua/plugins/markdown.lua`

| Tombol | Fungsi |
|---|---|
| `Spasi m p` | preview render-markdown di split |

## AI panel

| Claude (`Spasi a …`) | OpenCode (`Spasi o …`) | Fungsi |
|---|---|---|
| `a c` | `o c` | buka/tutup panel |
| `a f` | `o f` | fokus panel |
| `a C` | `o C` | lanjut sesi terakhir |
| `a r` | (Ctrl+p di TUI) | pilih sesi |
| `a b` | `o b` | kirim buffer ini |
| `a s` (visual) | `o s` (visual) | kirim seleksi |
| `a a` / `a d` | `o a` / `o d` | terima / tolak diff |
| | `o o`, `o x`, `go{motion}` | tanya, menu, tanya soal range |

## Flutter

| Tombol | Fungsi |
|---|---|
| `Spasi f l` | perintah Flutter (Telescope) |
