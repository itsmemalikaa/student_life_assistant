# Penjelasan Fitur Cari Buku (Open Library)

Alur: pengguna mengetik kata kunci, `BookService.search()` mengirim GET ke `openlibrary.org/search.json`, status diperiksa, JSON di-decode, tiap data diubah menjadi `Book`, lalu `FutureBuilder` menampilkan daftar. Ketuk buku untuk membuka detail.

- Keadaan layar: loading, data, kosong, error dengan tombol coba lagi.
- Sampul, penulis, dan tahun bisa kosong, jadi model memberi nilai pengganti.
- Detail memakai data dari hasil pencarian, tanpa request tambahan.
