import 'package:collection/collection.dart';

import '../cloudstream/cloudstream_provider.dart';
import 'base_provider.dart';

/// The provider [wanted] names among [providers]: by its id or its name.
///
/// A CloudStream provider's id has the repository it was installed from in it,
/// so a title saved on one device (Continue Watching, bookmarks) names one
/// that another device has under another id. There the same extension's
/// provider of the same name is it.
SkyStreamProvider? providerNamed(
  Iterable<SkyStreamProvider> providers,
  String? wanted,
) {
  if (wanted == null) return null;
  final exact = providers.firstWhereOrNull(
    (p) => p.packageName == wanted || p.name == wanted,
  );
  if (exact != null || !CloudStreamProvider.isCloudStreamId(wanted)) {
    return exact;
  }
  final own = _withoutRepository(wanted);
  return providers.firstWhereOrNull(
    (p) =>
        CloudStreamProvider.isCloudStreamId(p.packageName) &&
        _withoutRepository(p.packageName) == own,
  );
}

/// "cs3:87155466d9/Zxcstream/ZXCStream CS" without the repository's part.
String _withoutRepository(String id) {
  final cut = id.indexOf('/');
  return cut < 0 ? id : id.substring(cut + 1);
}

/// What to call the provider [id] when it isn't here.
String providerLabel(String id) {
  if (!CloudStreamProvider.isCloudStreamId(id)) return id;
  final own = _withoutRepository(id);
  final cut = own.indexOf('/');
  return cut < 0 ? own : own.substring(cut + 1);
}

/// [providerNamed], else [active] - but never for a CloudStream title: another
/// source asked for its links answers with another title's.
SkyStreamProvider? providerFor(
  Iterable<SkyStreamProvider> providers,
  String? wanted, {
  SkyStreamProvider? active,
}) =>
    providerNamed([...providers, ?active], wanted) ??
    (CloudStreamProvider.isCloudStreamId(wanted) ? null : active);
