import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/cards_wrapper.dart';
import 'party_dialog.dart';
import 'party_session.dart';

/// Home's way into a watch party: to join one, or see the one this is in.
class PartyHomeButton extends StatelessWidget {
  const PartyHomeButton({required this.background, super.key});

  final Color background;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: PartySession.instance,
      builder: (context, _) {
        final active = PartySession.instance.active;
        return Tooltip(
          message: l10n.party,
          child: CardsWrapper(
            scaleFactor: 1.01,
            onTap: () => showPartyDialog(context, canStart: false),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? theme.primary : background,
              ),
              child: Icon(
                Icons.groups_rounded,
                semanticLabel: l10n.party,
                size: 20,
                color: active ? theme.onPrimary : theme.onSurface,
              ),
            ),
          ),
        );
      },
    );
  }
}
