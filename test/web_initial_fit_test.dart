import 'package:dotlottie_flutter/dotlottie_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('includes mapped fit in web initialize params when fit is set', () {
    const view = DotLottieView(
      sourceType: 'url',
      source: 'https://example.com/anim.lottie',
      fit: BoxFit.fitWidth,
    );

    final params = buildWebInitializeParams(view);
    expect(params['fit'], 'fitWidth');
  });

  test('maps BoxFit.cover and BoxFit.scaleDown in web initialize params', () {
    const coverView = DotLottieView(
      sourceType: 'url',
      source: 'https://example.com/anim.lottie',
      fit: BoxFit.cover,
    );
    const scaleDownView = DotLottieView(
      sourceType: 'url',
      source: 'https://example.com/anim.lottie',
      fit: BoxFit.scaleDown,
    );

    expect(buildWebInitializeParams(coverView)['fit'], 'cover');
    expect(buildWebInitializeParams(scaleDownView)['fit'], 'contain');
  });

  test('omits fit from web initialize params when fit is null', () {
    const view = DotLottieView(
      sourceType: 'url',
      source: 'https://example.com/anim.lottie',
    );

    final params = buildWebInitializeParams(view);
    expect(params.containsKey('fit'), isFalse);
  });
}
