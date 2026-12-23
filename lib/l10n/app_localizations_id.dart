// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get accountReady => 'Akun siap';

  @override
  String get accountReadyLead =>
      'Belum ada yang mengundangmu. Menu muncul setelah trainer, manajer, atau pusat kebugaran mengirim tautan atau kode.';

  @override
  String get add => 'Tambah';

  @override
  String get addBalanceLater =>
      'Kamu bisa mengisi sisa sesi setelah klien bergabung.';

  @override
  String get addClient => 'Tambah klien';

  @override
  String get addClientLead =>
      'Tulis nama klien. Kamu mendapat tautan untuk dikirim.';

  @override
  String addCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tambah $n sesi',
    );
    return '$_temp0';
  }

  @override
  String get addExercise => 'Tambah latihan';

  @override
  String get addFirstExercise => 'Tambah latihan pertama';

  @override
  String get addFromLibrary => 'Tambah dari pustaka';

  @override
  String get addHours => 'Tambah jam';

  @override
  String get addSessions => 'Tambah sesi';

  @override
  String addSessionsLead(String left, String name) {
    return 'Sekarang $left. $name melihat ini di sisa sesi.';
  }

  @override
  String get addToDay => 'Tambah ke hari ini';

  @override
  String get addToLog => 'Tambah ke catatan';

  @override
  String get alertChanges => 'Perubahan';

  @override
  String get alertChangesSub => 'Sesi dipindah, dibatalkan, atau digantikan';

  @override
  String get alertRequests => 'Permintaan';

  @override
  String get alertRequestsSub => 'Permintaan dan jawabannya';

  @override
  String get alerts => 'Notifikasi';

  @override
  String get alertsLead => 'Pilih notifikasi yang tampil di ponselmu.';

  @override
  String get alertsLeadShort => 'Permintaan dan perubahan';

  @override
  String get allSetsDone => 'Semua set selesai';

  @override
  String get alreadyBooked => 'Sudah dipesan';

  @override
  String alreadyLogged(String name) {
    return '$name sudah mencatatnya';
  }

  @override
  String get alreadyLoggedLead =>
      'Mengubah rencana tidak mengubah yang sudah dicatat.';

  @override
  String answerBy(String when, String hour) {
    return 'Jawab sebelum $when, atau jadwal tetap $hour.';
  }

  @override
  String askAboutPain(String name) {
    return 'Tanyakan keluhan atau batasan $name sebelum mulai.';
  }

  @override
  String get askDelete => 'Minta hapus akun saya';

  @override
  String askFor(String hour) {
    return 'Minta pukul $hour';
  }

  @override
  String get askNewLink => 'Minta tautan baru';

  @override
  String get askedFor => 'Diminta';

  @override
  String get askedLate =>
      'Diminta setelah batas pembatalanmu. Memindahkannya tidak memakai sesi.';

  @override
  String asksFor(String hour) {
    return 'Kamu meminta pukul $hour';
  }

  @override
  String get assignDay => 'Berikan hari ini';

  @override
  String assignLead(String name) {
    return 'Terpisah dari sesi yang dipesan. $name berlatih sendiri.';
  }

  @override
  String get assignSolo => 'Beri latihan mandiri';

  @override
  String get back => 'Kembali';

  @override
  String get backToHours => 'Kembali ke jam terbuka';

  @override
  String get backToLogIn => 'Kembali ke halaman masuk';

  @override
  String get backToPlan => 'Kembali ke rencana';

  @override
  String get backToProfile => 'Kembali ke profil';

  @override
  String get backToSchedule => 'Kembali ke jadwal';

  @override
  String get backToWeek => 'Kembali ke minggu ini';

  @override
  String get balance => 'Sisa sesi';

  @override
  String balanceGoes(int from, int to) {
    return 'Sisa sesi berubah dari $from ke $to';
  }

  @override
  String bestLoad(String load) {
    return 'Terbaik $load kg';
  }

  @override
  String bestOf(String name, String load) {
    return '$name, terbaik $load kg';
  }

  @override
  String get bookedNow => 'Jadwal sekarang';

  @override
  String get bookedSessions => 'Sesi yang dipesan';

  @override
  String byPerson(String day, String name) {
    return '$day, oleh $name';
  }

  @override
  String get canStillBook => 'Kamu tetap bisa memesan';

  @override
  String get canWaiveLater => 'Kamu bisa menghapus hitungan sesi nanti.';

  @override
  String get cancel => 'Batal';

  @override
  String get cancelAndUse => 'Batalkan dan pakai 1 sesi';

  @override
  String cancelFreeWaiting(String name) {
    return 'Kamu meminta pindah tepat waktu, jadi batal tetap gratis sampai $name menjawab.';
  }

  @override
  String get cancelInvite => 'Batalkan undangan ini';

  @override
  String get cancelRequest => 'Batalkan permintaan';

  @override
  String get cancelRequestLead =>
      'Belum dikonfirmasi, jadi tidak memakai sesi.';

  @override
  String get cancelRequestTitle => 'Batalkan permintaan ini?';

  @override
  String get cancelSession => 'Batalkan sesi';

  @override
  String cancelledLead(String when, String name) {
    return '$when terbuka lagi. $name mendapat kabar.';
  }

  @override
  String get centerCodeNeedsLogin =>
      'Kode dari pusat kebugaran memerlukan akunmu. Masuk untuk memakainya.';

  @override
  String get change => 'Ubah';

  @override
  String get changeDate => 'Ubah tanggal';

  @override
  String get changeIt => 'Ubah';

  @override
  String get changePassword => 'Ubah kata sandi';

  @override
  String get changePasswordLead =>
      'Ponselmu yang lain akan keluar dalam satu jam.';

  @override
  String get changePlan => 'Ubah rencana';

  @override
  String checkAgain(String day) {
    return '$day. Apakah masih benar?';
  }

  @override
  String get checkCount => 'Tulis jumlah sesi, paling banyak 500.';

  @override
  String get checkEmail => 'Tulis alamat emailmu.';

  @override
  String get checkEntry =>
      'Periksa catatan ini. Catatan lama selalu tetap ada.';

  @override
  String get checkLoad => 'Tulis beban dalam kg, misalnya 52,5.';

  @override
  String get checkReps => 'Tulis repetisi dari 1 sampai 100.';

  @override
  String get checkYourEmail => 'Periksa emailmu';

  @override
  String get chipComing => 'Datang';

  @override
  String get chipCover => 'Pengganti';

  @override
  String get chooseAnother => 'Pilih gerakan lain';

  @override
  String get chooseEntry => 'Ketuk catatan yang salah';

  @override
  String get chooseHour => 'Pilih jam';

  @override
  String get chooseMovement => 'Pilih gerakan ini';

  @override
  String get chooseUse => 'Pilih cara kamu memakai Weekset.';

  @override
  String clientHas(String name, String left) {
    return '$name: $left';
  }

  @override
  String get clientName => 'Nama klien';

  @override
  String clientNowHas(String name, String left) {
    return '$name sekarang: $left.';
  }

  @override
  String clientSentNote(String name) {
    return '$name mengirim catatan';
  }

  @override
  String clientWrote(String note) {
    return 'Klien: $note';
  }

  @override
  String get clients => 'Klien';

  @override
  String get clientsLead => 'Orang yang kamu latih.';

  @override
  String get close => 'Tutup';

  @override
  String get closedThisDate => 'Tutup tanggal ini';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get confirmAll => 'Konfirmasi semua';

  @override
  String get confirmMove => 'Konfirmasi pindah';

  @override
  String get confirmOrDecline => 'Konfirmasi atau tolak';

  @override
  String get continueLabel => 'Lanjut';

  @override
  String get continueWithApple => 'Lanjut dengan Apple';

  @override
  String get continueWithEmail => 'Lanjut dengan email';

  @override
  String get continueWithGoogle => 'Lanjut dengan Google';

  @override
  String get copied => 'Tersalin.';

  @override
  String get copyMessage => 'Salin pesan';

  @override
  String get correctBalance => 'Koreksi sisa sesi';

  @override
  String correctLead(String name) {
    return 'Catatan lama tetap ada. $name melihat koreksi dan catatanmu.';
  }

  @override
  String get correctionHint => 'Sen 21 Des salah dihitung';

  @override
  String coverFor(String name) {
    return 'Menggantikan $name';
  }

  @override
  String coverLead(String name) {
    return '$name tidak bisa datang. Membatalkan tidak memakai sesi.';
  }

  @override
  String get coverMayNotRead => 'Tidak bisa membaca tujuan dan batasanmu';

  @override
  String get coverMayRead => 'Bisa membaca tujuan dan batasanmu';

  @override
  String get coverOnce => 'Kamu menggantikan satu sesi ini';

  @override
  String coverSharedLead(String name) {
    return 'Menggantikan $name. Akses berakhir 24 jam setelah sesi.';
  }

  @override
  String coverTrains(String name) {
    return '$name melatihmu';
  }

  @override
  String get createAccount => 'Buat akun';

  @override
  String get createInvite => 'Buat undangan';

  @override
  String get currentPassword => 'Kata sandi sekarang';

  @override
  String get dataAndDeletion => 'Data dan penghapusan akun';

  @override
  String datesLeftOut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tanggal tidak masuk. Ketuk untuk memilih jam lain.',
    );
    return '$_temp0';
  }

  @override
  String datesSent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tanggal terkirim',
    );
    return '$_temp0';
  }

  @override
  String get dayHoursLead => 'Jam ini berulang setiap minggu.';

  @override
  String dayOpenCount(String day, int n) {
    return '$day, $n jam terbuka';
  }

  @override
  String dayWith(String day, String name) {
    return '$day dengan $name.';
  }

  @override
  String get days => 'Hari';

  @override
  String get decline => 'Tolak';

  @override
  String get declineAll => 'Tolak semua';

  @override
  String get deleteLead =>
      'Kami menghapus akunmu setelah memeriksa permintaan ini.';

  @override
  String get deleteSentLead =>
      'Kami akan memeriksanya. Sampai saat itu akunmu tetap aktif.';

  @override
  String get deleteTitle => 'Hapus akunmu?';

  @override
  String didClientTrain(String name) {
    return 'Apakah $name berlatih?';
  }

  @override
  String didClientTrainLead(String name) {
    return 'Waktu mulai sudah lewat. Isi catatan latihan, atau tandai bahwa $name tidak datang.';
  }

  @override
  String get didNotLoad => 'Halaman ini gagal dimuat';

  @override
  String get didTheyTrain => 'Apakah jadi berlatih?';

  @override
  String get done => 'Selesai';

  @override
  String get doneBefore => 'Pernah';

  @override
  String get dropRequest => 'Tarik permintaan';

  @override
  String get duplicateSet => 'Salin set terakhir';

  @override
  String get earlyCancel => 'Batal lebih awal';

  @override
  String get editName => 'Ubah nama';

  @override
  String eitherUsesOne(int from, int to) {
    return 'Kedua pilihan memakai 1 sesi, jadi $from menjadi $to. Kamu bisa menghapus hitungan sesi nanti.';
  }

  @override
  String get email => 'Email';

  @override
  String emailStays(String email) {
    return 'Email tetap $email.';
  }

  @override
  String get endAfterStart => 'Jam selesai harus setelah jam mulai.';

  @override
  String get enterClientName => 'Tulis nama klien.';

  @override
  String get enterCode => 'Tulis kodemu.';

  @override
  String get enterName => 'Tulis namamu.';

  @override
  String get enterTimezone => 'Tulis zona waktumu, misalnya Asia/Jakarta.';

  @override
  String get enterWorkplace => 'Tulis tempat kamu melatih.';

  @override
  String get entry => 'Catatan';

  @override
  String get errAlreadyJoined => 'Kamu sudah bergabung di sini.';

  @override
  String get errBalanceNotStarted => 'Isi saldo awal dulu.';

  @override
  String get errBalanceStarted =>
      'Sisa sesi ini sudah dimulai. Gunakan koreksi.';

  @override
  String get errCannotCancel => 'Sesi ini tidak bisa dibatalkan lagi.';

  @override
  String get errCannotMove => 'Sesi ini tidak bisa dipindah. Pilih jam lain.';

  @override
  String get errCannotWaive =>
      'Sesi ini tidak dihitung, jadi tidak ada yang perlu dihapus.';

  @override
  String get errAccountNotWaiting =>
      'Belum ada akun dengan email ini yang bisa bergabung dengan peran ini. Minta orangnya mendaftar dulu.';

  @override
  String get errChanged => 'Ini sudah berubah. Periksa lagi.';

  @override
  String get errCheckFields =>
      'Ada isian yang belum benar. Periksa lalu coba lagi.';

  @override
  String get errChoiceMissing => 'Masih ada klien yang perlu keputusan.';

  @override
  String get errClientOnly =>
      'Hanya akun klien yang bisa bergabung dengan trainer.';

  @override
  String get errEmailInUse => 'Email ini sudah punya akun. Silakan masuk.';

  @override
  String get errEmailNeeded =>
      'Cara masuk ini tidak membagikan email. Pakai cara lain.';

  @override
  String get errHasSessions => 'Masih ada sesi yang dipesan.';

  @override
  String get errHourBooked => 'Jam ini sudah dipesan. Pilih yang lain.';

  @override
  String get errInviteInvalid =>
      'Undangan ini sudah dipakai atau kedaluwarsa. Minta yang baru.';

  @override
  String get errLogChanged => 'Catatan ini diubah di ponsel lain.';

  @override
  String get errMoveClosed => 'Waktu untuk menjawab sudah lewat.';

  @override
  String get errMoveWaiting => 'Permintaan pindah masih menunggu jawaban.';

  @override
  String get errNoFreeDates => 'Semua tanggal sudah dipesan atau tutup.';

  @override
  String get errNotAllowed => 'Kamu tidak bisa melakukan ini di sini.';

  @override
  String get errNotCovered => 'Sesi ini tidak lagi punya trainer pengganti.';

  @override
  String get errNotFound => 'Ini sudah tidak ada.';

  @override
  String get errOffline => 'Tidak ada koneksi. Coba lagi saat ada sinyal.';

  @override
  String get errOtherSignIn =>
      'Email ini masuk dengan cara lain. Pakai cara itu.';

  @override
  String get errSessionNotStarted => 'Sesi ini belum dimulai.';

  @override
  String get errSessionStarted => 'Sesi ini sudah dimulai.';

  @override
  String get errSignInAgain => 'Masuk lagi.';

  @override
  String get errSoloClosed =>
      'Hari ini sudah ditutup. Perubahan bisa sampai akhir hari berikutnya.';

  @override
  String get errSoloLogged => 'Klien sudah mencatat hari ini.';

  @override
  String get errSuspended => 'Aksesmu di sini dijeda.';

  @override
  String get errTooMany => 'Terlalu banyak percobaan. Tunggu beberapa menit.';

  @override
  String get errTryAgain => 'Belum berhasil. Coba lagi.';

  @override
  String get exerciseName => 'Latihan';

  @override
  String get exercises => 'Latihan';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n latihan',
    );
    return '$_temp0';
  }

  @override
  String exercisesDone(int done, int all) {
    return '$done dari $all latihan selesai';
  }

  @override
  String get exercisesLead =>
      'Beban terakhir dan beban terbaik setiap latihan.';

  @override
  String expiresIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Berakhir dalam $n hari',
    );
    return '$_temp0';
  }

  @override
  String get expiresToday => 'Berakhir hari ini';

  @override
  String get expiresTomorrow => 'Berakhir besok';

  @override
  String get finishDay => 'Selesaikan hari ini';

  @override
  String get finishSession => 'Selesaikan sesi';

  @override
  String get first => 'Pertama';

  @override
  String get fixedWeek => 'Jadwal tetap';

  @override
  String get fixedWeekAllSent =>
      'Trainer akan mengonfirmasi. Jawabannya ada di kabar terbaru.';

  @override
  String fixedWeekAsked(String days, String hour, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tanggal',
    );
    return '$days pukul $hour. $_temp0 dalam 8 minggu.';
  }

  @override
  String fixedWeekDates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jadwal tetap, $n tanggal',
    );
    return '$_temp0';
  }

  @override
  String get fixedWeekHint =>
      'Kamu bisa memindah atau membatalkan satu tanggal. Tanggal lain tetap.';

  @override
  String fixedWeekLead(String hour) {
    return 'Pukul $hour selama 8 minggu ke depan. Trainer mengonfirmasi.';
  }

  @override
  String fixedWeekOn(String days, String hour) {
    return 'Jadwal tetap: $days pukul $hour.';
  }

  @override
  String get forgotPassword => 'Lupa kata sandi?';

  @override
  String get freeUntil => 'Batal gratis sampai';

  @override
  String get from => 'Dari';

  @override
  String fromTo(String first, String last) {
    return '$first kg ke $last kg';
  }

  @override
  String get getReminder => 'Mau diingatkan?';

  @override
  String get getReminderLead =>
      'Satu hari dan dua jam sebelum setiap sesi. Hanya jam dan nama trainer yang tampil.';

  @override
  String get goal => 'Tujuan';

  @override
  String get goalAndLimits => 'Tujuan dan batasan';

  @override
  String get goalHint => 'Squat 60 kg sebelum April';

  @override
  String goalLeadClient(String name) {
    return 'Untuk kamu dan $name. Trainer pengganti perlu izinmu. Boleh dilewati.';
  }

  @override
  String goalLeadTrainer(String name) {
    return 'Untuk kamu dan $name. Trainer pengganti perlu izin $name.';
  }

  @override
  String goodAfternoon(String name) {
    return 'Selamat siang, $name';
  }

  @override
  String goodEvening(String name) {
    return 'Selamat malam, $name';
  }

  @override
  String goodMorning(String name) {
    return 'Selamat pagi, $name';
  }

  @override
  String hasToConfirm(String name) {
    return '$name harus mengonfirmasi';
  }

  @override
  String hasYourNote(String name) {
    return '$name menerima catatanmu';
  }

  @override
  String get haveAccount => 'Saya sudah punya akun';

  @override
  String get haveCode => 'Saya punya kode';

  @override
  String get history => 'Riwayat';

  @override
  String get historyEmpty => 'Sesi muncul setelah trainer menulisnya.';

  @override
  String get hourIsOpen => 'Jam ini terbuka. Trainer akan mengonfirmasi.';

  @override
  String hourIsYours(String hour) {
    return 'Pukul $hour milikmu';
  }

  @override
  String hoursBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jam sebelum mulai',
      zero: 'Sampai sesi mulai',
    );
    return '$_temp0';
  }

  @override
  String get hoursOverlap => 'Jam ini bertumpuk.';

  @override
  String get hoursPublished => 'Jammu sudah terbit.';

  @override
  String hoursShort(int n) {
    return '$n jam';
  }

  @override
  String get imComing => 'Saya datang';

  @override
  String get inOneWeek => 'Dalam kurang dari seminggu.';

  @override
  String inWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dalam $n minggu.',
    );
    return '$_temp0';
  }

  @override
  String get inviteCode => 'Tautan atau kode undangan';

  @override
  String inviteMessage(String link) {
    return 'Bergabung dengan saya di Weekset untuk memesan sesi dan melihat sisa sesi: $link';
  }

  @override
  String inviteMessageCode(String code) {
    return 'Bergabung dengan saya di Weekset. Buka aplikasi, ketuk Buat akun, lalu Klien, dan tempel seluruh pesan ini: $code';
  }

  @override
  String get inviteReady => 'Undangan siap';

  @override
  String inviteReadyLead(String name) {
    return 'Kirim ke $name. Hanya tampil sekali.';
  }

  @override
  String get inviteUsed => 'Undangan ini sudah dipakai atau kedaluwarsa.';

  @override
  String get inviteUsedNext =>
      'Hubungi trainer dan minta undangan lain. Jika sudah bergabung, silakan masuk.';

  @override
  String get isConfirmed => 'Dikonfirmasi.';

  @override
  String get isDeclined => 'Ditolak.';

  @override
  String get isNew => 'Baru';

  @override
  String get isOff => 'Mati';

  @override
  String get isOn => 'Aktif';

  @override
  String get join => 'Gabung';

  @override
  String joinTrainer(String name) {
    return 'Gabung dengan $name';
  }

  @override
  String joinTrainerConfirm(String name) {
    return '$name mengundangmu. Gabung untuk memesan sesi dan melihat sisa sesi.';
  }

  @override
  String joinTrainerLead(String name) {
    return '$name mengundangmu. Buat akun untuk memesan sesi dan melihat sisa sesi.';
  }

  @override
  String get joinWithCode => 'Gabung dengan undangan';

  @override
  String get joinWithCodeLead =>
      'Tempel pesan, tautan, atau kode yang kamu terima. Hanya bisa dipakai sekali.';

  @override
  String get keepAccount => 'Tetap di akun ini';

  @override
  String get keepBalance => 'Biarkan sisa sesi';

  @override
  String keepHour(String hour) {
    return 'Tetap pukul $hour';
  }

  @override
  String get keepIt => 'Biarkan';

  @override
  String get keepMyAccount => 'Pertahankan akun saya';

  @override
  String get keepRequest => 'Pertahankan permintaan';

  @override
  String get keepSession => 'Tetap dengan sesi ini';

  @override
  String get keepThisPhone => 'Pakai dari ponsel ini';

  @override
  String get keptForAccount => 'Disimpan untuk akunmu';

  @override
  String get language => 'Bahasa';

  @override
  String get languageLead =>
      'Simpan untuk mengubah bahasa aplikasi. Kamu tetap masuk.';

  @override
  String get lastChecked => 'Terakhir diperiksa';

  @override
  String lastLoad(String load) {
    return 'terakhir $load';
  }

  @override
  String get lastSession => 'Sesi terakhir';

  @override
  String get lastSessionShared => 'Tanggal, latihan, dan beban';

  @override
  String lastTime(String load, int reps) {
    return 'Terakhir: $load kg, $reps repetisi.';
  }

  @override
  String get lateFreeLead =>
      'Sesi segera dimulai, tetapi batal terlambat tidak memakai sesi di sini.';

  @override
  String lateMoveLead(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$name meminta $n jam sebelumnya',
    );
    return 'Ini terlambat: $_temp0. Kamu tetap bisa meminta, dan pindah tidak memakai sesi. Jika ditolak, membatalkan dihitung terlambat.';
  }

  @override
  String get less => 'Kurangi';

  @override
  String get lessLoad => 'Kurang 2,5 kg';

  @override
  String get library => 'Pustaka';

  @override
  String get libraryLead => 'Video singkat berulang tanpa suara.';

  @override
  String get limits => 'Batasan';

  @override
  String get limitsAskAgain => 'Batasan. Sudah lama ditulis, tanyakan lagi';

  @override
  String limitsChecked(String day) {
    return 'Batasan. Diperiksa $day';
  }

  @override
  String get limitsHint => 'Lutut kiri, tanpa lunge dalam';

  @override
  String get loadKg => 'Beban dalam kg';

  @override
  String get loading => 'Memuat';

  @override
  String get logAfterStart => 'Kamu bisa menulis catatan setelah sesi dimulai.';

  @override
  String get logCopied => 'Disalin dari sesi terakhir. Ubah yang berbeda.';

  @override
  String get logEditLead =>
      'Catatan ini sudah tersimpan. Klien melihat perubahanmu.';

  @override
  String get logIn => 'Masuk';

  @override
  String get logInLead => 'Gunakan email yang kamu daftarkan.';

  @override
  String get logIsEmpty => 'Tambah latihan atau catatan dulu.';

  @override
  String get logNote => 'Catatan';

  @override
  String get logNoteHint => 'Turun lebih pelan saat hinge';

  @override
  String get logSaved => 'Catatan latihan tersimpan.';

  @override
  String get logged => 'Tercatat';

  @override
  String logsSent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n catatan latihan terkirim.',
    );
    return '$_temp0';
  }

  @override
  String get loop => 'Video';

  @override
  String loopOf(String name) {
    return 'Video tanpa suara: $name';
  }

  @override
  String get markNoShow => 'Tandai tidak hadir';

  @override
  String get markedNoShow => 'Ditandai tidak hadir';

  @override
  String get membershipPaused => 'Keanggotaan dijeda';

  @override
  String membershipPausedLead(String center) {
    return '$center menjeda aksesmu. Catatan sesi tetap di sana.';
  }

  @override
  String get more => 'Tambah';

  @override
  String moreDates(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tanggal lagi, sampai $day.',
    );
    return '$_temp0';
  }

  @override
  String get moreLoad => 'Tambah 2,5 kg';

  @override
  String moreSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sesi lagi',
    );
    return '$_temp0';
  }

  @override
  String get move => 'Pindah';

  @override
  String moveConfirmedLead(String name) {
    return '$name setuju. Jam lamamu terbuka lagi.';
  }

  @override
  String moveDeclinedLate(String name) {
    return '$name menolak jam baru. Membatalkan sekarang dihitung terlambat.';
  }

  @override
  String moveDeclinedLead(String name, String when) {
    return '$name menolak jam baru. Kamu bisa batal gratis sampai $when.';
  }

  @override
  String moveFrom(String when) {
    return 'Pindah dari $when';
  }

  @override
  String moveLead(String hour, String name) {
    return 'Jadwal $hour tetap sampai $name menjawab.';
  }

  @override
  String moveNoAnswer(String name) {
    return '$name tidak menjawab tepat waktu.';
  }

  @override
  String moveNoAnswerLate(String name) {
    return '$name tidak menjawab tepat waktu. Membatalkan sekarang dihitung terlambat.';
  }

  @override
  String get moveRequestLead =>
      'Belum dikonfirmasi, jadi permintaanmu langsung pindah.';

  @override
  String get moveUp => 'Naikkan';

  @override
  String moveWaitingLead(String hour, String when) {
    return '$hour tetap milikmu. Tanpa jawaban sampai $when, permintaan berakhir.';
  }

  @override
  String movements(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gerakan',
    );
    return '$_temp0';
  }

  @override
  String get name => 'Nama';

  @override
  String get nameAndEmail => 'Nama dan email';

  @override
  String get newBalance => 'Sisa sesi baru';

  @override
  String newCount(int n) {
    return '$n baru';
  }

  @override
  String get newPassword => 'Kata sandi baru';

  @override
  String newcomerLead(String email) {
    return 'Kamu masuk sebagai $email. Pilih cara kamu memakai Weekset.';
  }

  @override
  String get newestFirst => 'Perubahan terbaru di atas.';

  @override
  String get nextExercise => 'Latihan berikutnya';

  @override
  String nextIs(String name) {
    return 'Berikutnya $name.';
  }

  @override
  String nextOn(String when) {
    return 'Berikutnya $when';
  }

  @override
  String nextSessionWith(String name) {
    return 'Sesi berikutnya dengan $name.';
  }

  @override
  String get nextWeek => 'Minggu depan';

  @override
  String get noAnswerYet => 'Belum ada jawaban';

  @override
  String get noCharge => 'Terlambat, tetap gratis';

  @override
  String get noClients => 'Belum ada klien';

  @override
  String get noClientsCenter => 'Pusat kebugaran menugaskan klien kepadamu.';

  @override
  String get noClientsLead => 'Tambah klien pertama dan bagikan tautan.';

  @override
  String get noConnection => 'Tidak ada koneksi';

  @override
  String get noConnectionLead => 'Kamu tetap masuk. Coba lagi saat ada sinyal.';

  @override
  String get noDate => 'Tanpa tanggal';

  @override
  String get noDatesSaved => 'Tidak ada tanggal tersimpan';

  @override
  String get noDatesSavedLead =>
      'Semua tanggal sudah dipesan atau tutup. Coba jam lain.';

  @override
  String get noExercises => 'Belum ada latihan tercatat';

  @override
  String get noFixedWeek => 'Tanpa jadwal tetap';

  @override
  String get noHours => 'Tidak ada jam';

  @override
  String noHoursOn(String day) {
    return 'Tidak ada jam pada $day.';
  }

  @override
  String get noHoursPublished =>
      'Belum ada jam. Jam muncul di sini saat trainer membukanya.';

  @override
  String get noLogToCopy => 'Belum ada catatan untuk disalin.';

  @override
  String get noLoopYet => 'Belum ada video untuk gerakan ini.';

  @override
  String get noOneBooked => 'Belum ada yang memesan.';

  @override
  String get noOpenHours => 'Tidak ada yang terbuka saat ini';

  @override
  String noOpeningBalance(String name) {
    return '$name belum mengisi saldo awal';
  }

  @override
  String get noSessionToday => 'Tidak ada sesi hari ini';

  @override
  String get noSessionsWeek => 'Tidak ada sesi minggu ini.';

  @override
  String get noShowIsFree =>
      'Catatan latihan memakai 1 sesi. Dengan aturanmu, tidak datang tidak memakai sesi.';

  @override
  String noSoloLead(String name) {
    return 'Minta ke $name jika ingin latihan untuk hari kamu berlatih sendiri.';
  }

  @override
  String get noSoloToday => 'Tidak ada latihan mandiri hari ini';

  @override
  String get noTemplateLead =>
      'Atur jam mingguanmu. Klien bisa memintanya setelah kamu terbitkan.';

  @override
  String get noUpdates => 'Belum ada kabar';

  @override
  String get noUpdatesClient =>
      'Permintaan, jawaban, dan perubahan muncul di sini.';

  @override
  String get noUpdatesTrainer =>
      'Permintaan, pembatalan, dan catatan muncul di sini.';

  @override
  String get nobodyWaits => 'Tidak ada yang menunggu';

  @override
  String get notCounted => 'Belum dihitung';

  @override
  String notCountedLead(String name) {
    return '$name belum mengisi saldo awal.';
  }

  @override
  String get notDone => 'Belum selesai';

  @override
  String get notNow => 'Nanti saja';

  @override
  String get notOpen => 'Tidak terbuka';

  @override
  String get notSaved => 'Tidak tersimpan';

  @override
  String notStartedTrainer(String name) {
    return 'Isi berapa sisa sesi $name hari ini.';
  }

  @override
  String noteFrom(String name) {
    return 'Catatan dari $name';
  }

  @override
  String get noteRequired => 'Tulis catatan singkat untuk klien.';

  @override
  String get noteRequiredLabel => 'Catatan (wajib)';

  @override
  String get nothingLogged => 'Belum ada catatan';

  @override
  String get nothingPlanned => 'Belum ada jadwal';

  @override
  String get nothingShared => 'Tidak ada yang dibagikan';

  @override
  String nothingSharedLead(String name) {
    return 'Tanyakan keluhan atau batasan $name sebelum mulai.';
  }

  @override
  String get nothingWritten => 'Belum diisi';

  @override
  String get notice => 'Kabar';

  @override
  String get noticeBalanceLow => 'Sisa sesi tinggal sedikit';

  @override
  String get noticeBalanceReport => 'Melaporkan kesalahan';

  @override
  String get noticeBalanceUntil => 'Tanggal berlaku hampir habis';

  @override
  String get noticeCancelled => 'Sesi dibatalkan. Jam terbuka lagi';

  @override
  String get noticeClientAssigned => 'Klien baru untukmu';

  @override
  String get noticeConfirmed => 'Sesi dikonfirmasi';

  @override
  String get noticeCoverAnswered => 'Menjawab soal berbagi catatan';

  @override
  String get noticeCoverArranged => 'Trainer lain mengambil sesi ini';

  @override
  String get noticeCoverAssigned => 'Kamu menggantikan sesi ini';

  @override
  String get noticeCoverEnded => 'Kamu tidak lagi menggantikan sesi ini';

  @override
  String get noticeCoverReturned => 'Trainer biasa kembali';

  @override
  String get noticeDeclined => 'Permintaan ditolak. Jam terbuka lagi';

  @override
  String get noticeLateCancelled => 'Batal terlambat';

  @override
  String get noticeMoveConfirmed => 'Pindah dikonfirmasi';

  @override
  String get noticeMoveDeclined => 'Pindah ditolak. Jam lama tetap';

  @override
  String get noticeMoveDropped => 'Permintaan pindah ditarik';

  @override
  String get noticeMoveRequested => 'Ingin memindah sesi ini';

  @override
  String get noticeMoved => 'Permintaan pindah ke jam ini';

  @override
  String get noticeNoShow => 'Ditandai tidak hadir';

  @override
  String get noticeOther => 'Ada perubahan';

  @override
  String get noticeRequested => 'Meminta jam ini';

  @override
  String get noticeSeriesCancelled => 'Jadwal tetap dibatalkan';

  @override
  String get noticeSeriesConfirmed => 'Jadwal tetap dikonfirmasi';

  @override
  String get noticeSeriesDeclined => 'Jadwal tetap ditolak';

  @override
  String get noticeSeriesRequested => 'Meminta jadwal tetap';

  @override
  String get noticeSoloDone => 'Menyelesaikan latihan mandiri';

  @override
  String get noticeTrainerAssigned => 'Kamu punya trainer';

  @override
  String get noticeTrainerChanged => 'Kamu punya trainer baru';

  @override
  String get noticeTrainerLeft => 'Trainermu sudah pergi';

  @override
  String get noticeWaived => 'Sesi ini tidak dihitung lagi';

  @override
  String get olderSessions => 'Sesi lebih lama';

  @override
  String get onlyClientJoins =>
      'Hanya klien yang bisa bergabung dengan trainer.';

  @override
  String get onlyClientJoinsNext =>
      'Keluar, lalu buka lagi undangan dengan akun klien.';

  @override
  String get onlyThisDate =>
      'Hanya tanggal ini. Jadwal tetap lainnya tidak berubah.';

  @override
  String get open => 'Terbuka';

  @override
  String get openAgain => 'Buka lagi';

  @override
  String get openHour => 'Jam terbuka';

  @override
  String get openHours => 'Jam terbuka';

  @override
  String get openIt => 'Buka';

  @override
  String get openLog => 'Buka catatan latihan';

  @override
  String get openPhoneSettings => 'Buka pengaturan ponsel';

  @override
  String openingLead(String name) {
    return 'Berapa sisa sesi $name hari ini? Hitungan dimulai sekarang.';
  }

  @override
  String partOf(int done, int all) {
    return '$done dari $all';
  }

  @override
  String get password => 'Kata sandi';

  @override
  String get passwordHint => 'Minimal 8 karakter';

  @override
  String get passwordSaved => 'Kata sandi tersimpan';

  @override
  String get passwordTooShort => 'Gunakan minimal 8 karakter.';

  @override
  String get pasteCode => 'Tempel di sini';

  @override
  String get pauseLoop => 'Jeda';

  @override
  String personsDay(String name) {
    return 'Hari $name';
  }

  @override
  String get pickAnotherHour => 'Pilih jam lain';

  @override
  String get pickAnotherTime => 'Pilih waktu lain';

  @override
  String get pickDays => 'Pilih harimu';

  @override
  String get pickExerciseLead => 'Pilih satu, atau tulis namanya.';

  @override
  String get playLoop => 'Putar';

  @override
  String get previousWeek => 'Minggu sebelumnya';

  @override
  String get privacy => 'Privasi';

  @override
  String get privacyLeadClient =>
      'Catatanmu untuk kamu dan trainermu. Trainer pengganti perlu izinmu.';

  @override
  String get privacyLeadTrainer =>
      'Catatan klien untuk kamu dan klien itu. Trainer pengganti perlu izin.';

  @override
  String get privacyPhone =>
      'Catatan yang belum terkirim tersimpan terenkripsi di ponsel ini sampai terkirim atau kamu keluar.';

  @override
  String get privacySignIn =>
      'Firebase, layanan Google, menyimpan email dan kata sandimu untuk masuk.';

  @override
  String get profile => 'Profil';

  @override
  String profileLeadCenters(String center) {
    return '$center sedang terbuka. Setiap tempat punya minggu dan riwayat sendiri.';
  }

  @override
  String profileLeadTrainer(String center) {
    return '$center. Kamu hanya melihat klienmu.';
  }

  @override
  String get progress => 'Perkembangan';

  @override
  String get publishHint => 'Terbitkan jammu supaya klien bisa memintanya.';

  @override
  String get readOnly => 'Kamu bisa membaca, tidak mengubah.';

  @override
  String get reasonAdded => 'Sesi ditambah';

  @override
  String get reasonCorrection => 'Koreksi';

  @override
  String get reasonOpening => 'Saldo awal';

  @override
  String get reasonOther => 'Perubahan';

  @override
  String get reasonWaived => 'Hitungan dihapus';

  @override
  String get recentSessions => 'Sesi terakhir';

  @override
  String get reminderDay => 'Sesimu besok.';

  @override
  String get reminderHours => 'Sesimu mulai dua jam lagi.';

  @override
  String reminderTitle(String day, String hour, String name) {
    return '$day $hour dengan $name';
  }

  @override
  String get reminders => 'Pengingat';

  @override
  String get remindersOff => 'Pengingat mati';

  @override
  String get remindersOffLead =>
      'Ponselmu memblokir notifikasi Weekset. Pemesanan tetap berjalan.';

  @override
  String get remindersSub => 'Satu hari dan dua jam sebelum sesi';

  @override
  String get remove => 'Hapus';

  @override
  String get removeAnswers => 'Hapus jawaban saya';

  @override
  String get removeDate => 'Hapus tanggal';

  @override
  String get removeDay => 'Hapus hari ini';

  @override
  String get removeExercise => 'Hapus latihan';

  @override
  String get removeSet => 'Hapus set';

  @override
  String reportLead(String name) {
    return '$name mendapat kabar dan bisa menambah koreksi.';
  }

  @override
  String get reportMistake => 'Laporkan kesalahan';

  @override
  String reportedLead(int n, String name) {
    return 'Sisa sesimu tetap $n sampai $name menambah koreksi.';
  }

  @override
  String reps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n repetisi',
    );
    return '$_temp0';
  }

  @override
  String get repsLabel => 'Repetisi';

  @override
  String get request => 'Permintaan';

  @override
  String get requestCancelled => 'Permintaan dibatalkan';

  @override
  String get requestEnded => 'Permintaan ini berakhir';

  @override
  String requestEndedLead(String hour) {
    return 'Waktu menjawab sudah lewat. Jadwal tetap $hour.';
  }

  @override
  String get requestEveryWeek => 'Minta setiap minggu';

  @override
  String get requestHour => 'Minta jam ini';

  @override
  String requestLead(String when) {
    return '$when. Konfirmasi mengisi jam ini. Menolak membiarkannya terbuka.';
  }

  @override
  String get requestSent => 'Permintaan terkirim';

  @override
  String get requestSentLead =>
      'Trainer akan mengonfirmasi atau menolak. Jam tetap terbuka sampai dikonfirmasi.';

  @override
  String get resetLead =>
      'Kami mengirim tautan lewat email. Tautan berlaku satu jam.';

  @override
  String get resetPassword => 'Atur ulang kata sandi';

  @override
  String get resetSentLead =>
      'Jika email ini punya akun, tautan sedang dikirim. Hanya bisa dipakai sekali.';

  @override
  String get restLabel => 'Istirahat';

  @override
  String restSeconds(int n) {
    return 'Istirahat $n dtk.';
  }

  @override
  String get roleClient => 'Klien';

  @override
  String get roleClientDetail => 'Gabung dengan undangan trainermu';

  @override
  String get roleTrainer => 'Trainer';

  @override
  String get roleTrainerDetail => 'Mulai sendiri, lalu tambah klienmu';

  @override
  String ruleCancelBy(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Batalkan paling lambat $n jam sebelum sesi.',
      zero: 'Kamu bisa membatalkan sampai sesi mulai.',
    );
    return '$_temp0';
  }

  @override
  String get ruleLateCounts => 'Batal setelah itu memakai 1 sesi.';

  @override
  String get ruleLateFree => 'Batal setelah itu tidak memakai sesi.';

  @override
  String get ruleNoShowCounts => 'Tidak datang memakai 1 sesi.';

  @override
  String get ruleNoShowFree => 'Tidak datang tidak memakai sesi.';

  @override
  String rulesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jam, batal terlambat dihitung',
      zero: 'Bisa batal sampai mulai',
    );
    return '$_temp0';
  }

  @override
  String rulesFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jam, batal terlambat gratis',
      zero: 'Bisa batal sampai mulai',
    );
    return '$_temp0';
  }

  @override
  String get saidComing => 'Bilang datang';

  @override
  String get save => 'Simpan';

  @override
  String get saveAndPublish => 'Simpan dan terbitkan';

  @override
  String get saveCorrection => 'Simpan koreksi';

  @override
  String get saveExercise => 'Simpan latihan';

  @override
  String get saveLog => 'Simpan catatan';

  @override
  String get saveName => 'Simpan nama';

  @override
  String get savePassword => 'Simpan kata sandi';

  @override
  String get savePlan => 'Simpan rencana';

  @override
  String get saveRules => 'Simpan aturan';

  @override
  String get saveSet => 'Simpan set';

  @override
  String get savedNotSent => 'Tersimpan di ponsel ini. Belum terkirim.';

  @override
  String get savedOnline => 'Tersimpan online';

  @override
  String scanLead(String name) {
    return '$name memindai ini dengan kamera ponsel. Hanya bisa dipakai sekali.';
  }

  @override
  String get scanToJoin => 'Pindai untuk bergabung';

  @override
  String seconds(int n) {
    return '$n dtk';
  }

  @override
  String get secondsLabel => 'Detik';

  @override
  String get seeChanges => 'Lihat semua perubahan';

  @override
  String get seeOpenHours => 'Lihat jam terbuka';

  @override
  String get seeWhatWasDone => 'Lihat yang sudah dilakukan';

  @override
  String get selected => 'Dipilih';

  @override
  String get sendRequest => 'Kirim permintaan';

  @override
  String get sendResetLink => 'Kirim tautan';

  @override
  String sendTo(String name) {
    return 'Kirim ke $name';
  }

  @override
  String get sendsLater => 'Terkirim saat kamu membuka aplikasi dengan sinyal.';

  @override
  String get session => 'Sesi';

  @override
  String get sessionCancelled => 'Sesi dibatalkan';

  @override
  String get sessionRules => 'Aturan sesi';

  @override
  String get sessionRulesLead =>
      'Klien melihat ini sebelum membatalkan. Perubahan berlaku untuk sesi berikutnya.';

  @override
  String get sessionStarted => 'Sesi ini sudah dimulai.';

  @override
  String get sessions => 'Sesi';

  @override
  String get sessionsAndLogs => 'Sesi dan catatan';

  @override
  String sessionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sesi',
    );
    return '$_temp0';
  }

  @override
  String sessionsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sisa $n sesi',
    );
    return '$_temp0';
  }

  @override
  String get sessionsLeftNow => 'Sisa sesi hari ini';

  @override
  String sessionsOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lebih $n sesi',
    );
    return '$_temp0';
  }

  @override
  String get sessionsToAdd => 'Sesi yang ditambah';

  @override
  String sessionsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sesi hari ini',
    );
    return '$_temp0';
  }

  @override
  String get setHours => 'Atur jam';

  @override
  String setNumber(int n) {
    return 'Set $n';
  }

  @override
  String get setOpening => 'Isi saldo awal';

  @override
  String setText(String load, int reps) {
    return '$load kg, $reps repetisi';
  }

  @override
  String setsDone(int done, int all) {
    return '$done dari $all set selesai.';
  }

  @override
  String get setsLabel => 'Set';

  @override
  String setsOf(int sets, int reps) {
    return '$sets set isi $reps';
  }

  @override
  String get shareInvite => 'Bagikan undangan';

  @override
  String shareLead(String name) {
    return 'Hanya untuk sesi ini. Akses $name berakhir 24 jam setelahnya.';
  }

  @override
  String get shareLink => 'Bagikan tautan';

  @override
  String get shareNo => 'Jangan bagikan';

  @override
  String shareWith(String name) {
    return 'Bagikan ke $name?';
  }

  @override
  String shareYes(String name) {
    return 'Bagikan ke $name';
  }

  @override
  String shortLeft(int n) {
    return 'Sisa $n';
  }

  @override
  String shortOver(int n) {
    return 'Lebih $n';
  }

  @override
  String get showQr => 'Tampilkan kode QR';

  @override
  String get signOut => 'Keluar';

  @override
  String get signOutAnyway => 'Keluar dan hapus';

  @override
  String get silentLoop => 'Singkat, berulang, tanpa suara.';

  @override
  String get soloAssigned => 'Latihan mandiri tersimpan.';

  @override
  String get soloDay => 'Latihan mandiri';

  @override
  String soloFinishedLead(String name) {
    return '$name bisa melihat ini. Kamu bisa mengubahnya sampai akhir besok.';
  }

  @override
  String soloItem(int sets, String count, int rest) {
    return '$sets set, $count, istirahat $rest dtk';
  }

  @override
  String get soloItemLead =>
      'Set, repetisi, dan istirahat. Ini bukan sesi yang dipesan.';

  @override
  String soloLead(String name) {
    return 'Terpisah dari sesimu dengan $name. Ketuk baris untuk membukanya.';
  }

  @override
  String get staffAccount => 'Akun trainer';

  @override
  String get start => 'Mulai';

  @override
  String get startWithClients => 'Mulai dengan klienmu';

  @override
  String get startWithClientsLead =>
      'Tidak perlu pusat kebugaran. Setelah ini kamu bisa menambah klien pertama.';

  @override
  String startsWith(String name) {
    return 'Mulai: $name';
  }

  @override
  String get statusCancelled => 'Dibatalkan';

  @override
  String get statusCompleted => 'Selesai';

  @override
  String get statusConfirmed => 'Dikonfirmasi';

  @override
  String get statusDeclined => 'Ditolak';

  @override
  String get statusLateCancel => 'Batal terlambat';

  @override
  String get statusNoShow => 'Tidak hadir';

  @override
  String get statusRequested => 'Diminta';

  @override
  String get statusUpdateApp => 'Perbarui aplikasi';

  @override
  String get staySignedIn => 'Tetap masuk';

  @override
  String staysBooked(String hour) {
    return 'Jadwal tetap $hour';
  }

  @override
  String stepOf(int at, int all) {
    return '$at dari $all';
  }

  @override
  String steps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n langkah',
    );
    return '$_temp0';
  }

  @override
  String get stepsLabel => 'Langkah';

  @override
  String get systemLanguage => 'Sistem';

  @override
  String get tabClients => 'Klien';

  @override
  String get tabHome => 'Beranda';

  @override
  String get tabHours => 'Jam';

  @override
  String get tabSchedule => 'Jadwal';

  @override
  String get tabToday => 'Hari ini';

  @override
  String get talkAboutNext =>
      'Bicarakan sesi berikutnya saat kalian berdua sempat.';

  @override
  String get tapInvite =>
      'Tautan hanya tampil sekali. Untuk membagikan lagi, ketuk undangan, batalkan, lalu buat yang baru.';

  @override
  String get tapSetToType => 'Ketuk set untuk menulis beban dan repetisi.';

  @override
  String get tapToRequest => 'Ketuk untuk meminta';

  @override
  String get thisPhone => 'Ponsel ini';

  @override
  String get thisUsedNone => 'Ini tidak memakai sesi.';

  @override
  String get thisUsedOne => 'Ini memakai 1 sesi.';

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String get tickSets => 'Ketuk set untuk mencentang.';

  @override
  String get time => 'Jam';

  @override
  String get timezone => 'Zona waktu';

  @override
  String get tip => 'Tips';

  @override
  String get to => 'Sampai';

  @override
  String get today => 'Hari ini';

  @override
  String get todaysSolo => 'Latihan mandiri hari ini';

  @override
  String get trainAlone => 'Berlatih sendiri';

  @override
  String trainerCancelLead(String name) {
    return '$name mendapat kabar. Tidak ada sesi yang terpakai.';
  }

  @override
  String get trainerCancelTitle => 'Batalkan sesi ini?';

  @override
  String trainerCancelled(String name) {
    return '$name membatalkan. Ini tidak memakai sesi.';
  }

  @override
  String trainerKnowsComing(String name) {
    return '$name tahu kamu akan datang.';
  }

  @override
  String trainerKnowsToo(String name) {
    return '$name juga tahu';
  }

  @override
  String get trainerSendsInvite => 'Trainermu mengirim undangan.';

  @override
  String get trendAfterThree => 'Grafik tampil setelah tiga sesi.';

  @override
  String trendLabel(String first, String last) {
    return 'Beban dari waktu ke waktu, dari $first kg ke $last kg';
  }

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get turnOnReminders => 'Aktifkan pengingat';

  @override
  String get unsentLead =>
      'Ada catatan latihan di ponsel ini yang belum terkirim. Keluar akan menghapusnya.';

  @override
  String get unsentTitle => 'Belum terkirim';

  @override
  String get upcoming => 'Akan datang';

  @override
  String get updates => 'Kabar terbaru';

  @override
  String get updatesLead => 'Ketuk baris untuk membukanya.';

  @override
  String get updatesSub => 'Permintaan dan konfirmasi';

  @override
  String useName(String name) {
    return 'Pakai \"$name\"';
  }

  @override
  String get useOnline => 'Pakai catatan online';

  @override
  String get usesNone => 'Tidak memakai sesi';

  @override
  String get usesOne => 'Memakai 1 sesi';

  @override
  String validUntil(String day) {
    return 'Berlaku sampai $day';
  }

  @override
  String validUntilDot(String day) {
    return 'Berlaku sampai $day.';
  }

  @override
  String validUntilNewest(String day) {
    return 'Berlaku sampai $day. Perubahan terbaru di atas.';
  }

  @override
  String get validUntilOptional => 'Berlaku sampai (opsional)';

  @override
  String waitingCount(int n) {
    return 'Menunggu bergabung ($n)';
  }

  @override
  String waitingFor(String name) {
    return 'Menunggu $name';
  }

  @override
  String get waitingForYou => 'Menunggu jawabanmu';

  @override
  String waitingLead(String day, String name) {
    return '$day. $name akan mengonfirmasi atau menolak.';
  }

  @override
  String get waitingLead2 => 'Mereka belum membuka undangan.';

  @override
  String get waitingToJoin => 'Menunggu bergabung';

  @override
  String get waive => 'Hapus hitungan sesi ini';

  @override
  String wantsToMove(String name) {
    return '$name ingin pindah';
  }

  @override
  String get weeklyTemplate => 'Jam mingguan';

  @override
  String get weeklyTemplateLead =>
      'Klien bisa meminta jam ini setelah kamu simpan.';

  @override
  String get welcomeLead =>
      'Lihat jam terbuka, simpan jadwal tetap, dan baca setiap sesi setelah selesai.';

  @override
  String get welcomeTitle => 'Minggumu, bersama trainermu.';

  @override
  String get whatIsWrong => 'Apa yang salah?';

  @override
  String get whatIsWrongHint => 'Saya tidak berlatih hari itu';

  @override
  String get whereYouTrain => 'Tempat kamu melatih';

  @override
  String get whichLog => 'Catatan mana yang benar?';

  @override
  String get whichLogLead => 'Catatan ini diubah di ponsel lain.';

  @override
  String get whoCancelsWhen => 'Kapan pembatalan dihitung';

  @override
  String get willCount => 'Sesi ini akan dihitung';

  @override
  String willCountLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Sesi mulai kurang dari $n jam lagi. Jika batal sekarang, tetap memakai 1 sesi.',
    );
    return '$_temp0';
  }

  @override
  String get willNotCount => 'Sesi ini tidak akan dihitung';

  @override
  String willNotCountLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Sesi mulai lebih dari $n jam lagi, jadi kamu bisa batal tanpa memakai sesi.',
      zero: 'Kamu bisa batal sampai sesi mulai tanpa memakai sesi.',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotes => 'Catatan latihan';

  @override
  String get worksOnce => 'Hanya bisa dipakai sekali. Berakhir dalam 7 hari.';

  @override
  String get writeHours => 'Tulis jam seperti 07:00.';

  @override
  String get writeWhatIsWrong => 'Tulis apa yang salah.';

  @override
  String writtenBy(String name) {
    return 'Ditulis oleh $name. Kamu tidak bisa mengubahnya.';
  }

  @override
  String writtenByAt(String name, String when) {
    return 'Ditulis oleh $name. Diubah $when. Kamu tidak bisa mengubahnya.';
  }

  @override
  String get wrongLogin => 'Email atau kata sandi salah.';

  @override
  String get wrongPassword => 'Kata sandi sekarang salah.';

  @override
  String get youAndTrainer => 'Kamu dan trainermu';

  @override
  String get youAreComing => 'Kamu akan datang';

  @override
  String get youChooseWhoSees => 'Kamu pilih siapa yang melihat';

  @override
  String get yourAccount => 'Akunmu';

  @override
  String get yourAccountLead =>
      'Trainer atau manajer. Menu muncul setelah pusat kebugaran mengundangmu.';

  @override
  String get yourCenters => 'Tempat latihanmu';

  @override
  String get yourCentersLead =>
      'Setiap tempat punya minggu, riwayat, dan trainer sendiri.';

  @override
  String get yourClients => 'Klienmu';

  @override
  String get yourName => 'Namamu';

  @override
  String get yourTrainer => 'Trainermu';

  @override
  String get yourWork => 'Pekerjaanmu';

  @override
  String get yours => 'Milikmu';
}
