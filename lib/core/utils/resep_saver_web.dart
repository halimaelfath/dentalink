import 'dart:html' as html;
import 'dart:typed_data';

Future<String> savePrescriptionPng(Uint8List pngBytes) async {
  final blob = html.Blob([pngBytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  (html.AnchorElement(href: url)
    ..setAttribute("download", "resep_digital.png")
    ..click());
  html.Url.revokeObjectUrl(url);
  return "Resep berhasil diunduh (browser)";
}
