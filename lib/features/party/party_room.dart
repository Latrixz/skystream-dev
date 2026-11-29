import 'package:flutter/foundation.dart';

/// What a watch party is playing, so that each member can find it on their own
/// device: nothing is streamed between them.
@immutable
class PartyMedia {
  const PartyMedia({
    required this.title,
    required this.source,
    required this.itemUrl,
    required this.videoUrl,
    this.year,
    this.poster,
    this.movie = false,
    this.season,
    this.episode,
    this.episodeName,
  });

  final String title;

  /// The source's name ("Kisskh Asia"): the same on every device, unlike the
  /// id it is installed under.
  final String source;
  final String itemUrl;

  /// The episode's or the film's token in that source.
  final String videoUrl;
  final int? year;
  final String? poster;
  final bool movie;
  final int? season;
  final int? episode;
  final String? episodeName;

  /// The same on every source that has it.
  String get key =>
      '${normalTitle(title)}|${movie ? 'movie' : '${season ?? 1}x${episode ?? normalTitle(episodeName ?? '')}'}';

  /// "Show · S1 E3", for people.
  String get label {
    if (movie) return title;
    final e = episode;
    final s = season;
    return [
      title,
      if (e != null)
        (s != null && s > 1 ? 'S$s E$e' : 'E$e')
      else if (episodeName case final name? when name.isNotEmpty)
        name,
    ].join(' · ');
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'source': source,
    'itemUrl': itemUrl,
    'videoUrl': videoUrl,
    'year': ?year,
    'poster': ?poster,
    'movie': movie,
    'season': ?season,
    'episode': ?episode,
    'episodeName': ?episodeName,
  };

  static PartyMedia? fromJson(Object? json) {
    if (json is! Map) return null;
    final title = json['title'];
    final source = json['source'];
    final itemUrl = json['itemUrl'];
    final videoUrl = json['videoUrl'];
    if (title is! String ||
        source is! String ||
        itemUrl is! String ||
        videoUrl is! String) {
      return null;
    }
    // Another member's word: a file on this device is not theirs to name.
    if (_local(itemUrl) || _local(videoUrl)) return null;
    int? n(Object? v) => v is num && v.isFinite ? v.toInt() : null;
    String? t(Object? v) => v is String ? v : null;
    return PartyMedia(
      title: title,
      source: source,
      itemUrl: itemUrl,
      videoUrl: videoUrl,
      year: n(json['year']),
      poster: t(json['poster']),
      movie: json['movie'] == true,
      season: n(json['season']),
      episode: n(json['episode']),
      episodeName: t(json['episodeName']),
    );
  }

  static bool _local(String url) =>
      url.startsWith('/') ||
      url.startsWith('file:') ||
      url.startsWith('content:') ||
      url.startsWith('magnet:') ||
      RegExp(r'^[A-Za-z]:[\\/]').hasMatch(url);
}

/// A title as it compares: letters and digits only, in lower case.
String normalTitle(String title) => title
    .toLowerCase()
    .replaceAll(RegExp(r'[(\[（【]\s*\d{4}\s*[)\]）】]'), '')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '');

@immutable
class PartyMember {
  const PartyMember({
    required this.id,
    required this.name,
    this.avatar = 0,
    this.ready = false,
    this.away = false,
    this.slow = false,
    this.watching = true,
  });

  final String id;
  final String name;
  final int avatar;
  final bool ready;

  /// In the background, or not heard from.
  final bool away;

  /// Stalled so often that the rest no longer wait.
  final bool slow;

  /// At the player.
  final bool watching;
}

/// Which video of a title a player has: sources hold the same episode in
/// versions of different lengths (with and without a station's opening), where
/// the same time is not the same picture.
@immutable
class PartyCut {
  const PartyCut({required this.stream, required this.length});

  /// The link's name, as its source gives it.
  final String stream;

  /// Seconds.
  final double length;

  /// Files of one version differ by a little.
  static const double tolerance = 3;

  bool matches(PartyCut other) => (length - other.length).abs() <= tolerance;

  static PartyCut? fromJson(Object? json) {
    if (json is! Map) return null;
    final length = json['length'];
    final stream = json['stream'];
    if (length is! num || !length.isFinite || length <= 0) return null;
    return PartyCut(
      stream: stream is String ? stream : '',
      length: length.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PartyCut && other.stream == stream && other.length == length;

  @override
  int get hashCode => Object.hash(stream, length);
}

/// A room as the server last told it (see party-worker/room.js).
@immutable
class PartyRoom {
  const PartyRoom({
    required this.you,
    this.host,
    this.everyone = false,
    this.hostIdle = false,
    this.media,
    this.cut,
    this.m = 0,
    this.playing = false,
    this.position = 0,
    this.at = 0,
    this.waiting = const {},
    this.members = const [],
  });

  /// This device's member id.
  final String you;
  final String? host;

  /// Whether guests may control playback too.
  final bool everyone;

  /// The host isn't at the video: until they are, anyone may control it.
  final bool hostIdle;
  final PartyMedia? media;

  /// The host's version of [media], once it plays.
  final PartyCut? cut;

  /// Counts media: what is said is about this one.
  final int m;
  final bool playing;

  /// Seconds, at [at] of the server's clock (ms).
  final double position;
  final int at;

  /// Members the others wait for.
  final Set<String> waiting;
  final List<PartyMember> members;

  bool get isHost => you == host;
  bool get mayControl => isHost || everyone || hostIdle;
  bool get running => playing && waiting.isEmpty;

  PartyMember? get me => members.where((p) => p.id == you).firstOrNull;

  /// Where playback should be at [serverNow] (ms), in seconds.
  double positionAt(int serverNow) =>
      running ? position + (serverNow - at).clamp(0, 1 << 40) / 1000 : position;

  /// This device's own change, until the server says it back.
  PartyRoom changed({
    required double position,
    bool? playing,
    required int at,
  }) => PartyRoom(
    you: you,
    host: host,
    everyone: everyone,
    hostIdle: hostIdle,
    media: media,
    cut: cut,
    m: m,
    playing: playing ?? this.playing,
    position: position,
    at: at,
    waiting: waiting,
    members: members,
  );

  static PartyRoom? fromJson(Map<String, dynamic> j) {
    final you = j['you'];
    final at = j['at'];
    final pos = j['pos'];
    if (you is! String || at is! num || pos is! num) return null;
    return PartyRoom(
      you: you,
      host: j['host'] as String?,
      everyone: j['everyone'] == true,
      hostIdle: j['hostIdle'] == true,
      media: PartyMedia.fromJson(j['media']),
      cut: PartyCut.fromJson(j['cut']),
      m: (j['m'] as num?)?.toInt() ?? 0,
      playing: j['playing'] == true,
      position: pos.toDouble(),
      at: at.toInt(),
      waiting: {...(j['waiting'] as List? ?? const []).whereType<String>()},
      members: [
        for (final p
            in (j['members'] as List? ?? const [])
                .whereType<Map<dynamic, dynamic>>())
          if (p['id'] case final String id)
            PartyMember(
              id: id,
              name: p['name'] is String ? p['name'] as String : '',
              avatar: p['avatar'] is int ? p['avatar'] as int : 0,
              ready: p['ready'] == true,
              away: p['away'] == true,
              slow: p['slow'] == true,
              watching: p['watching'] != false,
            ),
      ],
    );
  }
}
