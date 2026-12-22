/// Registry of UHF tags (the CSV produced during the hardware bring-up,
/// `03_Testing/01_app-bagsense/registry_tag_barang_v1.csv`, copied into
/// `assets/data/`). The app seeds its EPCs from this file.
///
/// The asset is copied verbatim; [kRegistrySeedCsv] is the same text embedded
/// as a fallback so tests and desktop runs never depend on the asset bundle.
class RegistryTag {
  const RegistryTag({required this.label, required this.epc, this.name});

  final String label;

  /// Raw 24-hex-char EPC as written by the reader.
  final String epc;

  /// Item name recorded in the registry (empty in the bring-up CSV).
  final String? name;
}

const String kRegistryAssetPath = 'assets/data/registry_tag_barang_v1.csv';

const String kRegistrySeedCsv = '\uFEFFtag_label,epc,nama_barang,kategori,ditempel_pada,nota,foto\r\n'
    '1,E2806A9600005027E7A2D891,,,,,\r\n'
    '2,E2806A9600004027E7A2D091,,,,"dibaca 2026-11-11, CPH-F206, band tidak diketahui",\r\n'
    '3,E2806A9600005027E7A2D491,,,,"dibaca 2026-11-11, CPH-F206, band tidak diketahui",\r\n'
    '4,E2806A9600005027E7A2CC91,,,,"dibaca 2026-11-11, CPH-F206, band tidak diketahui",\r\n'
    '5,E2806A9600004027E7A2DC91,,,,,"dibaca 2026-11-11, CPH-F206, band tidak diketahui",\r\n';

/// Parses the registry CSV. Only the first three columns are used
/// (`tag_label`, `epc`, `nama_barang`); they never contain commas.
List<RegistryTag> parseRegistryCsv(String csv) {
  final String text = csv.replaceFirst('\uFEFF', '');
  final List<RegistryTag> out = <RegistryTag>[];
  for (final String line in text.split(RegExp(r'\r?\n'))) {
    final String t = line.trim();
    if (t.isEmpty) continue;
    final List<String> cells = t.split(',');
    if (cells.length < 2) continue;
    final String label = cells[0].trim();
    final String epc = cells[1].trim();
    if (label.toLowerCase() == 'tag_label' || !RegExp(r'^[0-9A-Fa-f]+$').hasMatch(epc)) continue;
    final String name = cells.length > 2 ? cells[2].trim() : '';
    out.add(RegistryTag(label: label, epc: epc, name: name.isEmpty ? null : name));
  }
  return out;
}

/// Formats a raw EPC into 4-hex groups: `E280 6A96 0000 5027 E7A2 D891`.
String formatEpc(String raw) {
  final String s = raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < s.length; i += 4) {
    if (i > 0) b.write(' ');
    b.write(s.substring(i, i + 4 > s.length ? s.length : i + 4));
  }
  return b.toString();
}
