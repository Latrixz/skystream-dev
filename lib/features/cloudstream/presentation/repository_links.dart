import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cloudstream/cloudstream_repository.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/generated/app_localizations.dart';

/// [link] as [CloudStreamRepository.resolveUrl] reads it when it is a CloudStream repository link -
/// `cloudstreamrepo://host/repo.json` or `https://cs.repo/?url` - that opened the app; null for any other link.
String? repositoryLink(String link) {
  final text = link.trim();
  final match = RegExp(r'^(cloudstreamrepo://|https?://cs\.repo/\??)', caseSensitive: false).firstMatch(text);
  if (match == null) return null;
  var rest = text.substring(match.end);
  // A link put together by a web page may carry the address encoded (https%3A%2F%2F...).
  if (!rest.contains('://') && rest.toLowerCase().contains('%3a')) rest = Uri.decodeComponent(rest);
  if (rest.isEmpty) return null;
  return match.group(1)!.toLowerCase().startsWith('cloudstreamrepo')
      ? 'cloudstreamrepo://$rest'
      : 'https://cs.repo/?$rest';
}

/// Asks whether to add the repository [link] names (see [repositoryLink]), adds it, and says how that went; on success
/// it opens Settings > CloudStream Extensions, where the repository is listed.
Future<void> confirmRepositoryLink(BuildContext context, WidgetRef ref, String link) async {
  final l10n = AppLocalizations.of(context)!;
  final repositories = ref.read(cloudStreamRepositoryProvider.notifier);
  final String url;
  try {
    url = await repositories.resolveUrl(link);
  } catch (error) {
    talker.warning('[CloudStream] repository link $link not understood: $error');
    return;
  }
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final existing = ref.read(cloudStreamRepositoryProvider).repositories.where((r) => r.url == url).firstOrNull;
  if (existing != null) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.cloudStreamRepoLinkAlreadyAdded(existing.name))));
    return;
  }
  final add = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        title: Text(l10n.cloudStreamRepoLinkTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(url, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(l10n.cloudStreamRepoLinkMessage),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)),
          // Focused first, so a remote's OK adds it.
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.cloudStreamAdd),
          ),
        ],
      );
    },
  );
  if (add != true) return;
  try {
    final repo = await repositories.addRepository(url);
    messenger?.showSnackBar(SnackBar(content: Text(l10n.cloudStreamRepositoryAdded(repo.plugins.length, repo.name))));
    if (context.mounted) const CloudStreamRoute().go(context);
  } catch (error, stack) {
    talker.error('[CloudStream] adding repository $url from a link failed', error, stack);
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.cloudStreamCouldNotAdd(CloudStreamRepository.errorMessage(error)))),
    );
  }
}
