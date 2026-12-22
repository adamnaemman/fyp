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
    'welcome.skip': <String>['LANGKAU', 'SKIP'],

    // ---------------------------------------------------------------- 0a permissions
    'perm.title': <String>['Izin akses', 'Permissions'],
    'perm.sub': <String>['BagSense perlukan 2 kebenaran', 'BagSense needs 2 permissions'],
    'perm.bt': <String>['Peranti berdekatan', 'Nearby devices'],
    'perm.bt.sub': <String>['Sambung ke beg (Bluetooth)', 'Connect to bag (Bluetooth)'],
    'perm.active': <String>['AKTIF', 'ACTIVE'],
    'perm.gps': <String>['Lokasi (GPS)', 'Location (GPS)'],
    'perm.gps.sub': <String>['Simpan lokasi terakhir', 'Save last location'],
    'perm.needed': <String>['PERLU', 'NEEDED'],
    'perm.why': <String>['KENAPA PERLU?', 'WHY NEEDED?'],
    'perm.why.body': <String>[
      'Bluetooth untuk baca tag dalam beg. GPS untuk simpan lokasi terakhir bila barang hilang. Semua data kekal dalam phone — tiada internet.',
      'Bluetooth reads tags in the bag. GPS saves the last location when an item goes missing. All data stays on the phone — no internet.',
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
    'dev.lastAgo': <String>['terakhir {t}', 'last {t}'],
    'dev.minAgo': <String>['{n} min lalu', '{n} min ago'],

    // ---------------------------------------------------------------- 1b searching
    'searching.title': <String>['Mencari beg', 'Searching for bag'],
    'searching.sub': <String>['Pastikan beg dihidupkan · dekat phone', 'Make sure the bag is on · near the phone'],
    'searching.body': <String>['Mencari {name}…', 'Searching for {name}…'],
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
    'pocketMap.updated': <String>['{n} tag · dikemas kini {time}', '{n} tags · updated {time}'],
    'pocketMap.cta': <String>['KEMAS KINI LOKASI TAG', 'UPDATE TAG LOCATION'],
    'pocketMap.noteTitle': <String>['POKET vs GPS', 'POCKET vs GPS'],
    'pocketMap.noteBody': <String>[
      "Peta poket = bahagian dalam beg. Lokasi GPS (tempat terakhir hilang) di skrin 'Lokasi terakhir'.",
      "Pocket map = parts inside the bag. GPS location (last place seen) is on the 'Last location' screen.",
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

    // ---------------------------------------------------------------- 3 / 2f / 2g GPS
    'lastSeen.title': <String>['Lokasi terakhir', 'Last location'],
    'lastSeen.sub': <String>['{name} · GPS phone · ± {m} m', '{name} · phone GPS · ± {m} m'],
    'lastSeen.kicker': <String>['GPS PHONE · ± {m} M', 'GPS PHONE · ± {m} M'],
    'lastSeen.autoRecorded': <String>[
      'Dicatat automatik {time} · GPS phone, bukan reader beg.',
      'Recorded automatically {time} · phone GPS, not the bag reader.',
    ],
    'lastSeen.lastSeenKicker': <String>['TERAKHIR DIKESAN', 'LAST SEEN'],
    'lastSeen.missing': <String>['hilang', 'missing'],
    'lastSeen.reason': <String>['Sebab rekod', 'Reason'],
    'lastSeen.reasonValue': <String>['Tag hilang {n} saat', 'Tag missing {n} s'],
    'lastSeen.distanceNow': <String>['Jarak sekarang', 'Distance now'],
    'lastSeen.distanceValue': <String>['{d} km dari awak', '{d} km from you'],
    'lastSeen.limits': <String>['HAD GPS', 'GPS LIMITS'],
    'lastSeen.limitsBody': <String>[
      'GPS tahu tempat sahaja — dalam bangunan ±15–30 m. Lokasi kekal titik terakhir walaupun beg bergerak.',
      'GPS knows the place only — indoors ±15–30 m. The location stays as the last point even if the bag moves.',
    ],
    'lastSeen.openMaps': <String>['BUKA DI GOOGLE MAPS', 'OPEN IN GOOGLE MAPS'],
    'lastSeen.update': <String>['KEMAS KINI LOKASI', 'UPDATE LOCATION'],
    'map.title': <String>['Peta lokasi', 'Location map'],
    'map.sub': <String>['{name} · terakhir dikesan {time}', '{name} · last seen {time}'],
    'map.timeLine': <String>['{time} · hari ini · ±{m} m', '{time} · today · ±{m} m'],
    'map.note': <String>[
      'GPS phone — bukan reader beg. Titik ini titik terakhir masa tag hilang.',
      'Phone GPS — not the bag reader. This is the last point when the tag went missing.',
    ],
    'map.alertTitle': <String>['Ingatkan bila tertinggal', 'Alert when left behind'],
    'map.alertSub': <String>['Notifikasi bila beg jauh dari phone', 'Notify when the bag is far from the phone'],
    'map.directions': <String>['ARAH DI GOOGLE MAPS', 'DIRECTIONS IN GOOGLE MAPS'],
    'map.share': <String>['KONGSI LOKASI', 'SHARE LOCATION'],
    'lastSeen.copied': <String>[
      'Koordinat disalin. Tampal di Google Maps.',
      'Coordinates copied. Paste them into Google Maps.',
    ],
    'lastSeen.noneYet': <String>[
      'Belum ada titik GPS untuk tag ini. Lokasi disimpan bila tag hilang semasa imbasan.',
      'No GPS checkpoint for this tag yet. A location is saved when the tag goes missing during a scan.',
    ],
    'lastSeen.shared': <String>['Pautan lokasi disalin.', 'Location link copied.'],

    // ---------------------------------------------------------------- 2h find in bag
    'find.title': <String>['Cari dalam beg', 'Find in bag'],
    'find.sub': <String>['Isyarat tag · {name}', 'Tag signal · {name}'],
    'find.strongestKicker': <String>['ISYARAT TERKUAT · {name}', 'STRONGEST SIGNAL · {name}'],
    'find.near': <String>['Dekat', 'Near'],
    'find.strong': <String>['Isyarat kuat', 'Strong signal'],
    'find.rssiNote': <String>[
      'RSSI ialah kekuatan isyarat. Makin tinggi (dekat 0), makin dekat tag dengan phone.',
      'RSSI is signal strength. The higher (closer to 0), the closer the tag is to the phone.',
    ],
    'find.allTags': <String>['SEMUA TAG · {n}', 'ALL TAGS · {n}'],
    'find.level.near': <String>['dekat', 'near'],
    'find.level.medium': <String>['sederhana', 'medium'],
    'find.level.far': <String>['jauh', 'far'],
    'find.level.none': <String>['tiada', 'missing'],
    'find.howTitle': <String>['CARA GUNA', 'HOW TO USE'],
    'find.howBody': <String>[
      'Pegang phone dekat beg, buka zip, dan gerakkan perlahan ke arah poket. Bar penuh = tag paling hampir.',
      'Hold the phone near the bag, open the zip, and move slowly towards the pocket. Full bars = closest tag.',
    ],
    'find.rescan': <String>['IMBAS SEMULA', 'SCAN AGAIN'],
    'find.noSignal': <String>['Belum ada bacaan tag. Tekan IMBAS SEMULA.', 'No tag readings yet. Tap SCAN AGAIN.'],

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
      'Bluetooth + GPS untuk lokasi terakhir. Tiada data ke internet — semua berlaku pada telefon.',
      'Bluetooth + GPS for last-seen location. No data to the internet — everything stays on the phone.',
    ],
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
