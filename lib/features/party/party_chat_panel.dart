import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import 'party_chat.dart';
import 'party_client.dart';
import 'party_composer.dart';
import 'party_dialog.dart';
import 'party_room.dart';
import 'party_session.dart';
import 'party_surface.dart';

/// The party's chat over the video: reactions, messages and what to say.
Future<void> showPartyChat(BuildContext context, {bool isTv = false}) =>
    showPartyDrawer(
      context,
      isTv: isTv,
      builder: (_) => PartyChatPanel(isTv: isTv),
    );

class PartyChatPanel extends StatefulWidget {
  const PartyChatPanel({this.isTv = false, super.key});

  final bool isTv;

  @override
  State<PartyChatPanel> createState() => _PartyChatPanelState();
}

class _PartyChatPanelState extends State<PartyChatPanel> {
  final _session = PartySession.instance;
  final _scroll = ScrollController();
  final _listFocus = FocusNode(debugLabel: 'party-chat-list');
  bool _settings = false;
  bool _listFocused = false;

  @override
  void initState() {
    super.initState();
    _session.addListener(_changed);
    unawaited(PartyChatStyle.load());
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    _scroll.dispose();
    _listFocus.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    // The party ended under it.
    if (!_session.active) {
      unawaited(Navigator.of(context).maybePop());
      return;
    }
    setState(() {});
  }

  /// A remote reads back through the messages before it leaves them.
  KeyEventResult _listKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_scroll.hasClients) {
      return KeyEventResult.ignored;
    }
    final up = event.logicalKey == LogicalKeyboardKey.arrowUp;
    if (!up && event.logicalKey != LogicalKeyboardKey.arrowDown) {
      return KeyEventResult.ignored;
    }
    final at = _scroll.position;
    // Newest first: up is further along.
    final to = (at.pixels + (up ? 120 : -120)).clamp(
      at.minScrollExtent,
      at.maxScrollExtent,
    );
    if (to == at.pixels) return KeyEventResult.ignored;
    unawaited(
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
      ),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final room = _session.room;
    // Touch brings the keyboard by tapping the box, not by opening the chat.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return LayoutBuilder(
      builder: (context, box) {
        final bar = box.maxHeight < 100;
        // The same children in the same places however much room there is:
        // one that came and went took the box's focus, and so the keyboard,
        // with it.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Visibility(visible: !bar, child: _header(l10n, room)),
            const Divider(
              height: 0.5,
              thickness: 0.5,
              color: Color(0x1FFFFFFF),
            ),
            Expanded(
              child: bar
                  ? const SizedBox.shrink()
                  : _settings
                  ? const PartyChatSettings()
                  : _messages(l10n, room),
            ),
            Visibility(
              visible: !typing && !_settings,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: PartyReactions(),
              ),
            ),
            Visibility(
              visible: !_settings,
              child: PartyComposer(
                phrasesFirst: widget.isTv,
                autofocus: widget.isTv || _desktop,
                phrases: !typing,
                oneLine: !widget.isTv && box.maxHeight < 480,
              ),
            ),
            SizedBox(height: bar ? 4 : 14),
          ],
        );
      },
    );
  }

  static bool get _desktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    _ => false,
  };

  Widget _header(AppLocalizations l10n, PartyRoom? room) => PartyHeader(
    title: _settings ? l10n.partyBullets : l10n.partyChat,
    subtitle: _settings
        ? l10n.partyBulletsBody
        : _session.link == PartyLink.lost
        ? l10n.partyReconnecting
        : room == null
        ? l10n.partyConnecting
        : l10n.partyWatching(room.members.length),
    leading: room == null || _settings
        ? null
        : PartyFaces(members: room.members, size: 30, most: 3),
    actions: [
      IconButton(
        tooltip: _settings ? l10n.partyChat : l10n.partyBullets,
        onPressed: () => setState(() => _settings = !_settings),
        icon: Icon(
          _settings ? Icons.chat_bubble_outline_rounded : Icons.tune_rounded,
          size: 20,
        ),
      ),
      IconButton(
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.close_rounded, size: 20),
      ),
    ],
  );

  Widget _messages(AppLocalizations l10n, PartyRoom? room) {
    final log = _session.chatLog;
    final colors = Theme.of(context).colorScheme;
    if (log.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.forum_rounded,
                size: 40,
                color: colors.onSurface.withValues(alpha: 0.25),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.partyChatEmpty,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }
    return Focus(
      focusNode: _listFocus,
      onKeyEvent: _listKey,
      onFocusChange: (on) => setState(() => _listFocused = on),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: _listFocused && widget.isTv
                ? Colors.white
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: ListView.builder(
          controller: _scroll,
          reverse: true,
          padding: const EdgeInsets.fromLTRB(14, 12, 18, 12),
          itemCount: log.length,
          itemBuilder: (context, i) {
            final at = log.length - 1 - i;
            final chat = log[at];
            final first = at == 0 || log[at - 1].from != chat.from;
            return PartyMessage(
              chat: chat,
              mine: chat.from == room?.you,
              first: first,
            );
          },
        ),
      ),
    );
  }
}

/// One message in the list; those in a row from one member share a name.
class PartyMessage extends StatelessWidget {
  const PartyMessage({
    required this.chat,
    required this.mine,
    required this.first,
    super.key,
  });

  final PartyChat chat;
  final bool mine;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: mine ? colors.primary : colors.onSurface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        chat.text,
        style: TextStyle(
          color: mine ? colors.onPrimary : colors.onSurface,
          fontSize: 14.5,
          height: 1.3,
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? 12 : 3),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mine)
            const SizedBox(width: 48)
          else ...[
            SizedBox(
              width: 30,
              child: first ? PartyFace(avatar: chat.avatar, size: 30) : null,
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (first && !mine)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 3),
                    child: Text(
                      chat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                bubble,
              ],
            ),
          ),
          if (!mine) const SizedBox(width: 32),
        ],
      ),
    );
  }
}

/// The reactions, in one strip however wide it is.
class PartyReactions extends StatelessWidget {
  const PartyReactions({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      children: [
        for (final e in kPartyReactions)
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => PartySession.instance.react(e),
                icon: Text(
                  e,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// How this device shows messages over the video.
class PartyChatSettings extends StatelessWidget {
  const PartyChatSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<PartyChatStyle>(
      valueListenable: PartyChatStyle.current,
      builder: (context, style, _) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          SwitchListTile(
            autofocus: true,
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.partyBulletsShow),
            value: style.show,
            onChanged: (v) => PartyChatStyle.set(style.copyWith(show: v)),
          ),
          _choice(
            context,
            l10n.partyBulletsSize,
            [
              for (final v in BulletSize.values)
                (
                  v,
                  switch (v) {
                    BulletSize.small => l10n.partySmall,
                    BulletSize.medium => l10n.partyMedium,
                    BulletSize.large => l10n.partyLarge,
                  },
                ),
            ],
            style.size,
            (v) => PartyChatStyle.set(style.copyWith(size: v)),
          ),
          _choice(
            context,
            l10n.partyBulletsSpeed,
            [
              for (final v in BulletSpeed.values)
                (
                  v,
                  switch (v) {
                    BulletSpeed.slow => l10n.partySlowSpeed,
                    BulletSpeed.medium => l10n.partyMedium,
                    BulletSpeed.fast => l10n.partyFastSpeed,
                  },
                ),
            ],
            style.speed,
            (v) => PartyChatStyle.set(style.copyWith(speed: v)),
          ),
          _choice(
            context,
            l10n.partyBulletsOpacity,
            [
              for (final v in const [0.4, 0.7, 1.0])
                (v, '${(v * 100).round()}%'),
            ],
            style.opacity,
            (v) => PartyChatStyle.set(style.copyWith(opacity: v)),
          ),
        ],
      ),
    );
  }

  Widget _choice<T extends Object>(
    BuildContext context,
    String title,
    List<(T, String)> all,
    T value,
    ValueChanged<T> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title),
        const SizedBox(height: 8),
        SegmentedButton<T>(
          showSelectedIcon: false,
          segments: [
            for (final (v, label) in all)
              ButtonSegment(value: v, label: Text(label, maxLines: 1)),
          ],
          selected: {if (all.any((a) => a.$1 == value)) value},
          emptySelectionAllowed: true,
          onSelectionChanged: (s) {
            if (s.isNotEmpty) onChanged(s.first);
          },
        ),
      ],
    ),
  );
}
