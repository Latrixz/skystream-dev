import 'package:flutter/services.dart';

import '../../../core/cloudstream/cloudstream_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../../shared/perf/lite_graphics.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'home_provider.dart';
import 'home_state.dart';
import 'widgets/home_check_card.dart';

import 'package:skystream/features/home/presentation/widgets/continue_watching_section.dart';
import 'package:skystream/features/categories/presentation/home_categories_row.dart';
import 'package:skystream/features/search/presentation/search_provider.dart';
import 'package:skystream/features/tracking/data/sync_manager.dart';
import 'package:skystream/features/tracking/domain/sync_progress_item.dart';
import 'package:skystream/features/home/presentation/widgets/synced_progress_section.dart';
import 'package:skystream/features/library/presentation/history_provider.dart';

import '../../settings/presentation/general_settings_provider.dart';
import '../../explore/presentation/widgets/explore_carousel.dart';
import '../../explore/presentation/widgets/media_horizontal_list.dart';
import '../../explore/presentation/view_all_screen.dart';
import '../../../shared/focus/row_traversal.dart';
import '../../../shared/widgets/desktop_scroll_wrapper.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/no_scrollbar_behavior.dart';
import '../../../shared/widgets/plugin_logo.dart';
import '../../../shared/focus/text_field_keys.dart';
import '../../extensions/providers/extensions_controller.dart';
import '../../../core/extensions/models/extension_plugin.dart';

import '../../../l10n/generated/app_localizations.dart';

import 'package:skystream/core/extensions/extension_manager.dart';
import 'package:skystream/core/domain/entity/multimedia_item.dart';
import 'package:skystream/core/extensions/base_provider.dart';
import 'package:skystream/core/router/app_router.dart';

import 'delegates/home_search_delegate.dart';
import '../../party/party_home_button.dart';
import '../../profiles/profile_avatar.dart';
import '../../profiles/profiles.dart';
import '../../profiles/profiles_screen.dart';
import '../../../shared/widgets/cards_wrapper.dart';
import '../../../shared/widgets/shimmer_placeholder.dart';
import '../../../../core/utils/layout_constants.dart';
import '../../../../core/utils/responsive_breakpoints.dart';
import '../../../../core/providers/device_info_provider.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:skystream/features/sync/cloud_sync.dart';

import '../domain/new_episode_check.dart';
import 'widgets/dashboard_header_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _appBarOpacityNotifier = ValueNotifier<double>(0);
  final ValueNotifier<bool> _showBottomFade = ValueNotifier(false);
  final FocusNode _firstActionFocusNode = FocusNode();

  /// Carousel controller exposed by ExploreCarousel via [onControllerReady].
  /// Used by DashboardHeaderBar arrows.
  HeroCarouselController? _carouselController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // After the sources have loaded and the page is up; then as the app stays
    // open. The check itself keeps to each show's own interval.
    _newEpisodes = Timer(const Duration(seconds: 25), () {
      _checkNewEpisodes();
      _newEpisodes = Timer.periodic(
        const Duration(minutes: 30),
        (_) => _checkNewEpisodes(),
      );
    });
  }

  Timer? _newEpisodes;

  void _checkNewEpisodes() {
    if (!mounted || !ref.read(generalSettingsProvider).watchHistoryEnabled) {
      return;
    }
    unawaited(
      ref
          .read(newEpisodeCheckProvider)
          .run(
            busy: () => !mounted || playerRouteIsOnTop(GoRouter.of(context)),
          ),
    );
  }

  bool _isWidescreenForScroll() {
    final profile = ref.read(deviceProfileProvider).asData?.value;
    return profile?.isLargeScreen == true || context.isTabletOrLarger;
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    // Track gradient edge hint visibility — fades away near the bottom.
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final showFade = maxScroll > 0 && currentScroll < maxScroll - 10;
    if (showFade != _showBottomFade.value) {
      _showBottomFade.value = showFade;
    }

    // On widescreen there is no mobile AppBar (opacity notifier).
    // Skip all work to avoid per-frame overhead that
    // can stall the rendering pipeline during bounce / direction-change.
    if (_isWidescreenForScroll()) return;

    final opacity = (_scrollController.offset * 0.8 / 300).clamp(0.0, 1.0);
    if (opacity != _appBarOpacityNotifier.value) {
      _appBarOpacityNotifier.value = opacity;
    }
  }

  @override
  void dispose() {
    _newEpisodes?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _appBarOpacityNotifier.dispose();
    _showBottomFade.dispose();
    _firstActionFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final homeDataAsync = ref.watch(homeDataProvider);
    final now = DateTime.now();
    final history = [
      for (final h in ref.watch(watchHistoryProvider))
        if (showsInContinueWatching(h, now)) h,
    ];
    final syncedProgressAsync = ref.watch(syncedProgressProvider);
    final generalSettings = ref.watch(generalSettingsProvider);
    final l10n = AppLocalizations.of(context)!;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayStyle = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    final profile = ref.watch(deviceProfileProvider).asData?.value;
    // Use profile?.isLargeScreen so this matches AppScaffold's sidebar
    // decision even when the HomeScreen's context width is narrowed
    // by the sidebar (e.g. iPad portrait). A television needs no clause of
    // its own: isLargeScreen already ORs in DeviceProfile.isTv, and 960 dp
    // clears the tablet breakpoint regardless.
    final isWidescreen =
        profile?.isLargeScreen == true || context.isTabletOrLarger;

    // On widescreen: no AppBar, no FAB — we use the DashboardHeaderBar instead.
    // The header lives outside the scroll view in a plain Column so there is
    // no SliverPersistentHeader / pinned-header interaction with scroll
    // physics (which was causing scroll-direction-change jitter on iPad).
    if (isWidescreen) {
      return Scaffold(
        extendBodyBehindAppBar: false,
        backgroundColor: Colors.transparent,
        // UP / DOWN step a row at a time, past the section headers (see HomeRowTraversalPolicy). The top bar is
        // in the group too: a group of its own left DOWN from the bar with nowhere to go.
        body: FocusTraversalGroup(
          policy: HomeRowTraversalPolicy(),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: DashboardHeaderBar(
                  searchFocusNode: _firstActionFocusNode,
                  onShowProviderSelector: () =>
                      _showProviderSelector(context, ref),
                  onPrevious: _carouselController != null
                      ? () => _carouselController!.previousPage()
                      : null,
                  onNext: _carouselController != null
                      ? () => _carouselController!.nextPage()
                      : null,
                ),
              ),
              Expanded(
                child: _buildBody(
                  context,
                  homeDataAsync,
                  history,
                  generalSettings.watchHistoryEnabled,
                  syncedProgressAsync,
                  isWidescreen: true,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Mobile layout: existing AppBar + FAB
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 460;
    return FocusTraversalGroup(
      policy: HomeRowTraversalPolicy(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          systemOverlayStyle: overlayStyle,
          forceMaterialTransparency: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ValueListenableBuilder<double>(
            valueListenable: _appBarOpacityNotifier,
            // Apply the fade via the color's alpha channel rather than an
            // Opacity widget. Opacity forces a saveLayer() every frame for as
            // long as the AppBar is in the tree (even at opacity 1.0), which
            // shows up on the perf overlay as a constant raster cost. Alpha
            // blending on a Container fill costs ~0.
            //
            // Under that fill, a soft fade of the page's own colour: the hero
            // is a full poster, and the clock and title were lost on a dark
            // one in a light theme, and on a bright one in Dark.
            builder: (context, opacity, _) {
              final page = Theme.of(context).scaffoldBackgroundColor;
              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (final fade in const [0.85, 0.7, 0.35, 0.0])
                        page.withValues(alpha: math.max(fade, opacity)),
                    ],
                    stops: const [0, 0.45, 0.75, 1],
                  ),
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
          // Four buttons and a picture leave little on a phone: the name gives
          // way, and on the smallest goes.
          titleSpacing: narrow ? 12 : null,
          title: width < 340
              ? null
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.appTitle),
                ),
          actions: [
            // 1. Search Action Button. Nearly solid, as the pill beside it: a poster
            // fills the hero behind them, light or dark.
            Padding(
              padding: EdgeInsets.only(right: narrow ? 8 : LayoutConstants.spacingSm),
              child: CardsWrapper(
                focusNode: _firstActionFocusNode,
                onTap: () => unawaited(showHomeSearch(context)),
                borderRadius: BorderRadius.circular(50),
                child: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.78),
                  radius: 18,
                  child: Icon(
                    Icons.search,
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 18,
                  ),
                ),
              ),
            ),

            // 2. Provider / Extension Pill Selector (after Search button, using matching search button design)
            Consumer(
              builder: (context, ref, _) {
                final activeProvider = ref.watch(activeProviderProvider);
                final isDebug = activeProvider?.isDebug ?? false;
                return Padding(
                  padding: EdgeInsets.only(
                    right: narrow ? 8 : LayoutConstants.spacingSm,
                  ),
                  child: CardsWrapper(
                    onTap: () => _showProviderSelector(context, ref),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface
                            .withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.extension,
                            color: Theme.of(context).colorScheme.onSurface,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          // A long source name gives way to the profile
                          // picture beside it on a narrow phone.
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: narrow ? 56 : 110,
                            ),
                            child: Text(
                              activeProvider?.name ?? l10n.none,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isDebug) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l10n.debug,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // 3. Watch party: join one, or see the one this is in.
            Padding(
              padding: EdgeInsets.only(right: narrow ? 8 : LayoutConstants.spacingSm),
              child: PartyHomeButton(
                background: Theme.of(context).colorScheme.surface.withValues(
                  alpha: 0.78,
                ),
              ),
            ),

            // 4. Who's watching: a phone has no sidebar to carry the picture.
            Padding(
              padding: EdgeInsets.only(right: narrow ? 12 : LayoutConstants.spacingMd),
              child: ValueListenableBuilder<int>(
                valueListenable: Profiles.changed,
                builder: (context, _, _) => Tooltip(
                  message: profileName(Profiles.active, l10n),
                  child: CardsWrapper(
                    onTap: () => openProfiles(context),
                    borderRadius: BorderRadius.circular(8),
                    child: ProfileAvatar.of(Profiles.active, size: 36),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: _buildBody(
          context,
          homeDataAsync,
          history,
          generalSettings.watchHistoryEnabled,
          syncedProgressAsync,
        ),
      ),
    );
  }

  /// Home's wait or error, or in its place the bot check Home's plugin met.
  Widget _checkGate(Widget child) => HomeCheckGate(
    provider: ref.watch(activeProviderProvider),
    since: ref.read(homeDataProvider.notifier).fetchStartedAt,
    onRetry: () => ref.invalidate(homeDataProvider),
    child: child,
  );

  Widget _buildBody(
    BuildContext context,
    HomeState state,
    List<dynamic> history,
    bool watchHistoryEnabled,
    AsyncValue<List<SyncProgressItem>> syncedProgressAsync, {
    bool isWidescreen = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final isResolving = ref.watch(providerResolutionLoadingProvider);

    if (isResolving) {
      return Center(
        child: AppLoadingIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    if (ref.watch(activeProviderProvider) == null) {
      // Like CloudStream: what you were watching stays on Home without a
      // source (each item opens from the source it was watched on), with
      // the prompt to pick one under it.
      if (watchHistoryEnabled && history.isNotEmpty) {
        return CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(
                top: isWidescreen
                    ? 8
                    : MediaQuery.of(context).padding.top + kToolbarHeight,
              ),
            ),
            SliverToBoxAdapter(
              child: ContinueWatchingSection(
                title: l10n.continueWatching,
                items: history.cast<HistoryItem>(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: _buildNoProviderState(
                  context,
                  l10n,
                  isWidescreen: isWidescreen,
                ),
              ),
            ),
          ],
        );
      }
      return _buildNoProviderState(context, l10n, isWidescreen: isWidescreen);
    }

    return switch (state) {
      HomeLoading() => _checkGate(
        _withGradientEdgeHint(
          CustomScrollView(
            controller: _scrollController,
            // TV light mode: rows are built and their posters loaded ahead (~1.5 screens), so stepping down
            // quickly doesn't land on a row that's still being built.
            scrollCacheExtent: LiteGraphics.enabled
                ? const ScrollCacheExtent.viewport(1.5)
                : null,
            slivers: [
              SliverToBoxAdapter(child: _buildCarouselShimmer(context)),
              SliverToBoxAdapter(child: _buildListShimmer(context)),
              SliverToBoxAdapter(child: _buildListShimmer(context)),
              SliverToBoxAdapter(child: _buildListShimmer(context)),
            ],
          ),
        ),
      ),
      HomeNoProvider() => _buildNoProviderState(
        context,
        l10n,
        isWidescreen: isWidescreen,
      ),
      HomeOffline() => _buildErrorState(context, l10n.noInternetError, ref),
      HomeError(:final message) => _checkGate(
        _buildErrorState(context, message, ref),
      ),
      HomeSuccess(:final data) => _withGradientEdgeHint(
        RefreshIndicator(
          onRefresh: () => Future.wait([
            ref.read(homeDataProvider.notifier).fetch(),
            CloudSync.instance.sync(),
          ]),
          child: CustomScrollView(
            controller: _scrollController,
            // TV light mode: rows are built and their posters loaded ahead (~1.5 screens), so stepping down
            // quickly doesn't land on a row that's still being built.
            scrollCacheExtent: LiteGraphics.enabled
                ? const ScrollCacheExtent.viewport(1.5)
                : null,
            slivers: [
              if (data.containsKey('Trending'))
                SliverToBoxAdapter(
                  child: ExploreCarousel(
                    movies: data['Trending']!.take(7).toList(),
                    scrollController: _scrollController,
                    onNavigateUp: () => _firstActionFocusNode.requestFocus(),
                    onControllerReady: (c) =>
                        setState(() => _carouselController = c),
                    onTap: (item) {
                      DetailsRoute($extra: DetailsRouteExtra(item: item))
                          .push<void>(context);
                    },
                  ),
                )
              else if (data.isNotEmpty)
                SliverToBoxAdapter(
                  child: ExploreCarousel(
                    movies: data.values.first.take(7).toList(),
                    scrollController: _scrollController,
                    onNavigateUp: () => _firstActionFocusNode.requestFocus(),
                    onControllerReady: (c) =>
                        setState(() => _carouselController = c),
                    onTap: (item) {
                      DetailsRoute($extra: DetailsRouteExtra(item: item))
                          .push<void>(context);
                    },
                  ),
                )
              else if (!isWidescreen)
                // No carousel — add top padding so content below doesn't
                // overlap with the transparent app bar (mobile only).
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + kToolbarHeight,
                  ),
                ),

              if (watchHistoryEnabled && history.isNotEmpty)
                SliverToBoxAdapter(
                  child: ContinueWatchingSection(
                    title: l10n.continueWatching,
                    items: history.cast<HistoryItem>(),
                  ),
                ),

              // The provider's categories, as chips, when it has any.
              const SliverToBoxAdapter(child: HomeCategoriesRow()),

              if (syncedProgressAsync.asData?.value.isNotEmpty == true)
                SliverToBoxAdapter(
                  child: SyncedProgressSection(
                    title: 'Synced from Trakt',
                    items: syncedProgressAsync.asData!.value,
                    onItemTap: (item) {
                      // Pre-fill search query and navigate to Search tab
                      ref.read(searchQueryProvider.notifier).set(item.title);
                      const SearchRoute().go(context);
                    },
                  ),
                ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final filteredEntries = data.entries
                        .where((e) => e.key != 'Trending')
                        .toList();
                    if (index >= filteredEntries.length) return null;
                    final entry = filteredEntries[index];
                    void openDetails(MultimediaItem item) {
                      DetailsRoute($extra: DetailsRouteExtra(item: item))
                          .push<void>(context);
                    }

                    return MediaHorizontalList(
                      title: entry.key,
                      mediaList: entry.value,
                      category: ViewAllCategory.providerContent,
                      showViewAll: true,
                      onTap: openDetails,
                      // The row's full list pages through its provider, when
                      // the provider can.
                      onViewAll: () {
                        final provider = ref.read(activeProviderProvider);
                        ViewAllRoute(
                          $extra: ViewAllRouteExtra(
                            title: entry.key,
                            initialMediaList: entry.value,
                            category: ViewAllCategory.providerContent,
                            onTap: openDetails,
                            loadPage: provider == null
                                ? null
                                : (page) =>
                                      provider.getHomeSection(entry.key, page),
                          ),
                        ).push<void>(context);
                      },
                      heroTagPrefix: 'home',
                    );
                  },
                  childCount: data.entries
                      .where((e) => e.key != 'Trending')
                      .length,
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: LayoutConstants.shellBottomContentPadding(context),
                ),
              ),
            ],
          ),
        ),
      ),
    };
  }

  Widget _withGradientEdgeHint(Widget scrollView) {
    if (LiteGraphics.enabled) {
      return ScrollConfiguration(
        behavior: const NoScrollbarBehavior(),
        child: scrollView,
      );
    }
    return Stack(
      children: [
        ScrollConfiguration(
          behavior: const NoScrollbarBehavior(),
          child: scrollView,
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 48, // Taller height for smoother blend
          child: ValueListenableBuilder<bool>(
            valueListenable: _showBottomFade,
            builder: (context, show, _) {
              if (!show) return const SizedBox.shrink();
              final surfaceColor = Theme.of(context).colorScheme.surface;
              return IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        surfaceColor.withValues(alpha: 0.0),
                        surfaceColor.withValues(alpha: 0.15),
                        surfaceColor.withValues(alpha: 0.45),
                        surfaceColor.withValues(alpha: 0.8),
                        surfaceColor,
                      ],
                      stops: const [0.0, 0.5, 0.75, 0.9, 1.0],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoProviderState(
    BuildContext context,
    AppLocalizations l10n, {
    bool isWidescreen = false,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.extension_off_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.selectProviderToStart,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (isWidescreen) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _showProviderSelector(context, ref),
              icon: const Icon(Icons.extension_rounded),
              label: const Text('Select Provider'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    LayoutConstants.radiusPill,
                  ),
                ),
              ),
            ),
          ] else
            Text(l10n.tapExtensionIcon),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bool isOffline = error == l10n.noInternetError;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
              size: 80,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 24),
            Text(
              isOffline ? l10n.noInternetConnection : l10n.siteNotReachable,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              isOffline
                  ? l10n.checkConnectionOrDownloads
                  : l10n.tryVpnOrConnection,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (!isOffline) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  l10n.errorDetails(error),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => ref.invalidate(homeDataProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.retry),
                ),
                ElevatedButton.icon(
                  onPressed: () => const LibraryRoute().push<void>(context),
                  icon: const Icon(Icons.download_for_offline_rounded),
                  label: Text(l10n.goToDownloads),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .secondaryContainer,
                    foregroundColor: Theme.of(context)
                        .colorScheme
                        .onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProviderSelector(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final extManager = ref.read(extensionManagerProvider.notifier);
    final activeProvider = ref.read(activeProviderProvider);
    final providers = List<SkyStreamProvider>.from(extManager.getAllProviders())
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    if (providers.isEmpty) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.noPluginsInstalled),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.extension_off_rounded,
                size: 56,
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.6),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noPluginsMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.extension, size: 18),
              label: Text(l10n.goToExtensions),
              onPressed: () {
                Navigator.pop(context);
                const ExtensionsRoute().push<void>(context);
              },
            ),
          ],
        ),
      );
      return;
    }

    showProviderSelectorDialog(
      context,
      providers: providers,
      activeProvider: activeProvider,
    );
  }

  Widget _buildCarouselShimmer(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final heroHeight = size.height * 0.60;
    final isDesktop =
        size.width > LayoutConstants.exploreCarouselDesktopBreakpoint;

    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.dashboardContentPadding,
          vertical: LayoutConstants.spacingSm,
        ),
        child: SizedBox(
          height: heroHeight,
          width: double.infinity,
          child: ShimmerPlaceholder(borderRadius: 18),
        ),
      );
    } else {
      return SizedBox(
        height: heroHeight,
        width: double.infinity,
        child: ShimmerPlaceholder.rectangular(
          width: double.infinity,
          height: heroHeight,
          borderRadius: 0,
        ),
      );
    }
  }

  Widget _buildListShimmer(BuildContext context) {
    final isDesktop = context.isDesktop;
    final cardWidth = isDesktop ? 200.0 : 130.0;
    final imageHeight = cardWidth / (2 / 3);
    final listHeight = imageHeight + 40.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Placeholder
        Padding(
          padding: EdgeInsets.fromLTRB(
            isDesktop
                ? LayoutConstants.dashboardContentPadding
                : LayoutConstants.spacingMd,
            LayoutConstants.spacingLg,
            isDesktop
                ? LayoutConstants.dashboardContentPadding
                : LayoutConstants.spacingMd,
            LayoutConstants.spacingSm,
          ),
          child: ShimmerPlaceholder.rectangular(
            width: 150,
            height: 24,
            borderRadius: 4,
          ),
        ),
        const SizedBox(height: LayoutConstants.spacingMd),
        // List Placeholder
        SizedBox(
          height: listHeight,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop
                  ? LayoutConstants.dashboardContentPadding
                  : LayoutConstants.spacingMd,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: 10,
            separatorBuilder: (_, _) => SizedBox(
              width: isDesktop
                  ? LayoutConstants.spacingLg
                  : LayoutConstants.spacingSm,
            ),
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerPlaceholder.rectangular(
                    width: cardWidth,
                    height: imageHeight,
                    borderRadius: 12,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Opens the provider picker. Public only so a widget test can drive the
/// dialog through a pop mid-transition; [_HomeScreenState] is the caller
/// that matters and resolves the provider list first.
@visibleForTesting
Future<void> showProviderSelectorDialog(
  BuildContext context, {
  required List<SkyStreamProvider> providers,
  required SkyStreamProvider? activeProvider,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ProviderSelectorDialog(
      providers: providers,
      activeProvider: activeProvider,
    ),
  );
}

/// The dialog owns its scroll controllers so they live exactly as long as
/// its element tree. Creating them in the caller and disposing them once
/// `showDialog` resolved left the still-animating list and chip row holding
/// dead controllers - the same lifetime bug that took down the text-input
/// dialogs, and DesktopScrollWrapper listens on the chip controller.
class _ProviderSelectorDialog extends StatefulWidget {
  final List<SkyStreamProvider> providers;
  final SkyStreamProvider? activeProvider;

  const _ProviderSelectorDialog({
    required this.providers,
    required this.activeProvider,
  });

  @override
  State<_ProviderSelectorDialog> createState() =>
      _ProviderSelectorDialogState();
}

class _ProviderSelectorDialogState extends State<_ProviderSelectorDialog> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _chipsScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _activeKey = GlobalKey();

  /// Up and down leave the field while the keyboard is put away, and Select
  /// brings it back - see [remoteTextFieldKeys].
  final FocusNode _searchNode = FocusNode(
    debugLabel: 'provider selector search',
    onKeyEvent: remoteTextFieldKeys,
  );
  String _query = '';

  /// The language chip: null for every language.
  String? _language;
  bool _didInitialScroll = false;

  @override
  void dispose() {
    _scrollController.dispose();
    _chipsScrollController.dispose();
    _searchController.dispose();
    _searchNode.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  /// Case-insensitive substring match on the name. Scripts without case
  /// (Chinese, Japanese, Korean) match as typed.
  bool _matchesQuery(SkyStreamProvider p, String needle) =>
      needle.isEmpty || p.name.toLowerCase().contains(needle);

  String _getLocalizedType(ProviderType type, AppLocalizations l10n) {
    switch (type) {
      case ProviderType.movie:
        return l10n.movies;
      case ProviderType.series:
        return l10n.series;
      case ProviderType.anime:
        return l10n.anime;
      case ProviderType.livestream:
        return l10n.liveStreams;
      case ProviderType.other:
        return l10n.unknown;
    }
  }

  /// The language a provider is grouped under: its first one, "zh-CN" → "zh".
  static String _languageOf(SkyStreamProvider p) {
    final first = p.languages.isEmpty ? '' : p.languages.first;
    final code = first.split(RegExp('[-_]')).first.toLowerCase();
    return code.isEmpty ? 'other' : code;
  }

  static const Map<String, String> _languageNames = {
    'zh': '中文 Chinese',
    'en': 'English',
    'ko': '한국어 Korean',
    'ja': '日本語 Japanese',
    'th': 'ไทย Thai',
    'vi': 'Tiếng Việt',
    'id': 'Indonesia',
    'hi': 'हिन्दी Hindi',
    'es': 'Español',
    'fr': 'Français',
    'ar': 'العربية',
    'multi': 'Multi-language',
  };

  String _languageName(String code, AppLocalizations l10n) =>
      _languageNames[code] ??
      (code == 'other' ? l10n.unknown : code.toUpperCase());

  void _select(WidgetRef ref, SkyStreamProvider? provider) {
    ref.read(activeProviderProvider.notifier).set(provider);
    Navigator.pop(context);
    ref.invalidate(homeDataProvider);
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.selectProvider,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.close,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TextField(
        controller: _searchController,
        focusNode: _searchNode,
        textInputAction: TextInputAction.search,
        onChanged: (value) => setState(() => _query = value),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.discoverClearSearch,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _clearSearch,
                ),
          hintText: l10n.providerSelectorSearchHint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }

  /// Type chips, then (when the sources span more than one) language chips,
  /// in one left-aligned row under the search field.
  Widget _buildChips(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<String> languages,
  ) {
    final currentFilter = ref.watch(homeFilterProvider);
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: DesktopScrollWrapper(
        controller: _chipsScrollController,
        isCompact: true,
        child: SingleChildScrollView(
          key: const ValueKey('provider-chips'),
          controller: _chipsScrollController,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: Row(
            children: [
              _chip(
                l10n.all,
                currentFilter == null,
                () => ref.read(homeFilterProvider.notifier).setFilter(null),
              ),
              ...ProviderType.values
                  .where((t) => t != ProviderType.other)
                  .map(
                    (type) => _chip(
                      _getLocalizedType(type, l10n),
                      currentFilter == type,
                      () =>
                          ref.read(homeFilterProvider.notifier).setFilter(type),
                    ),
                  ),
              if (languages.length > 1) ...[
                Container(
                  width: 1,
                  height: 24,
                  margin: const EdgeInsets.only(left: 4, right: 12),
                  color: cs.outlineVariant,
                ),
                ...languages.map(
                  (code) => _chip(
                    _languageName(code, l10n),
                    _language == code,
                    () => setState(
                      () => _language = _language == code ? null : code,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title, int count) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(List<Widget> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 260).floor().clamp(1, 4);
        const gap = 10.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final c in cards) SizedBox(width: width, child: c)],
        );
      },
    );
  }

  Widget _providerCard(
    BuildContext context,
    WidgetRef ref,
    SkyStreamProvider p,
    List<ExtensionPlugin> installedPlugins,
    AppLocalizations l10n,
    SkyStreamProvider? activeProvider,
  ) {
    final cloudStream = p is CloudStreamProvider ? p : null;
    // The SkyStream plugin behind this provider: a plugin can register
    // several ("parent::sub").
    final sep = p.packageName.indexOf('::');
    final parentPackageName = sep == -1
        ? p.packageName
        : p.packageName.substring(0, sep);
    final String? iconUrl;
    if (cloudStream != null) {
      iconUrl = cloudStream.plugin.info.iconUrl;
    } else {
      iconUrl = installedPlugins
          .cast<ExtensionPlugin?>()
          .firstWhere(
            (pl) => pl?.packageName == parentPackageName,
            orElse: () => null,
          )
          ?.iconUrl;
    }
    final types = ProviderType.values
        .where((t) => t != ProviderType.other && p.supportedTypes.contains(t))
        .map((t) => _getLocalizedType(t, l10n))
        .join(' · ');
    final isSelected = activeProvider?.packageName == p.packageName;
    return _SourceCard(
      key: isSelected ? _activeKey : null,
      leading: PluginLogo(url: iconUrl, name: p.name),
      title: p.name,
      subtitle: types.isEmpty ? null : types,
      isDebug: p.isDebug,
      debugLabel: l10n.debug,
      selected: isSelected,
      autofocus: isSelected,
      onTap: () => _select(ref, p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final providers = widget.providers;
    final activeProvider = widget.activeProvider;
    final size = MediaQuery.sizeOf(context);

    // Languages in the order of how many sources each has.
    final counts = <String, int>{};
    for (final p in providers) {
      counts.update(_languageOf(p), (n) => n + 1, ifAbsent: () => 1);
    }
    final languages = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 920,
          // Holds its height while a search narrows the cards.
          minHeight: (size.height * 0.75).clamp(0, 760),
          maxHeight: (size.height * 0.85).clamp(0, 820),
        ),
        child: Consumer(
          builder: (context, ref, _) {
            final filter = ref.watch(homeFilterProvider);
            final installedPlugins = ref
                .watch(extensionsControllerProvider)
                .installedPlugins;
            final needle = _query.trim().toLowerCase();
            final shown = providers
                .where(
                  (p) =>
                      (filter == null || p.supportedTypes.contains(filter)) &&
                      (_language == null || _languageOf(p) == _language) &&
                      _matchesQuery(p, needle),
                )
                .toList();
            // "None" is not a provider name to search for: it only shows on
            // the unfiltered list.
            final showNone =
                filter == null && _language == null && needle.isEmpty;

            if (!_didInitialScroll) {
              _didInitialScroll = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final ctx = _activeKey.currentContext;
                if (ctx != null) {
                  Scrollable.ensureVisible(ctx, alignment: 0.4);
                }
              });
            }

            final body = <Widget>[];
            if (showNone) {
              final cs = Theme.of(context).colorScheme;
              body.add(
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _grid([
                    _SourceCard(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.block_rounded,
                          size: 20,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      title: l10n.none,
                      selected: activeProvider == null,
                      autofocus: activeProvider == null,
                      onTap: () => _select(ref, null),
                    ),
                  ]),
                ),
              );
            }
            // Grouped by language unless one language (or a search) is shown.
            final grouped =
                _language == null && needle.isEmpty && languages.length > 1;
            if (grouped) {
              for (final code in languages) {
                final group = shown
                    .where((p) => _languageOf(p) == code)
                    .toList();
                if (group.isEmpty) continue;
                body.add(
                  _sectionHeader(
                    context,
                    _languageName(code, l10n),
                    group.length,
                  ),
                );
                body.add(
                  _grid([
                    for (final p in group)
                      _providerCard(
                        context,
                        ref,
                        p,
                        installedPlugins,
                        l10n,
                        activeProvider,
                      ),
                  ]),
                );
              }
            } else if (shown.isNotEmpty) {
              body.add(const SizedBox(height: 8));
              body.add(
                _grid([
                  for (final p in shown)
                    _providerCard(
                      context,
                      ref,
                      p,
                      installedPlugins,
                      l10n,
                      activeProvider,
                    ),
                ]),
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, l10n),
                _buildSearchField(l10n),
                _buildChips(context, ref, l10n, languages),
                const Divider(height: 1),
                Expanded(
                  child: shown.isEmpty && !showNone
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              l10n.providerSelectorNoMatch(_query.trim()),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ),
                        )
                      : Material(
                          color: Colors.transparent,
                          child: SingleChildScrollView(
                            key: const ValueKey('provider-grid'),
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: body,
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One source in the picker's grid: logo, name and what it offers, with the
/// active one outlined and checked. Focus (TV remote, keyboard) draws the
/// same outline, so the grid can be walked with arrow keys.
class _SourceCard extends StatefulWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final bool isDebug;
  final String? debugLabel;
  final bool selected;
  final bool autofocus;
  final VoidCallback onTap;

  const _SourceCard({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.isDebug = false,
    this.debugLabel,
    required this.selected,
    required this.autofocus,
    required this.onTap,
  });

  @override
  State<_SourceCard> createState() => _SourceCardState();
}

class _SourceCardState extends State<_SourceCard> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lit = _focused || _hovered;
    final borderColor = widget.selected
        ? cs.primary
        : _focused
        ? cs.onSurface.withValues(alpha: 0.7)
        : Colors.transparent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: widget.selected
            ? cs.primaryContainer.withValues(alpha: 0.35)
            : lit
            ? cs.surfaceContainerHighest
            : cs.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: InkWell(
        autofocus: widget.autofocus,
        borderRadius: BorderRadius.circular(12),
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onFocusChange: (f) => setState(() => _focused = f),
        onHover: (h) => setState(() => _hovered = h),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Row(
            children: [
              SizedBox(width: 40, height: 40, child: widget.leading),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.isDebug && widget.debugLabel != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              widget.debugLabel!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.selected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_circle_rounded, color: cs.primary, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
