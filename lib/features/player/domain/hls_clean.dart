/// Takes the subtitles out of an HLS master playlist that names ones that
/// aren't there.
///
/// libVLC opens every subtitle track a master lists as the stream starts, and
/// goes on asking for each while it plays. A site that lists some thirty it
/// doesn't have (KissCloud: all of them 404) costs thirty failed openings and
/// a cancelled download every few seconds: a small television box stutters, or
/// never gets to its first picture.
library;

final RegExp _uri = RegExp('URI="([^"]+)"');

/// The addresses of [master]'s subtitle tracks, in order; empty for anything
/// but a master.
List<Uri> hlsSubtitleUris(Uri at, String master) {
  if (!master.contains('#EXT-X-STREAM-INF')) return const [];
  return [
    for (final line in master.split('\n'))
      if (line.startsWith('#EXT-X-MEDIA:') && line.contains('TYPE=SUBTITLES'))
        if (_uri.firstMatch(line)?.group(1) case final uri?) at.resolve(uri),
  ];
}

/// Whether [master] lists subtitles and none of those looked at is there:
/// [statusOf] answers an address's HTTP status, or null for no answer, which
/// says nothing.
Future<bool> hlsSubtitlesMissing(
  Uri at,
  String master,
  Future<int?> Function(Uri uri) statusOf,
) async {
  final uris = hlsSubtitleUris(at, master);
  if (uris.isEmpty) return false;
  final some = {uris.first, uris[uris.length ~/ 2], uris.last};
  final answers = await Future.wait(some.map(statusOf));
  return answers.every((status) => status == 404 || status == 410);
}

/// [master] without its subtitles, its addresses made whole, so that it can be
/// read from a file.
String withoutHlsSubtitles(Uri at, String master) => [
  for (final raw in master.split('\n'))
    if (raw.trimRight() case final line
        when !(line.startsWith('#EXT-X-MEDIA:') &&
            line.contains('TYPE=SUBTITLES')))
      if (line.startsWith('#'))
        line
            .replaceAll(RegExp(',SUBTITLES="[^"]*"'), '')
            .replaceAllMapped(_uri, (m) => 'URI="${at.resolve(m[1]!)}"')
      else if (line.isEmpty)
        line
      else
        '${at.resolve(line)}',
].join('\n');
