import 'package:material_ui/material_ui.dart';

class AudioPlayer extends StatelessWidget {
  const AudioPlayer({super.key, required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => const SizedBox(height: 54);
}
