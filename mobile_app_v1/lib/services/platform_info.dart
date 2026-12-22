// Platform detection that also behaves correctly under `flutter test`
// (where `defaultTargetPlatform` reports android on a desktop VM, but there
// are no Android platform channels).
export 'platform_info_stub.dart' if (dart.library.io) 'platform_info_io.dart';
