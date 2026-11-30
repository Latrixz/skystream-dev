// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'SkyStream';

  @override
  String get languageName => 'اردو';

  @override
  String get addonHealthChecking => 'Checking add-on…';

  @override
  String addonHealthWorking(int ms) {
    return 'Working · $ms ms';
  }

  @override
  String get addonHealthUnavailable => 'Unavailable';

  @override
  String get home => 'ہوم';

  @override
  String get search => 'تلاش';

  @override
  String get explore => 'دریافت کریں';

  @override
  String get exploreAnime => 'اینیمے دریافت کریں';

  @override
  String get exploreMovies => 'فلمیں دریافت کریں';

  @override
  String get library => 'لائبریری';

  @override
  String get settings => 'ترتیبات';

  @override
  String get extensions => 'ایکٹینشنز';

  @override
  String get updateAvailable => 'اپ ڈیٹ دستیاب ہے';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get factoryReset => 'فیکٹری ری سیٹ';

  @override
  String get startupError => 'اسٹارٹ اپ کی خرابی';

  @override
  String get general => 'عمومی';

  @override
  String get appTheme => 'ایپ تھیم';

  @override
  String get recordWatchHistory => 'دیکھنے کی تاریخ ریکارڈ کریں';

  @override
  String get fullScreenMode => 'فل اسکرین';

  @override
  String get fullScreenModeSubtitle => 'ٹی وی لے آؤٹ پر بدل جاتا ہے';

  @override
  String get defaultHomeScreen => 'ڈیفالٹ ہوم اسکرین';

  @override
  String get titlePosition => 'عنوان کی جگہ';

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
  String get titlePositionBelowPoster => 'پوسٹر کے نیچے';

  @override
  String get titlePositionInsidePoster => 'پوسٹر کے اندر';

  @override
  String get player => 'پلیئر';

  @override
  String get defaultPlayer => 'ڈیفالٹ پلیئر';

  @override
  String get leftGesture => 'بایاں اشارہ';

  @override
  String get rightGesture => 'دایاں اشارہ';

  @override
  String get doubleTapToSeek => 'تلاش کرنے کے لئے دو بار تھپتھپائیں';

  @override
  String get swipeToSeek => 'تلاش کرنے کے لئے سوائپ کریں';

  @override
  String get seekDuration => 'تلاش کا دورانیہ';

  @override
  String get defaultResizeMode => 'ڈیفالٹ ری سائز موڈ';

  @override
  String get hardwareDecoding => 'ہارڈ ویئر ڈی کوڈنگ';

  @override
  String get network => 'نیٹ ورک';

  @override
  String get dnsOverHttps => 'DNS over HTTPS';

  @override
  String get dohProvider => 'DoH فراہم کنندہ';

  @override
  String get githubProxy => 'GitHub پراکسی';

  @override
  String get githubProxySubtitle =>
      'آئی ایس پی کی پابندیوں سے بچنے کے لیے ایکسٹینشن ڈاؤن لوڈز jsDelivr کے ذریعے بھیجیں۔';

  @override
  String get manageExtensions => 'ایکٹینشنز کا انتظام کریں';

  @override
  String get appData => 'ایپ ڈیٹا';

  @override
  String get resetDataKeepExtensions => 'ڈیٹا ری سیٹ کریں (ایکٹینشنز رکھیں)';

  @override
  String get developer => 'ڈویلپر';

  @override
  String get developerOptions => 'ڈیولپر کے اختیارات';

  @override
  String get about => 'ایپ کے بارے میں';

  @override
  String get version => 'ورژن';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get openSourceLicencesSubtitle =>
      'SkyStream is free software under the GNU GPL v3';

  @override
  String get appLegalese =>
      'Copyright © 2025–2026 SkyStream contributors.\nSkyStream is free software: you can redistribute it and modify it under the terms of the GNU General Public License, version 3. It comes with ABSOLUTELY NO WARRANTY. Its source code is at github.com/akashdh11/skystream.';

  @override
  String get enabled => 'فعال';

  @override
  String get disabled => 'غیر فعال';

  @override
  String get discord => 'Discord';

  @override
  String get discordSubtitle => 'ہمارے سرور میں شامل ہوں';

  @override
  String get telegram => 'Telegram';

  @override
  String get telegramSubtitle => 'ہمارے چینل میں شامل ہوں';

  @override
  String developedBy(String name) {
    return '$name نے تیار کیا';
  }

  @override
  String get system => 'سسٹم';

  @override
  String get dark => 'ڈارک';

  @override
  String get light => 'لائٹ';

  @override
  String get pink => 'Pink';

  @override
  String get later => 'بعد میں';

  @override
  String get updateNow => 'ابھی اپ ڈیٹ کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get close => 'بند کریں';

  @override
  String get delete => 'ختم کریں';

  @override
  String get viewDetails => 'تفصیلات دیکھیں';

  @override
  String get clearAll => 'سب صاف کریں';

  @override
  String get clearAllHistory => 'تمام تاریخ صاف کریں';

  @override
  String get all => 'سب';

  @override
  String get none => 'کوئی نہیں';

  @override
  String get confirmDownload => 'ڈاؤن لوڈ کی تصدیق کریں';

  @override
  String get downloadNow => 'ابھی ڈاؤن لوڈ کریں';

  @override
  String get selectSource => 'ذریعہ منتخب کریں';

  @override
  String get downloadUnavailable => 'ڈاؤن لوڈ دستیاب نہیں ہے';

  @override
  String get selectAnotherSource => 'دوسرا ذریعہ منتخب کریں';

  @override
  String get watchHistoryCleared => 'دیکھنے کی تاریخ صاف کر دی گئی';

  @override
  String get downloadingUpdate => 'اپ ڈیٹ ڈاؤن لوڈ ہو رہا ہے...';

  @override
  String errorPrefix(String message) {
    return 'خرابی: $message';
  }

  @override
  String updateAvailableTag(String tag) {
    return 'اپ ڈیٹ دستیاب ہے: $tag';
  }

  @override
  String get selectProviderToStart =>
      'دیکھنا شروع کرنے کے لئے ایک فراہم کنندہ منتخب کریں';

  @override
  String get tapExtensionIcon => 'کونے میں ایکٹینشن آئیکن پر تھپتھپائیں';

  @override
  String get continueWatching => 'دیکھنا جاری رکھیں';

  @override
  String get noInternetConnection => 'انٹرنیٹ کنکشن نہیں ہے';

  @override
  String get siteNotReachable => 'سائٹ تک رسائی ممکن نہیں ہے';

  @override
  String get checkConnectionOrDownloads =>
      'اپنے کنکشن کی جانچ کریں یا اپنا ڈاؤن لوڈ کردہ مواد دیکھیں۔';

  @override
  String get tryVpnOrConnection =>
      'براہ کرم VPN کے ساتھ سائٹ تک رسائی کی کوشش کریں یا اپنا انٹرنیٹ کنکشن چیک کریں۔';

  @override
  String errorDetails(String error) {
    return 'خرابی کی تفصیلات: $error';
  }

  @override
  String get goToDownloads => 'ڈاؤن لوڈز پر جائیں';

  @override
  String get selectProvider => 'فراہم کنندہ منتخب کریں';

  @override
  String get searchHint => 'فلمیں، سیریز تلاش کریں...';

  @override
  String get searchFavoriteContent => 'اپنا پسندیدہ مواد تلاش کریں';

  @override
  String get pressSearchOrEnter =>
      'شروع کرنے کے لئے تلاش کی کلید یا انٹر دبائیں';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String removeFromSearchHistory(String query) {
    return 'Remove $query from search history';
  }

  @override
  String get noResultsFound => 'کوئی نتیجہ نہیں ملا۔';

  @override
  String get couldNotLoadTrending => 'ٹرینڈنگ آئٹمز لوڈ نہیں ہوسکے';

  @override
  String get popularMovies => 'مشہور فلمیں';

  @override
  String get popularTVShows => 'مشہور ٹی وی شوز';

  @override
  String get newMovies => 'نئی فلمیں';

  @override
  String get newTVShows => 'نئے ٹی وی شوز';

  @override
  String get featuredMovies => 'نمایاں فلمیں';

  @override
  String get featuredTVShows => 'نمایاں ٹی وی شوز';

  @override
  String get lastVideosTVShows => 'آخری ویڈیوز ٹی وی شوز';

  @override
  String get downloads => 'ڈاؤن لوڈز';

  @override
  String get bookmarks => 'بک مارکس';

  @override
  String get noDownloadsYet => 'ابھی تک کوئی ڈاؤن لوڈ نہیں ہے';

  @override
  String episodesCount(int count, int done) {
    return '$count قسطیں • $done مکمل';
  }

  @override
  String get deleteAllEpisodes => 'تمام قسطیں ختم کریں';

  @override
  String confirmDeleteAllEpisodes(int count, String title) {
    return 'کیا آپ واقعی \"$title\" کی تمام $count قسطیں اور ان کی فائلیں ختم کرنا چاہتے ہیں؟';
  }

  @override
  String get deleteAll => 'سب ختم کریں';

  @override
  String get completed => 'مکمل ہو گیا';

  @override
  String get statusQueued => 'قطار میں ہے...';

  @override
  String get statusDownloading => 'ڈاؤن لوڈ ہو رہا ہے...';

  @override
  String get statusFinished => 'ختم ہو گیا';

  @override
  String get statusFailed => 'ناکام رہا';

  @override
  String get statusCanceled => 'منسوخ کر دیا گیا';

  @override
  String get statusPaused => 'روک دیا گیا';

  @override
  String get statusWaiting => 'انتظار ہو رہا ہے...';

  @override
  String get fileNotFoundRemoving =>
      'ڈسک پر فائل نہیں ملی۔ ریکارڈ ہٹایا جا رہا ہے۔';

  @override
  String get fileNotFound => 'فائل نہیں ملی';

  @override
  String get deleteDownload => 'ڈاؤن لوڈ ختم کریں';

  @override
  String get confirmDeleteDownload =>
      'کیا آپ واقعی اس ڈاؤن لوڈ اور اس کی فائل کو ختم کرنا چاہتے ہیں؟';

  @override
  String get libraryEmpty => 'آپ کی لائبریری خالی ہے';

  @override
  String get language => 'زبان';

  @override
  String get english => 'انگریزی';

  @override
  String get hindi => 'ہندی';

  @override
  String get kannada => 'کنڑ';

  @override
  String get unknown => 'نامعلوم';

  @override
  String get recommended => 'تجویز کردہ';

  @override
  String get on => 'آن';

  @override
  String get off => 'آف';

  @override
  String get installRemoveProviders => 'فراہم کنندگان کو انسٹال یا ہٹائیں';

  @override
  String get resetDataSubtitle => 'ترتیبات اور ڈیٹا بیس صاف کریں، پلگ ان رکھیں';

  @override
  String get factoryResetSubtitle =>
      'تمام ڈیٹا، ترتیبات، اور ایکٹینشنز ختم کریں';

  @override
  String get developerOptionsSubtitle => 'ڈی بگ ٹولز اور لوکل پلے';

  @override
  String get loading => 'لوڈ ہو رہا ہے...';

  @override
  String get sec => 'سیکنڈ';

  @override
  String get min => 'منٹ';

  @override
  String playerRewindSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سیکنڈ پیچھے جائیں',
      one: '1 سیکنڈ پیچھے جائیں',
    );
    return '$_temp0';
  }

  @override
  String playerForwardSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سیکنڈ آگے جائیں',
      one: '1 سیکنڈ آگے جائیں',
    );
    return '$_temp0';
  }

  @override
  String get internalPlayer => 'اندرونی (VLC)';

  @override
  String get builtInPlayer => 'بلٹ ان پلیئر';

  @override
  String get customNotSet => 'کسٹم (سیٹ نہیں ہے)';

  @override
  String selectGesture(String side) {
    return '$side اشارہ منتخب کریں';
  }

  @override
  String get left => 'بایاں';

  @override
  String get right => 'دایاں';

  @override
  String get selectSeekDuration => 'تلاش کا دورانیہ منتخب کریں';

  @override
  String get subtitleSettings => 'سب ٹائٹل ترتیبات';

  @override
  String size(int size) {
    return 'سائز: $size';
  }

  @override
  String get background => 'پس منظر';

  @override
  String get customDohUrlLabel => 'کسٹم DoH URL';

  @override
  String get enterCustomDohUrl => 'اپنا DoH URL درج کریں';

  @override
  String get chooseTheme => 'تھیم منتخب کریں';

  @override
  String get resetDataDialogTitle => 'ڈیٹا ری سیٹ کریں؟';

  @override
  String get resetDataDialogContent =>
      'اس سے ترتیبات، فیورٹ، اور تاریخ صاف ہو جائے گی۔ آپ کی انسٹال کردہ ایکٹینشنز ختم نہیں ہوں گی۔';

  @override
  String get factoryResetDialogTitle => 'فیکٹری ری سیٹ؟';

  @override
  String get factoryResetDialogContent =>
      'اس سے سب کچھ ختم ہو جائے گا: فیورٹ، تاریخ، ترتیبات، اور تمام ایکٹینشنز۔ اسے واپس نہیں لایا جا سکتا۔';

  @override
  String get selectLanguage => 'زبان منتخب کریں';

  @override
  String get synopsis => 'خلاصہ';

  @override
  String get noDescription => 'کوئی تفصیل دستیاب نہیں ہے۔';

  @override
  String get videoAlreadyDownloadedPrompt =>
      'یہ ویڈیو پہلے ہی ڈاؤن لوڈ ہو چکی ہے۔ آپ کیا کرنا چاہیں گے؟';

  @override
  String get playNow => 'ابھی چلائیں';

  @override
  String get caughtUp => 'Caught up';

  @override
  String get newEpisode => 'New episode';

  @override
  String get noNewEpisodeYet => 'No new episode yet';

  @override
  String get playerLookingForBackups => 'Looking for backup links…';

  @override
  String get upNext => 'اگلا';

  @override
  String get deleteDownloadPrompt => 'ڈاؤن لوڈ ختم کریں؟';

  @override
  String get deleteDownloadConfirmation =>
      'کیا آپ واقعی اس فائل کو ختم کرنا چاہتے ہیں؟ اسے واپس نہیں لایا جا سکتا۔';

  @override
  String get no => 'نہیں';

  @override
  String get yesDelete => 'جی ہاں، ختم کریں';

  @override
  String get downloadPaused => 'ڈاؤن لوڈ روک دیا گیا';

  @override
  String get downloading => 'ڈاؤن لوڈ ہو رہا ہے';

  @override
  String get speed => 'رفتار';

  @override
  String get remaining => 'باقی';

  @override
  String get resume => 'دوبارہ شروع کریں';

  @override
  String get pause => 'روکیں';

  @override
  String get torrentContent => 'ٹورینٹ مواد';

  @override
  String get audioTracks => 'آڈیو ٹریکس';

  @override
  String get noAudioTracks => 'کوئی آڈیو ٹریک نہیں ملا';

  @override
  String get subtitles => 'سب ٹائٹلز';

  @override
  String get options => 'اختیارات';

  @override
  String get noSubtitlesFound => 'کوئی سب ٹائٹل ٹریک نہیں ملا';

  @override
  String get playbackSpeed => 'پلے بیک کی رفتار';

  @override
  String get subtitleOptions => 'سب ٹائٹل کے اختیارات';

  @override
  String get hlsSubtitleWarning =>
      'اس پلیٹ فارم پر ایکٹو HLS پلیئر پر بیرونی سب ٹائٹل فائلیں سپورٹ نہیں کی جاتی ہیں۔';

  @override
  String get loadFromDevice => 'ڈیوائس سے لوڈ کریں';

  @override
  String get syncDelay => 'سنک / تاخیر';

  @override
  String get styleSettings => 'اسٹائل ترتیبات';

  @override
  String get searchOnline => 'آن لائن تلاش کریں (سب ٹائٹل تلاش)';

  @override
  String get subtitleSync => 'سب ٹائٹل سنک';

  @override
  String get subtitleDelayWarning =>
      'سب ٹائٹل کی تاخیر موجودہ پلے بیک انجن کے ذریعے سپورٹ نہیں کی جاتی ہے۔';

  @override
  String get resetDelay => 'تاخیر ری سیٹ کریں';

  @override
  String get subtitleStyles => 'سب ٹائٹل اسٹائلز';

  @override
  String get resetToDefault => 'ڈیفالٹ پر ری سیٹ کریں';

  @override
  String get fontSize => 'فونٹ سائز';

  @override
  String get verticalPosition => 'عمودی پوزیشن';

  @override
  String get textColor => 'ٹیکسٹ کا رنگ';

  @override
  String get backgroundColor => 'پس منظر کا رنگ';

  @override
  String get backgroundOpacity => 'پس منظر کی دھندلاہٹ';

  @override
  String get subtitleSearch => 'سب ٹائٹل تلاش';

  @override
  String get searchSubtitleNameHint => 'سب ٹائٹل کا نام تلاش کریں...';

  @override
  String get enterSearchSubtitlePrompt =>
      'سب ٹائٹلز تلاش کرنے کے لئے نام درج کریں یا تلاش کریں۔';

  @override
  String get noSubtitleResults => 'کوئی نتیجہ نہیں ملا۔ دوسری کوئری آزمائیں۔';

  @override
  String get downloadingApplyingSubtitle =>
      'سب ٹائٹل ڈاؤن لوڈ اور اپلائی کیا جا رہا ہے...';

  @override
  String get failedToDownloadSubtitle =>
      'سب ٹائٹل ڈاؤن لوڈ کرنے میں ناکام رہا۔';

  @override
  String get failedToLoadSubtitles =>
      'سب ٹائٹلز لوڈ کرنے میں ناکام رہا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get noReposFound => 'کوئی ریپوزٹریز یا پلگ ان نہیں ملے';

  @override
  String get downloadAllProviders => 'سب ڈاؤن لوڈ کریں';

  @override
  String get removeRepository => 'ریپوزٹری ہٹائیں';

  @override
  String get addRepo => 'ریپو شامل کریں';

  @override
  String get extensionsNotInRepos => 'ریپوزٹریز میں نہیں ایکٹینشنز';

  @override
  String get noLongerInRepo => 'اب کسی بھی ریپوزٹری میں درج نہیں ہے';

  @override
  String get addRepoToBrowse =>
      'پلگ انز براؤز کرنے اور اپ ڈیٹ کرنے کے لئے ایک ریپوزٹری شامل کریں';

  @override
  String get debugExtensions => 'ڈی بگ ایکٹینشنز';

  @override
  String removeRepoConfirm(String repoName) {
    return '$repoName ہٹائیں؟';
  }

  @override
  String get removeRepoWarning =>
      'اس سے ریپوزٹری ہٹ جائے گی اور اس کے تمام پلگ انز ان انسٹال ہو جائیں گے۔';

  @override
  String get addRepository => 'ریپوزٹری شامل کریں';

  @override
  String get repoUrlOrShortcode => 'ریپوزٹری URL یا شارٹ کوڈ';

  @override
  String get assetPlugin => 'ایسٹ پلگ ان';

  @override
  String get installed => 'انسٹال شدہ';

  @override
  String get repositories => 'ریپوزٹریز';

  @override
  String get noExtensionsInstalled => 'کوئی ایکسٹینشن انسٹال نہیں';

  @override
  String get browseRepositoriesToInstall =>
      'ایکسٹینشنز تلاش کرنے اور انسٹال کرنے کے لیے ریپوزٹریز ٹیب دیکھیں۔';

  @override
  String get browseRepositories => 'ریپوزٹریز دیکھیں';

  @override
  String get addRepoDescription =>
      'ایکسٹینشن پلگ اِن تلاش کرنے اور انسٹال کرنے کے لیے ریپوزٹری URL یا شارٹ کوڈ شامل کریں۔';

  @override
  String updateTo(String version) {
    return '$version پر اپ ڈیٹ کریں';
  }

  @override
  String get install => 'انسٹال کریں';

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
  String get error => 'خرابی';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String pluginSettings(String pluginName) {
    return '$pluginName ترتیبات';
  }

  @override
  String get movies => 'فلمیں';

  @override
  String get series => 'سیریز';

  @override
  String get anime => 'اینیمی';

  @override
  String get liveStreams => 'لائیو اسٹریمز';

  @override
  String get debug => 'ڈی بگ';

  @override
  String extensionsUpdated(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ایکٹینشنز اپ ڈیٹ ہوگئیں',
      one: '1 ایکٹینشن اپ ڈیٹ ہو گئی',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewRepositories(int count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$source میں $count نئی ریپوزٹریز',
      one: '$source میں 1 نئی ریپوزٹری',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewPlugins(int count, String repository) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$repository میں $count نئے پلگ ان',
      one: '$repository میں 1 نیا پلگ ان',
    );
    return '$_temp0';
  }

  @override
  String get invalidNavigation => 'غلط نیویگیشن۔ براہ کرم پیچھے جائیں۔';

  @override
  String get startOver => 'دوبارہ شروع کریں';

  @override
  String get goBack => 'پیچھے جائیں';

  @override
  String get restartApp => 'ایپ دوبارہ شروع کریں';

  @override
  String get resolving => 'حل کیا جا رہا ہے...';

  @override
  String get downloaded => 'ڈاؤن لوڈ ہو گیا';

  @override
  String get download => 'ڈاؤن لوڈ';

  @override
  String get debugOnlyFeature => 'یہ فیچر صرف ڈی بگ بلڈز میں دستیاب ہے';

  @override
  String get streamUrl => 'اسٹریم URL';

  @override
  String get play => 'چلائیں';

  @override
  String get verifyingSourceSize => 'ذریعہ اور سائز کی تصدیق کی جا رہی ہے...';

  @override
  String get fileSaveLocationNotification =>
      'فائل آپ کے ڈاؤن لوڈز فولڈر میں محفوظ ہو جائے گی۔';

  @override
  String get resumingPlayback => 'پلے بیک دوبارہ شروع ہو رہا ہے';

  @override
  String pausedAt(String time) {
    return '$time پر روکا گیا';
  }

  @override
  String resumesAutomatically(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سیکنڈ میں خود بخود دوبارہ شروع ہو جائے گا',
      one: '1 سیکنڈ میں خود بخود دوبارہ شروع ہو جائے گا',
    );
    return '$_temp0';
  }

  @override
  String get resumeNow => 'ابھی دوبارہ شروع کریں';

  @override
  String get playbackError => 'پلے بیک کی خرابی';

  @override
  String get confirmClearHistory =>
      'کیا آپ واقعی اپنی دیکھنے کی تاریخ سے تمام آئٹمز ہٹانا چاہتے ہیں؟';

  @override
  String seasonWithNumber(Object number) {
    return 'سیزن $number';
  }

  @override
  String get starting => 'شروع ہو رہا ہے...';

  @override
  String percentWatched(int percent) {
    return '$percent% دیکھا گیا';
  }

  @override
  String get sub => 'سب';

  @override
  String get dub => 'ڈب';

  @override
  String playEpisode(String label, Object season, Object episode) {
    return '$label S$season E$episode';
  }

  @override
  String playEpisodeOnly(String label, int episode) {
    return '$label E$episode';
  }

  @override
  String get debugTools => 'ڈی بگ ٹولز';

  @override
  String get playLocalVideo => 'مقامی ویڈیو فائل چلائیں';

  @override
  String get playLocalVideoSubtitle => 'ڈیوائس سے کوئی بھی ویڈیو چلائیں';

  @override
  String get streamUrlSubtitle => 'نیٹ ورک URL سے چلائیں';

  @override
  String get streamTorrent => 'ٹورینٹ اسٹریم کریں';

  @override
  String get streamTorrentSubtitle =>
      'چلانے کے لئے مقامی ٹورینٹ فائل منتخب کریں';

  @override
  String get loadPluginFromAssets => 'ایسٹس سے پلگ ان لوڈ کریں';

  @override
  String get enterVideoUrlHint => 'ویڈیو URL درج کریں (http, magnet وغیرہ)';

  @override
  String get networkStream => 'نیٹ ورک اسٹریم';

  @override
  String removedFromHistory(String title) {
    return 'تاریخ سے $title ہٹا دیا گیا';
  }

  @override
  String get custom => 'کسٹم';

  @override
  String get refreshingLiveStream => 'لائیو اسٹریم کو تازہ کیا جا رہا ہے...';

  @override
  String get removeFromHistory => 'تاریخ سے ہٹائیں';

  @override
  String get live => 'لائیو';

  @override
  String get volume => 'والیم';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get brightness => 'رائٹنس';

  @override
  String get fit => 'فٹ';

  @override
  String get zoom => 'زوم';

  @override
  String get stretch => 'اسٹریچ';

  @override
  String titleWithParam(String title) {
    return 'عنوان: $title';
  }

  @override
  String sourceWithParam(String source) {
    return 'ذریعہ: $source';
  }

  @override
  String sizeWithParam(String size) {
    return 'سائز: $size';
  }

  @override
  String usingInternalPlayerError(String error) {
    return 'خرابی: $error۔ اندرونی پلیئر استعمال کیا جا رہا ہے۔';
  }

  @override
  String externalPlayerCannotSendHeaders(String playerName, String headers) {
    return '$playerName cannot send $headers. Using internal player.';
  }

  @override
  String playerNotDetected(String playerName) {
    return '$playerName کا پتہ نہیں چلا۔ اندرونی پلیئر شروع ہو رہا ہے۔';
  }

  @override
  String seasonWithEpisodes(Object number, int count) {
    return 'سیزن $number ($count قسطیں)';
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
    return '$playerName کے لئے ذریعہ منتخب کریں';
  }

  @override
  String get noPluginsInstalled => 'کوئی پلگ ان انسٹال نہیں ہے';

  @override
  String get noPluginsMessage =>
      'مواد کو براؤز اور اسٹریم کرنے کے لیے ایکسٹینشنز انسٹال کریں۔';

  @override
  String get goToExtensions => 'ایکسٹینشنز پر جائیں';

  @override
  String get availableSources => 'دستیاب ذرائع';

  @override
  String get seasons => 'سیزن';

  @override
  String get episodes => 'قسطیں';

  @override
  String get selectSourceToPlay =>
      'برائے مہربانی چلانے کے لئے اوپر \'دستیاب ذرائع\' سے ایک ذریعہ منتخب کریں۔';

  @override
  String episodeCountOnly(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قسطیں',
      one: '1 قسط',
    );
    return '$_temp0';
  }

  @override
  String get noEpisodesFound => 'کوئی قسط نہیں ملی';

  @override
  String get local => 'مقامی';

  @override
  String get remote => 'ریموٹ';

  @override
  String get torrent => 'ٹورینٹ';

  @override
  String get unlock => 'انلاک';

  @override
  String get lock => 'لاک';

  @override
  String get sources => 'ذرائع';

  @override
  String get tracks => 'ٹریکس';

  @override
  String get content => 'مواد';

  @override
  String get stats => 'اعداد و شمار';

  @override
  String get resize => 'ری سائز';

  @override
  String get next => 'اگلا';

  @override
  String get previous => 'Previous';

  @override
  String get pip => 'PiP';

  @override
  String get rotate => 'روٹیٹ';

  @override
  String get windowed => 'ونڈوڈ';

  @override
  String get fullscreen => 'فل اسکرین';

  @override
  String get movieDetails => 'فلم کی تفصیلات';

  @override
  String get showDetails => 'تفصیلات دکھائیں';

  @override
  String get tagline => 'ٹیگ لائن';

  @override
  String get status => 'اسٹیٹس';

  @override
  String get releaseDate => 'تاریخ اجرا';

  @override
  String get firstAirDate => 'پہلی نشریات کی تاریخ';

  @override
  String get originalLanguage => 'اصل زبان';

  @override
  String get originCountry => 'اصل ملک';

  @override
  String get budgetLabel => 'بجٹ';

  @override
  String get revenueLabel => 'آمدنی';

  @override
  String get paused => 'روکا ہوا ہے';

  @override
  String get watched => 'دیکھا گیا';

  @override
  String get watching => 'دیکھ رہے ہیں';

  @override
  String get lastWatched => 'آخری بار دیکھا گیا';

  @override
  String get movie => 'فلم';

  @override
  String get tvShow => 'ٹی وی شو';

  @override
  String get failedToLoadContent => 'مواد لوڈ کرنے میں ناکام رہا';

  @override
  String get director => 'ڈائریکٹر';

  @override
  String get creator => 'تخلیق کار';

  @override
  String get showMore => 'مزید دکھائیں';

  @override
  String get showLess => 'کم دکھائیں';

  @override
  String get viewAll => 'سب دیکھیں';

  @override
  String seasonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سیزن',
      one: '1 سیزن',
    );
    return '$_temp0';
  }

  @override
  String get noInternetError => 'انٹرنیٹ کنکشن نہیں ہے';

  @override
  String get timeoutError =>
      'درخواست کا وقت ختم ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get serverError => 'سرور کی خرابی۔ براہ کرم بعد میں دوبارہ کوشش کریں۔';

  @override
  String get contentNotFoundError => 'مواد نہیں ملا۔';

  @override
  String get accessDeniedError =>
      'رسائی سے انکار کردیا گیا۔ اپنے اسناد چیک کریں۔';

  @override
  String get serviceUnavailableError =>
      'سرور دستیاب نہیں ہے۔ دوبارہ کوشش کریں۔';

  @override
  String get generalError => 'کچھ غلط ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get skip => 'اسکپ';

  @override
  String get skipIntro => 'ابتدائیہ چھوڑیں';

  @override
  String get skipOutro => 'اختتامیہ چھوڑیں';

  @override
  String get skipRecap => 'خلاصہ چھوڑیں';

  @override
  String get goLive => 'لائیو جائیں';

  @override
  String get dismiss => 'خارج کریں';

  @override
  String get nextUp => 'اگلا';

  @override
  String sourceAttempt(int index, int total) {
    return '$total میں سے ذریعہ $index';
  }

  @override
  String get trying => 'کوشش جاری ہے';

  @override
  String get failed => 'ناکام رہا';

  @override
  String get selected => 'منتخب شدہ';

  @override
  String get playing => 'چل رہا ہے';

  @override
  String get pending => 'زیر التواء';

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
  String get mobileQualityPreference => 'موبائل ڈیٹا معیار کی ترجیح';

  @override
  String get anyNoPreference => 'کوئی بھی (کوئی ترجیح نہیں)';

  @override
  String get subtitleAccounts => 'سب ٹائٹل اکاؤنٹس';

  @override
  String get accounts => 'اکاؤنٹس';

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
  String get testConnection => 'کنکشن ٹیسٹ کریں';

  @override
  String get connectedSuccessfully => 'کامیابی سے منسلک ہو گیا';

  @override
  String get connectionFailed => 'کنکشن ناکام رہا';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register here';

  @override
  String get apiKey => 'API کلید';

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
      'کوالٹی کی ضمانت نہیں ہے۔ ذرائع اسی ترجیح کے مطابق ترتیب دیے جاتے ہیں، اور کئی کوالٹیز والی اسٹریم اسی کوالٹی میں یا اس سے نیچے قریب ترین کوالٹی میں چلتی ہے۔ پلے بیک اس پر منحصر ہے کہ فراہم کنندہ اصل میں کیا پیش کرتا ہے۔';

  @override
  String get keepSourcesOriginalOrder => 'Keep sources in original order';

  @override
  String get openLink => 'Open link';

  @override
  String get diagnostics => 'تشخیص';

  @override
  String get viewLogs => 'لاگز دیکھیں';

  @override
  String get viewLogsSubtitle => 'ایپلیکیشن کی سرگرمی اور غلطیاں دیکھیں';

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
  String get showRotate => 'روٹیٹ بٹن';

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
  String get sourcesSearching => 'اسکریپرز میں تلاش جاری ہے…';

  @override
  String get sourcesEmptyFiltered => 'موجودہ فلٹرز سے کوئی لنک میل نہیں کھاتا۔';

  @override
  String get sourcesEmptyNoTmdbId =>
      'اس عنوان کی TMDB ID نہیں ہے۔ \'Search manually\' سے درج کریں۔';

  @override
  String get sourcesEmptyNoScrapers =>
      'کوئی اسکریپر فعال نہیں۔ \'Nuvio Plugins\' میں ایک شامل کریں۔';

  @override
  String get sourcesEmptyAllFailed =>
      'تمام اسکریپرز ناکام ہو گئے۔ اپنا کنکشن دیکھیں یا اسکریپرز اپ ڈیٹ کریں۔';

  @override
  String sourcesEmptySomeFailed(int failed, int total) {
    return 'کوئی لنک نہیں ملا۔ $total میں سے $failed اسکریپرز ناکام۔';
  }

  @override
  String get sourcesEmptyNothingFound =>
      'آپ کے کسی اسکریپر کے پاس یہ عنوان نہیں ہے۔';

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
  String get showStatusOngoing => 'جاری';

  @override
  String get showStatusCompleted => 'مکمل';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String episodeAirsOn(String date) {
    return '$date کو نشر';
  }

  @override
  String seasonNumberAndName(Object number, String name) {
    return 'سیزن $number: $name';
  }

  @override
  String castLine(String names) {
    return 'کاسٹ: $names';
  }

  @override
  String get actorRoleMain => 'مرکزی';

  @override
  String get actorRoleSupporting => 'معاون';

  @override
  String get actorRoleBackground => 'ضمنی';

  @override
  String get playerQuality => 'کوالٹی';

  @override
  String get playerQualityAuto => 'آٹو';

  @override
  String playerQualityAutoPlaying(String height) {
    return 'آٹو · $height';
  }

  @override
  String get networkBufferAuto => 'آٹو (تجویز کردہ)';

  @override
  String get networkBufferAutoHint =>
      'ہر ویڈیو کے لیے اس کے بٹ ریٹ اور اس ڈیوائس کی میموری کے مطابق سائز طے ہوتا ہے۔';

  @override
  String get devQoeLog => 'QoE لاگ';

  @override
  String get devQoeLogSubtitle => 'پلے بیک کے اوقات ایپ لاگ میں لکھتا ہے';

  @override
  String get playerGoLive => 'لائیو پر جائیں';

  @override
  String playerBehindLive(String time) {
    return 'لائیو سے $time پیچھے';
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
