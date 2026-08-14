import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Запускает скачивание текстового файла в браузере (используется веб-админкой).
///
/// Добавляет BOM, чтобы Excel корректно открывал кириллицу в CSV.
void downloadTextFile(String content, String filename,
    {String mime = 'text/csv;charset=utf-8'}) {
  final bytes = utf8.encode('\u{FEFF}$content');
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: mime),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body!.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

/// Экранирует значение для CSV (кавычки, запятые, переносы строк).
String csvEscape(String value) {
  final needsQuotes =
      value.contains(',') || value.contains('"') || value.contains('\n');
  final v = value.replaceAll('"', '""');
  return needsQuotes ? '"$v"' : v;
}
