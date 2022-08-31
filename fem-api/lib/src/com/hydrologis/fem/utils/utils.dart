import 'dart:io';

/// Extension to ba able to properly format the urls.
extension StringFormating on String {
  String format(List<String> values) {
    int index = 0;
    return replaceAllMapped(RegExp(r'{.*?}'), (_) {
      final value = values[index];
      index++;
      return value;
    });
  }

  String formatWithMap(Map<String, String> mappedValues) {
    return replaceAllMapped(RegExp(r'{(.*?)}'), (match) {
      final mapped = mappedValues[match[1]];
      if (mapped == null) {
        throw ArgumentError(
            '$mappedValues does not contain the key "${match[1]}"');
      }
      return mapped;
    });
  }
}

bool isDesktop() {
  return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}

// Function to return a correct https URL
Uri urlHttps(base, url, parameters) {
  if (parameters != null) {
    return Uri.https(base!, url, parameters);
  } else {
    return Uri.https(base!, url);
  }
}

// Function to return a correct http URL
Uri urlHttp(base, url, parameters) {
  if (parameters != null) {
    return Uri.http(base!, url, parameters);
  } else {
    return Uri.http(base!, url);
  }
}
