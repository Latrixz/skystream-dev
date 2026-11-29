import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/focus/text_field_keys.dart';
import 'party_chat.dart';
import 'party_session.dart';

/// A message box and the phrases to send at a press.
class PartyComposer extends StatefulWidget {
  const PartyComposer({
    this.phrasesFirst = false,
    this.autofocus = true,
    this.phrases = true,
    this.oneLine = false,
    this.onSent,
    super.key,
  });

  /// A remote's keyboard is the slow way: it starts on the phrases.
  final bool phrasesFirst;
  final bool autofocus;
  final bool phrases;

  /// The phrases in a row to slide, where there is little height.
  final bool oneLine;
  final VoidCallback? onSent;

  @override
  State<PartyComposer> createState() => _PartyComposerState();
}

class _PartyComposerState extends State<PartyComposer> {
  final _text = TextEditingController();
  late final _focus = FocusNode(onKeyEvent: remoteTextFieldKeysFor(_text));

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _send(String text) {
    if (text.trim().isEmpty) return;
    PartySession.instance.say(text.trim());
    _text.clear();
    widget.onSent?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final phrases = [
      l10n.partyPhraseHaha,
      l10n.partyPhraseWow,
      l10n.partyPhrasePause,
      l10n.partyPhraseBrb,
      l10n.partyPhraseBack,
      l10n.partyPhraseGood,
      l10n.partyPhraseNo,
      l10n.partyPhraseLove,
    ];
    final written = _text.text.trim().isNotEmpty;
    final chips = [
      for (final p in phrases)
        ActionChip(
          autofocus:
              widget.autofocus && widget.phrasesFirst && p == phrases.first,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.zero,
          labelPadding: const EdgeInsets.symmetric(horizontal: 10),
          shape: const StadiumBorder(),
          side: BorderSide.none,
          backgroundColor: colors.onSurface.withValues(alpha: 0.1),
          label: Text(p, style: const TextStyle(fontSize: 13)),
          onPressed: () => _send(p),
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kept in its place when it isn't shown: without it the box below would
        // be another one, and lose the keyboard.
        Visibility(
          visible: widget.phrases,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: widget.oneLine
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(spacing: 6, children: chips),
                  )
                // All in view: a mouse can't pull a row sideways.
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Wrap(spacing: 6, runSpacing: 6, children: chips),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextField(
            controller: _text,
            focusNode: _focus,
            autofocus: widget.autofocus && !widget.phrasesFirst,
            textInputAction: TextInputAction.send,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(kPartyChatLength),
            ],
            decoration: InputDecoration(
              hintText: l10n.partyChatHint,
              filled: true,
              fillColor: colors.onSurface.withValues(alpha: 0.08),
              contentPadding: const EdgeInsets.fromLTRB(18, 12, 8, 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(5),
                child: IconButton.filled(
                  tooltip: l10n.partySend,
                  style: IconButton.styleFrom(
                    backgroundColor: written
                        ? colors.primary
                        : colors.onSurface.withValues(alpha: 0.1),
                    foregroundColor: written
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                  onPressed: () => _send(_text.text),
                  icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                ),
              ),
            ),
            onSubmitted: (text) {
              _send(text);
              if (widget.onSent == null) _focus.requestFocus();
            },
          ),
        ),
      ],
    );
  }
}
