import 'package:dotlottie_flutter/src/web/web_player_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts non-empty marker from web initialize config', () {
    expect(
      extractWebInitialMarker({
        'sourceType': 'url',
        'source': 'https://example.com/anim.lottie',
        'marker': 'intro',
      }),
      'intro',
    );
  });

  test('returns null when marker is omitted from web initialize config', () {
    expect(
      extractWebInitialMarker({
        'sourceType': 'url',
        'source': 'https://example.com/anim.lottie',
      }),
      isNull,
    );
  });

  test('returns null when marker is null', () {
    expect(
      extractWebInitialMarker({
        'sourceType': 'url',
        'source': 'https://example.com/anim.lottie',
        'marker': null,
      }),
      isNull,
    );
  });

  test('returns null when marker is empty', () {
    expect(
      extractWebInitialMarker({
        'sourceType': 'url',
        'source': 'https://example.com/anim.lottie',
        'marker': '',
      }),
      isNull,
    );
  });
}
