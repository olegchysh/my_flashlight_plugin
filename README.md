# my_flashlight_plugin

Плагін Flutter для ліхтарика на Android. Лабораторна робота №7.

```yaml
dependencies:
  my_flashlight_plugin:
    git:
      url: https://github.com/olegchysh/my_flashlight_plugin.git
```

```dart
try {
  final isOn = await MyFlashlightPlugin.toggle();
} on FlashlightException catch (error) {
  print(error.message);
}
```

На iOS, у вебі та на пристроях без спалаху `toggle()` кидає
`FlashlightException` з поясненням.
