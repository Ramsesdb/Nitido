import 'dart:async';

// ignore: implementation_imports
import 'package:google_fonts/src/google_fonts_base.dart' as google_fonts;
import 'package:http/http.dart' as http;

/// Leaves the fonts of google_fonts loading forever, instead of using the
/// network or failing.
void skipFontsDownload() => google_fonts.httpClient = _HangingClient();

class _HangingClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Completer<http.StreamedResponse>().future;
}
