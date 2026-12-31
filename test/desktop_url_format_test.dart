import 'dart:convert';

import 'package:dotlottie_flutter/src/desktop/dotlottie_desktop_player.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects a .json URL with a query string or fragment', () {
    expect(isJsonUrl('https://example.com/a.json'), isTrue);
    expect(isJsonUrl('https://example.com/a.json?v=1'), isTrue);
    expect(isJsonUrl('https://example.com/A.JSON?token=x#frag'), isTrue);
    expect(isJsonUrl('https://example.com/get?file=a.json'), isTrue);
  });

  test('treats other URLs as .lottie', () {
    expect(isJsonUrl('https://example.com/a.lottie'), isFalse);
    expect(isJsonUrl('https://example.com/a.lottie?v=1'), isFalse);
    expect(isJsonUrl('https://example.com/a.json.lottie'), isFalse);
  });

  test('decodes UTF-8 JSON bytes without corrupting non-ASCII characters', () {
    const json = '{"nm":"café 日本語 🎬"}';
    final bytes = utf8.encode(json);
    expect(decodeJsonBytes(bytes), equals(json));
    expect(decodeJsonBytes(const []), equals(''));
  });
}
