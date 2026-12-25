import 'package:flutter/material.dart';

import 'app_page_transitions.dart';

class TransitionLabScreen extends StatefulWidget {
  const TransitionLabScreen({super.key});

  @override
  State<TransitionLabScreen> createState() => _TransitionLabScreenState();
}

class _TransitionLabScreenState extends State<TransitionLabScreen> {
  AppTransitionType _selected = AppTransitionType.sharedAxisX;

  void _openPreview() {
    Navigator.of(context).push(
      AppPageTransitions.buildRoute(
        type: _selected,
        page: _PreviewScreen(type: _selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transition Lab')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Animazione', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in AppTransitionType.values)
                  ChoiceChip(
                    label: Text(_labelOf(type)),
                    selected: type == _selected,
                    onSelected: (_) => setState(() => _selected = type),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _openPreview,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Prova animazione'),
            ),
          ],
        ),
      ),
    );
  }

  String _labelOf(AppTransitionType type) => switch (type) {
    AppTransitionType.sharedAxisX => 'Shared X',
    AppTransitionType.sharedAxisY => 'Shared Y',
    AppTransitionType.elevationFade => 'Elevation',
    AppTransitionType.softZoom => 'Soft zoom',
    AppTransitionType.roundedReveal => 'Rounded reveal',
    AppTransitionType.slideUp => 'Slide up',
    AppTransitionType.iosParallax => 'iOS parallax',
  };
}

class _PreviewScreen extends StatelessWidget {
  const _PreviewScreen({required this.type});

  final AppTransitionType type;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(type.name)),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: RepaintBoundary(child: _ChartPlaceholder()),
      ),
    );
  }
}

class _ChartPlaceholder extends StatelessWidget {
  const _ChartPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      alignment: Alignment.center,
      child: const Text('Chart preview'),
    );
  }
}
