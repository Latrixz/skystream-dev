import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profiles/profiles.dart';
import 'party_client.dart';
import 'party_dialog.dart';
import 'party_session.dart';
import 'party_surface.dart';

/// What a party away from the player is doing, as one line.
enum PartyLobby {
  /// The room isn't known yet, or not any more.
  connecting,

  /// This device is the host and has yet to play something.
  yours,

  /// The host hasn't started.
  waiting,

  /// Looking for what they watch on this device's sources.
  finding,

  /// None of them has it.
  missing,

  /// They are watching without this device.
  without,
}

PartyLobby? partyLobbyOf(PartySession session) {
  if (!session.active || session.hasPlayer) return null;
  final room = session.room;
  if (room == null || session.link == PartyLink.lost) {
    return PartyLobby.connecting;
  }
  final media = room.media;
  if (media == null) return room.isHost ? PartyLobby.yours : PartyLobby.waiting;
  if (session.finding == media.key) return PartyLobby.finding;
  if (session.missing == media.key) return PartyLobby.missing;
  return PartyLobby.without;
}

/// A bar along the bottom while this device is in a party and not at the
/// player: otherwise someone waiting for the host sees nothing at all.
class PartyLobbyBar extends StatefulWidget {
  const PartyLobbyBar({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  State<PartyLobbyBar> createState() => _PartyLobbyBarState();
}

class _PartyLobbyBarState extends State<PartyLobbyBar> {
  late final Listenable _changes = Listenable.merge([
    PartySession.instance,
    PartyPanel.open,
    Profiles.changed,
  ]);
  bool _looking = false;

  @override
  void initState() {
    super.initState();
    _changes.addListener(_look);
    widget.router.routerDelegate.addListener(_look);
  }

  @override
  void dispose() {
    _changes.removeListener(_look);
    widget.router.routerDelegate.removeListener(_look);
    super.dispose();
  }

  /// Told from inside a build as often as not: the next frame shows it.
  void _look() {
    if (_looking) return;
    _looking = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _looking = false;
        if (mounted) setState(() {});
      })
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) {
    final lobby = partyLobbyOf(PartySession.instance);
    final show =
        lobby != null &&
        PartyPanel.open.value == 0 &&
        Profiles.gatePassed &&
        !playerRouteIsOnTop(widget.router);
    return Stack(
      children: [
        Positioned.fill(child: widget.child),
        if (show)
          Positioned(
            left: 16,
            right: 16,
            // Above a phone's dock.
            bottom:
                MediaQuery.viewPaddingOf(context).bottom +
                (MediaQuery.sizeOf(context).width < 600 ? 92 : 20),
            child: Center(child: PartyLobbyPill(lobby: lobby)),
          ),
      ],
    );
  }
}

class PartyLobbyPill extends StatelessWidget {
  const PartyLobbyPill({required this.lobby, super.key});

  final PartyLobby lobby;

  void _openWindow() {
    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      unawaited(showPartyDialog(context, canStart: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = PartySession.instance;
    final room = session.room;
    final text = switch (lobby) {
      PartyLobby.connecting => l10n.partyConnecting,
      PartyLobby.yours => l10n.partyYoursToStart,
      PartyLobby.waiting => l10n.partyNotStarted,
      PartyLobby.finding => l10n.partyFinding(room!.media!.label),
      PartyLobby.missing => l10n.partyNotFound(
        room!.media!.label,
        room.media!.source,
      ),
      PartyLobby.without => room!.media!.label,
    };
    final again = lobby == PartyLobby.without || lobby == PartyLobby.missing;
    return Theme(
      data: partyDarkTheme(Theme.of(context)),
      child: Builder(
        builder: (context) => Material(
          color: const Color(0xF2171B23),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(34),
            side: const BorderSide(color: Color(0x29FFFFFF), width: 0.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            // A remote goes to the party's own button on Home.
            canRequestFocus: false,
            onTap: _openWindow,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (room == null || room.members.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.groups_rounded, size: 22),
                      )
                    else
                      PartyFaces(members: room.members, size: 34, most: 3),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.party,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            text,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (again)
                      FilledButton(
                        onPressed: session.reopen,
                        child: Text(
                          lobby == PartyLobby.missing
                              ? l10n.retry
                              : l10n.partyWatchNow,
                        ),
                      )
                    else if (lobby == PartyLobby.yours)
                      const Icon(Icons.expand_less_rounded, size: 22)
                    else
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
