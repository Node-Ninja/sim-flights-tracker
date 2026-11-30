// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get tabHome => 'Beranda';

  @override
  String get tabControl => 'Kontrol';

  @override
  String get tabFlights => 'Penerbangan';

  @override
  String get tabMap => 'Peta';

  @override
  String get tabMenu => 'Menu';

  @override
  String get back => 'Kembali';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get viewMore => 'Lihat semua';

  @override
  String get loading => 'Memuat…';

  @override
  String get remove => 'Hapus';

  @override
  String get done => 'Selesai';

  @override
  String get details => 'Detail';

  @override
  String get appNameCaps => 'SIM FLIGHTS TRACKER';

  @override
  String get agoJustNow => 'baru saja';

  @override
  String agoSeconds(Object seconds) {
    return '$seconds dtk lalu';
  }

  @override
  String agoMinutes(Object minutes) {
    return '$minutes mnt lalu';
  }

  @override
  String durationHoursMinutes(Object hours, Object minutes) {
    return '$hours j $minutes m';
  }

  @override
  String durationMinutes(Object minutes) {
    return '$minutes m';
  }

  @override
  String leadMinutes(Object minutes) {
    return '$minutes menit';
  }

  @override
  String leadHours(Object hours) {
    return '$hours jam';
  }

  @override
  String eyebrowOnline(Object count, Object network) {
    return '$network · $count ONLINE';
  }

  @override
  String eyebrowAirborne(Object count, Object network) {
    return '$network · $count MENGUDARA';
  }

  @override
  String eyebrowUpdated(Object ago, Object network) {
    return '$network · DIPERBARUI $ago';
  }

  @override
  String liveNetwork(Object network) {
    return 'LANGSUNG · $network';
  }

  @override
  String connectingNetwork(Object network) {
    return 'MENYAMBUNG · $network';
  }

  @override
  String lastUpdate(Object ago) {
    return 'TERAKHIR $ago';
  }

  @override
  String get pilotsInTheAir => 'pilot\ndi udara';

  @override
  String get controllersLower => 'pengendali';

  @override
  String get observersLower => 'pengamat';

  @override
  String get sectionEvents => 'Acara';

  @override
  String get sectionFlights => 'Penerbangan';

  @override
  String get noFlightsOnline => 'Tidak ada penerbangan online saat ini.';

  @override
  String get controlTitle => 'Kontrol';

  @override
  String get searchAtcHint => 'Cari kode area atau ICAO bandara';

  @override
  String get noControllersOnline => 'Tidak ada pengendali online.';

  @override
  String noPositionsMatch(Object query) {
    return 'Tidak ada posisi yang cocok dengan “$query”.';
  }

  @override
  String get noFurtherDetails => 'Tidak ada detail lain untuk posisi ini.';

  @override
  String get controllerLabel => 'Pengendali';

  @override
  String get onlineSince => 'Online sejak';

  @override
  String get controllerInfo => 'Info pengendali';

  @override
  String get facilityDelivery => 'Delivery';

  @override
  String get facilityGround => 'Ground';

  @override
  String get facilityTower => 'Tower';

  @override
  String get facilityApproach => 'Approach';

  @override
  String get facilityDeparture => 'Departure';

  @override
  String get facilityCenter => 'Center';

  @override
  String get facilityService => 'Layanan penerbangan';

  @override
  String get facilityObserver => 'Pengamat';

  @override
  String get facilityOther => 'Lainnya';

  @override
  String get phaseBoarding => 'Boarding';

  @override
  String get phaseCircuits => 'Sirkuit';

  @override
  String get phaseDeparting => 'Berangkat';

  @override
  String get phaseEnRoute => 'Dalam perjalanan';

  @override
  String get phaseArriving => 'Segera tiba';

  @override
  String get phaseArrived => 'Tiba';

  @override
  String get phaseUnknown => 'Tidak diketahui';

  @override
  String get flightsTitle => 'Penerbangan';

  @override
  String get searchFlightHint => 'Cari dengan nomor penerbangan';

  @override
  String noFlightsMatch(Object query) {
    return 'Tidak ada penerbangan yang cocok dengan “$query”.';
  }

  @override
  String get noFlightPlan => 'Tanpa rencana penerbangan';

  @override
  String get statAlt => 'ALT';

  @override
  String get statGs => 'GS';

  @override
  String get statHdg => 'HDG';

  @override
  String flightGone(Object callsign) {
    return '$callsign tidak lagi terhubung ke jaringan.';
  }

  @override
  String get crewCaptain => 'KAPT';

  @override
  String get crewCompany => 'MASK';

  @override
  String get crewAircraft => 'PSWT';

  @override
  String get unknownPilot => 'Pilot tidak diketahui';

  @override
  String get pilotInCommand => 'Pilot in command';

  @override
  String get unknownAircraft => 'Pesawat tidak diketahui';

  @override
  String enginesCount(Object count) {
    return '$count mesin';
  }

  @override
  String get flightPlanCaps => 'RENCANA PENERBANGAN';

  @override
  String get noFlightPlanFiled => 'Belum ada rencana penerbangan.';

  @override
  String get altitude => 'Ketinggian';

  @override
  String get speed => 'Kecepatan';

  @override
  String get groundSpeedShort => 'Kec. darat';

  @override
  String get heading => 'Arah';

  @override
  String get squawk => 'Squawk';

  @override
  String get eta => 'ETA';

  @override
  String get timeToDestinationCaps => 'WAKTU KE TUJUAN';

  @override
  String get nmTravelled => 'nm ditempuh';

  @override
  String get nmToGo => 'nm tersisa';

  @override
  String totalDistance(Object distance) {
    return 'Total jarak $distance nm';
  }

  @override
  String get filedAltitude => 'Ketinggian rencana';

  @override
  String get alternate => 'Alternatif';

  @override
  String get aircraft => 'Pesawat';

  @override
  String get noRouteFiled => 'Tidak ada rute.';

  @override
  String noFlightMatchingOnline(Object query) {
    return 'Tidak ada penerbangan “$query” yang online.';
  }

  @override
  String get airportsEyebrow => 'METAR · LANDASAN · ATC';

  @override
  String get airportsTitle => 'Bandara';

  @override
  String get searchAirportHint => 'Cari nama bandara atau ICAO';

  @override
  String get typeThreeLetters => 'Ketik minimal 3 huruf lalu tekan cari.';

  @override
  String noAirportsMatch(Object query) {
    return 'Tidak ada bandara yang cocok dengan “$query”.';
  }

  @override
  String noAirportFound(Object icao) {
    return 'Bandara $icao tidak ditemukan.';
  }

  @override
  String elevationFt(Object feet) {
    return 'Elevasi $feet ft';
  }

  @override
  String get metar => 'METAR';

  @override
  String get noMetar => 'Tidak ada METAR untuk bandara ini.';

  @override
  String get metarFailed => 'Gagal memuat METAR.';

  @override
  String get runways => 'Landasan';

  @override
  String get onlineControllers => 'Pengendali online';

  @override
  String get noAtcHere => 'Tidak ada ATC online di sini saat ini.';

  @override
  String get atis => 'ATIS';

  @override
  String get frequenciesNavaids => 'Frekuensi · Navaid';

  @override
  String get eventsTitle => 'Acara';

  @override
  String noEventsOn(Object date) {
    return 'Tidak ada acara pada $date.';
  }

  @override
  String eventFinished(Object range) {
    return '$range · selesai';
  }

  @override
  String get previousWeek => 'Minggu sebelumnya';

  @override
  String get nextWeek => 'Minggu berikutnya';

  @override
  String get inProgressCaps => 'BERLANGSUNG';

  @override
  String get noEventDetails => 'Belum ada detail untuk acara ini.';

  @override
  String get airportsCaption => 'Bandara';

  @override
  String get routesCaption => 'Rute';

  @override
  String get reminderChannelName => 'Pengingat acara';

  @override
  String get reminderChannelDescription =>
      'Pengingat acara VATSIM dan IVAO yang Anda ikuti';

  @override
  String reminderBody(Object lead, Object time) {
    return 'Mulai dalam $lead · $time';
  }

  @override
  String reminderSetFor(Object event) {
    return 'Pengingat untuk $event sudah diatur';
  }

  @override
  String setReminderFor(Object event) {
    return 'Atur pengingat untuk $event';
  }

  @override
  String get remindMe => 'Ingatkan saya';

  @override
  String reminderBeforeStart(Object lead) {
    return 'Pengingat $lead sebelum mulai';
  }

  @override
  String reminderConfirm(Object event, Object lead) {
    return 'Saya akan mengingatkan $lead sebelum $event.';
  }

  @override
  String get notificationsOffReminders =>
      'Notifikasi Sim Flights Tracker dimatikan. Izinkan di pengaturan ponsel untuk menerima pengingat.';

  @override
  String get remindMeCaps => 'INGATKAN SAYA';

  @override
  String get reminderCaps => 'PENGINGAT';

  @override
  String get eventStartsCaps => 'MULAI';

  @override
  String reminderTooSoon(Object lead) {
    return 'Acara ini dimulai kurang dari $lead lagi, terlalu cepat untuk pengingat.';
  }

  @override
  String get beforeEventStarts => 'sebelum acara dimulai';

  @override
  String get setReminder => 'Atur pengingat';

  @override
  String get updateReminder => 'Perbarui pengingat';

  @override
  String get removeReminder => 'Hapus pengingat';

  @override
  String get unitMinCaps => 'MENIT';

  @override
  String get unitHourCaps => 'JAM';

  @override
  String get unitHoursCaps => 'JAM';

  @override
  String leadBefore(Object lead) {
    return '$lead sebelumnya';
  }

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuProfile => 'Profil VATSIM';

  @override
  String get menuProfileSub => 'Profil dan penerbangan Anda';

  @override
  String get menuStats => 'Statistik Jaringan';

  @override
  String get menuStatsSub => 'Maskapai, bandara dan pesawat teratas saat ini';

  @override
  String get menuAirports => 'Cari Bandara';

  @override
  String get menuAirportsSub => 'METAR, landasan, dan ATC online';

  @override
  String get menuAlerts => 'Notifikasi';

  @override
  String get menuAlertsSub => 'Peringatan saat ATC online';

  @override
  String get menuEvents => 'Acara';

  @override
  String get menuEventsSub => 'Yang sedang berlangsung di jaringan';

  @override
  String get menuSettings => 'Pengaturan';

  @override
  String get menuSettingsSub => 'Jaringan, waktu, tampilan, dan bahasa';

  @override
  String get menuFeature => 'Minta fitur';

  @override
  String get menuFeatureSub => 'Beri tahu saya apa yang dibuat berikutnya';

  @override
  String get menuAbout => 'Tentang';

  @override
  String menuAboutSub(Object network) {
    return 'Sim Flights Tracker untuk $network';
  }

  @override
  String get enjoyingSft => 'Suka SFT? ';

  @override
  String get buyMeCoffee => 'Traktir saya kopi';

  @override
  String get preferencesCaps => 'PREFERENSI';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get networkCaption => 'Jaringan';

  @override
  String get networkNoteVatsim =>
      'Penerbangan, pengendali, acara, peringatan, dan peta mengikuti jaringan ini.';

  @override
  String get networkNoteIvao =>
      'Penerbangan, pengendali, acara, peringatan, dan peta mengikuti jaringan ini. Masuk VATSIM dan stasiun suara disembunyikan di IVAO.';

  @override
  String get timesCaption => 'Waktu';

  @override
  String get zuluUtc => 'Zulu (UTC)';

  @override
  String get localTime => 'Lokal';

  @override
  String nowTime(Object time) {
    return 'Sekarang: $time';
  }

  @override
  String get appearanceCaption => 'Tampilan';

  @override
  String get themeSystem => 'Setelan ponsel';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get languageCaption => 'Bahasa';

  @override
  String get languageSystem => 'Bahasa ponsel';

  @override
  String get vatsimAccount => 'Akun VATSIM';

  @override
  String get notSignedIn => 'Belum masuk';

  @override
  String get signIn => 'Masuk';

  @override
  String cidValue(Object cid) {
    return 'CID $cid';
  }

  @override
  String get alertsCaption => 'Peringatan';

  @override
  String get atcAlerts => 'Peringatan ATC';

  @override
  String get manage => 'Kelola';

  @override
  String get feedbackCaps => 'MASUKAN';

  @override
  String get requestFeatureTitle => 'Minta fitur';

  @override
  String get requestFeatureIntro =>
      'Punya ide fitur baru atau peningkatan aplikasi? Beri tahu saya!';

  @override
  String get emailOptional => 'Alamat email (opsional)';

  @override
  String get emailInvalid => 'Itu tidak terlihat seperti alamat email.';

  @override
  String get featureTitleHint => 'Judul fitur';

  @override
  String get featureTitleRequired => 'Beri ide Anda judul singkat.';

  @override
  String get featureDescriptionHint =>
      'Jelaskan fitur yang ingin Anda lihat di aplikasi';

  @override
  String get featureDescriptionShort =>
      'Ceritakan sedikit lagi (minimal 10 karakter).';

  @override
  String get contactConsent =>
      'Saya setuju dihubungi pengembang tentang permintaan ini.';

  @override
  String get sending => 'Mengirim…';

  @override
  String get submit => 'Kirim';

  @override
  String get requestSent => 'Terima kasih! Permintaan Anda telah dikirim.';

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get aboutBody1 =>
      'Sim Flights Tracker melacak pesawat yang aktif di jaringan VATSIM dan IVAO menggunakan data publik dari keduanya. Ini proyek pribadi Node-Ninja, gratis, dan tidak didukung oleh VATSIM atau IVAO.';

  @override
  String get aboutBody2 =>
      'Semua nama, logo, dan merek dagang pihak ketiga, termasuk merek maskapai, adalah milik pemiliknya. Semuanya hanya untuk informasi dan tidak menyiratkan afiliasi, sponsor, atau dukungan dari pemiliknya. Aplikasi ini tidak berafiliasi dengan, disponsori, atau didukung oleh maskapai atau jaringan simulasi penerbangan mana pun.';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String versionBuild(Object build, Object version) {
    return 'Versi $version · build $build';
  }

  @override
  String couldntOpen(Object url) {
    return 'Tidak dapat membuka $url';
  }

  @override
  String get tipJarCaps => 'TIP JAR';

  @override
  String get supportTitle => 'Dukung aplikasi';

  @override
  String get thankYouCaptain => 'Terima kasih, Kapten';

  @override
  String get supportThanksBody =>
      'Dukungan Anda menjaga server tetap berjalan dan fitur baru terus hadir. Itu sangat berarti.';

  @override
  String get supportIntro =>
      'Suka Sim Flights Tracker? Kontribusi kecil membantu agar tetap gratis dan terus berkembang. Rating di toko juga membantu.';

  @override
  String get noSupportOptions => 'Tidak ada opsi dukungan saat ini.';

  @override
  String get storeUnavailable => 'Toko tidak tersedia di perangkat ini.';

  @override
  String get storeTimeout =>
      'Tidak dapat terhubung ke Google Play. Pastikan Play Store terpasang dan Anda sudah masuk.';

  @override
  String get paymentFailed => 'Pembayaran gagal. Silakan coba lagi nanti.';

  @override
  String get paymentsByGoogle =>
      'Pembayaran ditangani Google Play. Untuk pengembalian dana, lihat kebijakan Google Play.';

  @override
  String get refundPolicy => 'Kebijakan pengembalian dana Google Play';

  @override
  String get vatsimProfileCaps => 'PROFIL VATSIM';

  @override
  String get signInWithVatsim => 'Masuk dengan VATSIM';

  @override
  String get profileSignInIntro =>
      'Lihat jam, riwayat penerbangan, dan riwayat kontrol Anda.';

  @override
  String get starting => 'Memulai…';

  @override
  String get pilotRating => 'Pilot';

  @override
  String get controllerRating => 'Pengendali';

  @override
  String get flightHistory => 'Riwayat penerbangan';

  @override
  String get controlHistory => 'Riwayat kontrol';

  @override
  String get nothingYet => 'Belum ada apa-apa.';

  @override
  String get signOutVatsim => 'Keluar dari VATSIM';

  @override
  String get pilotHours => 'Jam pilot';

  @override
  String get atcHours => 'Jam ATC';

  @override
  String get supHours => 'Jam SUP';

  @override
  String get onlineNow => 'Online';

  @override
  String get signInCancelled => 'Masuk VATSIM dibatalkan atau gagal.';

  @override
  String get signInStartFailed =>
      'Tidak dapat memulai masuk VATSIM. Silakan coba lagi nanti.';

  @override
  String get statsTitle => 'Statistik jaringan';

  @override
  String get pilots => 'Pilot';

  @override
  String get controllers => 'Pengendali';

  @override
  String get observers => 'Pengamat';

  @override
  String get atcOnlineCaps => 'ATC ONLINE';

  @override
  String get topAirlinesCaps => 'MASKAPAI TERATAS';

  @override
  String mostFromTo(Object from, Object to) {
    return 'Terbanyak dari $from · terbanyak ke $to';
  }

  @override
  String get busiestAirportsCaps => 'BANDARA TERSIBUK';

  @override
  String get mostUsedAircraftCaps => 'PESAWAT PALING BANYAK DIGUNAKAN';

  @override
  String aircraftShareNote(Object total) {
    return 'Persentase dari $total penerbangan dengan tipe pesawat di rencana terbang';
  }

  @override
  String depArr(Object arr, Object dep) {
    return '$dep brgkt · $arr tiba';
  }

  @override
  String get departures => 'Keberangkatan';

  @override
  String get arrivals => 'Kedatangan';

  @override
  String get pushNotificationsCaps => 'NOTIFIKASI PUSH';

  @override
  String alertsIntro(Object max) {
    return 'Dapatkan notifikasi saat pengendali online di bandara atau area yang Anda ikuti. Hingga $max peringatan.';
  }

  @override
  String get turnOnAlerts => 'Aktifkan peringatan';

  @override
  String get noAlertsYet =>
      'Belum ada peringatan. Tambahkan untuk bandara asal atau area favorit Anda.';

  @override
  String get addAtcAlert => 'Tambah peringatan ATC';

  @override
  String get removeAlert => 'Hapus peringatan';

  @override
  String get pickArea => 'Pilih area dari daftar.';

  @override
  String get invalidAirport =>
      'Masukkan kode ICAO bandara yang valid, mis. EGLL.';

  @override
  String get newAtcAlert => 'Peringatan ATC baru';

  @override
  String get airportTab => 'Bandara';

  @override
  String get areaTab => 'Area (CTR)';

  @override
  String get airportIcaoHint => 'ICAO bandara, mis. EGLL';

  @override
  String get alertCodeNote =>
      'Gunakan kode yang dipakai pengendali di callsign mereka (beberapa bandara AS memakai kode FAA, mis. JFK_TWR).';

  @override
  String get searchAreaHint => 'Cari area, mis. London atau EGTT';

  @override
  String get creating => 'Membuat…';

  @override
  String get createAlert => 'Buat peringatan';

  @override
  String get notificationsOffAlerts =>
      'Notifikasi Sim Flights Tracker dimatikan. Izinkan di pengaturan ponsel untuk menerima peringatan ATC.';

  @override
  String get pushTokenFailed =>
      'Gagal mendapatkan token push dari Firebase. Silakan coba lagi.';

  @override
  String get registerFailed =>
      'Gagal mendaftarkan perangkat ini untuk peringatan. Silakan coba lagi nanti.';

  @override
  String get turnOnAlertsFirst => 'Aktifkan peringatan terlebih dahulu.';

  @override
  String maxAlertsReached(Object max) {
    return 'Anda bisa memiliki hingga $max peringatan. Hapus satu untuk menambah yang lain.';
  }

  @override
  String alertExists(Object callsign) {
    return 'Anda sudah punya peringatan untuk $callsign.';
  }

  @override
  String get airlineDetailsCaps => 'MASKAPAI';

  @override
  String get callsignLabel => 'Callsign';

  @override
  String get countryLabel => 'Negara';

  @override
  String get icaoLabel => 'ICAO';

  @override
  String get iataLabel => 'IATA';

  @override
  String get virtualAirline => 'Maskapai virtual';

  @override
  String get noAirlineDetails =>
      'Tidak ada detail maskapai untuk penerbangan ini.';

  @override
  String observedAt(Object time) {
    return 'Diamati $time';
  }

  @override
  String get navaids => 'Navaid';

  @override
  String get atisInformation => 'Informasi';

  @override
  String get errorOffline =>
      'Tidak dapat terhubung ke server. Periksa koneksi Anda.';

  @override
  String get errorTimeout => 'Server terlalu lama merespons.';

  @override
  String get errorRefused =>
      'Server menolak permintaan ini (verifikasi aplikasi gagal).';

  @override
  String errorServer(Object code) {
    return 'Kesalahan server ($code).';
  }

  @override
  String get errorGeneric => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get errorAlertsRefused => 'Server notifikasi menolak permintaan.';

  @override
  String get loaderText => 'Memuat Informasi';

  @override
  String get tipTitle => 'Ketuk untuk menjelajah';

  @override
  String get tipFlightDetails =>
      'Ketuk nomor penerbangan untuk info maskapai, atau bandara untuk cuaca, landasan pacu, dan ATC yang online.';

  @override
  String get tipAirline => 'Maskapai';

  @override
  String get tipDeparture => 'Bandara asal';

  @override
  String get tipArrival => 'Bandara tujuan';

  @override
  String get gotIt => 'Mengerti';

  @override
  String get showTips => 'Tampilkan tips';

  @override
  String get showTipsSub => 'Petunjuk saat pertama kali membuka layar';

  @override
  String get errTitleOffline => 'Anda sedang offline';

  @override
  String get errTitleTimeout => 'Server terlalu lama merespons';

  @override
  String get errTitleServer => 'Ada masalah di pihak kami';

  @override
  String get errTitleGeneric => 'Gagal memuat';

  @override
  String flightGoneTitle(Object callsign) {
    return '$callsign telah meninggalkan jaringan';
  }

  @override
  String get flightGoneMessage =>
      'Pilot terputus atau penerbangan telah selesai, jadi data langsungnya tidak tersedia lagi.';

  @override
  String get backToFlights => 'Kembali ke penerbangan';

  @override
  String get viewDetails => 'Lihat detail';

  @override
  String get cruiseSpeed => 'Kecepatan jelajah';

  @override
  String get remarksCaps => 'Catatan';

  @override
  String get duration => 'Durasi';

  @override
  String get aircraftTracked => 'Pesawat dipantau';

  @override
  String get aircraftSeen => 'Pesawat terlihat';

  @override
  String get squawksAssigned => 'Squawk diberikan';

  @override
  String get noticeEyebrow => 'NOTAM · PEMBERITAHUAN';

  @override
  String get serviceNotice => 'PEMBERITAHUAN LAYANAN';

  @override
  String get dismissNotice => 'Tutup pemberitahuan';

  @override
  String get expandNotice => 'Tampilkan pemberitahuan lengkap';

  @override
  String get collapseNotice => 'Ciutkan pemberitahuan';

  @override
  String get offlineMessage =>
      'Periksa Wi-Fi atau data seluler Anda. Aplikasi akan lanjut sendiri begitu Anda kembali online.';

  @override
  String get waitingForConnection => 'Menunggu koneksi…';

  @override
  String get noMatchesTitle => 'Tidak ada hasil';

  @override
  String get backToTheSkies => 'Kembali ke langit';

  @override
  String get boardingPassCaps => 'BOARDING PASS';

  @override
  String get firstClassCaps => 'KELAS SATU';

  @override
  String get passFrom => 'DARI';

  @override
  String get passTo => 'KE';

  @override
  String get passFlight => 'Penerbangan';

  @override
  String get passDate => 'Tanggal';

  @override
  String get passSeat => 'Kursi';

  @override
  String get passGate => 'Gerbang';

  @override
  String get passCoffee => 'Kopi untuk kru';

  @override
  String get yourFlightCaps => 'PENERBANGAN ANDA';

  @override
  String get yourFlight => 'Penerbangan Anda';

  @override
  String get allFlightsCaps => 'SEMUA PENERBANGAN';

  @override
  String get youTag => 'ANDA';

  @override
  String get you => 'Anda';

  @override
  String connectedAs(Object cid) {
    return 'Terhubung sebagai $cid';
  }

  @override
  String get timeLeft => 'Sisa waktu';

  @override
  String get distanceToGo => 'Tersisa';

  @override
  String get statLeft => 'SISA';

  @override
  String get destinationAtc => 'ATC tujuan';

  @override
  String get noAtcOnline => 'Tidak ada yang online';

  @override
  String get showOnMap => 'Lihat di peta';

  @override
  String get goToMyFlight => 'Ke penerbangan saya';

  @override
  String get runwayClosed => 'Ditutup';

  @override
  String get eventModeLive => 'MODE ACARA · LANGSUNG';

  @override
  String get viewOnMap => 'Lihat di peta';

  @override
  String get exitEventMode => 'Keluar';

  @override
  String get eventTrafficOnly => 'Hanya lalu lintas acara';

  @override
  String get eventTag => 'ACARA';

  @override
  String get eventFlightsLabel => 'penerbangan';

  @override
  String get eventAirportsLabel => 'bandara';

  @override
  String get tabEvents => 'Acara';

  @override
  String get closeLabel => 'Tutup';

  @override
  String get fullDetails => 'Detail lengkap';

  @override
  String get follow => 'Ikuti';

  @override
  String get following => 'Mengikuti';

  @override
  String get layerSectors => 'Sektor';

  @override
  String get layerTracks => 'Jalur';

  @override
  String get layerBoundaries => 'Batas bandara';

  @override
  String get layerRings => 'Lingkar pendekatan';

  @override
  String get layerTraffic => 'Lalu lintas';

  @override
  String get zoomIn => 'Perbesar';

  @override
  String get zoomOut => 'Perkecil';

  @override
  String get searchMapHint => 'Pesawat, bandara, sektor';

  @override
  String inViewCount(String count) {
    return 'Terlihat $count';
  }

  @override
  String get atcShort => 'ATC';

  @override
  String get distanceLabel => 'Jarak';

  @override
  String get pilotLabel => 'Pilot';

  @override
  String get altitudeProfile => 'Profil ketinggian';

  @override
  String get routeCaption => 'Rute';

  @override
  String get atcAlongRoute => 'ATC di sepanjang rute';

  @override
  String get flightPlanCaption => 'Rencana penerbangan';

  @override
  String get aircraftLabel => 'Pesawat';

  @override
  String nothingMatches(String query) {
    return 'Tidak ada yang online cocok dengan “$query”.';
  }

  @override
  String get liveNetworkTitle => 'Jaringan langsung';

  @override
  String get searchEverythingHint =>
      'Cari penerbangan, bandara, atau pengendali';

  @override
  String get controllersLabel => 'Pengendali';

  @override
  String get observersLabel => 'Pengamat';

  @override
  String get openMap => 'Buka peta';

  @override
  String get busiestAirports => 'Bandara tersibuk · pergerakan';

  @override
  String get allEvents => 'Semua acara';

  @override
  String get noUpcomingEvents => 'Tidak ada acara mendatang.';

  @override
  String eventUntil(String time) {
    return 'Sekarang · sampai $time';
  }

  @override
  String get liveTag => 'LANGSUNG';

  @override
  String get atcByType => 'ATC online per jenis';

  @override
  String get searchFlightsTableHint => 'Cari callsign, bandara, atau jenis';

  @override
  String pilotsCount(String count) {
    return '$count PILOT';
  }

  @override
  String get filterAll => 'Semua';

  @override
  String get filterArriving => 'Tiba';

  @override
  String get filterAny => 'Apa saja';

  @override
  String get filterAirliner => 'Pesawat niaga';

  @override
  String get filterGa => 'GA';

  @override
  String get filterHelicopter => 'Helikopter';

  @override
  String get airportFilterHint => 'ICAO, mis. EGLL';

  @override
  String get phaseCaption => 'Fase';

  @override
  String get aircraftCaption => 'Pesawat';

  @override
  String get airportCaption => 'Bandara';

  @override
  String get colCallsign => 'Callsign';

  @override
  String get colRoute => 'Rute';

  @override
  String get colType => 'Jenis';

  @override
  String get colAlt => 'Ket.';

  @override
  String get colGs => 'GS';

  @override
  String get colProgress => 'Kemajuan';

  @override
  String get colFlight => 'Penerbangan';

  @override
  String get colFrom => 'Dari';

  @override
  String get colTo => 'Ke';

  @override
  String get colStatus => 'Status';

  @override
  String get ratingLabel => 'Peringkat';

  @override
  String get onlineFor => 'Online selama';

  @override
  String get trafficInArea => 'Lalu lintas di area';

  @override
  String get statusLanded => 'Mendarat';

  @override
  String get statusFinal => 'Final';

  @override
  String get statusApproach => 'Pendekatan';

  @override
  String get statusDescending => 'Menurun';

  @override
  String get statusNotDeparted => 'Belum berangkat';

  @override
  String get statusAtGate => 'Di gerbang';

  @override
  String get statusTaxiing => 'Taksi';

  @override
  String get statusDeparted => 'Berangkat';

  @override
  String get liveCaps => 'LANGSUNG';

  @override
  String get nowCaps => 'SEKARANG';

  @override
  String get noArrivalsNow => 'Tidak ada kedatangan online saat ini.';

  @override
  String get noDeparturesNow => 'Tidak ada keberangkatan online saat ini.';

  @override
  String get boardNoteArrivals =>
      'ETA diperkirakan dari posisi langsung dan kecepatan darat tiap pesawat.';

  @override
  String get boardNoteDepartures =>
      'Status berasal dari posisi langsung dan kecepatan tiap pesawat. Waktu rencana pilot tidak ada dalam data langsung.';

  @override
  String atcOnlineCount(int count) {
    return 'ATC online · $count';
  }

  @override
  String totalCount(int count) {
    return '$count total';
  }

  @override
  String get onTheGround => 'Sekitar bandara';

  @override
  String get noEventsForFilter => 'Tidak ada acara untuk ditampilkan.';

  @override
  String eyebrowUpcoming(String network, int count) {
    return '$network · $count MENDATANG';
  }

  @override
  String get filterToday => 'Hari ini';

  @override
  String get filterThisWeek => 'Minggu ini';

  @override
  String get filterReminders => 'Pengingat';

  @override
  String get todayCaps => 'Hari ini';

  @override
  String get aboutCaption => 'Tentang';

  @override
  String flightsNow(int count) {
    return '$count penerbangan kini';
  }

  @override
  String get happeningNow => 'Sedang berlangsung';

  @override
  String get startsIn => 'Mulai dalam';

  @override
  String get startsLabel => 'Mulai';

  @override
  String get endsLabel => 'Berakhir';

  @override
  String get eventFlights => 'Penerbangan acara';

  @override
  String get atcOnlineLabel => 'ATC online';

  @override
  String get showEventOnMap => 'Tampilkan acara di peta';

  @override
  String eventTrafficCount(int count) {
    return 'Lalu lintas acara · $count penerbangan';
  }

  @override
  String get menuGroupYou => 'Anda';

  @override
  String get menuGroupApp => 'Aplikasi';

  @override
  String get menuGroupMore => 'Lainnya';

  @override
  String get menuSupport => 'Dukung aplikasi';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeLabelSub =>
      'Sistem mengikuti pengaturan terang atau gelap tablet Anda';

  @override
  String get themeSystemTablet => 'Sistem';

  @override
  String get mapStyleLabel => 'Gaya peta';

  @override
  String get mapStyleSub =>
      'Ikuti tema aplikasi, atau biarkan peta tetap gelap';

  @override
  String get mapStyleMatch => 'Ikuti tema';

  @override
  String get mapStyleDark => 'Selalu gelap';

  @override
  String get dataCaption => 'Data';

  @override
  String get timesSub => 'Cara waktu dan ETA ditampilkan';

  @override
  String get languageSub => 'Bahasa ponsel dulu, lalu Inggris';

  @override
  String get languageDevice => 'Bahasa perangkat';

  @override
  String eventTimeLeft(String time) {
    return '$time tersisa';
  }

  @override
  String get tabOnline => 'Online';

  @override
  String get tabBooked => 'Dipesan';

  @override
  String eyebrowBookedToday(String count, String network) {
    return '$network · $count DIPESAN HARI INI';
  }

  @override
  String get searchBookingsHint => 'Cari kode area atau ICAO bandara';

  @override
  String get dayToday => 'Hari ini';

  @override
  String get bookedNext2Hours => '2 jam ke depan';

  @override
  String get bookedLaterToday => 'Nanti hari ini';

  @override
  String get bookingOnlineNow => 'Online sekarang';

  @override
  String get bookingNotOnlineYet => 'Belum online';

  @override
  String bookingStartsIn(String time) {
    return 'dalam $time';
  }

  @override
  String get bookingTagEvent => 'Event';

  @override
  String get bookingTagTraining => 'Pelatihan';

  @override
  String get bookingTagExam => 'Ujian';

  @override
  String get bookingsFootnote =>
      'Ketuk lonceng untuk mendapat notifikasi saat posisi itu benar-benar online. Pemesanan dari VATSIM ATC Bookings.';

  @override
  String get noBookingsDay => 'Tidak ada ATC dipesan untuk hari ini.';

  @override
  String noBookingsMatch(String query) {
    return 'Tidak ada pemesanan yang cocok dengan $query.';
  }

  @override
  String get bookedToday => 'Dipesan hari ini';

  @override
  String get allBookings => 'Semua pemesanan';

  @override
  String get noBookingsHere => 'Tidak ada ATC dipesan di sini hari ini.';

  @override
  String bookedBy(String cid) {
    return 'dipesan oleh $cid';
  }

  @override
  String get bookingAlertBell => 'Beri tahu saya saat posisi ini online';

  @override
  String bookingAlertSet(String callsign) {
    return 'Anda akan mendapat notifikasi saat $callsign online.';
  }

  @override
  String bookedTimelineLabel(String airport) {
    return 'Pemesanan ATC hari ini di $airport';
  }

  @override
  String get timelineNow => 'KINI';

  @override
  String get filtersLabel => 'Filter';

  @override
  String filtersActive(String count) {
    return 'Filter, $count aktif';
  }

  @override
  String get filterAirliners => 'Pesawat maskapai';

  @override
  String get filterLightGa => 'GA ringan';

  @override
  String get filterHelis => 'Helikopter';

  @override
  String get phaseOnGround => 'Di darat';

  @override
  String get phaseClimbing => 'Menanjak';

  @override
  String get phaseCruising => 'Jelajah';

  @override
  String get phaseDescending => 'Menurun';

  @override
  String get groundShort => 'GND';

  @override
  String levelAndAbove(String level) {
    return '$level ke atas';
  }

  @override
  String levelBelow(String level) {
    return 'Di bawah $level';
  }

  @override
  String removeFilter(String name) {
    return 'Hapus filter $name';
  }

  @override
  String filterShownOf(String total) {
    return 'dari $total ditampilkan';
  }

  @override
  String get filterMapTitle => 'Filter peta';

  @override
  String get filterResetAll => 'Atur ulang semua';

  @override
  String get filterPresets => 'PRESET';

  @override
  String get filterWhatToShow => 'YANG DITAMPILKAN';

  @override
  String get filterAircraftType => 'JENIS PESAWAT';

  @override
  String get flyingNow => 'Sedang terbang';

  @override
  String get filterTypeHint => 'Tambah jenis, mis. A320 atau B738';

  @override
  String nothingFlyingMatches(String query) {
    return 'Tidak ada yang terbang cocok dengan $query';
  }

  @override
  String filterAddCode(String code) {
    return 'Tambah $code';
  }

  @override
  String get filterAirline => 'MASKAPAI';

  @override
  String get filterAirlineHint => 'Tambah maskapai, mis. SAA atau UAE';

  @override
  String get filterAltitude => 'KETINGGIAN';

  @override
  String get filterPhase => 'FASE PENERBANGAN';

  @override
  String get filterAlsoOnMap => 'JUGA DI PETA';

  @override
  String get filterAtcLayer => 'Sektor ATC dan bandara';

  @override
  String get filterAtcLayerNote => 'FIR aktif, lingkaran approach, titik tower';

  @override
  String get filterFade => 'Samarkan lalu lintas lain';

  @override
  String get filterFadeNote =>
      'Tampilkan pesawat yang tersaring sebagai titik samar alih-alih menyembunyikannya';

  @override
  String get presetNameHint => 'Nama preset';

  @override
  String get saveLabel => 'Simpan';

  @override
  String get filterSavePreset => 'Simpan sebagai preset';

  @override
  String filterShowFlights(String count) {
    return 'Tampilkan $count penerbangan';
  }

  @override
  String deletePreset(String name) {
    return 'Hapus preset $name';
  }

  @override
  String get worldView => 'Tampilan dunia';

  @override
  String get flatMap => 'Peta datar';

  @override
  String get pilotsLower => 'pilot';

  @override
  String get facingYou => 'menghadap Anda';

  @override
  String get globeHint => 'Seret untuk memutar · cubit untuk memperbesar';

  @override
  String get spinWest => 'Putar ke barat';

  @override
  String get spinEast => 'Putar ke timur';

  @override
  String get dayNight => 'Siang / malam';

  @override
  String get staffedFir => 'FIR aktif';

  @override
  String get regionEurope => 'Eropa';

  @override
  String get regionAfrica => 'Afrika';

  @override
  String get regionAsia => 'Asia';

  @override
  String get regionOceania => 'Oseania';

  @override
  String get regionNorthAmerica => 'Amerika Utara';

  @override
  String get regionSouthAmerica => 'Amerika Selatan';

  @override
  String get regionAtlantic => 'Atlantik';

  @override
  String get regionPacific => 'Pasifik';

  @override
  String get regionIndianOcean => 'Samudra Hindia';

  @override
  String get regionArctic => 'Arktik';

  @override
  String get regionAntarctica => 'Antartika';

  @override
  String worldViewGlobeLabel(String count) {
    return 'Bola dunia dengan $count penerbangan langsung. Seret untuk memutar.';
  }

  @override
  String get atcHidden => 'ATC disembunyikan';

  @override
  String get showAtcAgain =>
      'ATC disembunyikan. Tampilkan lagi sektor ATC dan bandara';
}
