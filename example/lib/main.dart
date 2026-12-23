import 'package:material_ui/material_ui.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

void main() {
  runApp(const MaterialApp(home: ExamplePage()));
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  String _status = 'Вимкнено';

  Future<void> _toggle() async {
    String status;
    try {
      status = await MyFlashlightPlugin.toggle() ? 'Увімкнено' : 'Вимкнено';
    } on FlashlightException catch (error) {
      status = error.message;
    }
    if (mounted) {
      setState(() => _status = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ліхтарик')),
      body: Center(child: Text(_status)),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggle,
        child: const Icon(Icons.flashlight_on),
      ),
    );
  }
}
