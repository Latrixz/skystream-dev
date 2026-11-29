import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/providers/device_info_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/focus/text_field_keys.dart';
import '../profiles/profiles.dart';
import '../sync/sync_scan_screen.dart';
import 'party_bullets.dart';
import 'party_chat_panel.dart';
import 'party_client.dart';
import 'party_code.dart';
import 'party_memory.dart';
import 'party_room.dart';
import 'party_session.dart';
import 'party_surface.dart';

const List<String> kPartyReactions = [
  '❤️',
  '😂',
  '😮',
  '😢',
  '👏',
  '🔥',
  '👍',
  '👀',
];

/// Start, join or manage a watch party. From the player it can start one;
/// elsewhere only join.
/// [onPlay] plays the title it was opened from.
Future<void> showPartyDialog(
  BuildContext context, {
  bool canStart = true,
  VoidCallback? onPlay,
}) => showDialog<void>(
  context: context,
  builder: (dialog) => Dialog(
    insetPadding: const EdgeInsets.all(20),
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: PartyPanel(canStart: canStart, onPlay: onPlay),
    ),
  ),
);

/// Why this video can't be watched together. (Notices stand down over the
/// player.)
Future<void> showPartyCannot(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.party),
      content: Text(l10n.partyCannot),
      actions: [
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(dialog),
          child: Text(MaterialLocalizations.of(dialog).okButtonLabel),
        ),
      ],
    ),
  );
}

/// The same beside the video.
Future<void> showPartyInPlayer(BuildContext context, {bool isTv = false}) =>
    showPartyDrawer(
      context,
      isTv: isTv,
      builder: (_) => const PartyPanel(canStart: true),
    );

/// Offers to go back to a party this device dropped out of, such as by a
/// restart. Asked once past "Who's watching?", which keeps the app's navigator
/// off screen ([contextOf] null) until the frame after it is answered.
Future<void> offerPartyRejoin(
  BuildContext? Function() contextOf, {
  @visibleForTesting Future<bool> Function(String code)? exists,
}) async {
  if (PartySession.instance.active || await PartyMemory.recall() == null) {
    return;
  }
  final context = await _pastGate(contextOf);
  // Whoever is watching may have taken their time.
  final party = await PartyMemory.recall();
  if (context == null || party == null) return;
  try {
    if (!await (exists ?? PartyClient.exists)(party.code)) {
      await PartyMemory.forget();
      return;
    }
  } catch (_) {
    return; // Offline: asked at the next start.
  }
  if (!context.mounted || PartySession.instance.active) return;
  final l10n = AppLocalizations.of(context)!;
  final back = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.party),
      content: Text(l10n.partyRejoin(prettyPartyCode(party.code))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l10n.partyLeave),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l10n.partyRejoinYes),
        ),
      ],
    ),
  );
  if (back == false) await PartyMemory.forget();
  if (back != true || PartySession.instance.active) return;
  final me = Profiles.active;
  PartySession.instance.enter(
    PartyClient(
      code: party.code,
      name: me.name,
      avatar: me.avatar,
      hostKey: party.hostKey,
      secret: party.secret,
    ),
  );
}

Future<BuildContext?> _pastGate(BuildContext? Function() contextOf) async {
  if (!Profiles.gatePassed) {
    final passed = Completer<void>();
    void look() {
      if (Profiles.gatePassed && !passed.isCompleted) passed.complete();
    }

    Profiles.changed.addListener(look);
    await passed.future;
    Profiles.changed.removeListener(look);
  }
  // The navigator comes with the next frame; not at all if the app restarted
  // into another profile, which asks for itself.
  for (var i = 0; i < 25; i++) {
    final context = contextOf();
    if (context != null) return context;
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  return null;
}

class PartyPanel extends ConsumerStatefulWidget {
  const PartyPanel({required this.canStart, this.onPlay, super.key});

  final bool canStart;
  final VoidCallback? onPlay;

  /// How many are on screen.
  static final ValueNotifier<int> open = ValueNotifier(0);

  @override
  ConsumerState<PartyPanel> createState() => _PartyPanelState();
}

class _PartyPanelState extends ConsumerState<PartyPanel> {
  final _session = PartySession.instance;
  final _code = TextEditingController();
  late final _codeFocus = FocusNode(onKeyEvent: remoteTextFieldKeysFor(_code));
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _session.addListener(_changed);
    PartyPanel.open.value++;
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    PartyPanel.open.value--;
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  bool get _canScan {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    final device = ref.watch(deviceProfileProvider).value;
    return device != null && !device.isTv;
  }

  PartyClient _client(String code, {String? hostKey}) {
    final me = Profiles.active;
    return PartyClient(
      code: code,
      name: me.name,
      avatar: me.avatar,
      hostKey: hostKey,
    );
  }

  Future<void> _run(Future<void> Function(AppLocalizations l10n) action) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action(l10n);
    } catch (_) {
      _message = l10n.partyOffline;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start() => _run((_) async {
    final (code, key) = await PartyClient.create();
    _session.enter(_client(code, hostKey: key));
  });

  Future<void> _join(String raw) => _run((l10n) async {
    final code = partyCodeFrom(raw);
    if (code == null || !await PartyClient.exists(code)) {
      _message = l10n.partyUnknown;
      return;
    }
    _session.enter(_client(code));
  });

  Future<void> _scan(AppLocalizations l10n) async {
    final code = await Navigator.of(context, rootNavigator: true).push<Object>(
      MaterialPageRoute<Object>(
        builder: (_) => SyncScanScreen(
          parse: partyCodeFrom,
          hint: l10n.partyScanHint,
          wrong: l10n.partyScanWrong,
        ),
      ),
    );
    if (code is String && mounted) await _join(code);
  }

  String? _problem(AppLocalizations l10n) => switch (_session.problem) {
    null => null,
    PartyProblem.full => l10n.partyFull,
    PartyProblem.replaced => l10n.partyReplaced,
    PartyProblem.unknownRoom => l10n.partyUnknown,
    PartyProblem.over => l10n.partyOver,
    PartyProblem.offline => l10n.partyOffline,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = _message ?? _problem(l10n);
    final room = _session.active ? _session.room : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PartyHeader(
          title: l10n.party,
          subtitle: room == null
              ? null
              : l10n.partyWatching(room.members.length),
          leading: room == null
              ? null
              : PartyFaces(members: room.members, size: 30, most: 3),
          actions: [
            if (_session.active)
              IconButton(
                tooltip: l10n.partyChat,
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  unawaited(
                    showPartyChat(
                      navigator.context,
                      isTv:
                          ref.read(deviceProfileProvider).value?.isTv ?? false,
                    ),
                  );
                },
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
              ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_session.active) ..._inside(l10n) else ..._outside(l10n),
                if (message != null && !_session.active) ...[
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                if (_busy) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _outside(AppLocalizations l10n) => [
    Text(l10n.partyIntro),
    const SizedBox(height: 16),
    if (widget.canStart) ...[
      FilledButton.icon(
        autofocus: true,
        onPressed: _busy ? null : _start,
        icon: const Icon(Icons.groups_rounded),
        label: Text(l10n.partyStart),
      ),
      const SizedBox(height: 16),
    ],
    if (_canScan) ...[
      FilledButton.tonalIcon(
        onPressed: _busy ? null : () => _scan(l10n),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: Text(l10n.syncScan),
      ),
      const SizedBox(height: 12),
    ],
    Row(
      children: [
        Expanded(
          child: TextField(
            controller: _code,
            focusNode: _codeFocus,
            autofocus: !widget.canStart,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9 -]')),
            ],
            decoration: InputDecoration(
              hintText: l10n.partyCode,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: _join,
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.tonal(
          onPressed: _busy ? null : () => _join(_code.text),
          child: Text(l10n.syncJoin),
        ),
      ],
    ),
  ];

  List<Widget> _inside(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final code = _session.code!;
    final room = _session.room;
    return [
      _invite(l10n, code),
      const SizedBox(height: 14),
      if (room == null)
        Text(
          _session.link == PartyLink.lost
              ? l10n.partyReconnecting
              : l10n.partyConnecting,
        )
      else ...[
        Row(
          children: [
            Icon(
              room.media == null
                  ? Icons.hourglass_empty_rounded
                  : Icons.play_circle_outline_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                room.media?.label ??
                    (!room.isHost
                        ? l10n.partyNotStarted
                        : widget.onPlay != null
                        ? l10n.partyPressWatch
                        : l10n.partyYoursToStart),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (_playLabel(l10n, room) case final label?) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            autofocus: true,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => _play(room),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(label),
          ),
        ],
        const SizedBox(height: 10),
        if (_session.otherCut case final mine?)
          if (room.cut case final theirs?) _otherCut(l10n, mine, theirs),
        for (final member in room.members) _member(l10n, room, member),
        if (room.isHost)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l10n.partyEveryone, style: theme.textTheme.bodyMedium),
            value: room.everyone,
            onChanged: _session.setEveryone,
          )
        else if (!room.mayControl)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.partyHostOnly,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
      const SizedBox(height: 10),
      TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: theme.colorScheme.error,
          backgroundColor: theme.colorScheme.error.withValues(alpha: 0.1),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: () {
          _session.leave();
          unawaited(Navigator.of(context).maybePop());
        },
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: Text(l10n.partyLeave),
      ),
    ];
  }

  /// What there is to play from here: the host's title before the party has
  /// one, the party's for whoever isn't at its player.
  String? _playLabel(AppLocalizations l10n, PartyRoom room) {
    if (_session.hasPlayer) return null;
    if (room.media == null) {
      return room.isHost && widget.onPlay != null
          ? l10n.partyStartWatching
          : null;
    }
    return _session.finding == room.media!.key ? null : l10n.partyWatchNow;
  }

  void _play(PartyRoom room) {
    final start = room.media == null ? widget.onPlay : _session.reopen;
    Navigator.of(context).pop();
    start?.call();
  }

  Widget _invite(AppLocalizations l10n, String code) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            // The blank border scanners look for.
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: QrImageView(
              data: partyLink(code),
              size: 88,
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          prettyPartyCode(code),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      autofocus:
                          _session.room == null ||
                          _playLabel(l10n, _session.room!) == null,
                      tooltip: l10n.partyCopy,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _copy(code),
                      icon: Icon(
                        _copied ? Icons.check_rounded : Icons.copy_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                Text(
                  l10n.partyCodeNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _copied = false;

  void _copy(String code) {
    unawaited(Clipboard.setData(ClipboardData(text: code)));
    setState(() => _copied = true);
  }

  /// "+5s", as signs and a unit alone.
  static String _seconds(int n) =>
      '${n > 0 ? '+' : (n < 0 ? '−' : '')}${n.abs()}s';

  /// Another version of the video than the host's: moved by hand, as the same
  /// time is another picture.
  Widget _otherCut(AppLocalizations l10n, PartyCut mine, PartyCut theirs) {
    final shift = _session.shift;
    Widget move(int seconds) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => _session.setShift(shift + seconds),
          child: Text(_seconds(seconds)),
        ),
      ),
    );
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.partyOtherCut(
                partyLength(mine.length),
                partyLength(theirs.length),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                move(-5),
                move(-1),
                SizedBox(
                  width: 64,
                  child: Text(
                    _seconds(shift.round()),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                move(1),
                move(5),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _member(AppLocalizations l10n, PartyRoom room, PartyMember member) {
    final theme = Theme.of(context);
    final waiting = room.waiting.contains(member.id);
    final status = switch (member) {
      _ when member.away => l10n.partyAway,
      _ when room.media != null && !member.watching => l10n.partyNotWatching,
      _ when room.media != null && waiting => l10n.partyLoading,
      _ when member.slow => l10n.partySlow,
      _ when room.media != null && !member.ready => l10n.partyLoading,
      _ => null,
    };
    final muted = _session.muted.contains(member.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Opacity(
            opacity: member.away ? 0.45 : 1,
            child: PartyFace(avatar: member.avatar, size: 36),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.id == room.you
                      ? '${member.name} (${l10n.partyYou})'
                      : member.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (status != null)
                  Text(
                    status,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (member.id == room.host)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                l10n.partyHost,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (member.id != room.you)
            IconButton(
              tooltip: muted ? l10n.partyUnmute : l10n.partyMute,
              visualDensity: VisualDensity.compact,
              onPressed: () => _session.mute(member.id, on: !muted),
              icon: Icon(
                muted
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// 44:41, or 1:44:41.
String partyLength(double seconds) {
  final s = seconds.round();
  String two(int n) => n.toString().padLeft(2, '0');
  return s >= 3600
      ? '${s ~/ 3600}:${two(s ~/ 60 % 60)}:${two(s % 60)}'
      : '${s ~/ 60}:${two(s % 60)}';
}

/// What a party shows over the picture: who is being waited for, a dropped
/// connection, and reactions floating up.
class PartyOverlay extends StatefulWidget {
  const PartyOverlay({super.key});

  @override
  State<PartyOverlay> createState() => _PartyOverlayState();
}

/// Across the whole picture, and never two in a row side by side.
const List<double> _places = [
  0.5, 0.15, 0.8, 0.32, 0.65, 0.04, 0.92, 0.42, 0.22, 0.73, //
];

class _PartyOverlayState extends State<PartyOverlay> {
  final _session = PartySession.instance;
  final List<(int, String, String)> _floating = [];
  StreamSubscription<(String, String)>? _reactions;
  Stream<(String, String)>? _from;
  int _next = 0;

  /// The notice of another version, for a while once it is known.
  bool _cutTold = false;
  Timer? _cutNotice;

  /// That the host left the video, for a while once they have.
  bool _idleTold = false;
  Timer? _idleNotice;

  @override
  void initState() {
    super.initState();
    _session.addListener(_changed);
    _listen();
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    _cutNotice?.cancel();
    _idleNotice?.cancel();
    unawaited(_reactions?.cancel());
    super.dispose();
  }

  void _listen() {
    final stream = _session.active ? _session.reactions : null;
    if (stream == _from) return;
    _from = stream;
    unawaited(_reactions?.cancel());
    _reactions = stream?.listen((r) {
      final (from, emoji) = r;
      if (!mounted ||
          !kPartyReactions.contains(emoji) ||
          _session.muted.contains(from)) {
        return;
      }
      final name = _session.room?.members
          .where((m) => m.id == from)
          .firstOrNull
          ?.name;
      setState(() {
        _floating.add((_next++, emoji, name ?? ''));
        if (_floating.length > 12) _floating.removeAt(0);
      });
    });
  }

  void _changed() {
    _listen();
    final room = _session.room;
    if (room == null || room.isHost || !room.hostIdle) {
      _idleTold = false;
      _idleNotice?.cancel();
      _idleNotice = null;
    } else if (!_idleTold) {
      _idleTold = true;
      _idleNotice = Timer(const Duration(seconds: 8), () {
        if (mounted) setState(() => _idleNotice = null);
      });
    }
    if (_session.otherCut == null) {
      _cutTold = false;
      _cutNotice?.cancel();
      _cutNotice = null;
    } else if (!_cutTold) {
      _cutTold = true;
      _cutNotice = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(() => _cutNotice = null);
      });
    }
    if (mounted) setState(() {});
  }

  String _hostName(AppLocalizations l10n) =>
      _session.room?.members
          .where((m) => m.id == _session.room!.host)
          .firstOrNull
          ?.name ??
      l10n.partyHost;

  String? _status(AppLocalizations l10n) {
    if (!_session.active) return null;
    if (_session.link == PartyLink.lost) return l10n.partyReconnecting;
    if (_session.matching) return l10n.partyMatching;
    if (_cutNotice != null) return l10n.partyOtherCutShort;
    if (_idleNotice != null) return l10n.partyHostLeft(_hostName(l10n));
    final room = _session.room;
    if (room == null || !room.playing || room.waiting.isEmpty) return null;
    final names = [
      for (final m in room.members)
        if (room.waiting.contains(m.id) && m.id != room.you) m.name,
    ];
    return names.isEmpty ? null : l10n.partyWaiting(names.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = _status(l10n);
    final asking = _session.stillWatchingUntil != null || _session.asleep;
    if (!_session.active) return const SizedBox.shrink();
    return IgnorePointer(
      child: SafeArea(
        child: Stack(
          children: [
            const Positioned.fill(child: PartyBullets()),
            if (status != null)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 64),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            if (asking)
              Center(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bedtime_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.partyStillWatching,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _session.asleep
                            ? l10n.partyAsleep
                            : l10n.partyStillWatchingBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            for (final (id, emoji, name) in _floating)
              _Floating(
                key: ValueKey(id),
                emoji: emoji,
                name: name,
                at: _places[id % _places.length],
                onDone: () {
                  if (mounted) {
                    setState(() => _floating.removeWhere((f) => f.$1 == id));
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Floating extends StatelessWidget {
  const _Floating({
    required this.emoji,
    required this.name,
    required this.at,
    required this.onDone,
    super.key,
  });

  final String emoji;
  final String name;

  /// How far across the screen, 0 to 1.
  final double at;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 2600),
    onEnd: onDone,
    builder: (context, t, child) => Align(
      alignment: Alignment(
        // Swaying a little on the way up.
        at * 1.8 - 0.9 + 0.03 * math.sin(t * 2 * math.pi),
        0.7 - 1.0 * Curves.easeOut.transform(t),
      ),
      child: Opacity(opacity: t < 0.7 ? 1 : (1 - t) / 0.3, child: child),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 34)),
        if (name.isNotEmpty)
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              shadows: [Shadow(blurRadius: 4)],
            ),
          ),
      ],
    ),
  );
}
