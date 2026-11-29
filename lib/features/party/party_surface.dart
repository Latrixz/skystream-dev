import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../profiles/profile_avatar.dart';
import 'party_room.dart';

/// A narrower window gets a sheet from the bottom, a wider one a drawer at the
/// side: the picture stays in view.
const double _sheetBelow = 600;
const double _drawerWidth = 372;

/// Less room than this above a keyboard, and only a bar is shown.
const double _barBelow = 300;
const double _barHeight = 64;

/// Kept clear of a television's edges, which many sets cut off.
const double _overscan = 32;

/// Shows [child] over the video without darkening it, so it can be watched
/// meanwhile. Pressing beside it closes it.
///
/// No blur: over a platform view that is a layer of its own, each frame.
Future<void> showPartyDrawer(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isTv = false,
}) {
  final sheet = !isTv && MediaQuery.sizeOf(context).width < _sheetBelow;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 240),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position:
          Tween(
            begin: sheet ? const Offset(0, 1) : const Offset(1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.fastOutSlowIn),
          ),
      child: child,
    ),
    pageBuilder: (context, _, _) => PartyDrawer(
      isTv: isTv,
      child: Builder(builder: builder),
    ),
  );
}

/// The surface itself: at the side, or along the bottom of a narrow window.
class PartyDrawer extends StatelessWidget {
  const PartyDrawer({required this.child, this.isTv = false, super.key});

  final Widget child;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final sheet = !isTv && size.width < _sheetBelow;
    final room = size.height - keyboard;
    // A keyboard over a phone held sideways leaves room for what is typed and
    // no more: a bar above it, and the picture behind.
    final bar = keyboard > 0 && room < _barBelow;
    final radius = bar
        ? BorderRadius.zero
        : sheet
        ? const BorderRadius.vertical(top: Radius.circular(24))
        : const BorderRadius.horizontal(left: Radius.circular(24));
    return Align(
      alignment: sheet ? Alignment.bottomCenter : Alignment.bottomRight,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SizedBox(
          width: sheet || bar
              ? size.width
              : (isTv ? _drawerWidth + _overscan : _drawerWidth).clamp(
                  0.0,
                  size.width * 0.62,
                ),
          height: bar
              ? math.min(_barHeight, room)
              : sheet
              ? (size.height * 0.62).clamp(0.0, room)
              : size.height - keyboard,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: Color(sheet || bar ? 0xEB101319 : 0xC7101319),
              border: Border.all(color: const Color(0x1FFFFFFF), width: 0.5),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Theme(
                data: partyDarkTheme(Theme.of(context)),
                child: Material(
                  type: MaterialType.transparency,
                  child: SafeArea(
                    left: sheet || bar,
                    top: !sheet && !bar,
                    child: Padding(
                      padding: isTv
                          ? const EdgeInsets.fromLTRB(0, 24, _overscan, 24)
                          : EdgeInsets.zero,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Over a video it is dark, whatever the app's own theme.
ThemeData partyDarkTheme(ThemeData app) {
  final font = app.textTheme.bodyMedium;
  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: app.colorScheme.primary,
      brightness: Brightness.dark,
    ),
    fontFamily: font?.fontFamily,
    fontFamilyFallback: font?.fontFamilyFallback,
    focusColor: const Color(0x33FFFFFF),
  );
}

/// Title, a line under it, and what there is to press.
class PartyHeader extends StatelessWidget {
  const PartyHeader({
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 10),
      child: Row(
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle case final subtitle?)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A round profile picture.
class PartyFace extends StatelessWidget {
  const PartyFace({required this.avatar, this.size = 32, super.key});

  final int avatar;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: ProfileAvatar(avatar: avatar, size: size),
  );
}

/// Pictures overlapping in a row; past [most], how many more.
class PartyFaces extends StatelessWidget {
  const PartyFaces({
    required this.members,
    this.size = 28,
    this.most = 4,
    super.key,
  });

  final List<PartyMember> members;
  final double size;
  final int most;

  @override
  Widget build(BuildContext context) {
    final shown = members.take(most).toList();
    final more = members.length - shown.length;
    final step = size * 0.7;
    final places = shown.length + (more > 0 ? 1 : 0);
    if (places == 0) return const SizedBox.shrink();
    Widget ring(Widget child) => Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF101319),
      ),
      padding: const EdgeInsets.all(1.5),
      child: child,
    );
    return SizedBox(
      width: size + step * (places - 1),
      height: size,
      child: Stack(
        children: [
          for (final (i, m) in shown.indexed)
            Positioned(
              left: step * i,
              child: ring(PartyFace(avatar: m.avatar, size: size - 3)),
            ),
          if (more > 0)
            Positioned(
              left: step * shown.length,
              child: ring(
                DecoratedBox(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF39404D),
                  ),
                  child: Center(
                    child: Text(
                      '+$more',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size * 0.36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Over the loading screen: that this is a party, and with whom.
class PartyJoining extends StatelessWidget {
  const PartyJoining({required this.room, super.key});

  final PartyRoom room;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final others = [
      for (final m in room.members)
        if (m.id != room.you) m,
    ];
    // The host first: theirs is the party.
    others.sort(
      (a, b) => (a.id == room.host ? 0 : 1) - (b.id == room.host ? 0 : 1),
    );
    final names = [for (final m in others.take(3)) m.name].join(', ');
    final more = others.length - 3;
    final who = others.isEmpty
        ? l10n.partyJustYou
        : more > 0
        ? l10n.partyWithMore(names, more)
        : l10n.partyWith(names);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
      decoration: BoxDecoration(
        color: const Color(0xC7101319),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: const Color(0x24FFFFFF), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (others.isEmpty)
            const SizedBox.square(
              dimension: 32,
              child: Icon(Icons.groups_rounded, color: Colors.white, size: 22),
            )
          else
            PartyFaces(members: others, size: 32),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.isHost ? l10n.partyStarting : l10n.partyJoining,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                Text(
                  who,
                  maxLines: 1,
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
        ],
      ),
    );
  }
}
