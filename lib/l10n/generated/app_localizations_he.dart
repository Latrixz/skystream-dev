// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'SkyStream';

  @override
  String get languageName => 'עברית';

  @override
  String get addonHealthChecking => 'Checking add-on…';

  @override
  String addonHealthWorking(int ms) {
    return 'Working · $ms ms';
  }

  @override
  String get addonHealthUnavailable => 'Unavailable';

  @override
  String get home => 'בית';

  @override
  String get search => 'חיפוש';

  @override
  String get explore => 'חקירה';

  @override
  String get exploreAnime => 'גילוי אנימה';

  @override
  String get exploreMovies => 'גילוי סרטים';

  @override
  String get library => 'ספרייה';

  @override
  String get settings => 'הגדרות';

  @override
  String get extensions => 'הרחבות';

  @override
  String get updateAvailable => 'עדכון זמין';

  @override
  String get retry => 'נסה שוב';

  @override
  String get factoryReset => 'איפוס יצרן';

  @override
  String get startupError => 'שגיאת הפעלה';

  @override
  String get general => 'כללי';

  @override
  String get appTheme => 'ערכת נושא';

  @override
  String get recordWatchHistory => 'תעד היסטוריית צפייה';

  @override
  String get fullScreenMode => 'מסך מלא';

  @override
  String get fullScreenModeSubtitle => 'מעבר לתצוגת הטלוויזיה';

  @override
  String get defaultHomeScreen => 'מסך הבית המחדל';

  @override
  String get titlePosition => 'מיקום הכותרת';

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
  String get titlePositionBelowPoster => 'מתחת לפוסטר';

  @override
  String get titlePositionInsidePoster => 'בתוך הפוסטר';

  @override
  String get player => 'נגן';

  @override
  String get defaultPlayer => 'נגן ברירת מחדל';

  @override
  String get leftGesture => 'מחווה שמאלית';

  @override
  String get rightGesture => 'מחווה ימנית';

  @override
  String get doubleTapToSeek => 'הקשה כפולה לחיפוש';

  @override
  String get swipeToSeek => 'החלק לחיפוש';

  @override
  String get seekDuration => 'משך חיפוש';

  @override
  String get defaultResizeMode => 'מצב שינוי גודל ברירת מחדל';

  @override
  String get hardwareDecoding => 'פענוח חומרה';

  @override
  String get network => 'רשת';

  @override
  String get dnsOverHttps => 'DNS מעל HTTPS';

  @override
  String get dohProvider => 'ספק DoH';

  @override
  String get githubProxy => 'פרוקסי GitHub';

  @override
  String get githubProxySubtitle =>
      'ניתוב הורדות של הרחבות דרך jsDelivr כדי לעקוף חסימות של הספק.';

  @override
  String get manageExtensions => 'ניהול הרחבות';

  @override
  String get appData => 'נתוני אפליקציה';

  @override
  String get resetDataKeepExtensions => 'איפוס נתונים (שמור הרחבות)';

  @override
  String get developer => 'מפתח';

  @override
  String get developerOptions => 'אפשרויות מפתח';

  @override
  String get about => 'אודות';

  @override
  String get version => 'גרסה';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get openSourceLicencesSubtitle =>
      'SkyStream is free software under the GNU GPL v3';

  @override
  String get appLegalese =>
      'Copyright © 2025–2026 SkyStream contributors.\nSkyStream is free software: you can redistribute it and modify it under the terms of the GNU General Public License, version 3. It comes with ABSOLUTELY NO WARRANTY. Its source code is at github.com/akashdh11/skystream.';

  @override
  String get enabled => 'מופעל';

  @override
  String get disabled => 'מושבת';

  @override
  String get discord => 'Discord';

  @override
  String get discordSubtitle => 'הצטרפו לשרת שלנו';

  @override
  String get telegram => 'Telegram';

  @override
  String get telegramSubtitle => 'הצטרפו לערוץ שלנו';

  @override
  String developedBy(String name) {
    return 'Developed by $name';
  }

  @override
  String get system => 'מערכת';

  @override
  String get dark => 'כהה';

  @override
  String get light => 'בהיר';

  @override
  String get pink => 'Pink';

  @override
  String get later => 'מאוחר יותר';

  @override
  String get updateNow => 'עדכן עכשיו';

  @override
  String get save => 'שמור';

  @override
  String get cancel => 'ביטול';

  @override
  String get close => 'סגור';

  @override
  String get delete => 'מחק';

  @override
  String get viewDetails => 'צפה בפרטים';

  @override
  String get clearAll => 'נקה הכל';

  @override
  String get clearAllHistory => 'נקה היסטוריה';

  @override
  String get all => 'הכל';

  @override
  String get none => 'ללא';

  @override
  String get confirmDownload => 'אשר הורדה';

  @override
  String get downloadNow => 'הורד עכשיו';

  @override
  String get selectSource => 'בחר מקור';

  @override
  String get downloadUnavailable => 'לא זמין';

  @override
  String get selectAnotherSource => 'בחר מקור אחר';

  @override
  String get watchHistoryCleared => 'היסטוריית צפייה נמחקה';

  @override
  String get downloadingUpdate => 'מוריד עדכון...';

  @override
  String errorPrefix(String message) {
    return 'שגיאה: $message';
  }

  @override
  String updateAvailableTag(String tag) {
    return 'עדכון זמין: $tag';
  }

  @override
  String get selectProviderToStart => 'בחר ספק כדי להתחיל';

  @override
  String get tapExtensionIcon => 'לחץ על סמל ההרחבה בפינה';

  @override
  String get continueWatching => 'המשך צפייה';

  @override
  String get noInternetConnection => 'אין חיבור לאינטרנט';

  @override
  String get siteNotReachable => 'האתר לא זמין';

  @override
  String get checkConnectionOrDownloads =>
      'בדוק את החיבור שלך או צפה בהורדות שלך.';

  @override
  String get tryVpnOrConnection => 'נסה להשתמש ב-VPN או בדוק את האינטרנט שלך.';

  @override
  String errorDetails(String error) {
    return 'פרטי שגיאה: $error';
  }

  @override
  String get goToDownloads => 'עבור להורדות';

  @override
  String get selectProvider => 'בחר ספק';

  @override
  String get searchHint => 'חפש סרטים, סדרות...';

  @override
  String get searchFavoriteContent => 'חפש את התוכן המועדף עליך';

  @override
  String get pressSearchOrEnter => 'לחץ על חיפוש או Enter להתחלה';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String removeFromSearchHistory(String query) {
    return 'Remove $query from search history';
  }

  @override
  String get noResultsFound => 'לא נמצאו תוצאות.';

  @override
  String get couldNotLoadTrending => 'לא ניתן לטעון מגמות';

  @override
  String get popularMovies => 'סרטים פופולריים';

  @override
  String get popularTVShows => 'סדרות פופולריות';

  @override
  String get newMovies => 'סרטים חדשים';

  @override
  String get newTVShows => 'סדרות חדשות';

  @override
  String get featuredMovies => 'סרטים מומלצים';

  @override
  String get featuredTVShows => 'סדרות מומלצות';

  @override
  String get lastVideosTVShows => 'פרקים אחרונים';

  @override
  String get downloads => 'הורדות';

  @override
  String get bookmarks => 'סימניות';

  @override
  String get noDownloadsYet => 'אין הורדות עדיין';

  @override
  String episodesCount(int count, int done) {
    return '$count פרקים • $done הושלמו';
  }

  @override
  String get deleteAllEpisodes => 'מחק את כל הפרקים';

  @override
  String confirmDeleteAllEpisodes(int count, String title) {
    return 'האם אתה בטוח שברצונך למחוק את כל $count הפרקים של \"$title\" ואת הקבצים שלהם?';
  }

  @override
  String get deleteAll => 'מחק הכל';

  @override
  String get completed => 'הושלם';

  @override
  String get statusQueued => 'בתור...';

  @override
  String get statusDownloading => 'מוריד...';

  @override
  String get statusFinished => 'הסתיים';

  @override
  String get statusFailed => 'נכשל';

  @override
  String get statusCanceled => 'בוטל';

  @override
  String get statusPaused => 'מושהה';

  @override
  String get statusWaiting => 'מחכה...';

  @override
  String get fileNotFoundRemoving => 'הקובץ לא נמצא. מוחק רשומה.';

  @override
  String get fileNotFound => 'הקובץ לא נמצא';

  @override
  String get deleteDownload => 'מחק הורדה';

  @override
  String get confirmDeleteDownload => 'האם אתה בטוח שברצונך למחוק הורדה זו?';

  @override
  String get libraryEmpty => 'הספרייה שלך ריקה';

  @override
  String get language => 'שפה';

  @override
  String get english => 'אנגלית';

  @override
  String get hindi => 'הינדי';

  @override
  String get kannada => 'קנאדה';

  @override
  String get unknown => 'לא ידוע';

  @override
  String get recommended => 'מומלץ';

  @override
  String get on => 'פעיל';

  @override
  String get off => 'כבוי';

  @override
  String get installRemoveProviders => 'התקן/הסר ספקים';

  @override
  String get resetDataSubtitle => 'נקה הגדרות ובסיס נתונים, שמור פלאגינים';

  @override
  String get factoryResetSubtitle => 'מחק את כל הנתונים, ההגדרות וההרחבות';

  @override
  String get developerOptionsSubtitle => 'כלי ניפוי שגיאות והפעלה מקומית';

  @override
  String get loading => 'טוען...';

  @override
  String get sec => 'שנ\'';

  @override
  String get min => 'דק\'';

  @override
  String playerRewindSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'אחורה $count שניות',
      two: 'אחורה שתי שניות',
      one: 'אחורה שנייה אחת',
    );
    return '$_temp0';
  }

  @override
  String playerForwardSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'קדימה $count שניות',
      two: 'קדימה שתי שניות',
      one: 'קדימה שנייה אחת',
    );
    return '$_temp0';
  }

  @override
  String get internalPlayer => 'נגן פנימי (VLC)';

  @override
  String get builtInPlayer => 'נגן מובנה';

  @override
  String get customNotSet => 'מותאם אישית (לא הוגדר)';

  @override
  String selectGesture(String side) {
    return 'בחר מחווה ($side)';
  }

  @override
  String get left => 'שמאלית';

  @override
  String get right => 'ימנית';

  @override
  String get selectSeekDuration => 'בחר משך חיפוש';

  @override
  String get subtitleSettings => 'הגדרות כתוביות';

  @override
  String size(int size) {
    return 'גודל: $size';
  }

  @override
  String get background => 'רקע';

  @override
  String get customDohUrlLabel => 'כתובת DoH מותאמת אישית';

  @override
  String get enterCustomDohUrl => 'הזן כתובת DoH משלך';

  @override
  String get chooseTheme => 'בחר ערכת נושא';

  @override
  String get resetDataDialogTitle => 'לאפס נתונים?';

  @override
  String get resetDataDialogContent =>
      'זה ינקה הגדרות, מועדפים והיסטוריה. הרחבות מותקנות יישארו.';

  @override
  String get factoryResetDialogTitle => 'איפוס יצרן?';

  @override
  String get factoryResetDialogContent => 'זה ימחק הכל. לא ניתן לבטל פעולה זו.';

  @override
  String get selectLanguage => 'בחר שפה';

  @override
  String get synopsis => 'תקציר';

  @override
  String get noDescription => 'אין תיאור זמין.';

  @override
  String get videoAlreadyDownloadedPrompt =>
      'הווידאו הזה כבר הורד. מה ברצונך לעשות?';

  @override
  String get playNow => 'נגן עכשיו';

  @override
  String get caughtUp => 'Caught up';

  @override
  String get newEpisode => 'New episode';

  @override
  String get noNewEpisodeYet => 'No new episode yet';

  @override
  String get playerLookingForBackups => 'Looking for backup links…';

  @override
  String get upNext => 'הבא בתור';

  @override
  String get deleteDownloadPrompt => 'למחוק הורדה?';

  @override
  String get deleteDownloadConfirmation =>
      'האם אתה בטוח שברצונך למחוק קובץ זה? לא ניתן לבטל.';

  @override
  String get no => 'לא';

  @override
  String get yesDelete => 'כן, מחק';

  @override
  String get downloadPaused => 'הורדה הושהתה';

  @override
  String get downloading => 'מוריד';

  @override
  String get speed => 'מהירות';

  @override
  String get remaining => 'נותר';

  @override
  String get resume => 'המשך';

  @override
  String get pause => 'השהה';

  @override
  String get torrentContent => 'תוכן טורנט';

  @override
  String get audioTracks => 'רצועות שמע';

  @override
  String get noAudioTracks => 'לא נמצאו רצועות שמע';

  @override
  String get subtitles => 'כתוביות';

  @override
  String get options => 'אפשרויות';

  @override
  String get noSubtitlesFound => 'לא נמצאו כתוביות';

  @override
  String get playbackSpeed => 'מהירות הפעלה';

  @override
  String get subtitleOptions => 'אפשרויות כתוביות';

  @override
  String get hlsSubtitleWarning =>
      'כתוביות חיצוניות לא נתמכות ב-HLS בפלטפורמה זו.';

  @override
  String get loadFromDevice => 'טען מהמכשיר';

  @override
  String get syncDelay => 'סנכרון / השהיה';

  @override
  String get styleSettings => 'הגדרות סגנון';

  @override
  String get searchOnline => 'חפש אונליין';

  @override
  String get subtitleSync => 'סנכרון כתוביות';

  @override
  String get subtitleDelayWarning => 'השהיית כתוביות לא נתמכת בנגן הנוכחי.';

  @override
  String get resetDelay => 'אפס השהיה';

  @override
  String get subtitleStyles => 'סגנונות כתוביות';

  @override
  String get resetToDefault => 'חזור לברירת מחדל';

  @override
  String get fontSize => 'גודל גופן';

  @override
  String get verticalPosition => 'מיקום אנכי';

  @override
  String get textColor => 'צבע טקסט';

  @override
  String get backgroundColor => 'צבע רקע';

  @override
  String get backgroundOpacity => 'שקיפות רקע';

  @override
  String get subtitleSearch => 'חיפוש כתוביות';

  @override
  String get searchSubtitleNameHint => 'שם כתוביות...';

  @override
  String get enterSearchSubtitlePrompt => 'הזן שם לחיפוש כתוביות.';

  @override
  String get noSubtitleResults => 'לא נמצאו תוצאות.';

  @override
  String get downloadingApplyingSubtitle => 'מוריד ומחיל כתוביות...';

  @override
  String get failedToDownloadSubtitle => 'נכשלה הורדת כתוביות.';

  @override
  String get failedToLoadSubtitles => 'נכשלה טעינת כתוביות. נסה שוב.';

  @override
  String get noReposFound => 'לא נמצאו מאגרים או פלאגינים';

  @override
  String get downloadAllProviders => 'הורד הכל';

  @override
  String get removeRepository => 'הסר מאגר';

  @override
  String get addRepo => 'הוסף מאגר';

  @override
  String get extensionsNotInRepos => 'הרחבות לא מהמאגר';

  @override
  String get noLongerInRepo => 'לא רשום יותר במאגרים';

  @override
  String get addRepoToBrowse => 'הוסף מאגר כדי לצפות בפלאגינים';

  @override
  String get debugExtensions => 'ניפוי שגיאות הרחבות';

  @override
  String removeRepoConfirm(String repoName) {
    return 'להסיר את $repoName?';
  }

  @override
  String get removeRepoWarning => 'זה יסיר את המאגר ויסיר את כל הפלאגינים שלו.';

  @override
  String get addRepository => 'הוסף מאגר';

  @override
  String get repoUrlOrShortcode => 'כתובת מאגר או קוד קצר';

  @override
  String get assetPlugin => 'פלאגין מקומי';

  @override
  String get installed => 'מותקן';

  @override
  String get repositories => 'מאגרים';

  @override
  String get noExtensionsInstalled => 'לא מותקנות הרחבות';

  @override
  String get browseRepositoriesToInstall =>
      'פתחו את לשונית המאגרים כדי לגלות ולהתקין הרחבות.';

  @override
  String get browseRepositories => 'עיון במאגרים';

  @override
  String get addRepoDescription =>
      'הוסיפו כתובת URL של מאגר או קוד קצר כדי לגלות ולהתקין תוספי הרחבה.';

  @override
  String updateTo(String version) {
    return 'עדכן ל-$version';
  }

  @override
  String get install => 'התקן';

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
  String get error => 'שגיאה';

  @override
  String get ok => 'אישור';

  @override
  String pluginSettings(String pluginName) {
    return 'הגדרות $pluginName';
  }

  @override
  String get movies => 'סרטים';

  @override
  String get series => 'סדרות';

  @override
  String get anime => 'אנימה';

  @override
  String get liveStreams => 'שידורים חיים';

  @override
  String get debug => 'ניפוי שגיאות';

  @override
  String extensionsUpdated(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count הרחבות עודכנו',
      one: 'הרחבה אחת עודכנה',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewRepositories(int count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count מאגרים חדשים ב-$source',
      one: 'מאגר חדש ב-$source',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewPlugins(int count, String repository) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פלאגינים חדשים ב-$repository',
      one: 'פלאגין חדש ב-$repository',
    );
    return '$_temp0';
  }

  @override
  String get invalidNavigation => 'ניווט לא תקין.';

  @override
  String get startOver => 'התחל מחדש';

  @override
  String get goBack => 'חזור';

  @override
  String get restartApp => 'הפעלה מחדש של האפליקציה';

  @override
  String get resolving => 'מפענח קישורים...';

  @override
  String get downloaded => 'הורד';

  @override
  String get download => 'הורדה';

  @override
  String get debugOnlyFeature => 'תכונה זו זמינה רק בגרסאות פיתוח';

  @override
  String get streamUrl => 'כתובת הזרמה';

  @override
  String get play => 'נגן';

  @override
  String get verifyingSourceSize => 'מאמת מקור וגודל...';

  @override
  String get fileSaveLocationNotification => 'הקובץ יישמר בתיקיית ההורדות שלך.';

  @override
  String get resumingPlayback => 'מחדש הפעלה';

  @override
  String pausedAt(String time) {
    return 'הושהה ב-$time';
  }

  @override
  String resumesAutomatically(int count) {
    return 'יחודש אוטומטית בעוד $count שנ\'';
  }

  @override
  String get resumeNow => 'חדש עכשיו';

  @override
  String get playbackError => 'שגיאת הפעלה';

  @override
  String get confirmClearHistory => 'לנקות את כל ההיסטוריה?';

  @override
  String seasonWithNumber(Object number) {
    return 'עונה $number';
  }

  @override
  String get starting => 'מפעיל...';

  @override
  String percentWatched(int percent) {
    return '$percent% נצפו';
  }

  @override
  String get sub => 'תרגום';

  @override
  String get dub => 'דיבוב';

  @override
  String playEpisode(String label, Object season, Object episode) {
    return '$label ע$season פ$episode';
  }

  @override
  String playEpisodeOnly(String label, int episode) {
    return '$label E$episode';
  }

  @override
  String get debugTools => 'כלי ניפוי שגיאות';

  @override
  String get playLocalVideo => 'וידאו מקומי';

  @override
  String get playLocalVideoSubtitle => 'נגן קובץ מהמכשיר';

  @override
  String get streamUrlSubtitle => 'נגן מכתובת URL';

  @override
  String get streamTorrent => 'הזרם טורנט';

  @override
  String get streamTorrentSubtitle => 'בחר קובץ טורנט';

  @override
  String get loadPluginFromAssets => 'טען פלאגין מהנכסים';

  @override
  String get enterVideoUrlHint => 'הזן כתובת וידאו';

  @override
  String get networkStream => 'הזרמת רשת';

  @override
  String removedFromHistory(String title) {
    return 'הוסר מההיסטוריה: $title';
  }

  @override
  String get custom => 'מותאם אישית';

  @override
  String get refreshingLiveStream => 'מרענן שידור...';

  @override
  String get removeFromHistory => 'הסר מההיסטוריה';

  @override
  String get live => 'חי';

  @override
  String get volume => 'עוצמת שמע';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get brightness => 'בהירות';

  @override
  String get fit => 'התאמה';

  @override
  String get zoom => 'זום';

  @override
  String get stretch => 'מתיחה';

  @override
  String titleWithParam(String title) {
    return 'כותרת: $title';
  }

  @override
  String sourceWithParam(String source) {
    return 'מקור: $source';
  }

  @override
  String sizeWithParam(String size) {
    return 'גודל: $size';
  }

  @override
  String usingInternalPlayerError(String error) {
    return 'שגיאה: $error. משתמש בנגן פנימי.';
  }

  @override
  String externalPlayerCannotSendHeaders(String playerName, String headers) {
    return '$playerName cannot send $headers. Using internal player.';
  }

  @override
  String playerNotDetected(String playerName) {
    return '$playerName לא נמצא.';
  }

  @override
  String seasonWithEpisodes(Object number, int count) {
    return 'עונה $number ($count פרקים)';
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
    return 'מקור עבור $playerName';
  }

  @override
  String get noPluginsInstalled => 'אין פלאגינים מותקנים';

  @override
  String get noPluginsMessage => 'התקן הרחבות כדי לעיין ולהזרים תוכן.';

  @override
  String get goToExtensions => 'עבור להרחבות';

  @override
  String get availableSources => 'מקורות זמינים';

  @override
  String get seasons => 'עונות';

  @override
  String get episodes => 'פרקים';

  @override
  String get selectSourceToPlay => 'בחר מקור כדי להתחיל בצפייה.';

  @override
  String episodeCountOnly(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרקים',
      one: 'פרק אחד',
    );
    return '$_temp0';
  }

  @override
  String get noEpisodesFound => 'לא נמצאו פרקים';

  @override
  String get local => 'מקומי';

  @override
  String get remote => 'מרוחק';

  @override
  String get torrent => 'טורנט';

  @override
  String get unlock => 'שחרר נעילה';

  @override
  String get lock => 'נעל';

  @override
  String get sources => 'מקורות';

  @override
  String get tracks => 'רצועות';

  @override
  String get content => 'תוכן';

  @override
  String get stats => 'סטטיסטיקה';

  @override
  String get resize => 'גודל';

  @override
  String get next => 'הבא';

  @override
  String get previous => 'Previous';

  @override
  String get pip => 'תמונה בתוך תמונה';

  @override
  String get rotate => 'סובב';

  @override
  String get windowed => 'חלון';

  @override
  String get fullscreen => 'מסך מלא';

  @override
  String get movieDetails => 'פרטי סרט';

  @override
  String get showDetails => 'צפה בפרטים';

  @override
  String get tagline => 'שורת מחץ';

  @override
  String get status => 'סטטוס';

  @override
  String get releaseDate => 'תאריך יציאה';

  @override
  String get firstAirDate => 'שידור ראשון';

  @override
  String get originalLanguage => 'שפה מקורית';

  @override
  String get originCountry => 'מדינת מקור';

  @override
  String get budgetLabel => 'תקציב';

  @override
  String get revenueLabel => 'הכנסות';

  @override
  String get paused => 'מושהה';

  @override
  String get watched => 'נצפה';

  @override
  String get watching => 'צופה';

  @override
  String get lastWatched => 'נצפה לאחרונה';

  @override
  String get movie => 'סרט';

  @override
  String get tvShow => 'סדרה';

  @override
  String get failedToLoadContent => 'נכשלה טעינת תוכן';

  @override
  String get director => 'במאי';

  @override
  String get creator => 'יוצר';

  @override
  String get showMore => 'עוד';

  @override
  String get showLess => 'פחות';

  @override
  String get viewAll => 'צפה בהכל';

  @override
  String seasonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count עונות',
      one: 'עונה אחת',
    );
    return '$_temp0';
  }

  @override
  String get noInternetError => 'אין אינטרנט';

  @override
  String get timeoutError => 'זמן הבקשה פג.';

  @override
  String get serverError => 'שגיאת שרת.';

  @override
  String get contentNotFoundError => 'לא נמצא.';

  @override
  String get accessDeniedError => 'גישה נדחתה.';

  @override
  String get serviceUnavailableError => 'השירות לא זמין.';

  @override
  String get generalError => 'משהו השתבש.';

  @override
  String get skip => 'דלג';

  @override
  String get skipIntro => 'דלג על הפתיח';

  @override
  String get skipOutro => 'דלג על הסיום';

  @override
  String get skipRecap => 'דלג על התקציר';

  @override
  String get goLive => 'לשידור חי';

  @override
  String get dismiss => 'סגור';

  @override
  String get nextUp => 'הבא';

  @override
  String sourceAttempt(int index, int total) {
    return 'מקור $index מתוך $total';
  }

  @override
  String get trying => 'מנסה';

  @override
  String get failed => 'נכשל';

  @override
  String get selected => 'נבחר';

  @override
  String get playing => 'מנגן';

  @override
  String get pending => 'ממתין';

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
  String get mobileQualityPreference => 'העדפת איכות נתונים ניידים';

  @override
  String get anyNoPreference => 'ללא העדפה';

  @override
  String get subtitleAccounts => 'חשבונות כתוביות';

  @override
  String get accounts => 'חשבונות';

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
  String get testConnection => 'בדיקת חיבור';

  @override
  String get connectedSuccessfully => 'מחובר בהצלחה';

  @override
  String get connectionFailed => 'החיבור נכשל';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register here';

  @override
  String get apiKey => 'מפתח API';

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
      'האיכות אינה מובטחת. המקורות ממוינים לפי העדפה זו, וזרם שמציע כמה איכויות מתנגן בה או באיכות הקרובה ביותר מתחתיה. ההפעלה תלויה במה שהספק מציע בפועל.';

  @override
  String get keepSourcesOriginalOrder => 'Keep sources in original order';

  @override
  String get openLink => 'Open link';

  @override
  String get diagnostics => 'אבחון';

  @override
  String get viewLogs => 'הצגת יומנים';

  @override
  String get viewLogsSubtitle => 'הצגת פעילות האפליקציה ושגיאות';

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
  String get showRotate => 'כפתור סיבוב';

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
  String get sourcesSearching => 'מחפש בסקרייפרים…';

  @override
  String get sourcesEmptyFiltered => 'אין קישורים שתואמים למסננים.';

  @override
  String get sourcesEmptyNoTmdbId =>
      'אין מזהה TMDB לכותר הזה. הזן אותו דרך \'Search manually\'.';

  @override
  String get sourcesEmptyNoScrapers =>
      'אין סקרייפרים פעילים. הוסף אחד ב-\'Nuvio Plugins\'.';

  @override
  String get sourcesEmptyAllFailed =>
      'כל הסקרייפרים נכשלו. בדוק את החיבור או עדכן את הסקרייפרים.';

  @override
  String sourcesEmptySomeFailed(int failed, int total) {
    return 'לא נמצאו קישורים. $failed מתוך $total סקרייפרים נכשלו.';
  }

  @override
  String get sourcesEmptyNothingFound =>
      'לאף אחד מהסקרייפרים שלך אין את הכותר הזה.';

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
  String get showStatusOngoing => 'משודרת';

  @override
  String get showStatusCompleted => 'הסתיימה';

  @override
  String get comingSoon => 'בקרוב';

  @override
  String episodeAirsOn(String date) {
    return 'משודר ב-$date';
  }

  @override
  String seasonNumberAndName(Object number, String name) {
    return 'עונה $number: $name';
  }

  @override
  String castLine(String names) {
    return 'שחקנים: $names';
  }

  @override
  String get actorRoleMain => 'ראשי';

  @override
  String get actorRoleSupporting => 'משנה';

  @override
  String get actorRoleBackground => 'ניצב';

  @override
  String get playerQuality => 'איכות';

  @override
  String get playerQualityAuto => 'אוטומטי';

  @override
  String playerQualityAutoPlaying(String height) {
    return 'אוטומטי · $height';
  }

  @override
  String get networkBufferAuto => 'אוטומטי (מומלץ)';

  @override
  String get networkBufferAutoHint =>
      'הגודל נקבע לכל סרטון לפי קצב הסיביות שלו והזיכרון של מכשיר זה.';

  @override
  String get devQoeLog => 'יומן QoE';

  @override
  String get devQoeLogSubtitle => 'כותב את זמני הניגון ביומן האפליקציה';

  @override
  String get playerGoLive => 'מעבר לשידור החי';

  @override
  String playerBehindLive(String time) {
    return '$time מאחורי השידור החי';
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
