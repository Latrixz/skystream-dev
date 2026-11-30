// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appTitle => 'SkyStream';

  @override
  String get languageName => 'Hrvatski';

  @override
  String get addonHealthChecking => 'Checking add-on…';

  @override
  String addonHealthWorking(int ms) {
    return 'Working · $ms ms';
  }

  @override
  String get addonHealthUnavailable => 'Unavailable';

  @override
  String get home => 'Početna';

  @override
  String get search => 'Pretraživanje';

  @override
  String get explore => 'Istraži';

  @override
  String get exploreAnime => 'Istraži anime';

  @override
  String get exploreMovies => 'Istraži filmove';

  @override
  String get library => 'Knjižnica';

  @override
  String get settings => 'Postavke';

  @override
  String get extensions => 'Proširenja';

  @override
  String get updateAvailable => 'Dostupno ažuriranje';

  @override
  String get retry => 'Pokušaj ponovno';

  @override
  String get factoryReset => 'Vraćanje na tvorničke postavke';

  @override
  String get startupError => 'Pogreška pri pokretanju';

  @override
  String get general => 'Opće';

  @override
  String get appTheme => 'Tema aplikacije';

  @override
  String get recordWatchHistory => 'Snimaj povijest gledanja';

  @override
  String get fullScreenMode => 'Cijeli zaslon';

  @override
  String get fullScreenModeSubtitle => 'Prebacuje se na televizijsko sučelje';

  @override
  String get defaultHomeScreen => 'Zadani početni zaslon';

  @override
  String get titlePosition => 'Položaj naslova';

  @override
  String get lightGraphics => 'Light graphics';

  @override
  String get lightGraphicsAutoOn => 'Auto (on for this device)';

  @override
  String get lightGraphicsAutoOff => 'Auto (off for this device)';

  @override
  String get lightGraphicsOn => 'On';

  @override
  String get lightGraphicsOff => 'Off';

  @override
  String get lightGraphicsOnSubtitle =>
      'On - fewer effects, smoother on slow machines';

  @override
  String get lightGraphicsOffSubtitle => 'Off - every effect';

  @override
  String get lightGraphicsDescription =>
      'Turns off the costly effects (banner fades and blur, animated dots, extra-large artwork) for smoother scrolling on TV boxes and slower computers. The app restarts.';

  @override
  String get titlePositionBelowPoster => 'Ispod plakata';

  @override
  String get titlePositionInsidePoster => 'Na plakatu';

  @override
  String get player => 'Reproduktor';

  @override
  String get defaultPlayer => 'Zadani reproduktor';

  @override
  String get leftGesture => 'Lijeva gesta';

  @override
  String get rightGesture => 'Desna gesta';

  @override
  String get doubleTapToSeek => 'Dvaput dodirnite za traženje';

  @override
  String get swipeToSeek => 'Povucite za traženje';

  @override
  String get seekDuration => 'Trajanje traženja';

  @override
  String get defaultResizeMode => 'Zadani način promjene veličine';

  @override
  String get hardwareDecoding => 'Hardversko dekodiranje';

  @override
  String get network => 'Mreža';

  @override
  String get dnsOverHttps => 'DNS preko HTTPS-a';

  @override
  String get dohProvider => 'DoH pružatelj';

  @override
  String get githubProxy => 'GitHub proxy';

  @override
  String get githubProxySubtitle =>
      'Preusmjeri preuzimanja proširenja preko jsDelivra radi zaobilaženja blokada pružatelja.';

  @override
  String get manageExtensions => 'Upravljanje proširenjima';

  @override
  String get appData => 'Podaci aplikacije';

  @override
  String get resetDataKeepExtensions => 'Resetiraj podatke (zadrži proširenja)';

  @override
  String get developer => 'Razvijatelj';

  @override
  String get developerOptions => 'Opcije za razvijatelje';

  @override
  String get about => 'O aplikaciji';

  @override
  String get version => 'Verzija';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get openSourceLicencesSubtitle =>
      'SkyStream is free software under the GNU GPL v3';

  @override
  String get appLegalese =>
      'Copyright © 2025–2026 SkyStream contributors.\nSkyStream is free software: you can redistribute it and modify it under the terms of the GNU General Public License, version 3. It comes with ABSOLUTELY NO WARRANTY. Its source code is at github.com/akashdh11/skystream.';

  @override
  String get enabled => 'Omogućeno';

  @override
  String get disabled => 'Onemogućeno';

  @override
  String get discord => 'Discord';

  @override
  String get discordSubtitle => 'Pridružite se našem poslužitelju';

  @override
  String get telegram => 'Telegram';

  @override
  String get telegramSubtitle => 'Pridružite se našem kanalu';

  @override
  String developedBy(String name) {
    return 'Developed by $name';
  }

  @override
  String get system => 'Sustav';

  @override
  String get dark => 'Tamno';

  @override
  String get light => 'Svijetlo';

  @override
  String get pink => 'Pink';

  @override
  String get later => 'Kasnije';

  @override
  String get updateNow => 'Ažuriraj sada';

  @override
  String get save => 'Spremi';

  @override
  String get cancel => 'Odustani';

  @override
  String get close => 'Zatvori';

  @override
  String get delete => 'Izbriši';

  @override
  String get viewDetails => 'Vidi detalje';

  @override
  String get clearAll => 'Očisti sve';

  @override
  String get clearAllHistory => 'Očisti povijest';

  @override
  String get all => 'Sve';

  @override
  String get none => 'Nijedan';

  @override
  String get confirmDownload => 'Potvrdi preuzimanje';

  @override
  String get downloadNow => 'Preuzmi sada';

  @override
  String get selectSource => 'Odaberi izvor';

  @override
  String get downloadUnavailable => 'Nedostupno';

  @override
  String get selectAnotherSource => 'Odaberi drugi';

  @override
  String get watchHistoryCleared => 'Povijest gledanja očišćena';

  @override
  String get downloadingUpdate => 'Preuzimanje ažuriranja...';

  @override
  String errorPrefix(String message) {
    return 'Pogreška: $message';
  }

  @override
  String updateAvailableTag(String tag) {
    return 'Dostupno ažuriranje: $tag';
  }

  @override
  String get selectProviderToStart => 'Odaberite pružatelja za početak';

  @override
  String get tapExtensionIcon => 'Dodirnite ikonu proširenja u kutu';

  @override
  String get continueWatching => 'Nastavi gledati';

  @override
  String get noInternetConnection => 'Nema internetske veze';

  @override
  String get siteNotReachable => 'Stranica nije dostupna';

  @override
  String get checkConnectionOrDownloads =>
      'Provjerite vezu ili pogledajte preuzimanja.';

  @override
  String get tryVpnOrConnection => 'Pokušajte s VPN-om ili provjerite vezu.';

  @override
  String errorDetails(String error) {
    return 'Detalji pogreške: $error';
  }

  @override
  String get goToDownloads => 'Idi na preuzimanja';

  @override
  String get selectProvider => 'Odaberi pružatelja';

  @override
  String get searchHint => 'Traži filmove, serije...';

  @override
  String get searchFavoriteContent => 'Pretražite omiljeni sadržaj';

  @override
  String get pressSearchOrEnter => 'Pritisnite Pretraživanje ili Enter';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String removeFromSearchHistory(String query) {
    return 'Remove $query from search history';
  }

  @override
  String get noResultsFound => 'Nema rezultata.';

  @override
  String get couldNotLoadTrending => 'Neuspjelo učitavanje trendova';

  @override
  String get popularMovies => 'Popularni filmovi';

  @override
  String get popularTVShows => 'Popularne serije';

  @override
  String get newMovies => 'Novi filmovi';

  @override
  String get newTVShows => 'Nove serije';

  @override
  String get featuredMovies => 'Izdvojeni filmovi';

  @override
  String get featuredTVShows => 'Izdvojene serije';

  @override
  String get lastVideosTVShows => 'Zadnji videozapisi';

  @override
  String get downloads => 'Preuzimanja';

  @override
  String get bookmarks => 'Oznake';

  @override
  String get noDownloadsYet => 'Još nema preuzimanja';

  @override
  String episodesCount(int count, int done) {
    return '$count epizoda • $done dovršeno';
  }

  @override
  String get deleteAllEpisodes => 'Izbriši sve epizode';

  @override
  String confirmDeleteAllEpisodes(int count, String title) {
    return 'Jeste li sigurni da želite izbrisati svih $count epizoda serije \"$title\"?';
  }

  @override
  String get deleteAll => 'Izbriši sve';

  @override
  String get completed => 'Dovršeno';

  @override
  String get statusQueued => 'U redu...';

  @override
  String get statusDownloading => 'Preuzimanje...';

  @override
  String get statusFinished => 'Završeno';

  @override
  String get statusFailed => 'Neuspjelo';

  @override
  String get statusCanceled => 'Otkazano';

  @override
  String get statusPaused => 'Pauzirano';

  @override
  String get statusWaiting => 'Čekanje...';

  @override
  String get fileNotFoundRemoving =>
      'Datoteka nije pronađena. Uklanjanje zapisa.';

  @override
  String get fileNotFound => 'Datoteka nije pronađena';

  @override
  String get deleteDownload => 'Izbriši preuzimanje';

  @override
  String get confirmDeleteDownload =>
      'Jeste li sigurni da želite izbrisati ovo preuzimanje?';

  @override
  String get libraryEmpty => 'Vaša knjižnica je prazna';

  @override
  String get language => 'Jezik';

  @override
  String get english => 'Engleski';

  @override
  String get hindi => 'Hindski';

  @override
  String get kannada => 'Kanada';

  @override
  String get unknown => 'Nepoznato';

  @override
  String get recommended => 'Preporučeno';

  @override
  String get on => 'Uključeno';

  @override
  String get off => 'Isključeno';

  @override
  String get installRemoveProviders => 'Instaliraj ili ukloni pružatelje';

  @override
  String get resetDataSubtitle => 'Očisti postavke i bazu, zadrži plagine';

  @override
  String get factoryResetSubtitle =>
      'Izbriši sve podatke, postavke i proširenja';

  @override
  String get developerOptionsSubtitle => 'Alati za otklanjanje pogrešaka';

  @override
  String get loading => 'Učitavanje...';

  @override
  String get sec => 'sek';

  @override
  String get min => 'min';

  @override
  String playerRewindSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Natrag $count sekundi',
      few: 'Natrag $count sekunde',
      one: 'Natrag $count sekundu',
    );
    return '$_temp0';
  }

  @override
  String playerForwardSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Naprijed $count sekundi',
      few: 'Naprijed $count sekunde',
      one: 'Naprijed $count sekundu',
    );
    return '$_temp0';
  }

  @override
  String get internalPlayer => 'Interni (VLC)';

  @override
  String get builtInPlayer => 'Ugrađeni reproduktor';

  @override
  String get customNotSet => 'Prilagođeno (nije postavljeno)';

  @override
  String selectGesture(String side) {
    return 'Odaberi $side gestu';
  }

  @override
  String get left => 'Lijevo';

  @override
  String get right => 'Desno';

  @override
  String get selectSeekDuration => 'Odaberi trajanje traženja';

  @override
  String get subtitleSettings => 'Postavke titlova';

  @override
  String size(int size) {
    return 'Veličina: $size';
  }

  @override
  String get background => 'Pozadina';

  @override
  String get customDohUrlLabel => 'Prilagođeni DoH URL';

  @override
  String get enterCustomDohUrl => 'Unesite svoj DoH URL';

  @override
  String get chooseTheme => 'Odaberi temu';

  @override
  String get resetDataDialogTitle => 'Resetiraj podatke?';

  @override
  String get resetDataDialogContent =>
      'Ovo će očistiti Postavke, Omiljene i Povijest. Proširenja NEĆE biti izbrisana.';

  @override
  String get factoryResetDialogTitle => 'Tvornički reset?';

  @override
  String get factoryResetDialogContent =>
      'Ovo će izbrisati SVE. Akcija je nepovratna.';

  @override
  String get selectLanguage => 'Odaberi jezik';

  @override
  String get synopsis => 'Sinopsis';

  @override
  String get noDescription => 'Opis nije dostupan.';

  @override
  String get videoAlreadyDownloadedPrompt =>
      'Ovaj video je već preuzet. Što želite učiniti?';

  @override
  String get playNow => 'Gledaj sada';

  @override
  String get caughtUp => 'Caught up';

  @override
  String get newEpisode => 'New episode';

  @override
  String get noNewEpisodeYet => 'No new episode yet';

  @override
  String get playerLookingForBackups => 'Looking for backup links…';

  @override
  String get upNext => 'Slijedi';

  @override
  String get deleteDownloadPrompt => 'Izbrisati preuzimanje?';

  @override
  String get deleteDownloadConfirmation =>
      'Jeste li sigurni? Ovo se ne može poništiti.';

  @override
  String get no => 'Ne';

  @override
  String get yesDelete => 'Da, izbriši';

  @override
  String get downloadPaused => 'Preuzimanje pauzirano';

  @override
  String get downloading => 'Preuzimanje';

  @override
  String get speed => 'Brzina';

  @override
  String get remaining => 'Preostalo';

  @override
  String get resume => 'Nastavi';

  @override
  String get pause => 'Pauziraj';

  @override
  String get torrentContent => 'Sadržaj torrenta';

  @override
  String get audioTracks => 'Audio zapisi';

  @override
  String get noAudioTracks => 'Nisu pronađeni audio zapisi';

  @override
  String get subtitles => 'Titlovi';

  @override
  String get options => 'Opcije';

  @override
  String get noSubtitlesFound => 'Nisu pronađeni titlovi';

  @override
  String get playbackSpeed => 'Brzina reprodukcije';

  @override
  String get subtitleOptions => 'Opcije titlova';

  @override
  String get hlsSubtitleWarning =>
      'Vanjski titlovi nisu podržani na ovoj platformi uz HLS.';

  @override
  String get loadFromDevice => 'Učitaj s uređaja';

  @override
  String get syncDelay => 'Sinkronizacija / Odgoda';

  @override
  String get styleSettings => 'Postavke stila';

  @override
  String get searchOnline => 'Pretraži online';

  @override
  String get subtitleSync => 'Sinkronizacija titlova';

  @override
  String get subtitleDelayWarning =>
      'Odgoda titlova nije podržana u trenutnom reproduktoru.';

  @override
  String get resetDelay => 'Resetiraj odgodu';

  @override
  String get subtitleStyles => 'Stilovi titlova';

  @override
  String get resetToDefault => 'Vrati na zadano';

  @override
  String get fontSize => 'Veličina fonta';

  @override
  String get verticalPosition => 'Vertikalna pozicija';

  @override
  String get textColor => 'Boja tekstu';

  @override
  String get backgroundColor => 'Boja pozadine';

  @override
  String get backgroundOpacity => 'Prozirnost pozadine';

  @override
  String get subtitleSearch => 'Pretraživanje titlova';

  @override
  String get searchSubtitleNameHint => 'Naziv titlova...';

  @override
  String get enterSearchSubtitlePrompt => 'Unesite naziv za pretraživanje.';

  @override
  String get noSubtitleResults => 'Nema rezultata.';

  @override
  String get downloadingApplyingSubtitle => 'Preuzimanje i primjena...';

  @override
  String get failedToDownloadSubtitle => 'Neuspjelo preuzimanje titlova.';

  @override
  String get failedToLoadSubtitles => 'Neuspjelo učitavanje titlova.';

  @override
  String get noReposFound => 'Nisu pronađena skladišta';

  @override
  String get downloadAllProviders => 'Preuzmi sve';

  @override
  String get removeRepository => 'Ukloni skladište';

  @override
  String get addRepo => 'Dodaj skladište';

  @override
  String get extensionsNotInRepos => 'Proširenja izvan skladišta';

  @override
  String get noLongerInRepo => 'Više nije na popisu';

  @override
  String get addRepoToBrowse => 'Dodajte skladište za pregled';

  @override
  String get debugExtensions => 'Otklanjanje pogrešaka';

  @override
  String removeRepoConfirm(String repoName) {
    return 'Ukloni $repoName?';
  }

  @override
  String get removeRepoWarning => 'Ovo će deinstalirati SVE njegove plagine.';

  @override
  String get addRepository => 'Dodaj skladište';

  @override
  String get repoUrlOrShortcode => 'URL ili kratki kod';

  @override
  String get assetPlugin => 'Ugrađeni plagin';

  @override
  String get installed => 'Instalirano';

  @override
  String get repositories => 'Repozitoriji';

  @override
  String get noExtensionsInstalled => 'Nema instaliranih proširenja';

  @override
  String get browseRepositoriesToInstall =>
      'Otvorite karticu Repozitoriji za pronalaženje i instaliranje proširenja.';

  @override
  String get browseRepositories => 'Pregledaj repozitorije';

  @override
  String get addRepoDescription =>
      'Dodajte URL repozitorija ili kratki kôd za pronalaženje i instaliranje dodataka.';

  @override
  String updateTo(String version) {
    return 'Ažuriraj na $version';
  }

  @override
  String get install => 'Instaliraj';

  @override
  String get installFromThisRepository => 'Install from this repository';

  @override
  String installFromThisRepositoryTitle(String pluginName) {
    return 'Install $pluginName from this repository?';
  }

  @override
  String installFromThisRepositoryMessage(
    String source,
    String version,
    String repoName,
  ) {
    return 'The copy you have came from $source. This installs version $version from $repoName in its place, and from then on its updates come from $repoName only.';
  }

  @override
  String get discoverSearchHint => 'Search community add-ons';

  @override
  String get discoverClearSearch => 'Clear';

  @override
  String get discoverNeedsWebSetup =>
      'Needs quick setup on the add-on\'s website';

  @override
  String get discoverOpenSetup => 'Set up on the add-on website';

  @override
  String get error => 'Pogreška';

  @override
  String get ok => 'U redu';

  @override
  String pluginSettings(String pluginName) {
    return '$pluginName postavke';
  }

  @override
  String get movies => 'Filmovi';

  @override
  String get series => 'Serije';

  @override
  String get anime => 'Anime';

  @override
  String get liveStreams => 'Uživo';

  @override
  String get debug => 'DEBUG';

  @override
  String extensionsUpdated(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proširenja ažurirano',
      few: '$count proširenja ažurirana',
      one: '1 proširenje ažurirano',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewRepositories(int count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novih repozitorija u $source',
      few: '$count nova repozitorija u $source',
      one: '$count novi repozitorij u $source',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewPlugins(int count, String repository) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novih plagina u $repository',
      few: '$count nova plagina u $repository',
      one: '$count novi plagin u $repository',
    );
    return '$_temp0';
  }

  @override
  String get invalidNavigation => 'Neispravna navigacija.';

  @override
  String get startOver => 'Počni ponovno';

  @override
  String get goBack => 'Natrag';

  @override
  String get restartApp => 'Ponovno pokreni aplikaciju';

  @override
  String get resolving => 'Rješavanje...';

  @override
  String get downloaded => 'Preuzeto';

  @override
  String get download => 'Preuzmi';

  @override
  String get debugOnlyFeature => 'Samo za razvojne verzije';

  @override
  String get streamUrl => 'URL streama';

  @override
  String get play => 'Reproduciraj';

  @override
  String get verifyingSourceSize => 'Provjera...';

  @override
  String get fileSaveLocationNotification =>
      'Datoteka će biti spremljena u mapu Preuzimanja.';

  @override
  String get resumingPlayback => 'Nastavak reprodukcije';

  @override
  String pausedAt(String time) {
    return 'Pauzirano na $time';
  }

  @override
  String resumesAutomatically(int count) {
    return 'Automatski za $count sek';
  }

  @override
  String get resumeNow => 'Nastavi sada';

  @override
  String get playbackError => 'Pogreška pri reprodukciji';

  @override
  String get confirmClearHistory => 'Očistiti cijelu povijest?';

  @override
  String seasonWithNumber(Object number) {
    return 'Sezona $number';
  }

  @override
  String get starting => 'Pokretanje...';

  @override
  String percentWatched(int percent) {
    return '$percent% pogledano';
  }

  @override
  String get sub => 'Sub';

  @override
  String get dub => 'Dub';

  @override
  String playEpisode(String label, Object season, Object episode) {
    return '$label S$season E$episode';
  }

  @override
  String playEpisodeOnly(String label, int episode) {
    return '$label E$episode';
  }

  @override
  String get debugTools => 'Alati za otklanjanje pogrešaka';

  @override
  String get playLocalVideo => 'Lokalni video';

  @override
  String get playLocalVideoSubtitle => 'Pokreni s uređaja';

  @override
  String get streamUrlSubtitle => 'Pokreni s URL-a';

  @override
  String get streamTorrent => 'Streamaj torrent';

  @override
  String get streamTorrentSubtitle => 'Odaberite torrent datoteku';

  @override
  String get loadPluginFromAssets => 'Učitaj iz resursa';

  @override
  String get enterVideoUrlHint => 'URL videozapisa';

  @override
  String get networkStream => 'Mrežni stream';

  @override
  String removedFromHistory(String title) {
    return 'Uklonjeno: $title';
  }

  @override
  String get custom => 'Prilagođeno';

  @override
  String get refreshingLiveStream => 'Osvježavanje...';

  @override
  String get removeFromHistory => 'Ukloni iz povijesti';

  @override
  String get live => 'UŽIVO';

  @override
  String get volume => 'Glasnoća';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get brightness => 'Svjetlina';

  @override
  String get fit => 'Prilagodi';

  @override
  String get zoom => 'Uvećaj';

  @override
  String get stretch => 'Rastegni';

  @override
  String titleWithParam(String title) {
    return 'Naslov: $title';
  }

  @override
  String sourceWithParam(String source) {
    return 'Izvor: $source';
  }

  @override
  String sizeWithParam(String size) {
    return 'Veličina: $size';
  }

  @override
  String usingInternalPlayerError(String error) {
    return 'Pogreška: $error. Interni reproduktor.';
  }

  @override
  String externalPlayerCannotSendHeaders(String playerName, String headers) {
    return '$playerName cannot send $headers. Using internal player.';
  }

  @override
  String playerNotDetected(String playerName) {
    return '$playerName nije pronađen.';
  }

  @override
  String seasonWithEpisodes(Object number, int count) {
    return 'Sezona $number ($count ep.)';
  }

  @override
  String get cloudflare => 'Cloudflare';

  @override
  String get google => 'Google';

  @override
  String get adguard => 'AdGuard';

  @override
  String get dnsWatch => 'DNS.Watch';

  @override
  String get quad9 => 'Quad9';

  @override
  String get dnsSb => 'DNS.SB';

  @override
  String get canadianShield => 'Canadian Shield';

  @override
  String get tmdb => 'TMDB';

  @override
  String selectSourceForPlayer(String playerName) {
    return 'Izvor za $playerName';
  }

  @override
  String get noPluginsInstalled => 'Nema instaliranih plagina';

  @override
  String get noPluginsMessage =>
      'Instalirajte proširenja za pregledavanje i strujanje sadržaja.';

  @override
  String get goToExtensions => 'Idi na proširenja';

  @override
  String get availableSources => 'Dostupni izvori';

  @override
  String get seasons => 'Sezone';

  @override
  String get episodes => 'Epizode';

  @override
  String get selectSourceToPlay => 'Odaberite izvor za gledanje.';

  @override
  String episodeCountOnly(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count epizoda',
      few: '$count epizode',
      one: '1 epizoda',
    );
    return '$_temp0';
  }

  @override
  String get noEpisodesFound => 'Epizode nisu pronađene';

  @override
  String get local => 'Lokalno';

  @override
  String get remote => 'Udaljeno';

  @override
  String get torrent => 'Torrent';

  @override
  String get unlock => 'Otključaj';

  @override
  String get lock => 'Zaključaj';

  @override
  String get sources => 'Izvori';

  @override
  String get tracks => 'Zapisi';

  @override
  String get content => 'Sadržaj';

  @override
  String get stats => 'Statistika';

  @override
  String get resize => 'Veličina';

  @override
  String get next => 'Sljedeće';

  @override
  String get previous => 'Previous';

  @override
  String get pip => 'PiP';

  @override
  String get rotate => 'Rotiraj';

  @override
  String get windowed => 'Prozor';

  @override
  String get fullscreen => 'Cijeli zaslon';

  @override
  String get movieDetails => 'Detalji';

  @override
  String get showDetails => 'Prikaži detalje';

  @override
  String get tagline => 'Slogan';

  @override
  String get status => 'Status';

  @override
  String get releaseDate => 'Datum izlaska';

  @override
  String get firstAirDate => 'Prvo emitiranje';

  @override
  String get originalLanguage => 'Izvorni jezik';

  @override
  String get originCountry => 'Zemlja podrijetla';

  @override
  String get budgetLabel => 'Proračun';

  @override
  String get revenueLabel => 'Prihod';

  @override
  String get paused => 'Pauzirano';

  @override
  String get watched => 'Pogledano';

  @override
  String get watching => 'Gledam';

  @override
  String get lastWatched => 'Zadnje';

  @override
  String get movie => 'Film';

  @override
  String get tvShow => 'Serija';

  @override
  String get failedToLoadContent => 'Neuspjelo učitavanje';

  @override
  String get director => 'Redatelj';

  @override
  String get creator => 'Autor';

  @override
  String get showMore => 'Više';

  @override
  String get showLess => 'Manje';

  @override
  String get viewAll => 'Vidi sve';

  @override
  String seasonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sezona',
      few: '$count sezone',
      one: '1 sezona',
    );
    return '$_temp0';
  }

  @override
  String get noInternetError => 'Nema interneta';

  @override
  String get timeoutError => 'Vrijeme je isteklo.';

  @override
  String get serverError => 'Pogreška poslužitelja.';

  @override
  String get contentNotFoundError => 'Nije pronađeno.';

  @override
  String get accessDeniedError => 'Pristup odbijen.';

  @override
  String get serviceUnavailableError => 'Usluga nedostupna.';

  @override
  String get generalError => 'Greška.';

  @override
  String get skip => 'Preskoči';

  @override
  String get skipIntro => 'Preskoči uvod';

  @override
  String get skipOutro => 'Preskoči odjavnu špicu';

  @override
  String get skipRecap => 'Preskoči sažetak';

  @override
  String get goLive => 'Uživo';

  @override
  String get dismiss => 'Zatvori';

  @override
  String get nextUp => 'Sljedeće';

  @override
  String sourceAttempt(int index, int total) {
    return 'Pokušaj $index od $total';
  }

  @override
  String get trying => 'Pokušaj';

  @override
  String get failed => 'Neuspjelo';

  @override
  String get selected => 'Odabrano';

  @override
  String get playing => 'Reprodukcija';

  @override
  String get pending => 'Na čekanju';

  @override
  String get openSubtitles => 'OpenSubtitles';

  @override
  String get subDl => 'SubDL';

  @override
  String get subSource => 'SubSource';

  @override
  String get unmeteredQualityPreference => 'Wi-Fi & Wired Quality Preference';

  @override
  String get playerNotOnThisDevice => 'Not offered on this device';

  @override
  String get mobileQualityPreference => 'Kvaliteta na mobilnoj mreži';

  @override
  String get anyNoPreference => 'Bez preferencije';

  @override
  String get subtitleAccounts => 'Računi za titlove';

  @override
  String get accounts => 'Računi';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String loggedInAs(String username) {
    return 'Logged in as $username';
  }

  @override
  String get apiKeyConfigured => 'API Key configured';

  @override
  String get keyNotSet => 'Key not set';

  @override
  String get testConnection => 'Testiraj vezu';

  @override
  String get connectedSuccessfully => 'Uspješno povezano';

  @override
  String get connectionFailed => 'Povezivanje neuspješno';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register here';

  @override
  String get apiKey => 'API ključ';

  @override
  String get email => 'Email';

  @override
  String get fetchMyApiKey => 'Fetch My API Key';

  @override
  String get keyVerified => 'Key Verified';

  @override
  String get invalidApiKey => 'Invalid API Key';

  @override
  String get openSubtitlesAuthSubtitle =>
      'Enter your account credentials for higher limits and ad-free subtitles.';

  @override
  String get subDlAuthSubtitle =>
      'Enter your SubDL API Key directly, or fetch it using your account credentials below.';

  @override
  String get orFetchViaAccount => 'OR FETCH VIA ACCOUNT';

  @override
  String get subSourceAuthSubtitle =>
      'SubSource works out-of-the-box, but you can add a personal official API key to override the default for better reliability.';

  @override
  String get apiKeyOptionalOverride => 'API Key (Optional Override)';

  @override
  String get enterKeyToOverrideDefault => 'Enter key to override default';

  @override
  String get getApiKeyFromProfile => 'Get your API Key from SubSource Profile';

  @override
  String get qualityNotGuaranteed =>
      'Kvaliteta nije zajamčena. Izvori se slažu prema ovoj postavci, a stream s više kvaliteta reproducira se u njoj ili u najbližoj nižoj. Reprodukcija ovisi o tome što pružatelj stvarno nudi.';

  @override
  String get keepSourcesOriginalOrder => 'Keep sources in original order';

  @override
  String get openLink => 'Open link';

  @override
  String get diagnostics => 'Dijagnostika';

  @override
  String get viewLogs => 'Vidi zapisnike';

  @override
  String get viewLogsSubtitle => 'Vidi aktivnost aplikacije i pogreške';

  @override
  String get clearCache => 'Clear image and video cache';

  @override
  String get clearCacheSubtitle =>
      'Frees up storage used by cached images and videos';

  @override
  String get clearCacheDialogTitle => 'Clear cache?';

  @override
  String get clearCacheDialogContent =>
      'This will delete cached images and video files. Your settings, history, and extensions will not be affected.';

  @override
  String get clearCacheNow => 'Clear Cache';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get calculating => 'Calculating…';

  @override
  String get playerControls => 'Player Controls';

  @override
  String get playerControlsSubtitle => 'Show or hide player control buttons';

  @override
  String get showPip => 'Picture-in-Picture button';

  @override
  String get showResize => 'Resize button';

  @override
  String get showRotate => 'Gumb za rotiranje';

  @override
  String get showPlaybackSpeed => 'Playback speed button';

  @override
  String get showVolume => 'Volume button';

  @override
  String get showEpisodeNavigation => 'Previous / next episode buttons';

  @override
  String get playerNoProviderSelected => 'No provider selected.';

  @override
  String get playerNothingToPlay => 'Nothing to play.';

  @override
  String playerCouldNotLoadSources(String error) {
    return 'Could not load sources: $error';
  }

  @override
  String get playerResolutionCancelled => 'Cancelled.';

  @override
  String get playerNoStreamsFound => 'No streams found.';

  @override
  String get playerDrmWidevine =>
      'This channel uses Widevine DRM, which needs a licence module this player does not have.';

  @override
  String get playerDrmPlayReady =>
      'This channel uses PlayReady DRM, which needs a licence module this player does not have.';

  @override
  String get playerDrmLicenceServer =>
      'This channel needs a decryption key from a licence server, and the server did not provide a usable one.';

  @override
  String get playerDrmUnknown =>
      'This channel is encrypted and no usable decryption key was provided.';

  @override
  String playerPlaybackFailed(String error) {
    return 'Playback failed: $error';
  }

  @override
  String playerNoSourcesPlayable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'None of the $count sources would play.',
      one: 'The only source would not play.',
    );
    return '$_temp0';
  }

  @override
  String playerNoSourcesPlayableWithReason(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'None of the $count sources would play - $reason',
      one: 'The only source would not play - $reason',
    );
    return '$_temp0';
  }

  @override
  String get playerPreparingTorrent => 'Preparing torrent…';

  @override
  String playerTorrentPeers(
    int connected,
    int total,
    String speed,
    String loaded,
  ) {
    return '$connected/$total peers · $speed · $loaded loaded';
  }

  @override
  String get playerReasonTorrentNotPrepared => 'torrent could not be prepared';

  @override
  String get playerReasonNoPlayableAddress => 'source has no playable address';

  @override
  String get playerReasonLiveFeedDropped => 'live feed dropped repeatedly';

  @override
  String get playerReasonStreamEndedEarly => 'stream ended before its duration';

  @override
  String get playerReasonPlaybackError => 'playback error';

  @override
  String get playerReasonSourceStoppedResponding =>
      'the source stopped responding';

  @override
  String get playerReasonSourceNeverStarted => 'the source never started';

  @override
  String get playerReasonNetworkDropped => 'the network dropped';

  @override
  String get playerReasonSkipped => 'you skipped this source';

  @override
  String get playerSkipSource => 'Skip source';

  @override
  String get playerSourceReachable => 'Reachable';

  @override
  String get playerReasonStreamEndedBeforePlaying =>
      'stream ended before it played';

  @override
  String playerFinished(String title) {
    return 'You\'ve finished $title';
  }

  @override
  String get playerReconnecting => 'Reconnecting…';

  @override
  String get playerWaitingForNetwork => 'Waiting for network…';

  @override
  String get playerSpeedNormal => 'Normal';

  @override
  String get torrentStats => 'Torrent stats';

  @override
  String get original => 'Original';

  @override
  String playerCouldNotReadTracks(String error) {
    return 'Could not read tracks: $error';
  }

  @override
  String playerTrackNumber(int id) {
    return 'Track $id';
  }

  @override
  String get subtitleDelay => 'Subtitle delay';

  @override
  String get playerSourceRestoredPrevious =>
      'That source would not play. Restored the previous one.';

  @override
  String get playerTorrentFileNotReady =>
      'That file is not ready to stream yet.';

  @override
  String get torrentFiles => 'Torrent files';

  @override
  String get audio => 'Audio';

  @override
  String get noAudioTracksReported => 'No audio tracks reported';

  @override
  String get loadSubtitleFile => 'Load subtitle file';

  @override
  String get searchSubtitlesOnline => 'Search online';

  @override
  String get searchOnlineSubtitles => 'Search online subtitles';

  @override
  String get subtitleLanguage => 'Subtitle language';

  @override
  String get subtitleDownloadFailed =>
      'That subtitle could not be downloaded. Try another result.';

  @override
  String subtitleSearchFailed(String error) {
    return 'Search failed: $error';
  }

  @override
  String get subtitleSearchPrompt =>
      'Search for a title to find subtitles for it.';

  @override
  String get noSubtitlesFoundTryAnother =>
      'No subtitles found. Try a different title or language.';

  @override
  String get seedsPeers => 'Seeds / Peers';

  @override
  String get subtitleAppearanceNote =>
      'Changes show at once. While a video plays, Subtitle style in the player\'s Subtitles tab changes them too.';

  @override
  String get textSize => 'Text size';

  @override
  String get subtitleTextColour => 'Text colour';

  @override
  String get resetSubtitleAppearance => 'Reset subtitle appearance';

  @override
  String get resetSubtitleAppearanceSubtitle => 'Back to white text at size 22';

  @override
  String get subtitlePreviewSample => 'The quick brown fox';

  @override
  String subtitleBackgroundSummary(String color, int percent) {
    return '$color · $percent%';
  }

  @override
  String get opacityOff => 'Opacity: off';

  @override
  String opacityPercent(int percent) {
    return 'Opacity: $percent%';
  }

  @override
  String get colorWhite => 'White';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorCyan => 'Cyan';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorMagenta => 'Magenta';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorDarkGrey => 'Dark grey';

  @override
  String get subtitleStyle => 'Subtitle style';

  @override
  String subtitleStyleSummary(int size, String color) {
    return '$size · $color';
  }

  @override
  String get subtitleBackgroundOpacity => 'Background opacity';

  @override
  String get subtitleOutline => 'Outline';

  @override
  String get subtitleOutlineNone => 'None';

  @override
  String get subtitleOutlineThin => 'Thin';

  @override
  String get subtitleOutlineNormal => 'Normal';

  @override
  String get subtitleOutlineThick => 'Thick';

  @override
  String get subtitlePosition => 'Position';

  @override
  String get subtitlePositionBottom => 'Bottom';

  @override
  String subtitlePositionRaised(int percent) {
    return '+$percent%';
  }

  @override
  String get subtitleBold => 'Bold';

  @override
  String get subtitleFont => 'Font';

  @override
  String get subtitleFontDefault => 'Default';

  @override
  String get subtitleFontSerif => 'Serif';

  @override
  String get subtitleFontMonospace => 'Monospace';

  @override
  String get subtitleTextOpacity => 'Text opacity';

  @override
  String subtitlePercent(int percent) {
    return '$percent%';
  }

  @override
  String get subtitleEncoding => 'Encoding';

  @override
  String get subtitleEncodingAuto => 'Auto';

  @override
  String get subtitleEncodingCentralEuropean => 'Central European';

  @override
  String get subtitleEncodingCyrillic => 'Cyrillic';

  @override
  String get subtitleEncodingWestern => 'Western';

  @override
  String get subtitleEncodingGreek => 'Greek';

  @override
  String get subtitleEncodingTurkish => 'Turkish';

  @override
  String get subtitleEncodingHebrew => 'Hebrew';

  @override
  String get subtitleEncodingArabic => 'Arabic';

  @override
  String get subtitleEncodingBaltic => 'Baltic';

  @override
  String get subtitleEncodingVietnamese => 'Vietnamese';

  @override
  String get subtitleNextTime => 'Next time the player opens';

  @override
  String get subtitleNextTimeNote =>
      'These change subtitle files at once, and subtitles inside the video the next time the player opens.';

  @override
  String get resetSubtitleStyle => 'Reset subtitle style';

  @override
  String get stepperDecrease => 'Decrease';

  @override
  String get stepperIncrease => 'Increase';

  @override
  String get playerNowPlaying => 'Now playing';

  @override
  String get playerQualityFilterDropped =>
      'Nothing matched your quality preference, so every source is listed.';

  @override
  String playerSeeders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seeders',
      one: '1 seeder',
    );
    return '$_temp0';
  }

  @override
  String get playerFiles => 'Files';

  @override
  String playerSeasonEpisode(int season, int episode) {
    return 'S$season E$episode';
  }

  @override
  String playerEpisodeNumber(int episode) {
    return 'E$episode';
  }

  @override
  String playerRuntimeMinutes(int count) {
    return '$count min';
  }

  @override
  String get audioDelay => 'Audio delay';

  @override
  String get subtitleSearchTitleFallback =>
      'Nothing matched this title\'s ID. Showing title matches instead.';

  @override
  String get subtitleSearchSeasonFallback =>
      'No subtitles for this episode. These are for the whole season, so check the episode number in the file name.';

  @override
  String get sourcesSearching => 'Pretraživanje scrapera…';

  @override
  String get sourcesEmptyFiltered => 'Nijedna poveznica ne odgovara filtrima.';

  @override
  String get sourcesEmptyNoTmdbId =>
      'Ovaj naslov nema TMDB ID. Unesite ga preko \'Search manually\'.';

  @override
  String get sourcesEmptyNoScrapers =>
      'Nijedan scraper nije uključen. Dodajte ga u \'Nuvio Plugins\'.';

  @override
  String get sourcesEmptyAllFailed =>
      'Svi scraperi nisu uspjeli. Provjerite vezu ili ih ažurirajte.';

  @override
  String sourcesEmptySomeFailed(int failed, int total) {
    return 'Nema pronađenih poveznica. Nije uspjelo $failed od $total scrapera.';
  }

  @override
  String get sourcesEmptyNothingFound =>
      'Nijedan vaš scraper nema ovaj naslov.';

  @override
  String get subtitleDefault => 'Subtitles by default';

  @override
  String get subtitleDefaultAuto => 'Auto';

  @override
  String get subtitleDefaultAutoDetail =>
      'A video starts with the subtitle its source selects, preferring your subtitle language when the source offers it.';

  @override
  String get subtitleDefaultOffDetail =>
      'A video starts with no subtitle. You can still turn one on from the Subtitles menu in the player.';

  @override
  String get audioLanguage => 'Audio language';

  @override
  String get audioLanguageAuto => 'Auto';

  @override
  String get audioLanguageAutoDetail =>
      'A video starts with the audio its source selects.';

  @override
  String get networkBuffer => 'Network buffer';

  @override
  String get networkBufferSubtitle =>
      'How much of a stream to hold in memory. A larger buffer makes seeking smoother and rides out a shaky connection, at the cost of memory.';

  @override
  String get selectNetworkBuffer => 'Select network buffer';

  @override
  String playerGettingLinks(String plugin) {
    return 'Getting links from $plugin…';
  }

  @override
  String get playerSourceChecking => 'Checking…';

  @override
  String get playerSourceOpening => 'Opening…';

  @override
  String get playerSourceNotChecked => 'Not checked';

  @override
  String get playerReasonNoAnswer => 'no answer from the link';

  @override
  String get playerSourceUnplayable => 'Unplayable';

  @override
  String get playerSourceCannotSeek => 'Can\'t seek';

  @override
  String get playerSourceNotVideo => 'Not a video';

  @override
  String get nuvioPlugins => 'Nuvio plugins';

  @override
  String get nuvioSearchForStreams => 'Search for streams';

  @override
  String get nuvioChooseEpisode => 'Choose an episode';

  @override
  String nuvioScraperCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scrapers',
      one: '1 scraper',
    );
    return '$_temp0';
  }

  @override
  String get stremioAddons => 'Stremio add-ons';

  @override
  String get stremioSearchAddons => 'Search Stremio add-ons';

  @override
  String stremioSearchAddonsForEpisode(int season, int episode) {
    return 'Search add-ons: S$season E$episode';
  }

  @override
  String stremioAddonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count add-ons',
      one: '1 add-on',
    );
    return '$_temp0';
  }

  @override
  String get addonSourcesSearchTooltip => 'Search links';

  @override
  String get addonSourcesCloseSearchTooltip => 'Close search';

  @override
  String get addonSourcesSearchHint => 'Add-on, provider, quality…';

  @override
  String get addonSourcesNoMatchFilter =>
      'No links match. Clear search or try \"All\".';

  @override
  String get addonManageSearchHint => 'Search installed add-ons…';

  @override
  String addonManageNoMatch(String query) {
    return 'No installed add-on matches \"$query\".';
  }

  @override
  String get cloudStream => 'CloudStream';

  @override
  String get searchTagSkyStream => 'SkyStream';

  @override
  String get searchTagStremio => 'Stremio';

  @override
  String get searchTagNuvio => 'Nuvio';

  @override
  String get searchNuvioSeriesFailed => 'Couldn\'t load this series\' episodes';

  @override
  String get cloudStreamExtensions => 'CloudStream Extensions';

  @override
  String get cloudStreamExtensionsSubtitle =>
      'Install and manage CloudStream (.cs3) extensions';

  @override
  String get cloudStreamOn =>
      'Providers from installed extensions appear on Home, in search and in the provider list.';

  @override
  String get cloudStreamOff =>
      'Off: no CloudStream extension is loaded, and their providers are hidden everywhere. Nothing is uninstalled.';

  @override
  String get cloudStreamCheckUpdates => 'Check Updates';

  @override
  String cloudStreamCheckUpdatesCount(int count) {
    return 'Check Updates ($count)';
  }

  @override
  String get cloudStreamChecking => 'Checking…';

  @override
  String get cloudStreamAddRepositoryTitle => 'Add CloudStream Repository';

  @override
  String get cloudStreamAddRepositoryMessage =>
      'Paste a repository URL (repo.json), a plugin list URL (plugins.json) or a cloudstreamrepo:// link, or enter a shortcode such as megarepo.';

  @override
  String get cloudStreamAdd => 'Add';

  @override
  String cloudStreamRepositoryAdded(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $name · $count extensions',
      one: 'Added $name · 1 extension',
    );
    return '$_temp0';
  }

  @override
  String cloudStreamCouldNotAdd(String error) {
    return 'Could not add repository: $error';
  }

  @override
  String get cloudStreamUpToDate => 'Everything is up to date';

  @override
  String cloudStreamUpdatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available',
      one: '1 update available',
    );
    return '$_temp0';
  }

  @override
  String cloudStreamCouldNotCheck(String names) {
    return 'Could not check $names';
  }

  @override
  String cloudStreamCouldNotCheckRepository(String name, String error) {
    return 'Could not check $name: $error';
  }

  @override
  String get cloudStreamRemove => 'Remove';

  @override
  String cloudStreamCouldNotRemove(String name, String error) {
    return 'Could not remove $name: $error';
  }

  @override
  String get cloudStreamNoRepositories => 'No repositories yet';

  @override
  String cloudStreamRepositorySummary(int count, int installed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extensions',
      one: '1 extension',
    );
    return '$_temp0 · $installed installed';
  }

  @override
  String get cloudStreamLastCheckFailed => 'last check failed';

  @override
  String get cloudStreamRefreshRepository => 'Refresh Repository';

  @override
  String cloudStreamProviders(String names) {
    return 'Providers: $names';
  }

  @override
  String cloudStreamCouldNotLoad(String error) {
    return 'Could not load: $error';
  }

  @override
  String get cloudStreamUpdate => 'Update';

  @override
  String get cloudStreamUninstall => 'Uninstall';

  @override
  String cloudStreamInstalled(String name) {
    return 'Installed $name';
  }

  @override
  String cloudStreamUpdated(String name) {
    return 'Updated $name';
  }

  @override
  String cloudStreamUninstalled(String name) {
    return 'Removed $name';
  }

  @override
  String cloudStreamInstalledNotLoading(String name, String error) {
    return '$name is installed, but it does not load: $error';
  }

  @override
  String cloudStreamFailed(String error) {
    return 'Failed: $error';
  }

  @override
  String get cloudStreamStatusDown => 'down';

  @override
  String get cloudStreamStatusSlow => 'slow';

  @override
  String get cloudStreamStatusBeta => 'beta';

  @override
  String get clearanceVerify => 'Verify';

  @override
  String checksCheckingAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checking $count sites automatically…',
      one: 'Checking 1 site automatically…',
    );
    return '$_temp0';
  }

  @override
  String checksNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sites need you',
      one: '1 site needs you',
    );
    return '$_temp0';
  }

  @override
  String checksCleared(int count) {
    return '$count cleared';
  }

  @override
  String checksChecking(int count) {
    return '$count checking';
  }

  @override
  String checksFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count couldn\'t be checked',
      one: '1 couldn\'t be checked',
    );
    return '$_temp0';
  }

  @override
  String checksOpening(String site) {
    return 'Opening $site\'s check…';
  }

  @override
  String get checksVerifyAll => 'Verify all';

  @override
  String get checksShow => 'Show the sites';

  @override
  String get checksHide => 'Hide the sites';

  @override
  String checkStateChecking(int seconds) {
    return 'Checking automatically… $seconds s';
  }

  @override
  String get checkStateNeedsYou => 'Needs a quick check from you';

  @override
  String checkStateOpening(int seconds) {
    return 'Opening the check… $seconds s';
  }

  @override
  String get checkStateCleared => 'Cleared';

  @override
  String get checkStateSearchingAgain => 'Cleared · searching again…';

  @override
  String get checkStateUnreachable => 'Couldn\'t reach the site';

  @override
  String get checkStateBlocked => 'Blocked by the site; try without a VPN';

  @override
  String checkStateSentElsewhere(String host) {
    return 'Sends the browser to $host; the extension may need updating';
  }

  @override
  String get checkStateStillNotCleared => 'Still not cleared';

  @override
  String get checkStateOutdated =>
      'Update Android System WebView to clear this site\'s check';

  @override
  String get checkStateTooOld =>
      'This device\'s browser is too old for this site\'s check';

  @override
  String get checkStateIneffective =>
      'The check passed, but this site still refuses SkyStream. Trying again in a few minutes.';

  @override
  String get checkStateKeepsAsking =>
      'This site keeps asking. Try later, or without a VPN.';

  @override
  String get checkUpdateWebView => 'Update';

  @override
  String get checkAskAgain => 'Ask again';

  @override
  String get checkQuietNote => 'Won\'t open by itself';

  @override
  String checkMovedFrom(String site) {
    return 'moved from $site';
  }

  @override
  String get checkCloudStreamExtension => 'A CloudStream extension';

  @override
  String checkLineChecking(String site, int seconds) {
    return 'Checking $site automatically… $seconds s';
  }

  @override
  String checkLineNeedsYou(String site) {
    return '$site needs a quick check';
  }

  @override
  String get extensionSheetCantShow =>
      'This part can\'t be shown in SkyStream yet.';

  @override
  String get extensionSheetClose => 'Close';

  @override
  String get extensionSheetForceClose => 'Force close';

  @override
  String get extensionSheetMore => 'More';

  @override
  String extensionSheetError(String error) {
    return 'The extension didn\'t take that: $error';
  }

  @override
  String get extensionCopied => 'Copied';

  @override
  String get extensionOpenLink => 'Open link';

  @override
  String get cloudStreamSettings => 'Settings';

  @override
  String get cloudStreamSettingsApplying => 'Applying settings…';

  @override
  String cloudStreamSettingsApplied(String name) {
    return '$name\'s settings applied';
  }

  @override
  String cloudStreamSettingsFailed(String name, String error) {
    return 'Couldn\'t open $name\'s settings: $error';
  }

  @override
  String cloudStreamSettingsApplyFailed(String name, String error) {
    return '$name\'s settings are saved, but it didn\'t reload: $error';
  }

  @override
  String get cloudStreamSupport => 'Support';

  @override
  String cloudStreamSupportFailed(String name, String error) {
    return 'Couldn\'t open $name\'s messages: $error';
  }

  @override
  String cloudStreamSettingsStopped(String name, String error) {
    return '$name\'s settings stopped: $error';
  }

  @override
  String get swipeAgainToBoost => 'Swipe up again to go past 100%';

  @override
  String get showStatusOngoing => 'U tijeku';

  @override
  String get showStatusCompleted => 'Završeno';

  @override
  String get comingSoon => 'Uskoro';

  @override
  String episodeAirsOn(String date) {
    return 'Emitira se $date';
  }

  @override
  String seasonNumberAndName(Object number, String name) {
    return 'Sezona $number: $name';
  }

  @override
  String castLine(String names) {
    return 'Glumačka postava: $names';
  }

  @override
  String get actorRoleMain => 'Glavna';

  @override
  String get actorRoleSupporting => 'Sporedna';

  @override
  String get actorRoleBackground => 'Epizodna';

  @override
  String get playerQuality => 'Kvaliteta';

  @override
  String get playerQualityAuto => 'Automatski';

  @override
  String playerQualityAutoPlaying(String height) {
    return 'Automatski · $height';
  }

  @override
  String get networkBufferAuto => 'Automatski (preporučeno)';

  @override
  String get networkBufferAutoHint =>
      'Veličina se određuje za svaki videozapis prema njegovoj brzini prijenosa i memoriji ovog uređaja.';

  @override
  String get devQoeLog => 'QoE zapisnik';

  @override
  String get devQoeLogSubtitle =>
      'Zapisuje vremena reprodukcije u zapisnik aplikacije';

  @override
  String get playerGoLive => 'Idi na uživo';

  @override
  String playerBehindLive(String time) {
    return '$time iza prijenosa uživo';
  }

  @override
  String get providerSelectorSearchHint => 'Search providers…';

  @override
  String providerSelectorNoMatch(String query) {
    return 'No provider matches \"$query\".';
  }

  @override
  String get categories => 'Categories';

  @override
  String categorySearchHint(String category) {
    return 'Search $category';
  }

  @override
  String get categorySort => 'Sort';

  @override
  String get categoryReset => 'Reset';

  @override
  String get categoryEmpty => 'Nothing here yet';

  @override
  String get categoryEmptyHint => 'Try other filters or another search.';

  @override
  String get categoryLoadFailed => 'Couldn\'t load this category';

  @override
  String get categoryLoadMoreFailed => 'Couldn\'t load more titles';

  @override
  String get sync => 'Sync';

  @override
  String get syncOffSubtitle =>
      'Off - Continue Watching and bookmarks stay on this device';

  @override
  String syncOnSubtitle(String time) {
    return 'On - last synced $time';
  }

  @override
  String get syncNotYet => 'not yet';

  @override
  String get syncIntro =>
      'Keep Continue Watching and bookmarks the same on all your devices. Devices with the same sync code share them.';

  @override
  String get syncStart => 'Start syncing';

  @override
  String get syncCodeHint => 'Sync code';

  @override
  String get syncJoin => 'Join';

  @override
  String get syncUnknownCode =>
      'That code wasn\'t found. Check it and try again.';

  @override
  String get syncPairBody =>
      'Easier on a TV: show a PIN here, then scan or enter it on a device that\'s already syncing.';

  @override
  String get syncShowPin => 'Show a PIN';

  @override
  String get syncPinExpired => 'The PIN expired. Show a new one.';

  @override
  String get syncCodeNote =>
      'Keep it to yourself: anyone with this code sees your Continue Watching and bookmarks.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncAddDevice => 'Add a device';

  @override
  String get syncAddDeviceBody => 'Enter the PIN the other device shows.';

  @override
  String get syncPinHint => 'PIN';

  @override
  String get syncAdd => 'Add';

  @override
  String get syncDeviceAdded => 'Device added. It syncs in a moment.';

  @override
  String get syncPinNotFound => 'That PIN wasn\'t found or has expired.';

  @override
  String get syncStop => 'Stop syncing on this device';

  @override
  String syncFailed(String error) {
    return 'Couldn\'t sync: $error';
  }

  @override
  String get syncDevicesTitle => 'Devices in this sync';

  @override
  String get syncDevicesNote =>
      'No device is the main one: any of them can add another device or stop syncing.';

  @override
  String get syncThisDevice => 'This device';

  @override
  String get syncForget => 'Remove from list';

  @override
  String get profilesTitle => 'Who\'s watching?';

  @override
  String get profileAdd => 'Add profile';

  @override
  String get profileManage => 'Manage profiles';

  @override
  String get profileDone => 'Done';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileNewTitle => 'New profile';

  @override
  String get profileName => 'Name';

  @override
  String get profileDefaultName => 'Me';

  @override
  String get profilePicture => 'Profile picture';

  @override
  String get profilePinLock => 'PIN lock';

  @override
  String get profilePinOffHint =>
      'Anyone on this device can open this profile.';

  @override
  String get profilePinOnHint =>
      'A 4-digit PIN is asked when switching to this profile and when the app opens on it.';

  @override
  String get profileSetPin => 'Set PIN';

  @override
  String get profileChangePin => 'Change PIN';

  @override
  String get profileRemovePin => 'Remove PIN';

  @override
  String profileEnterPin(String name) {
    return 'Enter the PIN for $name';
  }

  @override
  String get profileNewPin => 'Choose a 4-digit PIN';

  @override
  String get profileWrongPin => 'Wrong PIN. Try again.';

  @override
  String get profileSave => 'Save';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileDelete => 'Delete profile';

  @override
  String profileDeleteConfirm(String name) {
    return 'Delete $name? Their Continue Watching and bookmarks are removed from every synced device.';
  }

  @override
  String get profileSwitch => 'Switch profile';

  @override
  String profilesSettingsSubtitle(String name) {
    return '$name · switch, add or edit profiles';
  }

  @override
  String get profileUnlock => 'Unlock';

  @override
  String get trackerNotInBuild => 'Not available in this build';

  @override
  String get volumeLevelling => 'Volume levelling';

  @override
  String get volumeLevellingOn =>
      'On - quiet episodes are brought up, loud scenes kept in check';

  @override
  String get volumeLevellingOff => 'Off - each video plays at its own volume';

  @override
  String get cloudStreamRepoLinkTitle => 'Add this repository?';

  @override
  String get cloudStreamRepoLinkMessage =>
      'A link asked to add this CloudStream repository. Only add repositories you trust: their extensions run inside the app.';

  @override
  String cloudStreamRepoLinkAlreadyAdded(String name) {
    return '$name is already added';
  }

  @override
  String get profileAskAtLaunch => 'Ask who\'s watching at launch';

  @override
  String get profileAskAtLaunchOn =>
      'On - pick a profile each time the app starts';

  @override
  String get profileAskAtLaunchOff =>
      'Off - the app opens on the last profile used here';

  @override
  String get skyStreamDev => 'SkyStream Dev';

  @override
  String get skyStreamDevSubtitle => 'Modified by CS Asian · source on GitHub';

  @override
  String get originalDeveloper => 'Original developer';

  @override
  String get skyStreamDevLegalese =>
      'SkyStream Dev is a modified version of SkyStream, changed by CS Asian since November 2026 under the same licence. Its source code is at github.com/Latrixz/skystream-dev.';

  @override
  String get syncScan => 'Scan a QR code';

  @override
  String get syncScanBody =>
      'On a device that\'s already syncing, open Settings > Sync, then scan the QR code it shows.';

  @override
  String get syncScanPinBody =>
      'If the other device shows a PIN, scan its QR code or type the PIN.';

  @override
  String get syncScanHint =>
      'Point the camera at the QR code on the other device\'s Sync page.';

  @override
  String get syncScanWrong => 'That isn\'t a SkyStream sync code.';

  @override
  String get syncScanDenied =>
      'SkyStream needs the camera to scan. Allow it in the system settings, or type the code instead.';

  @override
  String get syncScanNoCamera =>
      'The camera isn\'t available. Type the code or the PIN instead.';

  @override
  String get syncScanOpenSettings => 'Open settings';

  @override
  String get syncScanSame => 'That\'s this sync. This device is already in it.';

  @override
  String get syncScanOther =>
      'This device is already in another sync. Stop syncing here first, then scan again.';

  @override
  String get syncScanPinFirst =>
      'That device isn\'t syncing yet. Start syncing here first, then scan its PIN again.';

  @override
  String get syncOr => 'or';

  @override
  String get syncFirstTitle => 'First device';

  @override
  String get syncFirstBody =>
      'Not syncing anywhere yet? Start here, then add your other devices.';

  @override
  String get syncAnotherTitle => 'Join your other devices';

  @override
  String get syncPinBody =>
      'On a device that\'s already syncing, open Settings > Sync and scan this, or enter the PIN under Add a device.';

  @override
  String get syncStatusTitle => 'This device';

  @override
  String get syncShowQrBody =>
      'On the other device, open Settings > Sync and scan this, or type the code.';

  @override
  String get downloadStreamOnly => 'Streaming only - can\'t be downloaded';

  @override
  String get downloadStreamOnlyBody =>
      'This source only streams: its video comes in many small pieces, not as a file to save. Try another source.';

  @override
  String get downloadNoAnswer =>
      'This source didn\'t offer a file to download, or isn\'t answering right now. Try another source.';

  @override
  String get downloadLive => 'This is a live broadcast, which can\'t be saved.';

  @override
  String get downloadProtected =>
      'This video is copy protected, so it can\'t be saved. Try another source.';

  @override
  String get party => 'Watch party';

  @override
  String get partySubtitle =>
      'Watch in step with others, each on their own device';

  @override
  String partyActive(String code) {
    return 'In a party: $code';
  }

  @override
  String get partyIntro =>
      'Watch in step with others. Each device plays from its own source; only play, pause and position are shared.';

  @override
  String get partyStart => 'Start a watch party';

  @override
  String get partyCode => 'Party code';

  @override
  String get partyCodeNote =>
      'Others scan this, or enter the code in Settings > Watch party.';

  @override
  String get partyConnecting => 'Connecting…';

  @override
  String get partyReconnecting => 'Reconnecting to the party…';

  @override
  String get partyEveryone => 'Everyone can control playback';

  @override
  String get partyHostOnly => 'The host controls playback.';

  @override
  String get partyLeave => 'Leave party';

  @override
  String get partyYou => 'you';

  @override
  String get partyHost => 'Host';

  @override
  String get partyLoading => 'Loading…';

  @override
  String partyWaiting(String names) {
    return 'Waiting for $names…';
  }

  @override
  String partyFinding(String title) {
    return 'Opening $title…';
  }

  @override
  String partyNotFound(String title, String source) {
    return '$title wasn\'t found on your sources. Install $source to watch along.';
  }

  @override
  String get partyUnknown => 'That code wasn\'t found. Check it and try again.';

  @override
  String get partyFull => 'That party is full.';

  @override
  String get partyOver => 'The party is over.';

  @override
  String get partyReplaced => 'This device joined the party elsewhere.';

  @override
  String get partyOffline =>
      'Couldn\'t reach the watch party server. Try again.';

  @override
  String get partyScanHint => 'Point the camera at the watch party\'s QR code.';

  @override
  String get partyScanWrong => 'That isn\'t a watch party code.';

  @override
  String get partyPressWatch =>
      'Share the code, then start when you are ready.';

  @override
  String get partyNotStarted => 'Waiting for the host to start.';

  @override
  String get partyAway => 'Away';

  @override
  String get partySlow => 'Slow connection - catching up';

  @override
  String get partyStillWatching => 'Still watching?';

  @override
  String get partyStillWatchingBody =>
      'Press any key or tap to keep the party going.';

  @override
  String get partyAsleep =>
      'The party is paused. Press any key or tap, then Play.';

  @override
  String partyRejoin(String code) {
    return 'You were in watch party $code. Rejoin it?';
  }

  @override
  String get partyRejoinYes => 'Rejoin';

  @override
  String get partyChat => 'Chat';

  @override
  String get partyChatHint => 'Say something';

  @override
  String get partySend => 'Send';

  @override
  String get partyMute => 'Hide their messages';

  @override
  String get partyUnmute => 'Show their messages';

  @override
  String get partyBullets => 'Messages over the video';

  @override
  String get partyBulletsBody => 'Only on this device';

  @override
  String get partyBulletsShow => 'Show over the video';

  @override
  String get partyBulletsSize => 'Text size';

  @override
  String get partyBulletsSpeed => 'Speed';

  @override
  String get partyBulletsOpacity => 'Visibility';

  @override
  String get partySmall => 'Small';

  @override
  String get partyMedium => 'Medium';

  @override
  String get partyLarge => 'Large';

  @override
  String get partySlowSpeed => 'Slow';

  @override
  String get partyFastSpeed => 'Fast';

  @override
  String get partyPhraseHaha => 'Haha';

  @override
  String get partyPhraseWow => 'Wow!';

  @override
  String get partyPhrasePause => 'Pause please';

  @override
  String get partyPhraseBrb => 'Brb';

  @override
  String get partyPhraseBack => 'I\'m back';

  @override
  String get partyPhraseGood => 'So good';

  @override
  String get partyPhraseNo => 'Nooo';

  @override
  String get partyPhraseLove => 'I love this';

  @override
  String get partyMatching => 'Finding the same video as the host...';

  @override
  String get partyOtherCutShort =>
      'Your video is a different version, so it may be ahead or behind. Adjust it in the party window.';

  @override
  String partyOtherCut(String mine, String theirs) {
    return 'Your video is a different version ($mine, the host\'s is $theirs), so the same time may not be the same picture. Move yours until they match:';
  }

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkForUpdatesSubtitle => 'Look for a newer SkyStream Dev';

  @override
  String get checkingForUpdates => 'Checking...';

  @override
  String get upToDate => 'You\'re up to date';

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Try again later.';

  @override
  String get partyChatEmpty => 'No messages yet. Say hi!';

  @override
  String partyWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count watching',
      one: '1 watching',
    );
    return '$_temp0';
  }

  @override
  String get partyJoining => 'Joining the watch party';

  @override
  String get partyStarting => 'Starting the watch party';

  @override
  String partyWith(String names) {
    return 'with $names';
  }

  @override
  String partyWithMore(String names, int more) {
    return 'with $names and $more more';
  }

  @override
  String get partyJustYou => 'Just you so far';

  @override
  String get partyCopy => 'Copy the code';

  @override
  String get partyStartWatching => 'Start watching';

  @override
  String get partyWatchNow => 'Watch';

  @override
  String get partyYoursToStart => 'Open a title and press Play to start';

  @override
  String get settingsProfileDevices => 'Profile & devices';

  @override
  String get settingsProfileSubtitle => 'Switch, add or edit profiles';

  @override
  String get settingsWatching => 'Watching';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsNetworkStorage => 'Network & storage';

  @override
  String get settingsAccounts => 'Accounts & services';

  @override
  String get settingsAccountsSubtitle =>
      'Trackers, subtitle services, TMDB and skip times';

  @override
  String get settingsPlayerSubtitle =>
      'Default player, gestures, decoding and quality';

  @override
  String get settingsDownloadsSubtitle =>
      'Where they are saved and how many at once';

  @override
  String get settingsNetworkSubtitle => 'Secure DNS and GitHub proxy';

  @override
  String get settingsAdvanced => 'Reset & developer';

  @override
  String get settingsAdvancedSubtitle =>
      'Reset data, factory reset and developer options';

  @override
  String get settingsReset => 'Reset';

  @override
  String get settingsTrackers => 'Trackers';

  @override
  String get settingsMetadata => 'Metadata & skip times';

  @override
  String get partyCannot =>
      'This can\'t be watched together: live streams, torrents, Stremio titles and files on this device can\'t be shared.';

  @override
  String get partyNotWatching => 'Not watching right now';

  @override
  String partyHostLeft(String name) {
    return '$name left the video. Anyone can control it until they are back.';
  }

  @override
  String playerSourceNotInstalled(String name) {
    return '$name isn\'t installed on this device. Add it in Settings › Extensions.';
  }
}
