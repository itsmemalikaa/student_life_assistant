# Deploy ke Vercel (Flutter Web)

Vercel tidak memiliki Flutter, jadi aplikasi di-build di laptop lalu hasilnya (`build/web`) di-upload.
File `web/vercel.json` otomatis ikut tersalin ke `build/web` dan menyuruh Vercel memakai file statis apa adanya.

```cmd
cd %USERPROFILE%\student_life_assistant_github
git pull
flutter build web --release
cd build\web
npx vercel --prod
```

Pertama kali, jawab pertanyaan Vercel: login (browser terbuka), *Set up and deploy* = Y, *Link to existing project* = N,
nama proyek bebas, *In which directory is your code located* = Enter. Selesai bila muncul alamat `https://...vercel.app`.

Deploy ulang setelah ada perubahan: ulangi `git pull`, `flutter build web --release`, lalu `npx vercel --prod` dari `build\web`.

## Catatan
- Fitur Cari Buku memanggil `openlibrary.org` langsung dari browser. Bila di Vercel muncul error jaringan padahal di lokal normal, cek tab Network di DevTools (kemungkinan CORS).
