import 'package:flutter/material.dart';

import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/l10n/app_strings.dart';

/// Back button, title and '+' of the detail screens.
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.title,
    required this.addTooltip,
    required this.onAdd,
  });

  final String title;
  final String addTooltip;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
          RoundIconButton(
            icon: Icons.add_rounded,
            tooltip: context.tr(addTooltip),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
