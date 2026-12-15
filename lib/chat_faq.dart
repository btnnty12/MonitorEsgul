import 'package:flutter/material.dart';

enum FaqKind {
  locked,
  liveSignal,
  recommendation,
  avoidSpots,
  myStats,
  standards,
  troubleshoot,
  surveyGuide,
}

class FaqCategory {
  final String id;
  final String title;
  final IconData icon;
  final Color color;

  const FaqCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
  });
}

class FaqEntry {
  final String id;
  final String categoryId;
  final String question;
  final String intro;
  final List<String> steps;
  final String? note;
  final List<String> keywords;
  final FaqKind kind;

  const FaqEntry({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.intro,
    this.steps = const [],
    this.note,
    this.keywords = const [],
    this.kind = FaqKind.locked,
  });
}

const faqCategories = <FaqCategory>[
  FaqCategory(
    id: 'app',
    title: 'Aplikasi',
    icon: Icons.dashboard_rounded,
    color: Color(0xFF1769AA),
  ),
  FaqCategory(
    id: 'zoom',
    title: 'Sinyal untuk Zoom',
    icon: Icons.videocam_rounded,
    color: Color(0xFF0F766E),
  ),
  FaqCategory(
    id: 'tempat',
    title: 'Rekomendasi tempat',
    icon: Icons.place_rounded,
    color: Color(0xFFB45309),
  ),
  FaqCategory(
    id: 'survei',
    title: 'Langkah survei',
    icon: Icons.fact_check_rounded,
    color: Color(0xFF6D28D9),
  ),
  FaqCategory(
    id: 'kendala',
    title: 'Kendala yang sering muncul',
    icon: Icons.build_rounded,
    color: Color(0xFFB91C1C),
  ),
  FaqCategory(
    id: 'angka',
    title: 'Arti angka & skor',
    icon: Icons.speed_rounded,
    color: Color(0xFF0369A1),
  ),
];

const faqCatalog = <FaqEntry>[
  FaqEntry(
    id: 'fungsi',
    categoryId: 'app',
    question: 'Apa fungsi aplikasi NetMonitor?',
    keywords: ['fungsi aplikasi', 'untuk apa', 'apa itu netmonitor', 'guna aplikasi'],
    intro:
        'NetMonitor dipakai sebelum kamu memilih tempat Zoom di kampus. Aplikasi ini mengukur WiFi di 15 lokasi, menyimpan hasilnya di perangkat, lalu mengurutkan tempat dari angka yang benar-benar kamu ukur.',
    steps: [
      'Membaca nama WiFi (SSID), kekuatan sinyal (RSSI), dan IP lokal.',
      'Mengukur jeda koneksi, kecepatan unduh, dan kecepatan unggah.',
      'Menyimpan sampel beserta catatan suasana lokasi.',
      'Menyusun peringkat hanya dari pengukuran yang lengkap.',
    ],
    note:
        'Skor membantu membandingkan tempat. Skor tinggi bukan jaminan Zoom tidak akan tersendat jika jaringan kampus tiba-tiba ramai.',
  ),
  FaqEntry(
    id: 'beda_tab',
    categoryId: 'app',
    question: 'Apa bedanya tab Survei, Riwayat, Rekomendasi, dan Tanya Kami?',
    keywords: ['beda tab', 'fungsi tab', 'tab survei', 'tab riwayat', 'tab rekomendasi'],
    intro: 'Empat tab itu satu alur. Kamu ukur, menyimpan, membandingkan, lalu bertanya kalau ada yang belum jelas.',
    steps: [
      'Survei: pilih lokasi, baca WiFi, jalankan pengukuran, tulis catatan, lalu simpan.',
      'Riwayat: semua sampel yang sudah tersimpan. Satu baris bisa dihapus dari sini.',
      'Rekomendasi: peringkat lokasi dari sampel yang ping, unduh, dan unggahnya terisi.',
      'Tanya Kami: langkah, kendala, sinyal, dan tempat untuk Zoom.',
    ],
  ),
  FaqEntry(
    id: 'penyimpanan',
    categoryId: 'app',
    question: 'Data survei disimpan di mana?',
    keywords: ['disimpan di mana', 'sqlite', 'hapus aplikasi', 'data hilang', 'privasi'],
    intro: 'Hasil survei tinggal di perangkatmu. Tidak ada server NetMonitor yang menerima data ini.',
    steps: [
      'Sampel tersimpan di dalam aplikasi, di HP kamu.',
      'Menghapus aplikasi ikut menghapus riwayat tersebut.',
      'Nama WiFi dan IP lokal adalah info jaringan. Jangan dibagikan mentah-mentah.',
    ],
  ),
  FaqEntry(
    id: 'server',
    categoryId: 'app',
    question: 'Apakah NetMonitor butuh server sendiri atau kuota besar?',
    keywords: ['server', 'kuota', 'cloudflare', 'biaya'],
    intro: 'Tidak ada server milik aplikasi. Yang dibutuhkan hanya WiFi yang sedang kamu nilai, plus internet untuk tes kecepatan singkat.',
    steps: [
      'Nama WiFi dan RSSI dibaca dari HP, bukan dari server kampus.',
      'Jeda koneksi diukur dengan sambungan singkat, bukan unduhan file besar.',
      'Tes unduh dan unggah memakai layanan publik. Sekali ukur biasanya selesai dalam belasan detik.',
      'Kalau layanan itu menolak, hasilnya ditampilkan kosong, bukan dipaksa menjadi 0 Mbps.',
    ],
  ),
  FaqEntry(
    id: 'cek_vs_full',
    categoryId: 'app',
    question: 'Apa bedanya cek di chat dengan pengukuran penuh?',
    keywords: ['pengukuran penuh', 'beda cek', 'cek cepat', 'ukur full'],
    intro: 'Cek di chat untuk keputusan cepat. Pengukuran di tab Survei untuk data yang bisa dibanding antar tempat.',
    steps: [
      'Cek di chat membaca WiFi lalu mengukur jeda koneksi. Cocok saat kamu sudah duduk dan ingin tahu “jadi Zoom di sini atau pindah?”.',
      'Tab Survei menambah tes unduh dan unggah, lalu hasilnya bisa disimpan.',
      'Peringkat tempat hanya memakai sampel yang ketiga angkanya lengkap dan sudah disimpan.',
    ],
  ),
  FaqEntry(
    id: 'live',
    categoryId: 'zoom',
    kind: FaqKind.liveSignal,
    question: 'Apakah WiFi saya sekarang cukup untuk Zoom?',
    keywords: ['cukup untuk zoom', 'kuat untuk zoom', 'siap zoom'],
    intro: 'Cek sinyal WiFi saat ini untuk melihat apakah cukup stabil untuk Zoom.',
  ),
  FaqEntry(
    id: 'kamera',
    categoryId: 'zoom',
    question: 'Kapan saya harus mematikan kamera?',
    keywords: ['matikan kamera', 'tanpa kamera', 'kamera zoom'],
    intro: 'Kamera dan berbagi layar mengirim gambar keluar, jadi yang menentukan adalah unggah dan jeda, bukan cuma bar sinyal.',
    steps: [
      'Unggah di bawah 1,5 Mbps atau ping di atas 110 ms: matikan kamera dan pakai audio saja.',
      'Unggah 1,5–3 Mbps: kamera boleh sebentar, hindari berbagi layar yang bergerak.',
      'Unggah 3 Mbps atau lebih dan ping di bawah 55 ms: kamera serta berbagi layar biasanya nyaman.',
      'Jika hasil pengukuran belum ada, cek koneksi dulu agar saran sesuai kondisi WiFi saat ini.',
    ],
  ),
  FaqEntry(
    id: 'tips_zoom',
    categoryId: 'zoom',
    question: 'Apa yang bisa saya lakukan supaya Zoom lebih stabil?',
    keywords: ['tips zoom', 'zoom stabil', 'biar tidak putus', 'supaya lancar'],
    intro: 'Sebagian ada di pengaturan Zoom, sebagian harus diselesaikan dengan pindah tempat. NetMonitor membantu yang kedua.',
    steps: [
      'Duduk di tempat yang RSSI-nya -67 dBm atau lebih kuat, lalu cek lagi ping-nya.',
      'Pakai headset. Ruangan bising tidak memperbaiki sinyal, tapi mengurangi kamu diminta mengulang.',
      'Tutup unduhan dan video lain di HP yang sama.',
      'Hindari jam makan dan pergantian kelas di area yang sama.',
      'Kalau tetap tersendat, buka rekomendasi dan pindah ke lokasi dengan skor lebih tinggi.',
    ],
  ),
  FaqEntry(
    id: 'rekomendasi',
    categoryId: 'tempat',
    kind: FaqKind.recommendation,
    question: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
    keywords: ['paling direkomendasikan', 'spot terbaik', 'tempat terbaik'],
    intro: 'Urutan tempat mengikuti skor survei yang sudah kamu simpan.',
  ),
  FaqEntry(
    id: 'hindari',
    categoryId: 'tempat',
    kind: FaqKind.avoidSpots,
    question: 'Tempat mana yang sebaiknya saya hindari untuk Zoom?',
    keywords: ['sebaiknya dihindari', 'jangan zoom', 'tempat terburuk', 'paling lemah', 'lokasi terburuk'],
    intro: 'Daftar hindari mengikuti skor terendah di data surveimu.',
  ),
  FaqEntry(
    id: 'statistik',
    categoryId: 'tempat',
    kind: FaqKind.myStats,
    question: 'Lihat ringkasan data survei saya',
    keywords: ['ringkasan data', 'data survei saya', 'progres survei'],
    intro: 'Ringkasan dihitung dari riwayat yang tersimpan di perangkat.',
  ),
  FaqEntry(
    id: 'belum_survei',
    categoryId: 'tempat',
    question: 'Bagaimana jika satu lokasi belum pernah saya ukur?',
    keywords: ['belum pernah ukur', 'belum disurvei', 'lokasi belum'],
    intro: 'Lokasi yang belum diukur tidak boleh dianggap bagus atau jelek. Ciri ruangan hanya gambaran awal.',
    steps: [
      'Buka tab Survei, pilih lokasi itu, lalu jalankan pengukuran sampai ping, unduh, dan unggah terisi.',
      'Simpan, lalu tanyakan lagi nama lokasinya di sini.',
      'Baru setelah itu saya bisa menampilkan skor, rata-rata ping, dan catatanmu.',
    ],
    note: 'Deskripsi seperti “tenang” atau “terbuka” tidak menggantikan hasil monitor.',
  ),
  FaqEntry(
    id: 'langkah',
    categoryId: 'survei',
    kind: FaqKind.surveyGuide,
    question: 'Bagaimana langkah survei dari awal sampai tersimpan?',
    keywords: ['langkah survei', 'cara survei', 'dari awal'],
    intro: 'Satu survei yang rapi butuh empat langkah dan biasanya selesai dalam belasan detik.',
  ),
  FaqEntry(
    id: 'kapan',
    categoryId: 'survei',
    question: 'Kapan waktu yang tepat untuk survei?',
    keywords: ['waktu yang tepat', 'jam ramai', 'jam sepi', 'kapan mengukur'],
    intro: 'Ukur di jam yang mirip dengan jam kamu benar-benar Zoom. Angka jam sepi sering terlalu optimistis.',
    steps: [
      'Pagi, kira-kira 08.30–10.00, saat koridor masih lengang.',
      'Siang, kira-kira 11.30–13.30, saat kantin dan lobi paling ramai.',
      'Sore, kira-kira 16.00–18.00, saat sebagian kelas sudah selesai.',
      'Kalau rapatmu selalu siang, sampel siang lebih berharga daripada sampel pagi yang bagus.',
    ],
  ),
  FaqEntry(
    id: 'berapa_kali',
    categoryId: 'survei',
    question: 'Berapa kali saya perlu mengukur satu lokasi?',
    keywords: ['berapa kali', 'berapa sampel', 'sampel cukup'],
    intro: 'Sekali ukur cukup untuk keputusan hari ini. Untuk peringkat yang adil, ulang di jam berbeda.',
    steps: [
      'Cek dadakan: 1 kali, lalu lihat ping dan unggah.',
      'Membandingkan tempat: minimal 2–3 sampel per lokasi.',
      'Untuk laporan atau penelitian: beberapa sampel di jam ramai dan jam sepi, lalu lihat rata-rata beserta selisihnya.',
    ],
  ),
  FaqEntry(
    id: 'catatan',
    categoryId: 'survei',
    question: 'Untuk apa kolom catatan lokasi?',
    keywords: ['kolom catatan', 'catatan lokasi', 'tulis catatan'],
    intro: 'Angka tidak tahu ruangan itu bising atau tidak ada stopkontak. Catatan melengkapi skor.',
    steps: [
      'Tulis suasana singkat: ramai, sepi, dekat colokan, bising, atau panas.',
      'Catatan terbaru ikut tampil saat kamu menanyakan lokasi itu.',
      'Catatan tidak mengubah skor. Skor tetap dari ping, unduh, dan unggah.',
    ],
  ),
  FaqEntry(
    id: 'hapus',
    categoryId: 'survei',
    question: 'Bagaimana cara menghapus satu riwayat?',
    keywords: ['hapus riwayat', 'menghapus', 'tempat sampah'],
    intro: 'Hapus dipakai kalau sampelnya salah lokasi atau pengukurannya putus di tengah.',
    steps: [
      'Buka tab Riwayat.',
      'Cari kartu lokasi yang ingin dibuang.',
      'Ketuk ikon tempat sampah di kanan kartu.',
      'Peringkat rekomendasi ikut berubah karena rata-rata dihitung ulang dari sisa data.',
    ],
  ),
  FaqEntry(
    id: 'ssid',
    categoryId: 'kendala',
    kind: FaqKind.troubleshoot,
    question: 'Mengapa nama WiFi atau RSSI tidak muncul?',
    keywords: ['ssid tidak', 'rssi tidak', 'nama wifi tidak', 'tidak muncul'],
    intro: 'Mulai Android 10, nama WiFi dan RSSI disembunyikan sampai izin lokasi dan GPS aktif.',
  ),
  FaqEntry(
    id: 'gagal_ukur',
    categoryId: 'kendala',
    question: 'Mengapa pengukuran tertulis gagal atau tidak tersedia?',
    keywords: ['gagal ukur', 'tidak tersedia', 'pengukuran gagal', 'gagal / tidak'],
    intro: '“Gagal / tidak tersedia” berarti tahap itu tidak selesai. Sengaja tidak ditulis 0, karena nol akan merusak peringkat.',
    steps: [
      'Pastikan HP tersambung ke WiFi kampus, bukan hanya sinyal seluler.',
      'Tunggu sampai tiga tahap selesai: jeda, unduh, lalu unggah.',
      'Ulangi sekali. Layanan tes publik kadang menolak permintaan sesaat.',
      'Kalau tetap gagal, geser beberapa meter lebih dekat ke dalam gedung lalu ukur lagi.',
      'Sampel yang tersimpan dengan angka kosong tidak masuk peringkat.',
    ],
  ),
  FaqEntry(
    id: 'lama',
    categoryId: 'kendala',
    question: 'Mengapa pengukuran terasa lama?',
    keywords: ['terasa lama', 'pengukuran lama', 'speed test lama', 'masih mengukur'],
    intro: 'Pengukuran memang bertahap, bukan satu angka yang langsung muncul.',
    steps: [
      'Tahap pertama mengukur jeda koneksi.',
      'Tahap kedua mengambil sampel unduh.',
      'Tahap ketiga mengirim sampel unggah. Tahap ini yang paling sering lebih lama.',
      'Biarkan layar tetap di aplikasi sampai statusnya berubah menjadi selesai.',
    ],
  ),
  FaqEntry(
    id: 'peringkat_kosong',
    categoryId: 'kendala',
    question: 'Mengapa rekomendasi masih kosong padahal saya sudah survei?',
    keywords: ['rekomendasi kosong', 'peringkat kosong', 'tidak masuk peringkat', 'belum cukup data'],
    intro: 'Tab Rekomendasi hanya menghitung sampel yang ping, unduh, dan unggahnya terisi semua.',
    steps: [
      'Buka Riwayat dan lihat apakah ada metrik “Gagal / tidak tersedia”.',
      'Ulangi pengukuran di lokasi itu sampai ketiga angka muncul.',
      'Simpan lagi. Baris lama yang tidak lengkap tidak ikut dirata-rata.',
      'Ketuk perbarui di tab Rekomendasi jika daftar belum berubah.',
    ],
  ),
  FaqEntry(
    id: 'berubah',
    categoryId: 'kendala',
    question: 'Mengapa hasil WiFi berubah di tempat yang sama?',
    keywords: ['berubah-ubah', 'hasil berubah', 'tidak konsisten', 'beda terus'],
    intro: 'Itu wajar di WiFi kampus. Satu access point dipakai banyak orang, dan HP bisa berpindah titik akses.',
    steps: [
      'Jam makan dan pergantian kelas menaikkan ping meski kamu duduk di kursi yang sama.',
      'RSSI bisa turun hanya karena badan membelakangi jendela atau menjauh dua meter.',
      'Jangan mengunci penilaian dari satu sampel. Ulangi di jam yang sama besok, lalu bandingkan rata-ratanya.',
    ],
  ),
  FaqEntry(
    id: 'izin',
    categoryId: 'kendala',
    question: 'Izin lokasi ditolak, harus bagaimana?',
    keywords: ['izin lokasi ditolak', 'izin ditolak', 'lokasi ditolak'],
    intro: 'Tanpa izin lokasi, Android sering mengosongkan nama WiFi. Pengukuran kecepatan kadang tetap jalan, tetapi kamu tidak tahu sedang tersambung ke SSID yang mana.',
    steps: [
      'Buka Pengaturan HP, lalu aplikasi NetMonitor.',
      'Izinkan lokasi saat aplikasi digunakan.',
      'Nyalakan GPS dari panel cepat.',
      'Kembali ke tab Survei, baca ulang WiFi, lalu cek lagi di sini.',
    ],
  ),
  FaqEntry(
    id: 'putus',
    categoryId: 'kendala',
    question: 'Zoom tetap putus meski bar sinyal kelihatan penuh?',
    keywords: ['tetap putus', 'sinyal penuh', 'bar sinyal', 'masih lag', 'suara robot'],
    intro: 'Bar sinyal hanya bercerita tentang jarak ke access point. Zoom juga butuh jalur keluar yang tidak macet.',
    steps: [
      'Lihat ping. Di atas 100 ms, suara sering telat meski RSSI masih bagus.',
      'Lihat unggah. Di bawah 3 Mbps, kamera dan berbagi layar mudah pecah.',
      'Access point yang sama bisa dipadati puluhan HP. Pindah ke lantai atau gedung lain, lalu cek ulang.',
      'Kalau hanya menerima materi, matikan kamera dulu supaya jalur unggah lega.',
    ],
  ),
  FaqEntry(
    id: 'arti',
    categoryId: 'angka',
    question: 'Apa arti RSSI, ping, download, dan upload?',
    keywords: ['apa arti', 'arti rssi', 'arti ping', 'apa itu rssi', 'apa itu ping'],
    intro: 'Empat angka itu menjawab pertanyaan yang berbeda. Jangan menilai Zoom dari salah satunya saja.',
    steps: [
      'RSSI (dBm): seberapa kuat sinyal sampai ke HP. Makin dekat ke nol makin kuat. -67 ke atas nyaman, di bawah -80 lemah.',
      'Ping / jeda (ms): berapa lama data berangkat dan kembali. Makin kecil makin cepat reaksi Zoom.',
      'Download (Mbps): data yang masuk. Penting saat kamu menerima banyak video peserta.',
      'Upload (Mbps): data yang keluar. Penting saat kamera, mikrofon, atau berbagi layar kamu menyala.',
    ],
  ),
  FaqEntry(
    id: 'standar',
    categoryId: 'angka',
    kind: FaqKind.standards,
    question: 'Berapa standar kecepatan dan ping untuk Zoom?',
    keywords: ['standar zoom', 'ping ideal', 'kecepatan ideal'],
    intro: 'Ini ambang yang dipakai NetMonitor saat menilai siap tidaknya sebuah koneksi.',
  ),
  FaqEntry(
    id: 'upload_penting',
    categoryId: 'angka',
    question: 'Mengapa upload lebih menentukan saat kamera menyala?',
    keywords: ['upload lebih', 'unggah lebih', 'kamera menyala'],
    intro: 'Video orang lain yang kamu tonton memakai unduh. Wajah dan layar yang kamu kirim memakai unggah.',
    steps: [
      'Unduh 20 Mbps tetap terasa macet kalau unggah hanya 1 Mbps dan kamera menyala.',
      'Untuk menyimak saja, unggah kecil masih bisa ditoleransi.',
      'Untuk presentasi, kejar unggah minimal 3 Mbps, idealnya 5 Mbps atau lebih.',
    ],
  ),
  FaqEntry(
    id: 'skor',
    categoryId: 'angka',
    question: 'Bagaimana cara membaca skor rekomendasi?',
    keywords: ['membaca skor', 'arti skor', 'skor 100', 'heuristik'],
    intro: 'Skor 0–100 hanya membandingkan lokasi di dalam datamu. Bukan nilai resmi kualitas Zoom.',
    steps: [
      'Ping menyumbang 35%. Makin kecil jedanya, makin besar bagian ini.',
      'Unduh menyumbang 30%.',
      'Unggah menyumbang 35%, karena kamera kamu sensitif terhadap angka ini.',
      'Satu lokasi dibanding dengan lokasi lain yang juga sudah kamu ukur lengkap.',
      'Sampel yang ada angkanya kosong tidak masuk rata-rata.',
    ],
    note: 'Kumpulkan beberapa sampel per tempat sebelum menganggap peringkat itu stabil.',
  ),
  FaqEntry(
    id: 'tcp',
    categoryId: 'angka',
    question: 'Apa beda latency di aplikasi ini dengan ping biasa?',
    keywords: ['tcp', 'bukan ping', 'ping biasa', 'icmp'],
    intro: 'Angka jeda di NetMonitor adalah waktu membuka sambungan TCP ke 1.1.1.1 port 443, bukan ping ICMP.',
    steps: [
      'ICMP sering diblokir jaringan kampus, jadi hasilnya bisa kosong meski internet hidup.',
      'TCP 443 lebih dekat dengan cara aplikasi sungguhan membuka koneksi.',
      'Pakai angkanya untuk membandingkan lokasi di aplikasi yang sama, jangan dibanding mentah dengan aplikasi ping lain.',
    ],
  ),
  FaqEntry(
    id: 'daftar_lokasi',
    categoryId: 'app',
    question: 'Apa saja 15 lokasi yang bisa saya survei?',
    keywords: ['15 lokasi', 'daftar lokasi', 'lokasi apa saja', 'lokasi kampus'],
    intro: 'Lokasinya sudah dikunci supaya perbandingan antar mahasiswa memakai nama tempat yang sama.',
    steps: [
      'Dalam gedung: Perpustakaan, Esa Corner, Gedung Teknik, Gedung C, Gedung E, Lobby Gedung A, Lantai 8 Gedung A, dan Ballroom.',
      'Area kampus lain: Kantin, Belakang masjid, Lapangan, Danau jauh, Parkiran depan, Parkiran sebelah klinik, dan Pintu belakang Universitas Esa Unggul.',
      'Ketuk tombol 15 Lokasi di bawah chat untuk membuka satu tempat beserta catatan surveimu.',
      'Lokasi di luar daftar ini tidak bisa disimpan, supaya peringkatnya tidak pecah menjadi nama yang berbeda-beda.',
    ],
  ),
  FaqEntry(
    id: 'sebelum_zoom',
    categoryId: 'zoom',
    question: 'Apa yang sebaiknya saya lakukan 5 menit sebelum Zoom?',
    keywords: ['sebelum zoom', '5 menit', 'mau zoom', 'sebelum rapat', 'sebelum kuliah'],
    intro: 'Lima menit itu cukup untuk memutuskan tetap di tempat atau pindah, sebelum dosen atau rekan tim sudah masuk ruang.',
    steps: [
      'Duduk di tempat yang akan kamu pakai, jangan mengukur dari lorong lalu pindah ke dalam ruangan.',
      'Tanyakan “Apakah WiFi saya sekarang cukup untuk Zoom?” supaya jeda koneksi dicek ulang.',
      'Kalau unggah di bawah 3 Mbps, matikan kamera dari awal. Jangan menunggu suara sudah pecah.',
      'Kalau hasilnya lemah, buka rekomendasi dan pindah ke lokasi dengan skor lebih tinggi sebelum rapat dimulai.',
      'Pakai headset. Angka sinyal tidak memperbaiki ruangan yang bising.',
    ],
  ),
  FaqEntry(
    id: 'wifi_kampus',
    categoryId: 'survei',
    question: 'Apakah saya harus tersambung ke WiFi kampus?',
    keywords: ['wifi kampus', 'paket data', 'hotspot', 'bukan wifi', 'seluler'],
    intro: 'Ya, kalau yang ingin kamu nilai adalah tempat di kampus. Pengukuran mengikuti jaringan yang sedang tersambung di HP.',
    steps: [
      'Matikan data seluler sebentar, atau pastikan ikon WiFi yang aktif.',
      'Sambungkan ke WiFi kampus sebelum menekan mulai pengukuran.',
      'Hotspot dari HP lain mengukur jalur hotspot itu, bukan access point di ruangan.',
      'Nama WiFi yang tersimpan di riwayat membantu kamu mengingat jaringan mana yang tadi diukur.',
    ],
  ),
  FaqEntry(
    id: 'simpan_dini',
    categoryId: 'survei',
    question: 'Apa yang terjadi jika saya simpan sebelum pengukuran selesai?',
    keywords: ['simpan sebelum', 'belum selesai', 'simpan dulu', 'masih mengukur'],
    intro: 'Sampel tetap tersimpan, tetapi angka yang belum selesai ditulis kosong. Baris itu tidak ikut peringkat.',
    steps: [
      'Tunggu status berubah menjadi selesai sebelum menekan simpan.',
      'Ping, unduh, dan unggah harus terisi ketiganya supaya lokasi masuk rekomendasi.',
      'Kalau sudah terlanjur menyimpan baris kosong, hapus dari tab Riwayat lalu ukur ulang.',
    ],
  ),
  FaqEntry(
    id: 'bandingkan',
    categoryId: 'tempat',
    question: 'Bagaimana cara membandingkan dua lokasi?',
    keywords: ['membandingkan', 'bandingkan dua', 'dua lokasi', 'mana yang lebih'],
    intro: 'Bandingkan dari sampel yang lengkap, di jam yang mirip dengan jam Zoom kamu. Satu angka bagus di pagi hari tidak adil dibanding angka siang.',
    steps: [
      'Ukur lokasi pertama sampai ping, unduh, dan unggah terisi, lalu simpan.',
      'Pindah ke lokasi kedua dan ulangi langkah yang sama.',
      'Buka tab Rekomendasi, atau tanyakan tempat terbaik di sini. Urutannya memakai rata-rata skor.',
      'Ketuk nama lokasinya untuk melihat ping, unggah, dan catatan suasana berdampingan dengan skor.',
    ],
    note: 'Kalau salah satu lokasi belum punya sampel lengkap, saya tidak akan menaruhnya di atas lokasi yang sudah terukur.',
  ),
  FaqEntry(
    id: 'baca_riwayat',
    categoryId: 'app',
    question: 'Bagaimana cara membaca satu kartu riwayat?',
    keywords: ['kartu riwayat', 'membaca riwayat', 'arti riwayat', 'baris riwayat'],
    intro: 'Satu kartu adalah satu kali kamu menekan simpan. Isinya kondisi tempat itu pada jam tersebut, bukan rata-rata.',
    steps: [
      'Baris judul adalah nama lokasi yang kamu pilih di tab Survei.',
      'Waktu di bawahnya adalah saat sampel disimpan.',
      'RSSI, ping, unduh, dan unggah adalah angka pengukuran itu. “Gagal / tidak tersedia” berarti tahap itu tidak selesai.',
      'Untuk rata-rata sebuah tempat, buka Rekomendasi atau tanyakan nama lokasinya di sini.',
    ],
  ),
  FaqEntry(
    id: 'ganti_wifi',
    categoryId: 'kendala',
    question: 'Bagaimana jika WiFi berganti di tengah pengukuran?',
    keywords: ['wifi berganti', 'ganti wifi', 'pindah wifi', 'ssid berubah'],
    intro: 'Pengukuran yang sedang jalan mengikuti koneksi yang putus atau berpindah. Hasilnya sering tidak utuh, jadi jangan dipakai untuk peringkat.',
    steps: [
      'Biarkan pengukuran selesai, lalu lihat apakah ada angka yang gagal.',
      'Sambungkan kembali ke WiFi kampus yang ingin kamu nilai.',
      'Baca ulang informasi WiFi sampai nama jaringannya benar.',
      'Ukur sekali lagi dan simpan yang lengkap. Hapus sampel yang terpotong dari tab Riwayat.',
    ],
  ),
  FaqEntry(
    id: 'kuota',
    categoryId: 'app',
    question: 'Apakah pengukuran menghabiskan banyak kuota?',
    keywords: ['kuota', 'boros', 'berapa mb', 'data seluler'],
    intro: 'Sekali pengukuran mengirim sampel kecil, bukan mengunduh film. Yang perlu dijaga adalah kamu mengukur WiFi, bukan paket data.',
    steps: [
      'Jeda koneksi hanya membuka sambungan singkat.',
      'Tes unduh dan unggah mengambil sampel beberapa detik, lalu berhenti.',
      'Cek di chat lebih ringan karena tidak menjalankan tes unduh dan unggah.',
      'Ulangi pengukuran saat kamu memang sedang membandingkan tempat, bukan setiap beberapa menit di jaringan yang sama.',
    ],
  ),
  FaqEntry(
    id: 'ip_lokal',
    categoryId: 'angka',
    question: 'Untuk apa IP lokal dicatat?',
    keywords: ['ip lokal', 'alamat ip', 'untuk apa ip'],
    intro: 'IP lokal menandai perangkat di jaringan yang sedang kamu pakai. Angka ini tidak menentukan lancar atau tidaknya Zoom.',
    steps: [
      'IP membantu membedakan “tersambung ke WiFi” dan “hanya melihat nama jaringan”.',
      'Alamat ini bisa berubah setiap kali kamu menyambung ulang.',
      'Jangan membagikan tangkapan riwayat yang masih menampilkan IP dan nama WiFi.',
    ],
  ),
  FaqEntry(
    id: 'skor_tetap_lag',
    categoryId: 'angka',
    question: 'Skor lokasi tinggi, tetapi Zoom saya tetap tersendat. Mengapa?',
    keywords: ['skor tinggi', 'tetap tersendat', 'skor bagus', 'masih putus'],
    intro: 'Skor adalah rata-rata sampel yang sudah kamu simpan. Zoom yang sedang berjalan mengikuti kondisi menit ini.',
    steps: [
      'Sampel pagi yang bagus bisa menaikkan rata-rata, sementara jam makan siang sedang macet.',
      'Cek sinyal sekarang. Kalau ping menit ini di atas 110 ms, jangan berpegang pada skor kemarin.',
      'Lihat unggah, bukan hanya skor. Kamera macet kalau unggah jatuh meski unduh masih besar.',
      'Tambah sampel di jam yang sama dengan jadwal Zoom kamu, supaya rata-ratanya tidak terlalu optimistis.',
    ],
  ),
  FaqEntry(
    id: 'kapan_rekom',
    categoryId: 'app',
    question: 'Kapan saya membuka tab Rekomendasi, dan kapan cukup bertanya di sini?',
    keywords: ['kapan rekomendasi', 'tab rekomendasi', 'cukup bertanya', 'beda rekomendasi'],
    intro: 'Keduanya membaca data yang sama. Bedanya, tab Rekomendasi menampilkan seluruh peringkat, sedangkan chat membantu kamu memutuskan langkah berikutnya.',
    steps: [
      'Buka tab Rekomendasi saat kamu ingin melihat urutan lengkap semua lokasi yang sudah diukur.',
      'Tanya di sini saat kamu sedang duduk dan perlu tahu: tetap, pindah, atau matikan kamera.',
      'Chat juga menjelaskan kendala, langkah survei, dan arti angka. Tab Rekomendasi tidak menjelaskan itu.',
      'Kalau peringkat di chat dan di tab terasa beda, ketuk perbarui di tab Rekomendasi. Keduanya memakai sampel lengkap yang tersimpan.',
    ],
  ),
  FaqEntry(
    id: 'tidak_ke_dosen',
    categoryId: 'app',
    question: 'Apakah hasil survei saya terkirim ke dosen atau ke server?',
    keywords: ['terkirim', 'ke dosen', 'ke server', 'dibagikan', 'privasi data'],
    intro: 'Tidak. Sampel tetap di HP kamu. Tidak ada akun, dan tidak ada unggahan riwayat ke server NetMonitor.',
    steps: [
      'Menyimpan survei hanya menulis database lokal di dalam aplikasi.',
      'Dosen atau teman tidak melihat datamu kecuali kamu memperlihatkan layarnya.',
      'Nama WiFi dan IP lokal tetap info jaringan pribadimu. Tutup layar riwayat sebelum memfoto.',
      'Menghapus aplikasi menghapus riwayat itu dari perangkat.',
    ],
  ),
];

FaqEntry? faqById(String id) {
  for (final item in faqCatalog) {
    if (item.id == id) return item;
  }
  return null;
}

FaqEntry? matchExactFaq(String raw) {
  final normalized = raw.trim().toLowerCase();
  for (final item in faqCatalog) {
    if (item.question.toLowerCase() == normalized) return item;
  }
  return null;
}

FaqCategory? categoryByTitle(String raw) {
  final normalized = raw.trim().toLowerCase();
  for (final category in faqCategories) {
    if (category.title.toLowerCase() == normalized) return category;
  }
  return null;
}

FaqEntry? matchFaqKeyword(String normalizedQuery) {
  FaqEntry? best;
  var bestLength = 0;
  for (final item in faqCatalog) {
    if (item.kind != FaqKind.locked) continue;
    for (final keyword in item.keywords) {
      if (normalizedQuery.contains(keyword) && keyword.length > bestLength) {
        best = item;
        bestLength = keyword.length;
      }
    }
  }
  return best;
}

List<FaqEntry> faqsInCategory(String categoryId) {
  return faqCatalog.where((item) => item.categoryId == categoryId).toList();
}
