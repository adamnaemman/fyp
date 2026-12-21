/// BagSense two-language strings (BM / EN).
///
/// Keys are shared between both languages so every label switches together
/// when the user taps the BM / EN chips in Settings.
class L {
  static const String bm = 'BM';
  static const String en = 'EN';

  static const Map<String, List<String>> _s = <String, List<String>>{
    // key: [BM, EN]
    'tab.beg': ['Beg', 'Bag'],
    'tab.lists': ['Senarai', 'Lists'],
    'tab.find': ['Cari', 'Find'],
    'tab.settings': ['Tetapan', 'Settings'],
    'tagline': [
      'Tahu apa dalam beg, dan di mana terakhir nampak.',
      "Know what's in your bag, and where it was last seen.",
    ],
    'kicker.smartbag': ['BEG PINTAR · RFID UHF', 'SMART BAG · UHF RFID'],
    'kicker.permissions': ['IZIN AKSES', 'PERMISSIONS'],
    'welcome.body': [
      'BagSense ialah app companion untuk beg pintar. FYP1 fokus pada app (M1) dan auto-fill nama + kategori dengan AI (M2).',
      'BagSense is a companion app for a smart bag. FYP1 focuses on the app (M1) and AI name + category auto-fill (M2).',
    ],
    'welcome.p1': ['Semak barang dalam beg', 'Check the items in your bag'],
    'welcome.p2': ['Lokasi terakhir ikut GPS phone', 'Last-seen location from phone GPS'],
    'welcome.p3': ['Tambah barang dengan bantuan AI', 'Add items with AI assistance'],
    'welcome.start': ['MULA SEKARANG', 'GET STARTED'],
    'welcome.skip': ['LANGKAU', 'SKIP'],
    'connect.notConnected': ['Bag belum disambung', 'Bag not connected'],
    'connect.notConnectedHint': ['Tekan SCAN untuk cari beg.', 'Tap SCAN to find the bag.'],
    'connect.connected': ['Beg disambung', 'Bag connected'],
    'connect.connectedHint': ['Tekan SCAN untuk semak barang.', 'Tap SCAN to check the items.'],
    'connect.scanBtn': ['SCAN FOR BAGSENSE', 'SCAN FOR BAGSENSE'],
    'connect.searching': ['Mencari beg…', 'Searching for bag…'],
    'connect.scanning': ['Mengimbas beg…', 'Scanning bag…'],
    'connect.devices': ['Peranti terdekat', 'Nearby devices'],
    'connect.tapToPair': ['ketik untuk pasangkan', 'tap to pair'],
    'connect.paired': ['BAG DISAMBUNG', 'PAIRED'],
    'connect.statusTitle': ['Status beg', 'Bag status'],
    'connect.presentOf': ['{a} daripada {b} ada', '{a} of {b} present'],
    'connect.missingN': ['{n} hilang', '{n} missing'],
    'connect.lastSync': ['Imbasan terakhir', 'Last scan'],
    'checklist.title': ['Senarai', 'Checklist'],
    'checklist.subtitle': ['Beg harian · {n} barang', 'Daily bag · {n} items'],
    'checklist.add': ['+ TAMBAH BARANG', '+ ADD ITEM'],
    'checklist.removeHint': [
      'Leret ke kiri untuk buang barang · tekan lama dalam senarai untuk buang dari katalog',
      'Swipe left to remove an item · long-press inside a list to remove from the catalogue',
    ],
    'checklist.missingTag': ['tiada', 'missing'],
    'checklist.presentTag': ['ada', 'present'],
    'checklist.notDetected': ['tidak dikesan dalam beg', 'not detected in bag'],
    'pocket.A': ['Poket A', 'Pocket A'],
    'pocket.B': ['Poket B', 'Pocket B'],
    'pocket.C': ['Poket C', 'Pocket C'],
    'pocket.A.place': ['Poket A · Utama', 'Pocket A · Main'],
    'pocket.B.place': ['Poket B · Depan', 'Pocket B · Front'],
    'pocket.C.place': ['Poket C · Sisi', 'Pocket C · Side'],
    'item.details': ['BUTIRAN TAG', 'TAG DETAILS'],
    'item.category': ['Kategori', 'Category'],
    'item.epc': ['EPC', 'EPC'],
    'item.pocket': ['Poket', 'Pocket'],
    'item.lastRead': ['Bacaan terakhir', 'Last read'],
    'item.neverRead': ['Belum ada bacaan', 'No reading yet'],
    'item.changeLocation': ['TUKAR LOKASI', 'CHANGE LOCATION'],
    'item.remove': ['BUANG BARANG', 'REMOVE ITEM'],
    'remove.title': ['Buang barang?', 'Remove item?'],
    'remove.body': [
      '{name} akan dibuang dari katalog, semua senarai, dan lokasi terakhir. Tidak boleh dibatalkan.',
      '{name} will be removed from the catalogue, all lists and its last-seen location. This cannot be undone.',
    ],
    'remove.confirm': ['BUANG', 'REMOVE'],
    'settings.evRemoved': ['{name} dibuang dari beg', '{name} removed from bag'],
    'item.save': ['SIMPAN', 'SAVE'],
    'cancel': ['BATAL', 'CANCEL'],
    'save': ['SIMPAN', 'SAVE'],
    'missing.title': ['Barang hilang', 'Missing item'],
    'missing.kicker': ['BARANG HILANG', 'MISSING ITEM'],
    'missing.alertTitle': ['Tag hilang {n} saat', 'Tag missing {n} s'],
    'missing.alertBody': ['{name} tidak dikesan di {pocket} · {time}', '{name} not detected in {pocket} · {time}'],
    'missing.lastSeen': ['TERAKHIR DIKESAN · GPS', 'LAST SEEN · GPS'],
    'missing.scanAgain': ['SCAN BAG AGAIN', 'SCAN BAG AGAIN'],
    'missing.openLastSeen': ['BUKA LOKASI TERAKHIR', 'OPEN LAST LOCATION'],
    'lastSeen.title': ['Lokasi terakhir (GPS)', 'Last location (GPS)'],
    'lastSeen.kicker': ['GPS PHONE · ± 15 M', 'PHONE GPS · ± 15 M'],
    'lastSeen.lastSeenAt': ['{name} · terakhir dikesan {time}', '{name} · last seen {time}'],
    'lastSeen.note': [
      'GPS phone — bukan reader beg. Titik ini titik terakhir masa tag hilang.',
      'Phone GPS — not the bag reader. This is the last point when the tag went missing.',
    ],
    'lastSeen.openMaps': ['BUKA DI GOOGLE MAPS', 'OPEN IN GOOGLE MAPS'],
    'lastSeen.update': ['KEMAS KINI LOKASI', 'UPDATE LOCATION'],
    'lastSeen.copied': ['Koordinat disalin. Tampal di Google Maps.', 'Coordinates copied. Paste them into Google Maps.'],
    'lastSeen.pickPocket': ['Pilih poket baharu', 'Choose a new pocket'],
    'lastSeen.saved': ['Lokasi disimpan', 'Location saved'],
    'lists.title': ['Senarai', 'Lists'],
    'lists.kicker': ['SENARAI PACKING', 'PACKING LISTS'],
    'lists.daily': ['Senarai Harian', 'Daily list'],
    'lists.class': ['Senarai Kelas pagi', 'Morning class list'],
    'lists.trip': ['Senarai Perjalanan', 'Trip list'],
    'lists.active': ['aktif', 'active'],
    'lists.itemsN': ['{n} barang', '{n} items'],
    'lists.new': ['+ SENARAI BAHARU', '+ NEW LIST'],
    'lists.newTitle': ['Nama senarai baharu', 'New list name'],
    'lists.empty': ['Tiada senarai lagi', 'No lists yet'],
    'list.add': ['+ TAMBAH BARANG', '+ ADD ITEM'],
    'list.remove': ['Buang dari senarai?', 'Remove from list?'],
    'find.title': ['Cari dalam beg', 'Find in bag'],
    'find.kicker': ['CARI DALAM BEG', 'FIND IN BAG'],
    'find.signalCard': ['Kad isyarat', 'Signal card'],
    'find.strongest': ['ISYARAT TERKUAT · {name}', 'STRONGEST SIGNAL · {name}'],
    'find.hint': [
      'Pegang phone dekat beg, buka zip, dan gerakkan perlahan. Bar penuh = tag paling hampir.',
      'Hold the phone near the bag, open the zip, and move slowly. Full bars = closest tag.',
    ],
    'find.rescan': ['IMBAS SEMULA', 'SCAN AGAIN'],
    'find.pocketMap': ['Peta poket', 'Pocket map'],
    'find.pocketsNote': [
      'Peta poket = bahagian dalam beg. Lokasi GPS (tempat terakhir hilang) di skrin Lokasi terakhir.',
      'Pocket map = parts inside the bag. GPS location (last place seen) is on the Last location screen.',
    ],
    'find.lastLoc': ['Cari lokasi terakhir', 'Find last location'],
    'find.noSignal': ['Belum ada bacaan tag. Tekan IMBAS SEMULA.', 'No tag readings yet. Tap SCAN AGAIN.'],
    'find.noMissing': ['Semua barang ada dalam beg.', 'All items are in the bag.'],
    'find.tagsInPocket': ['{n} tag', '{n} tags'],
    'settings.title': ['Tetapan', 'Settings'],
    'settings.language': ['Bahasa', 'Language'],
    'settings.history': ['SEJARAH', 'HISTORY'],
    'settings.historyEmpty': ['Belum ada rekod imbasan.', 'No scan records yet.'],
    'settings.evScan': ['Imbasan {time} · {a} daripada {b} ada', 'Scan {time} · {a} of {b} present'],
    'settings.evMissing': ['{name} hilang · lokasi disimpan', '{name} missing · location saved'],
    'settings.evAdded': ['{name} ditambah ke senarai', '{name} added to list'],
    'settings.modules': ['MODUL FYP1 (BICS 4321)', 'FYP1 MODULES (BICS 4321)'],
    'settings.m1': ['M1  Aplikasi mudah alih · FYP1', 'M1  Mobile app · FYP1'],
    'settings.m2': ['M2  AI auto-fill nama + kategori · FYP1', 'M2  AI name + category auto-fill · FYP1'],
    'settings.m3': ['M3  RFID reader + BLE · FYP2 (ditangguh)', 'M3  RFID reader + BLE · FYP2 (deferred)'],
    'settings.m4': ['M4–M6  e-paper, kuasa, penutup — FYP2', 'M4–M6  e-paper, power, enclosure — FYP2'],
    'settings.diag': ['DIAGNOSTIK', 'DIAGNOSTICS'],
    'settings.version': ['Versi', 'Version'],
    'settings.bluetooth': ['Bluetooth', 'Bluetooth'],
    'settings.connected': ['Disambung', 'Connected'],
    'settings.disconnected': ['Tidak disambung', 'Disconnected'],
    'settings.lastSync': ['Sync terakhir', 'Last sync'],
    'settings.never': ['Belum ada', 'Never'],
    'settings.mock': ['Mod data palsu (ujian)', 'Mock data mode (test)'],
    'settings.aboutTitle': ['TENTANG APP', 'ABOUT THE APP'],
    'settings.about': [
      'BagSense ialah app companion untuk beg pintar. FYP1 fokus pada app (M1) dan auto-fill nama + kategori dengan AI (M2). Modul RFID (YRM100 + ESP32-S3, M3) ditangguh ke FYP2.',
      'BagSense is a companion app for a smart bag. FYP1 focuses on the app (M1) and AI name + category auto-fill (M2). The RFID module (YRM100 + ESP32-S3, M3) is deferred to FYP2.',
    ],
    'settings.tourReplay': ['Ulang tour 4 langkah', 'Replay 4-step tour'],
    'settings.langNote': [
      'Tukar bahasa antara BM dan EN.',
      'Switch language between BM and EN.',
    ],
    'add.title': ['Tambah barang', 'Add item'],
    'add.kicker': ['TAMBAH BARANG', 'ADD ITEM'],
    'add.name': ['Nama barang', 'Item name'],
    'add.nameHint': ['cth. Charger', 'e.g. Charger'],
    'add.category': ['Kategori', 'Category'],
    'add.pocket': ['Poket', 'Pocket'],
    'add.save': ['SIMPAN BARANG', 'SAVE ITEM'],
    'add.aiBtn': ['Ambil gambar — AI isi nama & kategori', 'Take a photo — AI fills name & category'],
    'add.aiNeeds': ['AI auto-fill (M2) memerlukan sambungan API. Tetapkan endpoint dalam build; buat masa ini isi nama secara manual.', 'AI auto-fill (M2) needs the API endpoint set at build time; for now enter the name manually.'],
    'add.aiBusy': ['AI sedang membaca gambar…', 'AI is reading the photo…'],
    'add.aiPickTitle': ['Pilih gambar untuk AI', 'Choose a photo for AI'],
    'add.aiCamera': ['Ambil gambar (kamera)', 'Take a photo (camera)'],
    'add.aiGallery': ['Pilih dari galeri', 'Pick from gallery'],
    'add.aiCandidates': ['Cadangan AI (pilih satu jika perlu)', 'AI suggestions (pick one if needed)'],
    'add.aiError': ['AI gagal — isi manual atau cuba lagi.', 'AI failed — fill it in manually or try again.'],
    'add.needName': ['Sila isi nama barang.', 'Please enter the item name.'],
    'cat.Elektronik': ['Elektronik', 'Electronics'],
    'cat.Dokumen': ['Dokumen', 'Documents'],
    'cat.Buku': ['Buku', 'Books'],
    'cat.Pakaian': ['Pakaian', 'Clothing'],
    'cat.Makanan/Minuman': ['Makanan/Minuman', 'Food/Drink'],
    'cat.Lain-lain': ['Lain-lain', 'Others'],
    'tour.1': [
      'Tekan SCAN setiap kali nak semak barang dalam beg.',
      'Tap SCAN whenever you want to check the items in your bag.',
    ],
    'tour.2': [
      'Titik hijau = barang ada dalam beg. Merah = hilang.',
      'Green dot = item is in the bag. Red = missing.',
    ],
    'tour.3': [
      'Bila tag hilang, app simpan lokasi terakhir ikut GPS phone.',
      "When a tag goes missing, the app saves the last location from the phone's GPS.",
    ],
    'tour.4': [
      'Tekan sini untuk buka lokasi dalam Google Maps.',
      'Tap here to open the location in Google Maps.',
    ],
    'tour.skip': ['Langkau', 'Skip'],
    'tour.next': ['Seterusnya', 'Next'],
    'tour.done': ['Siap', 'Done'],
    'common.back': ['Kembali', 'Back'],
    'common.now': ['Sekarang', 'Now'],
    'common.today': ['hari ini', 'today'],
    'common.yesterday': ['Semalam', 'Yesterday'],
  };

  static String t(String key, String lang, {Map<String, String>? args}) {
    final List<String>? v = _s[key];
    String out = v == null ? key : (lang == en ? v[1] : v[0]);
    if (args != null) {
      for (final MapEntry<String, String> e in args.entries) {
        out = out.replaceAll('{${e.key}}', e.value);
      }
    }
    return out;
  }

  static String categoryLabel(String categoryKey, String lang) {
    final String k = 'cat.$categoryKey';
    return _s.containsKey(k) ? t(k, lang) : categoryKey;
  }

  /// Short clock string (e.g. 09:41) from an event time: today -> HH:mm,
  /// earlier -> "1 Dis" style short date (BM) or "1 Dec" (EN).
  static String timeLabel(DateTime t, String lang, {DateTime? now}) {
    final DateTime n = now ?? DateTime.now();
    final bool sameDay = t.year == n.year && t.month == n.month && t.day == n.day;
    final String hh = t.hour.toString().padLeft(2, '0');
    final String mm = t.minute.toString().padLeft(2, '0');
    if (sameDay) return '$hh:$mm';
    const List<String> bmBulan = ['Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul', 'Ogo', 'Sep', 'Okt', 'Nov', 'Dis'];
    const List<String> enMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final String bulan = (lang == en ? enMonths : bmBulan)[t.month - 1];
    return '${t.day} $bulan · $hh:$mm';
  }
}
