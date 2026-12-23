import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FlashlightException implements Exception {
  const FlashlightException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MyFlashlightPlugin {
  static const _channel = MethodChannel('my_flashlight_plugin');

  /// Перемикає ліхтарик і повертає його новий стан.
  static Future<bool> toggle() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw const FlashlightException('Ліхтарик працює лише на Android');
    }

    try {
      return await _channel.invokeMethod<bool>('toggle') ?? false;
    } on PlatformException catch (error) {
      throw FlashlightException(error.message ?? 'Помилка ліхтарика');
    } on MissingPluginException {
      throw const FlashlightException('Плагін недоступний на цьому пристрої');
    }
  }
}
