export 'qr_exporter_stub.dart'
    if (dart.library.io) 'qr_exporter_io.dart'
    if (dart.library.html) 'qr_exporter_web.dart';