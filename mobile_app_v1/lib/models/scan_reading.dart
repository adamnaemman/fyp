/// One tag reading inside an inventory round (what the reader reported for an
/// EPC: RSSI and whether the tag was seen in this round).
class ScanReading {
  const ScanReading({
    required this.epc,
    required this.rssi,
    required this.present,
    required this.at,
  });

  final String epc;

  /// RSSI in dBm, or null when the tag was not read in this round.
  final int? rssi;
  final bool present;
  final DateTime at;

  @override
  String toString() => 'ScanReading($epc, rssi: $rssi, present: $present)';
}
