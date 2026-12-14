# Penjelasan Bab 6: Tugas Eksternal

## Naskah (2–3 menit)
Di Bab 6, Student Life Assistant saya tambah fitur Tugas Eksternal yang mengambil data dari REST API JSONPlaceholder. Data lokal dari bab sebelumnya tetap dipakai seperti biasa.

Alurnya begini. Dari Beranda, pengguna membuka `ExternalTaskScreen`. Di `initState`, screen memanggil `_loadTodos()`, yang mengubah state menjadi loading lalu memanggil `fetchTodos()` di `ExternalTodoService`.

Service membentuk alamat `https://jsonplaceholder.typicode.com/todos`, mengirim request GET dengan batas waktu 10 detik, lalu memeriksa status HTTP. Kalau 200, isi response dibaca dengan `jsonDecode`, dipastikan berbentuk list, diambil 15 data pertama, dan tiap data diubah menjadi objek `ExternalTodo` lewat `fromJson`.

Hasilnya kembali ke screen dan disimpan dengan `setState`, sehingga daftar tampil. UI punya empat keadaan: loading, error dengan tombol coba lagi, data kosong, dan berhasil. Untuk menguji kondisi gagal, ada menu yang sengaja memanggil endpoint yang salah.

## Pertanyaan code defense
1. **Method apa yang memicu pengambilan data?** `initState()` memanggil `_loadTodos()`, yang memanggil `fetchTodos()`.
2. **Mengapa `fetchTodos()` mengembalikan `Future`?** Request jaringan butuh waktu. Hasilnya baru ada nanti, dan UI tidak boleh membeku selama menunggu.
3. **Di mana status HTTP diperiksa?** Di service: `if (response.statusCode != 200)`.
4. **Di mana JSON berubah menjadi `ExternalTodo`?** Di `ExternalTodo.fromJson`, dipanggil dari `map` di service.
5. **Mengapa widget tidak menyimpan endpoint?** Supaya tugasnya terpisah: screen mengurus tampilan dan state, service mengurus komunikasi. Kalau API berubah, cukup ubah service.
6. **Apa yang dilihat pengguna saat jaringan gagal?** Pesan error yang mudah dipahami dan tombol coba lagi.
7. **Beda data lokal Bab 5 dan data eksternal Bab 6?** Data lokal tersimpan di perangkat lewat `shared_preferences` dan tetap ada setelah aplikasi ditutup. Data eksternal berasal dari server, diambil lagi setiap screen dibuka, dan butuh internet.
