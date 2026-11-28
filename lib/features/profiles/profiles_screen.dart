import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/app_utils.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/focus/text_field_keys.dart';
import '../../shared/perf/lite_graphics.dart';
import 'profile_avatar.dart';
import 'profiles.dart';

String profileName(Profile p, AppLocalizations l10n) =>
    p.name.trim().isEmpty ? l10n.profileDefaultName : p.name;

/// Opens "Who's watching?" full screen: on the root navigator, since a phone's
/// dock lies over the pages of the shell's own.
Future<void> openProfiles(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => const ProfilesScreen()));

/// Opens [p] on this device: its PIN first when it has one, then the app
/// restarts on its history and bookmarks.
Future<void> switchToProfile(BuildContext context, Profile p) async {
  if (p.id == Profiles.activeId) {
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    return;
  }
  if (p.locked && !await askPin(context, p)) return;
  await Profiles.setActive(p.id);
  await AppUtils.restartApp(null);
}

/// Asks for [p]'s PIN; true when it matched.
Future<bool> askPin(BuildContext context, Profile p) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          ProfileAvatar.of(p, size: 40),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.profileEnterPin(profileName(p, l10n)))),
        ],
      ),
      content: PinEntry(
        check: (pin) => Profiles.pinMatches(p, pin),
        onDone: (_) => Navigator.of(context).pop(true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.profileCancel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Asks for a new 4-digit PIN.
Future<String?> chooseNewPin(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.profileNewPin),
      content: PinEntry(onDone: (pin) => Navigator.of(context).pop(pin)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.profileCancel),
        ),
      ],
    ),
  );
}

/// Four digits, hidden. With [check], a wrong PIN clears the field and says
/// so; [onDone] gets the PIN once it's complete (and right).
class PinEntry extends StatefulWidget {
  const PinEntry({super.key, required this.onDone, this.check});

  final ValueChanged<String> onDone;
  final bool Function(String pin)? check;

  @override
  State<PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends State<PinEntry> {
  final _field = TextEditingController();
  final _focus = FocusNode(onKeyEvent: remoteTextFieldKeys);
  bool _wrong = false;

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String v) {
    if (_wrong) setState(() => _wrong = false);
    if (v.length < 4) return;
    final check = widget.check;
    if (check != null && !check(v)) {
      _field.clear();
      setState(() => _wrong = true);
      return;
    }
    widget.onDone(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 260,
      child: TextField(
        controller: _field,
        focusNode: _focus,
        autofocus: true,
        obscureText: true,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 4,
        style: const TextStyle(fontSize: 28, letterSpacing: 16),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          counterText: '',
          border: const OutlineInputBorder(),
          errorText: _wrong ? l10n.profileWrongPin : null,
        ),
        onChanged: _changed,
      ),
    );
  }
}

/// "Who's watching?": pick a profile, add one, or manage them.
class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key});

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  bool _managing = false;

  @override
  void initState() {
    super.initState();
    Profiles.changed.addListener(_changed);
  }

  @override
  void dispose() {
    Profiles.changed.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _edit(Profile? p) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ProfileEditorScreen(profile: p)),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final profiles = Profiles.all;
    final activeId = Profiles.activeId;

    Widget tile({
      required Widget avatar,
      required String label,
      required VoidCallback onTap,
      bool autofocus = false,
      bool current = false,
    }) => SizedBox(
      width: 150,
      child: FocusPick(
        autofocus: autofocus,
        selected: current,
        onTap: onTap,
        label: label,
        child: avatar,
      ),
    );

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _managing ? l10n.profileManage : l10n.profilesTitle,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in profiles)
                    tile(
                      autofocus: p.id == activeId,
                      current: p.id == activeId,
                      avatar: Stack(
                        children: [
                          ProfileAvatar.of(p, size: 110, showLock: true),
                          if (_managing)
                            const Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0x88000000),
                                  // ProfileAvatar's corners, at 110.
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Icon(
                                  Icons.edit_rounded,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            ),
                        ],
                      ),
                      label: profileName(p, l10n),
                      onTap: () =>
                          _managing ? _edit(p) : switchToProfile(context, p),
                    ),
                  if (profiles.length < 8)
                    tile(
                      avatar: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.colorScheme.outline),
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      label: l10n.profileAdd,
                      onTap: () => _edit(null),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              OutlinedButton(
                onPressed: () => setState(() => _managing = !_managing),
                child: Text(_managing ? l10n.profileDone : l10n.profileManage),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Name, picture and PIN of a profile; null [profile] makes a new one.
class ProfileEditorScreen extends StatefulWidget {
  const ProfileEditorScreen({super.key, this.profile});

  final Profile? profile;

  @override
  State<ProfileEditorScreen> createState() => _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends State<ProfileEditorScreen> {
  late final _name = TextEditingController(text: widget.profile?.name ?? '');
  final _nameFocus = FocusNode(onKeyEvent: remoteTextFieldKeys);
  late int _avatar =
      widget.profile?.avatar ??
      _unusedPicture();
  late String? _pinHash = widget.profile?.pinHash;
  String? _newPin;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  /// The first picture no other profile wears.
  static int _unusedPicture() {
    final used = {for (final p in Profiles.all) p.avatar % profileAvatarCount};
    return profileAvatarOrder.firstWhere(
      (i) => !used.contains(i),
      orElse: () => profileAvatarOrder.first,
    );
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    var p = widget.profile;
    if (p == null) {
      p = await Profiles.create(name, _avatar);
      if (_newPin != null) {
        await Profiles.update(
          p.copyWith(pinHash: Profiles.hashPin(p.id, _newPin!)),
        );
      }
    } else {
      await Profiles.update(
        p.copyWith(
          name: name,
          avatar: _avatar,
          pinHash: _newPin != null ? Profiles.hashPin(p.id, _newPin!) : null,
          clearPin: _pinHash == null && _newPin == null,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(AppLocalizations l10n) async {
    final p = widget.profile!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.profileDeleteConfirm(profileName(p, l10n))),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.profileCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.profileDelete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final wasActive = p.id == Profiles.activeId;
    await Profiles.remove(p.id);
    if (!mounted) return;
    if (wasActive) {
      await AppUtils.restartApp(null);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final existing = widget.profile;
    final hasPin = _newPin != null || _pinHash != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          existing == null ? l10n.profileNewTitle : l10n.profileEditTitle,
        ),
        actions: [
          // Always in view: the pictures make this a long page.
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton(
              onPressed: _save,
              child: Text(l10n.profileSave),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  ProfileAvatar(avatar: _avatar, size: 88),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      controller: _name,
                      focusNode: _nameFocus,
                      autofocus: existing == null,
                      maxLength: 24,
                      decoration: InputDecoration(
                        labelText: l10n.profileName,
                        hintText: l10n.profileDefaultName,
                        counterText: '',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(l10n.profilePinLock, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                hasPin ? l10n.profilePinOnHint : l10n.profilePinOffHint,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      final pin = await chooseNewPin(context);
                      if (pin != null) setState(() => _newPin = pin);
                    },
                    child: Text(
                      hasPin ? l10n.profileChangePin : l10n.profileSetPin,
                    ),
                  ),
                  if (hasPin)
                    TextButton(
                      onPressed: () => setState(() {
                        _newPin = null;
                        _pinHash = null;
                      }),
                      child: Text(l10n.profileRemovePin),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(l10n.profilePicture, style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 104,
                  mainAxisExtent: 100,
                ),
                itemCount: profileAvatarOrder.length,
                itemBuilder: (context, n) {
                  final i = profileAvatarOrder[n];
                  return Center(
                    child: FocusPick(
                      selected: i == _avatar % profileAvatarCount,
                      radius: 16,
                      onTap: () => setState(() => _avatar = i),
                      child: ProfileAvatar(avatar: i, size: 60),
                    ),
                  );
                },
              ),
              if (existing != null && existing.id != Profiles.mainId) ...[
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => _delete(l10n),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    child: Text(l10n.profileDelete),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Over the whole app at launch: "Who's watching?" with two profiles or more
/// (unless turned off), and the PIN of a locked one.
class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key, required this.child});

  final Widget child;

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  String? _chosen;

  @override
  void initState() {
    super.initState();
    // Decided once, at launch: a profile that syncs in later, or a PIN set on
    // the profile in use, must not put the gate up in the middle of a film.
    if (Profiles.launchAsked) return;
    if (!Profiles.askAtLaunch || Profiles.all.length < 2) {
      Profiles.launchAsked = true;
    }
    if (!Profiles.active.locked) Profiles.unlocked = true;
  }

  Future<void> _open(Profile p) async {
    if (p.id == Profiles.activeId) {
      setState(() {
        Profiles.unlocked = true;
        Profiles.launchAsked = true;
      });
      // What waited for the gate (an update offer) may go ahead.
      Profiles.changed.value++;
      return;
    }
    await Profiles.setActive(p.id);
    await AppUtils.restartApp(null);
  }

  @override
  Widget build(BuildContext context) {
    if (Profiles.gatePassed) return widget.child;
    // Above the app's navigator there is no overlay, which the PIN field needs.
    return Overlay.wrap(
      child: ValueListenableBuilder<int>(
        valueListenable: Profiles.changed,
        builder: (context, _, _) => _picker(context),
      ),
    );
  }

  Widget _picker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final active = Profiles.active;
    // Asking who's watching, nobody is chosen yet and the last profile is only
    // highlighted; with that off, it's the remembered profile's PIN.
    final chosen = _chosen != null
        ? Profiles.byId(_chosen!)
        : Profiles.launchAsked
        ? active
        : null;
    final highlighted = chosen ?? active;
    return FocusScope(
      autofocus: true,
      child: Material(
        color: theme.colorScheme.surface,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.profilesTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final p in Profiles.all)
                        FocusPick(
                          autofocus: p.id == highlighted.id && chosen == null,
                          selected: p.id == highlighted.id,
                          onTap: () => p.locked
                              ? setState(() => _chosen = p.id)
                              : _open(p),
                          label: profileName(p, l10n),
                          child: ProfileAvatar.of(p, size: 88, showLock: true),
                        ),
                    ],
                  ),
                  if (chosen != null && chosen.locked) ...[
                    const SizedBox(height: 24),
                    Text(l10n.profileEnterPin(profileName(chosen, l10n))),
                    const SizedBox(height: 12),
                    PinEntry(
                      key: ValueKey(chosen.id),
                      check: (pin) => Profiles.pinMatches(chosen, pin),
                      onDone: (_) => _open(chosen),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture to pick with a remote, mouse or finger. Focused or hovered, it
/// wears a thick white ring and grows a little, so it's plain where the
/// remote is; the chosen one has a coloured ring and a check.
class FocusPick extends StatefulWidget {
  const FocusPick({
    super.key,
    required this.child,
    required this.onTap,
    this.selected = false,
    this.autofocus = false,
    this.radius = 20,
    this.label,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool selected;
  final bool autofocus;
  final double radius;
  final String? label;

  @override
  State<FocusPick> createState() => _FocusPickState();
}

class _FocusPickState extends State<FocusPick> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lit = _focused || _hovered;
    // White on a dark theme; on Light and Pink white would vanish.
    final litColor = theme.brightness == Brightness.dark
        ? Colors.white
        : theme.colorScheme.onSurface;
    final ring = lit
        ? litColor
        : widget.selected
        ? theme.colorScheme.primary
        : Colors.transparent;
    return InkWell(
      autofocus: widget.autofocus,
      onTap: widget.onTap,
      onFocusChange: (f) => setState(() => _focused = f),
      onHover: (h) => setState(() => _hovered = h),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      borderRadius: BorderRadius.circular(widget.radius + 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: lit ? 1.1 : 1.0,
              duration: LiteGraphics.enabled
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(widget.radius + 4),
                      border: Border.all(color: ring, width: lit ? 4 : 3),
                    ),
                    child: widget.child,
                  ),
                  if (widget.selected)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.label != null) ...[
              const SizedBox(height: 10),
              Text(
                widget.label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: lit ? litColor : null,
                  fontWeight: lit ? FontWeight.w700 : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
