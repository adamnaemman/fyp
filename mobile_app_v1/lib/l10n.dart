/// BagSense two-language strings (BM / EN).
///
/// Every string on FigCraft v5 (BM page + EN page) lives here, keyed so each
/// screen switches language together when the user taps BM / EN in Settings.
class L {
  static const String bm = 'BM';
  static const String en = 'EN';

  static const Map<String, List<String>> _s = <String, List<String>>{
    // key: [BM, EN]
    // ---------------------------------------------------------------- tabs
    'tab.beg': <String>['Beg', 'Bag'],
    'tab.lists': <String>['Senarai', 'Lists'],
    'tab.find': <String>['Cari', 'Find'],
    'tab.settings': <String>['Tetapan', 'Settings'],

    // ---------------------------------------------------------------- splash / welcome
    'tagline': <String>[
      'Tahu apa dalam beg, dan di mana terakhir nampak.',
      "Know what's in your bag, and where it was last seen.",
    ],
    'kicker.smartbag': <String>['BEG PINTAR  ·  RFID UHF', 'SMART BAG  ·  UHF RFID'],
    'splash.footer': <String>['BagSense  ·  FYP1  ·  BICS 4321', 'BagSense  ·  FYP1  ·  BICS 4321'],
    'welcome.how': <String>['CARA GUNA · 3 LANGKAH', 'HOW TO USE · 3 STEPS'],
    'welcome.s1.t': <String>['Tambah barang', 'Add item'],
    'welcome.s1.s': <String>[
      'Ambil gambar — AI isi nama & kategori',
      'Take a photo — AI fills name & category',
    ],
    'welcome.s2.t': <String>['Imbas beg', 'Scan bag'],
    'welcome.s2.s': <String>['App tunjuk barang ada atau hilang', 'App shows items present or missing'],
    'welcome.s3.t': <String>['Cari lokasi terakhir', 'Find last location'],
    'welcome.s3.s': <String>['GPS phone simpan titik terakhir barang', "Phone GPS saves the item's last point"],
    'welcome.start': <String>['MULA SEKARANG', 'GET STARTED'],
    'welcome.next': <String>['SETERUSNYA', 'NEXT'],
    'welcome.skip': <String>['LANGKAU', 'SKIP'],
    // onboarding page 2 — AI & privacy
    'welcome.ai.kicker': <String>['AI & PRIVASI', 'AI & PRIVACY'],
    'welcome.ai.s1.t': <String>['Gambar barang (auto-fill)', 'Item photo (auto-fill)'],
    'welcome.ai.s1.s': <String>[
      'Dihantar ke perkhidmatan AI melalui proksi BagSense untuk kenal pasti nama & kategori.',
      'Sent to the AI service through the BagSense proxy to identify the name & category.',
    ],
    'welcome.ai.s2.t': <String>['Mesej Assistant', 'Assistant message'],
    'welcome.ai.s2.s': <String>[
      'Dihantar ke perkhidmatan AI melalui proksi BagSense untuk dijawab.',
      'Sent to the AI service through the BagSense proxy to be answered.',
    ],
    'welcome.ai.s3.t': <String>['Data lain kekal dalam phone', 'Everything else stays on the phone'],
    'welcome.ai.s3.s': <String>[
      'Senarai, poket, lokasi terakhir dan sejarah imbasan tidak dihantar ke AI.',
      'Lists, pockets, last-seen locations and scan history are never sent to the AI.',
    ],
    // onboarding page 3 — permissions summary
    'welcome.perm.kicker': <String>['KEBENARAN', 'PERMISSIONS'],
    'welcome.perm.s1.t': <String>['Bluetooth · Peranti berdekatan', 'Bluetooth · Nearby devices'],
    'welcome.perm.s1.s': <String>[
      'Untuk sambung ke beg dan baca tag RFID dalam beg.',
      'To connect to the bag and read the RFID tags inside it.',
    ],
    'welcome.perm.s2.t': <String>['Lokasi (GPS)', 'Location (GPS)'],
    'welcome.perm.s2.s': <String>[
      'Untuk simpan lokasi terakhir bila barang hilang semasa imbasan.',
      'To save the last location when an item goes missing during a scan.',
    ],

    // ---------------------------------------------------------------- 0a permissions
    'perm.title': <String>['Izin akses', 'Permissions'],
    'perm.sub': <String>['BagSense perlukan 2 kebenaran', 'BagSense needs 2 permissions'],
    'perm.bt': <String>['Peranti berdekatan', 'Nearby devices'],
    'perm.bt.sub': <String>['Sambung ke beg (Bluetooth)', 'Connect to bag (Bluetooth)'],
    'perm.active': <String>['AKTIF', 'ACTIVE'],
    'perm.gps': <String>['Lokasi (GPS)', 'Location (GPS)'],
    'perm.gps.sub': <String>['Simpan lokasi terakhir', 'Save last location'],
    'perm.camera': <String>['Kamera', 'Camera'],
    'perm.camera.sub': <String>['Ambil gambar barang (AI)', 'Photograph items (AI)'],
    'perm.notif': <String>['Pemberitahuan', 'Notifications'],
    'perm.notif.sub': <String>['Alert barang hilang', 'Missing-item alerts'],
    'perm.needed': <String>['PERLU', 'NEEDED'],
    'perm.why': <String>['KENAPA PERLU?', 'WHY NEEDED?'],
    'perm.why.body': <String>[
      'Bluetooth untuk baca tag dalam beg. GPS untuk simpan lokasi terakhir bila barang hilang.',
      'Bluetooth reads tags in the bag. GPS saves the last location when an item goes missing.',
    ],
    'perm.granted': <String>['DIBERIKAN', 'GRANTED'],
    'perm.denied': <String>['DITOLAK', 'DENIED'],
    'perm.notNeeded': <String>['TIDAK DIPERLUKAN', 'NOT NEEDED'],
    'perm.stayNote': <String>[
      'Barang, senarai, checkpoint dan sejarah kekal dalam phone. Hanya gambar barang (auto-fill) atau mesej Assistant dihantar melalui proksi BagSense apabila anda guna ciri itu.',
      'Items, lists, checkpoints and history stay on the phone. Only an item photo (auto-fill) or an Assistant message is sent via the BagSense proxy when you use those features.',
    ],
    'perm.allowAll': <String>['BENARKAN SEMUA', 'ALLOW ALL'],
    'perm.notNow': <String>['NANTI SAHAJA', 'NOT NOW'],

    // ---------------------------------------------------------------- 0c system permission (Android dialog replica)
    'sys.title': <String>['Izin sistem', 'System permission'],
    'sys.sub': <String>['Dialog Android · lokasi', 'Android dialog · location'],
    'sys.q': <String>[
      'Benarkan BagSense akses lokasi peranti ini?',
      "Allow BagSense to access this device's location?",
    ],
    'sys.body': <String>[
      'Lokasi digunakan untuk simpan titik terakhir barang bila tag hilang.',
      "Location is used to save the item's last point when its tag goes missing.",
    ],
    'sys.precise': <String>['Tepat', 'Precise'],
    'sys.approx': <String>['Anggaran', 'Approximate'],
    'sys.whileUsing': <String>['SEMASA APP DIGUNAKAN', 'WHILE USING THE APP'],
    'sys.onlyThis': <String>['HANYA KALI INI', 'ONLY THIS TIME'],
    'sys.deny': <String>['TIDAK BENARKAN', "DON'T ALLOW"],
    'sys.noteTitle': <String>['NOTA', 'NOTE'],
    'sys.noteBody': <String>[
      'Dialog ini dipaparkan oleh Android. App tunjuk skrin 0a dahulu untuk terangkan kenapa lokasi diperlukan.',
      'This dialog is shown by Android. The app shows screen 0a first to explain why location is needed.',
    ],

    // ------------------------------------------- permissions (real status, phase 0.5)
    'perm.askNote': <String>[
      'Android akan tanya untuk setiap izin. Pilih "While using the app" atau "Only this time", kemudian Allow.',
      'Android will ask for each permission. Pick "While using the app" or "Only this time", then Allow.',
    ],
    'perm.openSettings': <String>['BUKA TETAPAN', 'OPEN SETTINGS'],
    'perm.tryAgain': <String>['CUBA LAGI', 'TRY AGAIN'],
    'perm.close': <String>['TUTUP', 'CLOSE'],
    'perm.limited': <String>['ANGGARAN', 'APPROXIMATE'],
    'perm.required': <String>['PERLU', 'NEEDED'],
    'perm.simNote': <String>[
      'Mod simulator — izin Nearby devices tidak diperlukan.',
      'Simulator mode — Nearby devices permission is not required.',
    ],
    'perm.block.nearby.t': <String>[
      'Izin Peranti berdekatan diperlukan',
      'Nearby devices permission needed',
    ],
    'perm.block.nearby.b': <String>[
      'BagSense membaca tag dalam beg melalui Bluetooth. Benarkan "Peranti berdekatan" supaya boleh sambung ke beg.',
      'BagSense reads the tags in the bag over Bluetooth. Allow "Nearby devices" so it can connect to the bag.',
    ],
    'perm.block.location.t': <String>[
      'Izin lokasi diperlukan',
      'Location permission needed',
    ],
    'perm.block.location.b': <String>[
      'Lokasi digunakan untuk simpan titik terakhir bila barang hilang. Tanpa izin ini, lokasi terakhir tidak dapat disimpan.',
      'Location is used to save the last point when an item goes missing. Without it, the last location cannot be saved.',
    ],
    'perm.block.camera.t': <String>[
      'Izin kamera diperlukan',
      'Camera permission needed',
    ],
    'perm.block.camera.b': <String>[
      'Kamera digunakan untuk ambil gambar barang untuk AI. Tanpa izin ini, anda masih boleh pilih dari galeri atau isi borang secara manual.',
      'The camera is used to photograph items for the AI. Without it you can still pick from the gallery or fill the form manually.',
    ],
    'perm.block.notifications.t': <String>[
      'Izin pemberitahuan diperlukan',
      'Notification permission needed',
    ],
    'perm.block.notifications.b': <String>[
      'Pemberitahuan memberitahu anda apabila barang hilang selepas imbasan.',
      'Notifications tell you when an item is missing after a scan.',
    ],
    'sys.subReal': <String>['Status kebenaran sebenar', 'Real permission status'],
    'sys.continue': <String>['TERUSKAN', 'CONTINUE'],
    'sys.grant': <String>['BENARKAN', 'ALLOW'],
    'sys.cameraNote': <String>[
      'Diminta bila anda tekan ambil gambar di skrin Semakan AI.',
      'Asked when you tap take photo on the AI Review screen.',
    ],
    'sys.notifNote': <String>[
      'Diminta bila anda hidupkan alert barang hilang.',
      'Asked when you turn on missing-item alerts.',
    ],
    'sys.simNote': <String>[
      'Mod simulator — tiada izin sebenar diperlukan.',
      'Simulator mode — no real permission needed.',
    ],
    'sys.approxTitle': <String>['LOKASI ANGGARAN', 'APPROXIMATE LOCATION'],
    'sys.approxBody': <String>[
      'Anda pilih Anggaran. Lokasi terakhir boleh tersasar lebih 1 km. Untuk ketepatan, buka Tetapan dan pilih Tepat.',
      'You chose Approximate. The last location can be off by more than 1 km. For accuracy, open Settings and pick Precise.',
    ],
    'lastSeen.approxWarn': <String>[
      'Lokasi anggaran — boleh tersasar lebih 1 km.',
      'Approximate location — can be off by more than 1 km.',
    ],
    'lastSeen.unavailableT': <String>['Lokasi tidak tersedia', 'Location unavailable'],
    'lastSeen.unavailableB': <String>[
      'Izin lokasi ditolak atau tiada isyarat GPS semasa checkpoint disimpan.',
      'Location permission was denied or there was no GPS fix when the checkpoint was saved.',
    ],

    // ---------------------------------------------------------------- 0d bluetooth off
    'bt.title': <String>['Bluetooth mati', 'Bluetooth off'],
    'bt.sub': <String>['Perlu hidup untuk sambung ke beg', 'Needs to be on to connect to the bag'],
    'bt.heading': <String>[
      'Bluetooth & lokasi perlu dihidupkan',
      'Bluetooth & location need to be on',
    ],
    'bt.body': <String>[
      'Tanpa Bluetooth, app tak dapat baca tag dalam beg.',
      'Without Bluetooth, the app cannot read the tags in the bag.',
    ],
    'bt.how': <String>['CARA HIDUPKAN', 'HOW TO TURN ON'],
    'bt.s1.t': <String>['Buka Tetapan phone', 'Open phone Settings'],
    'bt.s1.s': <String>['Tarikan dari atas atau ikon gear', 'Swipe down or tap the gear icon'],
    'bt.s2.t': <String>['Bluetooth › On', 'Bluetooth › On'],
    'bt.s2.s': <String>['Lokasi › Benarkan untuk BagSense', 'Location › Allow for BagSense'],
    'bt.s3.t': <String>['Balik ke BagSense', 'Return to BagSense'],
    'bt.s3.s': <String>['Tekan Cuba Semula di bawah', 'Tap Try Again below'],
    'bt.open': <String>['BUKA TETAPAN', 'OPEN SETTINGS'],
    'bt.retry': <String>['CUBA SEMULA', 'TRY AGAIN'],

    // ---------------------------------------------------------------- 1 / 4 connect
    'connect.subtitle': <String>['Beg pintar · RFID', 'Smart bag · RFID'],
    'connect.notConnected': <String>['Bag belum disambung', 'Bag not connected'],
    'connect.notConnectedHint': <String>['ketik untuk pasangkan', 'tap to pair'],
    'connect.connected': <String>['Beg disambung', 'Bag connected'],
    'connect.connectedHint': <String>['paired · isyarat kuat', 'paired · strong signal'],
    'connect.scanBtn': <String>['SCAN FOR BAGSENSE', 'SCAN FOR BAGSENSE'],
    'connect.paired': <String>['paired', 'paired'],

    // ---------------------------------------------- Phase 2: Beg tab + Cari hub
    'beg.scanNow': <String>['IMBAS SEKARANG', 'SCAN NOW'],
    'beg.disconnect': <String>['PUTUS SAMBUNGAN', 'DISCONNECT'],
    'beg.listKicker': <String>['SENARAI AKTIF', 'ACTIVE LIST'],
    'beg.battery': <String>['Bateri beg {p}% · simulasi', 'Bag battery {p}% · simulated'],
    'beg.timeoutTitle': <String>['Beg tidak menjawab', 'The bag did not answer'],
    'beg.timeoutBody': <String>[
      'Tiada jawapan dalam 6 saat. Pastikan beg berhampiran dan cuba lagi.',
      'No answer within 6 seconds. Make sure the bag is nearby and try again.',
    ],
    'beg.searchTimeoutT': <String>['Beg tidak dijumpai', 'Bag not found'],
    'beg.searchTimeoutB': <String>[
      'Tiada peranti BagSense dikesan. Pastikan Bluetooth hidup dan beg berhampiran.',
      'No BagSense device detected. Make sure Bluetooth is on and the bag is nearby.',
    ],
    'findHub.sub': <String>['Cari · peta poket · lokasi · sejarah', 'Find · pocket map · location · history'],
    'findHub.findSub': <String>['Isyarat tag paling kuat', 'Strongest tag signal'],
    'findHub.pocketSub': <String>['Peta poket dalam beg', 'Pocket map inside the bag'],
    'findHub.lastSub': <String>['Titik GPS terakhir barang', 'Last GPS checkpoint per item'],
    'findHub.historySub': <String>['Log imbasan · GPS · tag', 'Scan log · GPS · tags'],
    'checkpoints.sub': <String>['Checkpoint GPS ikut barang', 'GPS checkpoints per item'],
    'checkpoints.empty': <String>['Belum ada checkpoint GPS.', 'No GPS checkpoints yet.'],
    'missing.othersT': <String>['{n} barang lain hilang', '{n} other items missing'],
    'missing.othersHint': <String>['Tekan untuk lihat lokasi barang ini', 'Tap to see this item\'s location'],
    'foreign.bannerT': <String>['Tag asing dikesan semasa imbasan', 'Foreign tag detected during the scan'],
    'foreign.bannerBtn': <String>['SEMAK TAG ASING', 'REVIEW FOREIGN TAG'],
    'status.scanTimeout': <String>['Tiada jawapan daripada beg.', 'No answer from the bag.'],
    'dev.lastAgo': <String>['terakhir {t}', 'last {t}'],
    'dev.minAgo': <String>['{n} min lalu', '{n} min ago'],
    // ------------------------------------------------- nearby bags (P3/P4)
    'nearby.title': <String>['BEG BERDEKATAN', 'NEARBY BAGS'],
    'nearby.inRange': <String>['Dalam julat', 'In range'],
    'nearby.refresh': <String>['Muat semula senarai beg', 'Refresh nearby bags'],
    'nearby.rename': <String>['Namakan semula', 'Rename'],
    'nearby.forget': <String>['Lupakan', 'Forget'],
    'nearby.renameTitle': <String>['Nama untuk beg ini', 'Name this bag'],
    'nearby.renameHint': <String>['cth. Beg kuliah', 'e.g. Class bag'],
    'nearby.save': <String>['SIMPAN', 'SAVE'],
    'nearby.cancel': <String>['BATAL', 'CANCEL'],
    // ------------------------------------------------- add-item suggestions (F9)
    'suggest.title': <String>['CADANGAN UNTUK ANDA', 'SUGGESTED FOR YOU'],
    'suggest.basedOn': <String>['Berdasarkan barang yang kerap anda bawa', 'Based on items you often carry'],
    'suggest.starter': <String>['Barang permulaan popular', 'Popular starter items'],
    'suggest.dismiss': <String>['Buangkan cadangan', 'Dismiss suggestion'],

    // ---------------------------------------------------------------- 1b searching
    'searching.title': <String>['Mencari beg', 'Searching for bag'],
    'searching.sub': <String>['Pastikan beg dihidupkan · dekat phone', 'Make sure the bag is on · near the phone'],
    'searching.body': <String>['Mencari {name}…', 'Searching for {name}…'],
    'searching.anyName': <String>['beg BagSense', 'a BagSense bag'],
    'searching.sub2': <String>['Mengimbas isyarat Bluetooth berdekatan.', 'Scanning nearby Bluetooth signals.'],
    'searching.notFound': <String>['TAK JUMPA?', 'NOT FOUND?'],
    'searching.tip1': <String>['• Pastikan bateri beg cukup.', '• Make sure the bag battery is charged.'],
    'searching.tip2': <String>['• Bawa phone dalam 1 m dari beg.', '• Keep the phone within 1 m of the bag.'],
    'searching.tip3': <String>[
      '• Tekan butang pada beg sekali (kalau ada).',
      '• Press the button on the bag once (if any).',
    ],
    'searching.retry': <String>['CUBA SEMULA', 'TRY AGAIN'],
    'searching.cancel': <String>['BATAL', 'CANCEL'],

    // ---------------------------------------------------------------- 2 checklist
    'checklist.bagTitle': <String>['Beg harian', 'Daily bag'],
    'checklist.scanSub': <String>['Imbasan {time} · {n} barang', 'Scan {time} · {n} items'],
    'checklist.status': <String>['Status beg', 'Bag status'],
    'checklist.presentOf': <String>['{a} daripada {b} ada', '{a} of {b} present'],
    'checklist.missing': <String>['tiada', 'missing'],
    'checklist.present': <String>['hadir', 'present'],
    'checklist.add': <String>['+ TAMBAH BARANG', '+ ADD ITEM'],
    'checklist.noMissing': <String>['Semua barang ada dalam beg.', 'All items are in the bag.'],

    // ---------------------------------------------------------------- pockets / categories
    'pocket.A': <String>['Poket A', 'Pocket A'],
    'pocket.B': <String>['Poket B', 'Pocket B'],
    'pocket.C': <String>['Poket C', 'Pocket C'],
    'pocket.A.place': <String>['Poket A · Utama', 'Pocket A · Main'],
    'pocket.B.place': <String>['Poket B · Depan', 'Pocket B · Front'],
    'pocket.C.place': <String>['Poket C · Sisi', 'Pocket C · Side'],
    'pocket.A.short': <String>['A · Utama', 'A · Main'],
    'pocket.B.short': <String>['B · Depan', 'B · Front'],
    'pocket.C.short': <String>['C · Sisi', 'C · Side'],
    'cat.Elektronik': <String>['Elektronik', 'Electronics'],
    'cat.Dokumen': <String>['Dokumen', 'Documents'],
    'cat.Buku': <String>['Buku', 'Books'],
    'cat.Pakaian': <String>['Pakaian', 'Clothing'],
    'cat.Makanan/Minuman': <String>['Makanan/Minuman', 'Food/Drink'],
    'cat.Lain-lain': <String>['Lain-lain', 'Others'],
    'cat.Lain': <String>['Lain', 'Other'],

    // ---------------------------------------------------------------- 2a pocket map
    'pocketMap.title': <String>['Peta poket', 'Pocket map'],
    'pocketMap.sub': <String>['Lokasi dalam beg · bukan GPS', 'Location inside the bag · not GPS'],
    'pocketMap.updated': <String>['{n} tag · imbasan {time}', '{n} tags · scan {time}'],
    'pocketMap.noteTitle': <String>['POKET vs GPS', 'POCKET vs GPS'],
    'pocketMap.noteBody': <String>[
      "Peta poket = bahagian dalam beg. Tekan barang yang dikesan untuk tukar poketnya. Lokasi GPS (tempat terakhir dikesan) ada di skrin 'Lokasi terakhir'.",
      "Pocket map = parts inside the bag. Tap a detected item to change its pocket. GPS location (the last place it was detected) is on the 'Last location' screen.",
    ],

    // ---------------------------------------------------------------- 2b tag details
    'item.title': <String>['Butiran tag', 'Tag details'],
    'item.sub': <String>['{name} · tag {short}', '{name} · tag {short}'],
    'item.kind': <String>['Tag RFID UHF pasif', 'Passive UHF RFID tag'],
    'item.registered': <String>['Didaftar {date}', 'Registered {date}'],
    'item.locInBag': <String>['LOKASI DALAM BEG', 'LOCATION IN BAG'],
    'item.savedToday': <String>['Disimpan {time} hari ini', 'Saved {time} today'],
    'item.savedOn': <String>['Disimpan {date}', 'Saved {date}'],
    'item.locNote': <String>[
      'Ditetapkan oleh awak untuk poket dalam beg. Tempat terakhir hilang dicatat automatik guna GPS phone.',
      "Set by you for the pocket inside the bag. The last-seen place is recorded automatically using the phone's GPS.",
    ],
    'item.historyN': <String>['SEJARAH LOKASI · {n}', 'LOCATION HISTORY · {n}'],
    'item.historyToday': <String>['hari ini {time}', 'today {time}'],
    'item.change': <String>['TUKAR LOKASI', 'CHANGE LOCATION'],

    // ---------------------------------------------------------------- 2c change location
    'change.title': <String>['Tukar lokasi', 'Change location'],
    'change.sub': <String>['{name} · pilih poket baharu', '{name} · choose a new pocket'],
    'change.A.desc': <String>['Bahagian utama · zip · {n} tag', 'Main compartment · zip · {n} tags'],
    'change.B.desc': <String>['Poket hadapan · {n} tag', 'Front pocket · {n} tags'],
    'change.C.desc': <String>['Poket sisi kiri · {n} tag', 'Left side pocket · {n} tags'],
    'change.noteTitle': <String>['NOTA', 'NOTE'],
    'change.note': <String>[
      'Poket disimpan dalam app. Lokasi GPS dicatat berasingan bila tag berhenti dikesan. Selepas awak tekan Simpan, beg akan dirujuk ke poket ini untuk tag {name}.',
      'Pockets are saved in the app. GPS location is recorded separately when a tag stops being detected. After you tap Save, the bag will refer to this pocket for the {name} tag.',
    ],
    'change.save': <String>['SIMPAN LOKASI', 'SAVE LOCATION'],

    // ---------------------------------------------------------------- 2d location saved
    'locSaved.title': <String>['Lokasi disimpan', 'Location saved'],
    'locSaved.sub': <String>['{name} · {pocket}', '{name} · {pocket}'],
    'locSaved.nowIn': <String>['kini di {pocket}', 'now in {pocket}'],
    'locSaved.summary': <String>['RINGKASAN', 'SUMMARY'],
    'locSaved.before': <String>['Sebelum ini', 'Before'],
    'locSaved.now': <String>['Sekarang', 'Now'],
    'locSaved.saved': <String>['Disimpan', 'Saved'],
    'locSaved.at': <String>['{time} · hari ini', '{time} · today'],
    'locSaved.note': <String>[
      'Kali seterusnya beg diimbas, app akan cari tag {name} di Poket {p}. Peta poket dikemas kini serta-merta.',
      'Next time the bag is scanned, the app will look for the {name} tag in Pocket {p}. The pocket map updates immediately.',
    ],
    'locSaved.done': <String>['SELESAI', 'DONE'],
    'locSaved.again': <String>['TUKAR LAGI', 'CHANGE AGAIN'],

    // ---------------------------------------------------------------- 2e history
    'history.title': <String>['Sejarah', 'History'],
    'history.sub': <String>['Log imbasan · GPS · tag', 'Scan log · GPS · tags'],
    'history.all': <String>['Semua', 'All'],
    'history.scan': <String>['Imbasan', 'Scan'],
    'history.location': <String>['Lokasi', 'Location'],
    'history.tag': <String>['Tag', 'Tag'],
    'history.todayHeader': <String>['HARI INI · {date}', 'TODAY · {date}'],
    'history.yesterdayHeader': <String>['SEMALAM · {date}', 'YESTERDAY · {date}'],
    'history.scanClosed': <String>['Imbasan · zip ditutup', 'Scan · zip closed'],
    'history.scanOpen': <String>['Imbasan · zip dibuka', 'Scan · zip opened'],
    'history.scanMissing': <String>[
      '{time} · {name} tidak dikesan di {pocket}',
      '{time} · {name} not detected in {pocket}',
    ],
    'history.scanCount': <String>['{time} · {a} of {b} present', '{time} · {a} of {b} present'],
    'history.lastLoc': <String>['Lokasi terakhir (GPS)', 'Last location (GPS)'],
    'history.lastLocDetail': <String>['{name} · {place} · ±{m} m', '{name} · {place} · ±{m} m'],
    'history.tagRegistered': <String>['Tag didaftar', 'Tag registered'],
    'history.missingN': <String>['{n} hilang', '{n} missing'],
    'history.complete': <String>['Lengkap', 'Complete'],
    'history.export': <String>['EKSPORT LOG (CSV)', 'EXPORT LOG (CSV)'],
    'history.exported': <String>['Log CSV disalin ke clipboard.', 'CSV log copied to clipboard.'],
    'history.pocketChanged': <String>['Lokasi tag dikemas kini', 'Tag location updated'],
    'history.removed': <String>['Barang dibuang', 'Item removed'],

    // ---------------------------------------------------------------- 3 / 2f GPS
    'lastSeen.title': <String>['Lokasi terakhir', 'Last location'],
    'lastSeen.sub': <String>['{name} · GPS phone · ± {m} m', '{name} · phone GPS · ± {m} m'],
    'lastSeen.kicker': <String>['GPS PHONE · ± {m} M', 'GPS PHONE · ± {m} M'],
    'lastSeen.coordsKicker': <String>['KOORDINAT TERSIMPAN', 'SAVED COORDINATES'],
    'lastSeen.lat': <String>['Latitud', 'Latitude'],
    'lastSeen.lng': <String>['Longitud', 'Longitude'],
    'lastSeen.accuracy': <String>['Ketepatan', 'Accuracy'],
    'lastSeen.recorded': <String>['Direkod {time}', 'Recorded {time}'],
    'lastSeen.lastSeenKicker': <String>['TERAKHIR DIKESAN', 'LAST SEEN'],
    'lastSeen.missing': <String>['hilang', 'missing'],
    'lastSeen.lastScanRow': <String>['Imbasan terakhir', 'Last scan'],
    'lastSeen.limits': <String>['HAD GPS', 'GPS LIMITS'],
    'lastSeen.limitsBody': <String>[
      'GPS tahu tempat sahaja — dalam bangunan ±15–30 m. Lokasi kekal titik terakhir walaupun beg bergerak.',
      'GPS knows the place only — indoors ±15–30 m. The location stays as the last point even if the bag moves.',
    ],
    'lastSeen.openMaps': <String>['BUKA DI GOOGLE MAPS', 'OPEN IN GOOGLE MAPS'],
    'lastSeen.scanAgain': <String>['IMBAS SEMULA', 'SCAN AGAIN'],
    'lastSeen.copied': <String>[
      'Koordinat disalin. Tampal di Google Maps.',
      'Coordinates copied. Paste them into Google Maps.',
    ],
    'lastSeen.noRecordT': <String>['Tiada lokasi direkodkan', 'No location recorded'],
    'lastSeen.noRecordB': <String>[
      'Tiada titik GPS untuk barang ini. Lokasi disimpan automatik bila tag hilang semasa imbasan.',
      'No GPS point for this item. A location is saved automatically when the tag goes missing during a scan.',
    ],
    'lastSeen.permOffT': <String>['Kebenaran lokasi dimatikan', 'Location permission is off'],
    'lastSeen.permOffB': <String>[
      'Hidupkan kebenaran lokasi di Tetapan supaya lokasi terakhir boleh direkod dan dipaparkan.',
      'Turn on location permission in Settings so the last location can be recorded and shown.',
    ],
    'lastSeen.permOffWarn': <String>[
      'Kebenaran lokasi dimatikan — tiada lokasi baharu akan direkod.',
      'Location permission is off — no new location will be recorded.',
    ],
    'lastSeen.noneYet': <String>[
      'Belum ada titik GPS untuk tag ini. Lokasi disimpan bila tag hilang semasa imbasan.',
      'No GPS checkpoint for this tag yet. A location is saved when the tag goes missing during a scan.',
    ],

    // ---------------------------------------------------------------- 2h find in bag
    'find.title': <String>['Cari dalam beg', 'Find in bag'],
    'find.sub': <String>['Isyarat tag · {name}', 'Tag signal · {name}'],
    'find.strongestKicker': <String>['ISYARAT TERKUAT · {name}', 'STRONGEST SIGNAL · {name}'],
    'find.near': <String>['Dekat', 'Near'],
    'find.strong': <String>['Isyarat kuat', 'Strong signal'],
    'find.rssiNote': <String>[
      'Isyarat diukur oleh reader UHF di dalam beg, bukan oleh phone. Isyarat lebih kuat mencadangkan tag lebih dekat dengan antena reader — panduan kasar sahaja.',
      'Signal is measured by the UHF reader inside the bag, not by the phone. A stronger signal suggests the tag is nearer the reader antenna — a rough guide only.',
    ],
    'find.allTags': <String>['SEMUA TAG · {n}', 'ALL TAGS · {n}'],
    'find.level.near': <String>['dekat', 'near'],
    'find.level.medium': <String>['sederhana', 'medium'],
    'find.level.far': <String>['jauh', 'far'],
    'find.level.none': <String>['tiada', 'missing'],
    'find.missingPill': <String>['hilang', 'missing'],
    'find.howTitle': <String>['CARA GUNA', 'HOW TO USE'],
    'find.howBody': <String>[
      'Buka zip dan jalankan imbasan. Bar penuh = bacaan lebih kuat, jadi tag berkemungkinan lebih dekat dengan antena reader. Semak poket untuk kedudukan sebenar.',
      'Open the zip and run a scan. Full bars = a stronger reading, so the tag is likely nearer the reader antenna. Check the pocket for the exact position.',
    ],
    'find.rescan': <String>['IMBAS SEMULA', 'SCAN AGAIN'],
    'find.noSignal': <String>['Belum ada bacaan tag. Tekan IMBAS SEMULA.', 'No tag readings yet. Tap SCAN AGAIN.'],
    'find.nothingDetected': <String>['Tiada tag dikesan dalam beg.', 'No tags detected in the bag.'],
    'find.lastSeen': <String>['Terakhir dikesan {time}', 'Last seen {time}'],
    'find.scanNeedsBag': <String>[
      'Beg belum disambung. Sambung di tab Beg dahulu.',
      'Bag not connected. Connect in the Bag tab first.',
    ],
    // Find home summary + states (shared by every Find screen)
    'find.summaryKicker': <String>['STATUS CARIAN', 'FIND STATUS'],
    'find.summaryMissing': <String>['{n} barang hilang', '{n} items missing'],
    'find.summaryAllOk': <String>['Semua barang dikesan', 'All items detected'],
    'find.summaryLastScan': <String>['Imbasan terakhir {time}', 'Last scan {time}'],
    'find.summaryNoScan': <String>['Belum ada imbasan disimpan', 'No saved scan yet'],
    'find.scanning': <String>['Mengimbas beg…', 'Scanning bag…'],
    'find.notConnected': <String>['Beg belum disambung', 'Bag not connected'],
    'find.notConnectedBody': <String>[
      'Data ini dari imbasan terakhir yang disimpan. Sambung ke beg di tab Beg untuk mengimbas semula.',
      'This data is from the last saved scan. Connect to the bag in the Bag tab to scan again.',
    ],
    'find.neverScannedT': <String>['Belum diimbas', 'Never scanned'],
    'find.neverScannedB': <String>[
      'Belum ada imbasan beg. Sambung ke beg dan tekan IMBAS SEMULA.',
      'No bag scan yet. Connect to the bag and tap SCAN AGAIN.',
    ],
    // Find item detail
    'detail.title': <String>['Butiran barang', 'Item details'],
    'detail.sub': <String>['{name} · tag {short}', '{name} · tag {short}'],
    'detail.signalKicker': <String>['ISYARAT', 'SIGNAL'],
    'detail.pocketKicker': <String>['POKET', 'POCKET'],
    'detail.pocket': <String>['Poket', 'Pocket'],
    'detail.lastLocKicker': <String>['LOKASI TERAKHIR', 'LAST LOCATION'],
    'detail.historyKicker': <String>['SEJARAH TERKINI · {n}', 'RECENT HISTORY · {n}'],
    'detail.noSignal': <String>['Tiada bacaan isyarat — tag tidak dikesan.', 'No signal reading — tag not detected.'],
    'detail.signalRough': <String>[
      'Dari reader dalam beg · panduan kasar sahaja.',
      'From the reader inside the bag · a rough guide only.',
    ],
    'detail.lastSeen': <String>['Terakhir dikesan {time}', 'Last seen {time}'],
    'detail.neverSeen': <String>['Belum pernah dikesan', 'Never detected'],
    'detail.noLocation': <String>['Tiada lokasi direkodkan untuk barang ini.', 'No location recorded for this item.'],
    'detail.noHistory': <String>['Tiada rekod lagi untuk barang ini.', 'No entries for this item yet.'],
    'detail.movePocket': <String>['TUKAR POKET', 'MOVE POCKET'],
    'detail.openLocation': <String>['BUKA LOKASI TERAKHIR', 'OPEN LAST LOCATION'],
    'detail.missingBody': <String>[
      'Tag tidak dikesan dalam imbasan terakhir.',
      'Tag not detected in the last scan.',
    ],

    // ---------------------------------------------------------------- 3 missing item
    'missing.title': <String>['Barang hilang', 'Missing item'],
    'missing.lastScan': <String>['Imbasan terakhir {time}', 'Last scan {time}'],
    'missing.notDetected': <String>['tidak dikesan dalam beg', 'not detected in bag'],
    'missing.lastSeenAt': <String>[
      'terakhir dikesan {time} · {place}',
      'last seen {time} · {place}',
    ],
    'missing.gpsKicker': <String>['TERAKHIR DIKESAN · GPS', 'LAST SEEN · GPS'],
    'missing.gpsLine': <String>['{place} · {time} · ±{m} m', '{place} · {time} · ±{m} m'],
    'missing.scanAgain': <String>['IMBAS BEG SEMULA', 'SCAN BAG AGAIN'],

    // ---------------------------------------------------------------- 5a lists
    'lists.title': <String>['Senarai', 'Lists'],
    'lists.sub': <String>['{a} senarai aktif · {b} barang', '{a} active lists · {b} items'],
    'lists.daily': <String>['Senarai Harian', 'Daily list'],
    'lists.class': <String>['Senarai Kelas pagi', 'Morning class list'],
    'lists.trip': <String>['Senarai Perjalanan', 'Trip list'],
    'lists.daily.short': <String>['Harian', 'Daily'],
    'lists.class.short': <String>['Kelas pagi', 'Morning class'],
    'lists.trip.short': <String>['Perjalanan', 'Trip'],
    'lists.active': <String>['aktif', 'active'],
    'lists.inactive': <String>['tidak aktif', 'inactive'],
    'lists.itemsN': <String>['{n} barang', '{n} items'],
    'lists.lastUsed': <String>['Terakhir digunakan {time}', 'Last used {time}'],
    'lists.updated': <String>['Dikemas kini {date}', 'Updated {date}'],
    'lists.muted': <String>['Disenyapkan {date}', 'Muted {date}'],
    'lists.new': <String>['+ SENARAI BAHARU', '+ NEW LIST'],
    'lists.newTitle': <String>['Nama senarai baharu', 'New list name'],
    'lists.empty': <String>['Tiada senarai lagi', 'No lists yet'],

    // ---------------------------------------------------------------- 5b list detail
    'list.sub': <String>['{n} barang · dikemas kini {time}', '{n} items · updated {time}'],
    'list.filter.all': <String>['Semua', 'All'],
    'list.add': <String>['+ TAMBAH BARANG', '+ ADD ITEM'],

    // ---------------------------------------------------------------- 5c register tag
    'reg.title': <String>['Daftar tag', 'Register tag'],
    'reg.sub': <String>['Letak tag dalam beg · app baca EPC', 'Place the tag in the bag · the app reads its EPC'],
    'reg.badge': <String>['TAG', 'TAG'],
    'reg.detected': <String>['Tag dikesan', 'Tag detected'],
    'reg.scanned': <String>['Diimbas {time} · RSSI {r} dBm', 'Scanned {time} · RSSI {r} dBm'],
    'reg.details': <String>['BUTIRAN BARANG', 'ITEM DETAILS'],
    'reg.name': <String>['Nama barang', 'Item name'],
    'reg.category': <String>['Kategori', 'Category'],
    'reg.pocket': <String>['Poket', 'Pocket'],
    'reg.note': <String>[
      'Tag ini akan dijangka hadir dalam setiap imbasan senarai {list}.',
      'This tag will be expected present in every scan of the {list} list.',
    ],
    'reg.save': <String>['SIMPAN TAG', 'SAVE TAG'],
    'reg.foreignLink': <String>['Tag asing?', 'Foreign tag?'],

    // ---------------------------------------------------------------- 5d foreign tag
    'foreign.title': <String>['Tag asing', 'Foreign tag'],
    'foreign.sub': <String>['EPC tidak dalam senarai · {n} tag', 'EPC not in list · {n} tag'],
    'foreign.unknown': <String>['Tag tidak dikenali', 'Unknown tag'],
    'foreign.info': <String>[
      'Dibaca {n} kali · RSSI {r} dBm · {time} · masih dalam beg',
      'Read {n} times · RSSI {r} dBm · {time} · still in bag',
    ],
    'foreign.note': <String>[
      'Tag ini bukan milik barang dalam senarai awak. Daftar jika ia barang awak, atau abaikan supaya ia tidak dikira dalam imbasan.',
      'This tag does not belong to an item in your list. Register it if it is yours, or ignore it so it is not counted in scans.',
    ],
    'foreign.register': <String>['DAFTAR SEBAGAI BARANG', 'REGISTER AS ITEM'],
    'foreign.ignore': <String>['ABAIKAN TAG INI', 'IGNORE THIS TAG'],

    // ---------------------------------------------------------------- 5e AI review
    'ai.title': <String>['Semakan AI', 'AI Review'],
    'ai.sub': <String>['Cadangan dari gambar · sahkan', 'Suggestions from photo · confirm'],
    'ai.photo': <String>['FOTO BARANG · {n} px', 'ITEM PHOTO · {n} px'],
    'ai.names': <String>['CADANGAN NAMA · {n}', 'NAME SUGGESTIONS · {n}'],
    'ai.category': <String>['KATEGORI', 'CATEGORY'],
    'ai.catNote': <String>[
      'Kategori lain: Pakaian, Makanan/Minuman, Lain-lain. Semua cadangan boleh diedit.',
      'Other categories: Clothing, Food/Drink, Others. All suggestions can be edited.',
    ],
    'ai.noteTitle': <String>['NOTA', 'NOTE'],
    'ai.note': <String>[
      'AI hanya cadangan. Tekan terima untuk simpan nama & kategori, atau edit dahulu.',
      'AI is only a suggestion. Tap accept to save the name & category, or edit first.',
    ],
    'ai.accept': <String>['TERIMA & SIMPAN', 'ACCEPT & SAVE'],
    'ai.edit': <String>['EDIT NAMA / KATEGORI', 'EDIT NAME / CATEGORY'],
    'ai.takePhoto': <String>['AMBIL GAMBAR', 'TAKE PHOTO'],
    'ai.gallery': <String>['PILIH DARI GALERI', 'PICK FROM GALLERY'],
    'ai.retake': <String>['TUKAR GAMBAR', 'CHANGE PHOTO'],
    'ai.busy': <String>['AI sedang membaca gambar…', 'AI is reading the photo…'],
    'ai.error': <String>['AI gagal — isi manual atau cuba lagi.', 'AI failed — fill it in manually or try again.'],
    'ai.noPhoto': <String>['Ambil gambar barang untuk cadangan AI, atau isi manual.', 'Take a photo for AI suggestions, or fill it in manually.'],
    'ai.demo': <String>['GUNA CONTOH (DEMO)', 'USE SAMPLE (DEMO)'],
    'ai.manual': <String>['ISI MANUAL', 'ENTER MANUALLY'],
    'ai.pickTitle': <String>['Pilih gambar untuk AI', 'Choose a photo for AI'],
    'ai.camera': <String>['Ambil gambar (kamera)', 'Take a photo (camera)'],
    'ai.pickGallery': <String>['Pilih dari galeri', 'Pick from gallery'],
    'ai.candidates': <String>['Cadangan AI (pilih satu jika perlu)', 'AI suggestions (pick one if needed)'],
    'ai.needName': <String>['Sila isi nama barang.', 'Please enter the item name.'],
    'ai.itemsFound': <String>['{n} barang dijumpai dalam gambar', '{n} items found in the photo'],
    'bulk.title': <String>['Semakan {n}', 'Review {n}'],
    'bulk.found': <String>['BARANG DIJUMPAI · {n}', 'ITEMS FOUND · {n}'],
    'bulk.noteTitle': <String>['NOTA', 'NOTE'],
    'bulk.note': <String>[
      'AI jumpa {n} barang dalam satu gambar. Ubah kuantiti atau buang yang salah sebelum simpan.',
      'AI found {n} items in one photo. Adjust quantities or remove wrong ones before saving.',
    ],
    'bulk.save': <String>['SIMPAN {n} BARANG', 'SAVE {n} ITEMS'],
    'bulk.rescan': <String>['IMBAS SEMULA', 'SCAN AGAIN'],

    // ---------------------------------------------------------------- 5f item form
    'form.title': <String>['Borang barang', 'Item form'],
    'form.sub': <String>['Tambah barang · boleh edit', 'Add item · editable'],
    'form.details': <String>['BUTIRAN', 'DETAILS'],
    'form.nameHint': <String>['Nama barang', 'Item name'],
    'form.descHint': <String>['Penerangan ringkas', 'Short description'],
    'form.size': <String>['SAIZ', 'SIZE'],
    'size.Kecil': <String>['Kecil', 'Small'],
    'size.Sederhana': <String>['Sederhana', 'Medium'],
    'size.Besar': <String>['Besar', 'Large'],
    'form.color': <String>['WARNA', 'COLOUR'],
    'form.save': <String>['SIMPAN BARANG', 'SAVE ITEM'],
    'form.cancel': <String>['BATAL', 'CANCEL'],

    // ------------------------------------------- Phase 3: items + AI registration
    'form.edit': <String>['SUNTING BARANG', 'EDIT ITEM'],
    'form.titleEdit': <String>['Sunting barang', 'Edit item'],
    'form.subEdit': <String>['Ubah butiran · poket · tag', 'Change details · pocket · tag'],
    'form.epc': <String>['EPC TAG', 'TAG EPC'],
    'form.epcHint': <String>['EPC tag (opsyenal)', 'Tag EPC (optional)'],
    'form.epcDup': <String>['EPC ini sudah dipakai oleh {name}', 'This EPC is already used by {name}'],
    'form.epcAuto': <String>['JANA', 'GENERATE'],
    'form.pocket': <String>['POKET', 'POCKET'],
    'form.updated': <String>['Barang dikemas kini.', 'Item updated.'],
    'add.title': <String>['Tambah barang', 'Add item'],
    'add.sub': <String>['Kamera, galeri atau isi sendiri', 'Camera, gallery or fill in manually'],
    'add.camera': <String>['KAMERA', 'CAMERA'],
    'add.cameraSub': <String>['Ambil gambar barang', 'Take a photo of the item'],
    'add.gallery': <String>['GALERI', 'GALLERY'],
    'add.gallerySub': <String>['Pilih gambar dari galeri', 'Pick a photo from the gallery'],
    'add.manual': <String>['ISI SENDIRI', 'FILL IN MANUALLY'],
    'add.manualSub': <String>['Taip nama dan butiran sendiri', 'Type the name and details yourself'],
    'add.pickFailed': <String>[
      'Gambar tidak dapat dibaca. Cuba lagi atau isi sendiri.',
      'Could not read the photo. Try again or fill in manually.',
    ],
    'allItems.title': <String>['Semua barang', 'All items'],
    'allItems.open': <String>['SEMUA BARANG · {n}', 'ALL ITEMS · {n}'],
    'allItems.hint': <String>['Cari nama atau kategori', 'Search name or category'],
    'allItems.sub': <String>['{n} barang dalam katalog', '{n} items in the catalogue'],
    'allItems.empty': <String>['Tiada barang sepadan.', 'No matching items.'],
    'ai.lowConfidence': <String>[
      'AI kurang yakin — semak nama sebelum simpan.',
      'AI is not very sure — check the name before saving.',
    ],
    'ai.timeout': <String>[
      'AI tamat masa. Semak sambungan dan cuba lagi.',
      'AI timed out. Check your connection and try again.',
    ],
    'ai.offline': <String>[
      'Tiada sambungan internet. Isi sendiri atau cuba lagi.',
      'No internet connection. Fill it in manually or try again.',
    ],
    'ai.badResponse': <String>[
      'Balasan AI tidak sah. Cuba lagi atau isi sendiri.',
      'The AI response was invalid. Try again or fill it in manually.',
    ],

    // ---------------------------------------------------------------- 5h item saved
    'savedItem.title': <String>['Barang disimpan', 'Item saved'],
    'savedItem.sub': <String>['{name} · {category}', '{name} · {category}'],
    'savedItem.line': <String>['{category} · {pocket} · tag {short}', '{category} · {pocket} · tag {short}'],
    'savedItem.summary': <String>['RINGKASAN', 'SUMMARY'],
    'savedItem.name': <String>['Nama', 'Name'],
    'savedItem.category': <String>['Kategori', 'Category'],
    'savedItem.pocket': <String>['Poket', 'Pocket'],
    'savedItem.tag': <String>['Tag', 'Tag'],
    'savedItem.next': <String>['SETERUSNYA', 'NEXT'],
    'savedItem.nextBody': <String>[
      'Barang ni akan disemak dalam imbasan seterusnya. Kalau tag hilang, app simpan lokasi terakhir (GPS).',
      'This item will be checked in the next scan. If the tag goes missing, the app saves the last location (GPS).',
    ],
    'savedItem.done': <String>['SELESAI', 'DONE'],
    'savedItem.again': <String>['TAMBAH LAGI', 'ADD ANOTHER'],

    // ---------------------------------------------------------------- 6 loading / 6a sync
    'loading.scanning': <String>['Mengimbas beg…', 'Scanning bag…'],
    'wifi.title': <String>['Sync Wi-Fi', 'Sync Wi-Fi'],
    'wifi.sub': <String>['Hantar log & tarik status · bukan GPS', 'Send logs & pull status · not GPS'],
    'wifi.netKicker': <String>['RANGKAIAN WI-FI BEG', 'BAG WI-FI NETWORK'],
    'wifi.net1': <String>['KICT-Guest', 'KICT-Guest'],
    'wifi.net1.sub': <String>['Rangkaian kampus · disyorkan', 'Campus network · recommended'],
    'wifi.net2': <String>['Hotspot Adam', 'Hotspot Adam'],
    'wifi.net2.sub': <String>['Telefon awak · kuota data', 'Your phone · mobile data'],
    'wifi.pass': <String>['KATA LALUAN', 'PASSWORD'],
    'wifi.pending': <String>['Log menunggu dalam beg', 'Pending log in bag'],
    'wifi.lastSync': <String>['Terakhir sync', 'Last sync'],
    'wifi.yesterday': <String>['Semalam {time}', 'Yesterday {time}'],
    'wifi.connect': <String>['SAMBUNG & SYNC', 'CONNECT & SYNC'],
    'wifi.note': <String>[
      'Wi-Fi hanya untuk sync log. Lokasi terakhir datang dari GPS phone — bukan Wi-Fi.',
      'Wi-Fi is only for syncing logs. The last location comes from the phone GPS — not Wi-Fi.',
    ],

    // ---------------------------------------------------------------- 7 settings
    'settings.title': <String>['Tetapan', 'Settings'],
    'settings.language': <String>['Bahasa', 'Language'],
    'settings.history': <String>['SEJARAH', 'HISTORY'],
    'settings.historyEmpty': <String>['Belum ada rekod imbasan.', 'No scan records yet.'],
    'settings.modules': <String>['MODUL FYP1 (BICS 4321)', 'FYP1 MODULES (BICS 4321)'],
    'settings.m1': <String>['M1  Aplikasi mudah alih · FYP1', 'M1  Mobile app · FYP1'],
    'settings.m2': <String>['M2  AI auto-fill nama + kategori · FYP1', 'M2  AI name + category auto-fill · FYP1'],
    'settings.m3': <String>['M3  RFID reader + BLE · FYP2 (ditangguh)', 'M3  RFID reader + BLE · FYP2 (deferred)'],
    'settings.m4': <String>['M4–M6  e-paper, kuasa, penutup — FYP2', 'M4–M6  e-paper, power, enclosure — FYP2'],
    'settings.bleTitle': <String>['DIAGNOSTIK · KONTRAK BLE', 'DIAGNOSTICS · BLE CONTRACT'],
    'settings.bleService': <String>['Servis  6b1d0001…', 'Service  6b1d0001…'],
    'settings.bleEpc': <String>['EPC  notify · 6b1d0002…', 'EPC  notify · 6b1d0002…'],
    'settings.bleControl': <String>['Kawalan  write · 6b1d0003…', 'Control  write · 6b1d0003…'],
    'settings.bleStatus': <String>['Status  read · 6b1d0004…', 'Status  read · 6b1d0004…'],
    'settings.bleMtu': <String>[
      'MTU dirunding: 517 · had 1 notifikasi/saat per EPC',
      'Negotiated MTU: 517 · limit 1 notification/s per EPC',
    ],
    'settings.versionTitle': <String>['DIAGNOSTIK · VERSI', 'DIAGNOSTICS · VERSION'],
    'settings.versionLine': <String>[
      'App {v}  ·  firmware BLE v2  ·  {date}',
      'App {v}  ·  firmware BLE v2  ·  {date}',
    ],
    'settings.testLine': <String>[
      'Ujian terakhir: MTU 517, 203 EPC, 0 drop, 0 invalid',
      'Last test: MTU 517, 203 EPC, 0 drop, 0 invalid',
    ],
    'settings.permissionsTitle': <String>['KEBENARAN & DATA', 'PERMISSIONS & DATA'],
    'settings.permissionsBody': <String>[
      'Bluetooth + GPS untuk lokasi terakhir. Barang, senarai, checkpoint dan sejarah kekal dalam phone; hanya gambar barang (auto-fill) atau mesej Assistant dihantar melalui proksi BagSense apabila anda guna ciri itu.',
      'Bluetooth + GPS for last-seen location. Items, lists, checkpoints and history stay on the phone; only an item photo (auto-fill) or an Assistant message is sent via the BagSense proxy when you use those features.',
    ],
    'settings.introTitle': <String>['INTRO', 'INTRO'],
    'settings.introBody': <String>['Tunjuk semula slider pengenalan 3 halaman.', 'Show the 3-page onboarding slider again.'],
    'settings.introButton': <String>['TUNJUK INTRO SEMULA', 'SHOW INTRO AGAIN'],
    'settings.aboutTitle': <String>['TENTANG APP', 'ABOUT THE APP'],
    'settings.about': <String>[
      'BagSense ialah app companion untuk beg pintar. FYP1 fokus pada app (M1) dan auto-fill nama + kategori dengan AI (M2). Modul RFID (YRM100 + ESP32-S3, M3) ditangguh ke FYP2.',
      'BagSense is a companion app for a smart bag. FYP1 focuses on the app (M1) and AI name + category auto-fill (M2). The RFID module (YRM100 + ESP32-S3, M3) is deferred to FYP2.',
    ],
    'settings.diag': <String>['DIAGNOSTIK', 'DIAGNOSTICS'],
    'settings.version': <String>['Versi', 'Version'],
    'settings.bluetooth': <String>['Bluetooth', 'Bluetooth'],
    'settings.connected': <String>['Disambung', 'Connected'],
    'settings.disconnected': <String>['Tidak disambung', 'Disconnected'],
    'settings.lastSync': <String>['Sync terakhir', 'Last sync'],
    'settings.never': <String>['Belum ada', 'Never'],
    'settings.mock': <String>['Mod data palsu (ujian)', 'Mock data mode (test)'],
    'settings.tourReplay': <String>['Ulang tour 4 langkah', 'Replay 4-step tour'],

    // ------------------------------------------- Phase 4: settings, alerts, privacy
    'notif.title': <String>['Barang hilang selepas imbasan', 'Item missing after the scan'],
    'notif.body': <String>['{n} barang tiada dalam beg: {names}', '{n} missing from the bag: {names}'],
    'settings.simulatorTitle': <String>['MOD APP', 'APP MODE'],
    'settings.simulator': <String>['Peranti sebenar (BLE)', 'Real device (BLE)'],
    'settings.simulatorSub': <String>[
      'Padam = simulator (tiada perkakasan diperlukan)',
      'Off = simulator (no hardware needed)',
    ],
    'settings.alertsTitle': <String>['ALERT BARANG HILANG', 'MISSING-ITEM ALERTS'],
    'settings.alertToggle': <String>['Pemberitahuan bila barang hilang', 'Notify when an item is missing'],
    'settings.demoTitle': <String>['SENARIO DEMO', 'DEMO SCENARIOS'],
    'settings.demoMissing': <String>['2 hilang (4/6)', '2 missing (4/6)'],
    'settings.demoAll': <String>['Semua ada (6/6)', 'All present (6/6)'],
    'settings.demoForeign': <String>['Tag asing', 'Foreign tag'],
    'settings.demoDone': <String>['Senario demo digunakan.', 'Demo scenario applied.'],
    'settings.exportTitle': <String>['EKSPORT DATA', 'EXPORT DATA'],
    'settings.exportCsv': <String>['EKSPORT CSV', 'EXPORT CSV'],
    'settings.exportJson': <String>['EKSPORT JSON', 'EXPORT JSON'],
    'settings.exported': <String>['{fmt} disalin ke clipboard.', '{fmt} copied to clipboard.'],
    'settings.exportFail': <String>['Tidak dapat menyalin ke clipboard.', 'Could not copy to clipboard.'],
    'settings.privacyTitle': <String>['PRIVASI', 'PRIVACY'],
    'settings.privacy': <String>[
      'Barang, senarai, checkpoint dan sejarah disimpan dalam phone ini sahaja. Bila anda guna ciri AI, gambar barang atau mesej Assistant dihantar ke perkhidmatan AI (melalui proksi BagSense) untuk dapatkan jawapan. Peta dibuka dalam app luar (Google Maps). Tiada data lain dihantar keluar.',
      'Items, lists, checkpoints and history are stored on this phone only. When you use the AI features, the item photo or your Assistant messages are sent to the AI service (through the BagSense proxy) to get an answer. Maps open an external app (Google Maps). Nothing else leaves the phone.',
    ],
    'settings.dangerTitle': <String>['DATA SAYA', 'MY DATA'],
    'settings.dangerSub': <String>[
      'Padam semua barang, senarai, checkpoint dan sejarah.',
      'Delete all items, lists, checkpoints and history.',
    ],
    'settings.delete': <String>['PADAM SEMUA DATA', 'DELETE MY DATA'],
    'settings.deleteT': <String>['Padam semua data?', 'Delete all data?'],
    'settings.deleteB': <String>[
      'Semua barang, senarai, lokasi terakhir dan sejarah akan dipadam. Tindakan ini tidak boleh dibatalkan.',
      'All items, lists, last locations and history will be deleted. This cannot be undone.',
    ],
    'settings.deleteYes': <String>['PADAM', 'DELETE'],
    'settings.deleted': <String>['Semua data telah dipadam.', 'All data deleted.'],
    'settings.diagSub': <String>['Kontrak BLE · versi · ujian', 'BLE contract · version · test'],
    'diag.sub': <String>['Kontrak BLE, versi dan status', 'BLE contract, version and status'],
    'diag.statusTitle': <String>['STATUS', 'STATUS'],
    'diag.connection': <String>['Sambungan', 'Connection'],
    'diag.mode': <String>['Mod', 'Mode'],
    'diag.simOn': <String>['Simulator (tiada perkakasan)', 'Simulator (no hardware)'],
    'diag.simOff': <String>['Peranti sebenar (BLE)', 'Real device (BLE)'],
    'diag.battery': <String>['Bateri beg (simulasi)', 'Bag battery (simulated)'],
    'diag.batteryValue': <String>['78% · simulasi', '78% · simulated'],

    // ------------------------------------------- Phase 5: BagSense Assistant
    'assistant.open': <String>['TANYA BAGSENSE ASSISTANT', 'ASK BAGSENSE ASSISTANT'],
    'assistant.title': <String>['BagSense Assistant', 'BagSense Assistant'],
    'assistant.sub': <String>['Tanya tentang beg anda', 'Ask about your bag'],
    'assistant.notice': <String>[
      'Mesej anda dihantar ke perkhidmatan AI untuk dijawab. Data beg lain kekal dalam phone.',
      'Your messages are sent to an AI service to be answered. Other bag data stays on the phone.',
    ],
    'assistant.noticeOk': <String>['FAHAM', 'GOT IT'],
    'assistant.inputHint': <String>['Tanya sesuatu…', 'Ask something…'],
    'assistant.send': <String>['Hantar', 'Send'],
    'assistant.typing': <String>['Assistant sedang menaip…', 'Assistant is typing…'],
    'assistant.q1': <String>['Apa yang hilang?', 'What is missing?'],
    'assistant.q2': <String>['Di mana Wallet?', 'Where is Wallet?'],
    'assistant.q3': <String>['Senarai Daily ada apa?', 'What is in the Daily list?'],
    'assistant.q4': <String>['Bila imbasan terakhir?', 'When was the last scan?'],
    'assistant.missingNone': <String>[
      'Semua {n} barang ada dalam beg.',
      'All {n} items are in the bag.',
    ],
    'assistant.missingList': <String>[
      '{n} barang tiada dalam beg: {names}.',
      '{n} missing from the bag: {names}.',
    ],
    'assistant.scanAge': <String>['Imbasan terakhir: {age}.', 'Last scan: {age}.'],
    'assistant.ageNow': <String>['baru sahaja', 'just now'],
    'assistant.ageMin': <String>['{n} min lalu', '{n} min ago'],
    'assistant.ageHour': <String>['{n} jam lalu', '{n} h ago'],
    'assistant.ageDay': <String>['{n} hari lalu', '{n} d ago'],
    'assistant.noScan': <String>['belum ada imbasan', 'no scan yet'],
    'assistant.itemPresent': <String>[
      '{name} ada dalam beg, poket {pocket}.',
      '{name} is in the bag, pocket {pocket}.',
    ],
    'assistant.itemMissing': <String>['{name} tiada dalam beg.', '{name} is not in the bag.'],
    'assistant.itemRssi': <String>['Isyarat terakhir {r} dBm.', 'Last signal {r} dBm.'],
    'assistant.lastSeen': <String>[
      '{name} terakhir dikesan {place} pada {time} (±{m} m).',
      '{name} was last detected at {place} at {time} (±{m} m).',
    ],
    'assistant.lastSeenApprox': <String>[
      'Lokasi ini anggaran — boleh tersasar lebih 1 km.',
      'This location is approximate — it can be off by more than 1 km.',
    ],
    'assistant.lastSeenNone': <String>[
      'Tiada checkpoint GPS untuk {name}. Checkpoint disimpan bila barang hilang semasa imbasan.',
      'No GPS checkpoint for {name}. A checkpoint is saved when an item goes missing during a scan.',
    ],
    'assistant.lastSeenUnavailable': <String>[
      'Lokasi {name} tidak tersedia — izin lokasi ditolak atau tiada isyarat GPS.',
      'Location for {name} is unavailable — location permission was denied or there was no GPS fix.',
    ],
    'assistant.listSummary': <String>[
      '{list}: {a} of {b} present — {detail}.',
      '{list}: {a} of {b} present — {detail}.',
    ],
    'assistant.scansSummary': <String>[
      'Imbasan terakhir {age}: {a}/{b} ada{miss}.',
      'Last scan {age}: {a}/{b} present{miss}.',
    ],
    'assistant.scansMissing': <String>[' · tiada: {names}', ' · missing: {names}'],
    'assistant.recentNone': <String>['Belum ada rekod imbasan.', 'No scan records yet.'],
    'assistant.noDelete': <String>[
      'Saya tidak boleh memadam barang. Padam sendiri di skrin Butiran tag.',
      'I cannot delete items. Delete them yourself on the Tag details screen.',
    ],
    'assistant.confirmMove': <String>[
      'Pindahkan {name} ke poket {pocket}?',
      'Move {name} to pocket {pocket}?',
    ],
    'assistant.confirmAdd': <String>[
      'Tambah {name} ke senarai {list}?',
      'Add {name} to the {list} list?',
    ],
    'assistant.alreadyInList': <String>[
      '{name} sudah ada dalam senarai {list}.',
      '{name} is already in the {list} list.',
    ],
    'assistant.confirm': <String>['SAHKAN', 'CONFIRM'],
    'assistant.cancel': <String>['BATAL', 'CANCEL'],
    'assistant.doneMove': <String>['{name} kini di poket {pocket}.', '{name} is now in pocket {pocket}.'],
    'assistant.doneAdd': <String>['{name} ditambah ke senarai {list}.', '{name} added to the {list} list.'],
    'assistant.cancelled': <String>['Dibatalkan — tiada perubahan.', 'Cancelled — nothing changed.'],
    'assistant.tooLong': <String>[
      'Soalan terlalu panjang (maksimum 500 aksara).',
      'Question too long (500 characters max).',
    ],
    'assistant.limit': <String>[
      'Had harian assistant dicapai. Cuba lagi esok.',
      'Daily assistant limit reached. Try again tomorrow.',
    ],
    'assistant.fallback': <String>[
      'Saya tidak dapat menjawab soalan itu dari data phone. Cuba tanya "Apa yang hilang?", "Di mana Wallet?" atau "Bila imbasan terakhir?".',
      'I cannot answer that from the phone data. Try "What is missing?", "Where is Wallet?" or "When was the last scan?".',
    ],
    'assistant.offline': <String>[
      '(Tiada sambungan — jawapan dibuat dari data phone.)',
      '(Offline — answered from the phone data.)',
    ],
    'assistant.empty': <String>['Taip soalan dulu.', 'Type a question first.'],
    'assistant.cardMissing': <String>['BARANG HILANG', 'MISSING ITEMS'],
    'assistant.cardScans': <String>['IMBASAN TERKINI', 'RECENT SCANS'],
    'assistant.cardList': <String>['SENARAI', 'LIST'],
    'assistant.cardItem': <String>['BARANG', 'ITEM'],
    'assistant.cardLocation': <String>['LOKASI TERAKHIR', 'LAST LOCATION'],
    'assistant.cardPocket': <String>['POKET {p}', 'POCKET {p}'],

    // F7: wider assistant scope — intents, glossary, out-of-scope
    'assistant.whereIs': <String>['Di mana {name}?', 'Where is {name}?'],
    'assistant.outOfScope': <String>[
      'Saya boleh bantu tentang beg, barang dan ciri app anda.',
      'I can help with your bag, items and app features.',
    ],
    'assistant.pocketSummary': <String>['Poket {pocket}: {names}.', 'Pocket {pocket}: {names}.'],
    'assistant.pocketEmpty': <String>['Poket {pocket} kosong.', 'Pocket {pocket} is empty.'],
    'assistant.pocketMissing': <String>['{name} (tiada)', '{name} (missing)'],
    'assistant.counts': <String>[
      '{a} daripada {b} barang ada, {m} tiada.',
      '{a} of {b} items are present, {m} missing.',
    ],
    'assistant.activeList': <String>[
      'Senarai aktif: {list} · {a}/{b} ada.',
      'Active list: {list} · {a}/{b} present.',
    ],
    'assistant.countsQ': <String>['Berapa barang ada?', 'How many items are present?'],
    'assistant.pocketQ': <String>['Apa dalam poket A?', "What's in pocket A?"],
    'assistant.activeListQ': <String>['Senarai aktif?', 'Which list is active?'],

    // Offline glossary (works without internet, BM + EN)
    'glossary.rssi': <String>[
      'RSSI (dBm) ialah kekuatan isyarat tag yang dibaca pembaca. Nilainya negatif: -41 dBm lebih dekat daripada -72 dBm. Ia anggaran jarak sahaja, bukan lokasi tepat.',
      'RSSI (dBm) is the signal strength of a tag as read by the reader. Values are negative: -41 dBm is closer than -72 dBm. It is only a rough distance hint, not an exact location.',
    ],
    'glossary.pocketGps': <String>[
      'Peta poket menunjukkan poket (A/B/C) tempat barang disimpan dalam beg. Lokasi terakhir (GPS) ialah titik Google Maps yang disimpan bila tag hilang semasa imbasan. Poket = dalam beg; GPS = di mana beg berada.',
      'The pocket map shows the pocket (A/B/C) where an item lives inside the bag. Last seen (GPS) is a Google Maps point saved when the tag went missing during a scan. Pocket = inside the bag; GPS = where the bag was.',
    ],
    'glossary.accuracy': <String>[
      'GPS phone biasanya tepat ±5–15 m di luar dan ±15–30 m dalam bangunan. Mod Anggaran (Approximate) boleh tersasar lebih 1 km — app akan beri amaran. GPS tunjuk tempat, bukan poket.',
      'Phone GPS is usually ±5–15 m outdoors and ±15–30 m indoors. Approximate location can be off by more than 1 km — the app warns you. GPS tells the place, not the pocket.',
    ],
    'glossary.simulator': <String>[
      'Mod Simulator guna data palsu (tiada perkakasan, tiada Bluetooth). Mod Peranti sebenar menyambung ke beg melalui BLE dan perlukan kebenaran Peranti berdekatan. Tukar dalam Tetapan → APP MODE.',
      'Simulator mode uses fake data (no hardware, no Bluetooth). Real device mode connects to the bag over BLE and needs the Nearby devices permission. Switch in Settings → APP MODE.',
    ],
    'glossary.addItem': <String>[
      'Buka tab Beg → tekan "+ TAMBAH BARANG" → pilih Kamera, Galeri atau Isi manual. AI cadang nama & kategori (boleh ubah), kemudian pilih poket dan simpan.',
      'Open the Bag tab → tap "+ ADD ITEM" → choose Camera, Gallery or Manual. AI suggests the name & category (editable), then pick a pocket and save.',
    ],

    // ---------------------------------------------------------------- tours
    'tour.1': <String>[
      'Tekan SCAN setiap kali nak semak barang dalam beg.',
      'Tap SCAN whenever you want to check the items in your bag.',
    ],
    'tour.2': <String>[
      'Titik hijau = barang ada dalam beg. Merah = hilang.',
      'Green dot = item is in the bag. Red = missing.',
    ],
    'tour.3': <String>[
      'Bila tag hilang, app simpan lokasi terakhir ikut GPS phone.',
      "When a tag goes missing, the app saves the last location from the phone's GPS.",
    ],
    'tour.4': <String>[
      'Tekan sini untuk buka lokasi dalam Google Maps.',
      'Tap here to open the location in Google Maps.',
    ],
    'tour.skip': <String>['Langkau', 'Skip'],
    'tour.next': <String>['Seterusnya', 'Next'],
    'tour.done': <String>['Seterusnya', 'Next'],

    // ---------------------------------------------------------------- common / legacy
    'cancel': <String>['BATAL', 'CANCEL'],
    'save': <String>['SIMPAN', 'SAVE'],
    'common.back': <String>['Kembali', 'Back'],
    'common.now': <String>['Sekarang', 'Now'],
    'common.today': <String>['hari ini', 'today'],
    'common.yesterday': <String>['Semalam', 'Yesterday'],
    'add.name': <String>['Nama barang', 'Item name'],
    'add.nameHint': <String>['cth. Charger', 'e.g. Charger'],
    'add.category': <String>['Kategori', 'Category'],
    'add.pocket': <String>['Poket', 'Pocket'],
    'add.save': <String>['SIMPAN BARANG', 'SAVE ITEM'],
    'add.needName': <String>['Sila isi nama barang.', 'Please enter the item name.'],
    'add.aiNeeds': <String>[
      'AI auto-fill (M2) memerlukan sambungan API. Tetapkan endpoint dalam build; buat masa ini isi nama secara manual.',
      'AI auto-fill (M2) needs the API endpoint set at build time; for now enter the name manually.',
    ],
    'item.details': <String>['BUTIRAN TAG', 'TAG DETAILS'],
    'item.epc': <String>['EPC', 'EPC'],
    'item.pocket': <String>['Poket', 'Pocket'],
    'item.lastRead': <String>['Bacaan terakhir', 'Last read'],
    'item.neverRead': <String>['Belum ada bacaan', 'No reading yet'],
    'item.save': <String>['SIMPAN', 'SAVE'],
    'item.remove': <String>['BUANG BARANG', 'REMOVE ITEM'],
    'remove.title': <String>['Buang barang?', 'Remove item?'],
    'remove.body': <String>[
      '{name} akan dibuang dari katalog, semua senarai, dan lokasi terakhir. Tidak boleh dibatalkan.',
      '{name} will be removed from the catalogue, all lists and its last-seen location. This cannot be undone.',
    ],
    'remove.confirm': <String>['BUANG', 'REMOVE'],
    'settings.evRemoved': <String>['{name} dibuang dari beg', '{name} removed from bag'],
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

  static bool has(String key) => _s.containsKey(key);

  static String categoryLabel(String categoryKey, String lang) {
    final String k = 'cat.$categoryKey';
    return _s.containsKey(k) ? t(k, lang) : categoryKey;
  }

  static const List<String> bmMonths = <String>[
    'Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul', 'Ogo', 'Sep', 'Okt', 'Nov', 'Dis',
  ];
  static const List<String> enMonths = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "4 Dis" / "4 Dec".
  static String dayMonth(DateTime t, String lang) =>
      '${t.day} ${(lang == en ? enMonths : bmMonths)[t.month - 1]}';

  /// "17 DIS" / "17 DEC".
  static String dayMonthUpper(DateTime t, String lang) =>
      '${t.day} ${(lang == en ? enMonths : bmMonths)[t.month - 1].toUpperCase()}';

  /// "4 Disember 2026" / "4 December 2026".
  static String dayMonthYear(DateTime t, String lang) {
    const List<String> bmFull = <String>[
      'Januari', 'Februari', 'Mac', 'April', 'Mei', 'Jun', 'Julai', 'Ogos', 'September', 'Oktober', 'November', 'Disember',
    ];
    const List<String> enFull = <String>[
      'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${t.day} ${(lang == en ? enFull : bmFull)[t.month - 1]} ${t.year}';
  }

  /// "09:41" (24h).
  static String clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// "10:02 pagi" (BM) / "10:02 am" (EN).
  static String clock12(DateTime t, String lang) {
    final int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final String mm = t.minute.toString().padLeft(2, '0');
    final String part = lang == en
        ? (t.hour < 12 ? 'am' : 'pm')
        : (t.hour < 11
            ? 'pagi'
            : t.hour < 15
                ? 'tengah hari'
                : t.hour < 19
                    ? 'petang'
                    : 'malam');
    return '$h:$mm $part';
  }

  /// "pagi" / "am" (time-of-day only).
  static String dayPart(DateTime t, String lang) {
    final String full = clock12(t, lang);
    return full.substring(full.indexOf(' ') + 1);
  }

  /// Relative day word: "hari ini" / "today", "semalam" / "yesterday", or date.
  static String dayWord(DateTime t, String lang, {DateTime? now}) {
    final DateTime n = now ?? DateTime.now();
    final DateTime a = DateTime(t.year, t.month, t.day);
    final DateTime b = DateTime(n.year, n.month, n.day);
    final int diff = b.difference(a).inDays;
    if (diff == 0) return lang == en ? 'today' : 'hari ini';
    if (diff == 1) return lang == en ? 'yesterday' : 'semalam';
    return dayMonth(t, lang);
  }

  /// Short clock string: today -> HH:mm, earlier -> "1 Dis · 09:41" (BM) /
  /// "1 Dec · 09:41" (EN).
  static String timeLabel(DateTime t, String lang, {DateTime? now}) {
    final DateTime n = now ?? DateTime.now();
    final bool sameDay = t.year == n.year && t.month == n.month && t.day == n.day;
    final String hm = clock(t);
    if (sameDay) return hm;
    return '${dayMonth(t, lang)} · $hm';
  }

  /// "8027…F004" style short tag id from a full EPC.
  static String epcShort(String epc) {
    final List<String> parts = epc.trim().split(RegExp(r'\s+')).where((String s) => s.isNotEmpty).toList();
    if (parts.length >= 3) {
      final String last = parts.last;
      final String tail = last.length >= 4 ? last.substring(last.length - 4) : last;
      return '${parts[2]}…$tail';
    }
    if (epc.length > 8) return '${epc.substring(0, 4)}…${epc.substring(epc.length - 4)}';
    return epc;
  }
}
