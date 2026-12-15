# Penjelasan Fitur Cari Buku (Open Library)

Alur: pengguna mengetik kata kunci, `BookService.search()` mengirim GET ke `openlibrary.org/search.json`, status diperiksa, JSON di-decode, tiap data diubah menjadi `Book`, lalu `FutureBuilder` menampilkan daftar. Ketuk buku untuk membuka detail.

- Keadaan layar: loading, data, kosong, error dengan tombol coba lagi.
- Sampul, penulis, dan tahun bisa kosong, jadi model memberi nilai pengganti.
- Detail memakai data dari hasil pencarian, tanpa request tambahan.
- Hasil ditampilkan dengan `GridView.builder` dan `SliverGridDelegateWithMaxCrossAxisExtent`, jadi jumlah kolom menyesuaikan lebar layar.
- Dari detail tugas, tombol **Cari referensi buku** membuka `BookSearchScreen(initialQuery: nama mata kuliah)`. Kata kunci awal dikirim lewat constructor, lalu langsung dicari di `initState`.
- Tampilan formal dan elegan dengan palet warna aplikasi: judul bagian, kolom pencarian, chip topik (Kriptografi, Flutter, dst.), jumlah hasil, dan pesan baku untuk kondisi loading, kosong, dan error.
- Pesan error ditampilkan lewat `BookException.message`, bukan stack trace.
