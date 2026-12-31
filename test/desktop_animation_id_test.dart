import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dotlottie_flutter/dotlottie_flutter.dart';
import 'package:dotlottie_flutter/src/desktop/dotlottie_desktop_player_stub.dart'
    if (dart.library.ffi) 'package:dotlottie_flutter/src/desktop/dotlottie_desktop_player.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFfiPlayer implements DotLottieFfiPlayer {
  final List<String> calls = [];
  Completer<void>? pendingLoadUrl;
  String? _activeAnimationId;
  bool _disposed = false;
  bool _smActive = false;

  @override
  bool get isDisposed => _disposed;

  @override
  bool get stateMachineActive => _smActive;

  @override
  void configure({
    bool loop = false,
    double speed = 1.0,
    bool autoplay = false,
    int loopCount = 0,
    String mode = 'forward',
    bool useFrameInterpolation = false,
  }) {}

  @override
  void setSize(int width, int height) {}

  @override
  bool loadBytes(Uint8List bytes) {
    calls.add('loadBytes');
    _activeAnimationId = 'anim_a';
    return true;
  }

  @override
  Future<void> loadUrl(String url) async {
    calls.add('loadUrl');
    if (pendingLoadUrl != null) {
      await pendingLoadUrl!.future;
    }
  }

  @override
  bool loadAnimation(String animationId) {
    calls.add('loadAnimation:$animationId');
    _activeAnimationId = animationId;
    return true;
  }

  @override
  String? getAnimationId() => _activeAnimationId;

  @override
  bool loadStateMachine(String stateMachineId) {
    calls.add('loadStateMachine:$stateMachineId');
    _smActive = true;
    return true;
  }

  @override
  bool startStateMachine() {
    calls.add('startStateMachine');
    return true;
  }

  @override
  void releaseStateMachine() {
    _smActive = false;
  }

  @override
  int frameworkSetup() => 0;

  @override
  bool tick(double dt) => false;

  @override
  bool stateMachineTick(double dt) => false;

  @override
  void pollEvents({
    void Function()? onLoad,
    void Function()? onLoadError,
    void Function()? onPlay,
    void Function()? onPause,
    void Function()? onStop,
    void Function()? onComplete,
    void Function(double frameNo)? onFrame,
    void Function(double frameNo)? onRender,
    void Function(int loopCount)? onLoop,
  }) {}

  @override
  void pollStateMachineEvents({
    void Function()? onStart,
    void Function()? onStop,
    void Function(String previousState, String newState)? onTransition,
    void Function(String enteringState)? onStateEntered,
    void Function(String leavingState)? onStateExit,
    void Function(String message)? onCustomEvent,
    void Function(String message)? onError,
    void Function(String inputName, String oldValue, String newValue)?
        onStringInputValueChange,
    void Function(String inputName, double oldValue, double newValue)?
        onNumericInputValueChange,
    void Function(String inputName, bool oldValue, bool newValue)?
        onBooleanInputValueChange,
    void Function(String inputName)? onInputFired,
  }) {}

  @override
  void dispose() {
    _disposed = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

void main() {
  late Directory dir;
  late File lottieFile;
  late _FakeFfiPlayer fakePlayer;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('dotlottie_desktop_anim_id');
    lottieFile = File('${dir.path}/multi.lottie')
      ..writeAsBytesSync(Uint8List.fromList([0x50, 0x4b, 0x03, 0x04]));
    fakePlayer = _FakeFfiPlayer();
    debugDesktopPlayerFactory = () => fakePlayer;
  });

  tearDown(() {
    debugDesktopPlayerFactory = null;
    dir.deleteSync(recursive: true);
  });

  final linux = TargetPlatformVariant.only(TargetPlatform.linux);

  testWidgets(
      'selects requested animationId after load and before stateMachineId and onViewCreated',
      (tester) async {
    DotLottieViewController? controller;
    final events = <String>[];

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DotLottieView(
          sourceType: 'file',
          source: lottieFile.path,
          animationId: 'anim_b',
          stateMachineId: 'sm_1',
          onViewCreated: (c) {
            controller = c;
            events.add('onViewCreated');
          },
        ),
      ),
    );
    await _settle(tester);

    expect(controller, isNotNull);
    expect(await controller!.activeAnimationId(), 'anim_b');
    expect(
      fakePlayer.calls,
      [
        'loadBytes',
        'loadAnimation:anim_b',
        'loadStateMachine:sm_1',
        'startStateMachine',
      ],
    );
    expect(events, ['onViewCreated']);
  }, variant: linux);

  testWidgets('keeps default first animation when animationId is null or empty',
      (tester) async {
    DotLottieViewController? controller;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DotLottieView(
          sourceType: 'file',
          source: lottieFile.path,
          onViewCreated: (c) => controller = c,
        ),
      ),
    );
    await _settle(tester);

    expect(controller, isNotNull);
    expect(await controller!.activeAnimationId(), 'anim_a');
    expect(fakePlayer.calls, ['loadBytes']);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DotLottieView(
          sourceType: 'file',
          source: lottieFile.path,
          animationId: '',
          onViewCreated: (c) => controller = c,
        ),
      ),
    );
    await _settle(tester);

    expect(await controller!.activeAnimationId(), 'anim_a');
    expect(fakePlayer.calls, ['loadBytes']);
  }, variant: linux);

  testWidgets('switches animation when animationId updates on desktop',
      (tester) async {
    DotLottieViewController? controller;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DotLottieView(
          sourceType: 'file',
          source: lottieFile.path,
          animationId: 'anim_a',
          onViewCreated: (c) => controller = c,
        ),
      ),
    );
    await _settle(tester);
    expect(await controller!.activeAnimationId(), 'anim_a');

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DotLottieView(
          sourceType: 'file',
          source: lottieFile.path,
          animationId: 'anim_b',
          onViewCreated: (c) => controller = c,
        ),
      ),
    );
    await _settle(tester);
    expect(await controller!.activeAnimationId(), 'anim_b');
    expect(
      fakePlayer.calls,
      ['loadBytes', 'loadAnimation:anim_a', 'loadAnimation:anim_b'],
    );
  }, variant: linux);

  testWidgets('does not call loadAnimation after unmount during async load',
      (tester) async {
    final loadCompleter = Completer<void>();
    fakePlayer.pendingLoadUrl = loadCompleter;

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: DotLottieView(
          sourceType: 'url',
          source: 'https://example.com/multi.lottie',
          animationId: 'anim_b',
        ),
      ),
    );
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    expect(fakePlayer.isDisposed, isTrue);

    loadCompleter.complete();
    await _settle(tester);

    expect(fakePlayer.calls, ['loadUrl']);
  }, variant: linux);
}
