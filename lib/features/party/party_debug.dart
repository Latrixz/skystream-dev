import 'dart:io';

/// Writes what a party does to a file, and joins one named in the environment
/// at the start: for trying real devices against each other. Off in builds.
const bool kPartyDebug = bool.fromEnvironment('PARTY_DEBUG');

IOSink? _sink;

void partyDebug(String line) {
  final path = Platform.environment['PARTY_LOG'];
  if (!kPartyDebug || path == null) return;
  (_sink ??= File(path).openWrite(
    mode: FileMode.append,
  )).writeln('${DateTime.now().toIso8601String().substring(11, 23)} $line');
}

String? get partyDebugJoin =>
    kPartyDebug ? Platform.environment['PARTY_JOIN'] : null;

List<String> partyDebugCommands() {
  final path = Platform.environment['PARTY_CMD'];
  if (path == null) return const [];
  try {
    return File(path).readAsLinesSync().where((l) => l.isNotEmpty).toList();
  } catch (_) {
    return const [];
  }
}
