import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('my_flashlight_plugin');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('на Android повертає стан ліхтарика', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(channel, (call) async => true);

    expect(await MyFlashlightPlugin.toggle(), isTrue);
  });

  test('на iOS повідомляє, що функція не підтримується', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await expectLater(
      MyFlashlightPlugin.toggle(),
      throwsA(isA<FlashlightException>()),
    );
  });

  test('помилка без спалаху', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'NO_FLASH', message: 'Немає спалаху');
    });

    await expectLater(
      MyFlashlightPlugin.toggle(),
      throwsA(isA<FlashlightException>()),
    );
  });
}
