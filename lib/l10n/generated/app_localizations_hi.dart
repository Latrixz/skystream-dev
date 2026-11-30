// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'SkyStream';

  @override
  String get languageName => 'हिन्दी';

  @override
  String get addonHealthChecking => 'ऐड-ऑन की जाँच हो रही है…';

  @override
  String addonHealthWorking(int ms) {
    return 'चालू है · $ms मि.से.';
  }

  @override
  String get addonHealthUnavailable => 'अनुपलब्ध';

  @override
  String get home => 'होम';

  @override
  String get search => 'खोजें';

  @override
  String get explore => 'अन्वेषण करें';

  @override
  String get exploreAnime => 'एनिमे खोजें';

  @override
  String get exploreMovies => 'फ़िल्में खोजें';

  @override
  String get library => 'लाइब्रेरी';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get extensions => 'एक्सटेंशन';

  @override
  String get updateAvailable => 'अपडेट उपलब्ध है';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get factoryReset => 'फ़ैक्टरी रीसेट';

  @override
  String get startupError => 'स्टार्टअप त्रुटಿ';

  @override
  String get general => 'सामान्य';

  @override
  String get appTheme => 'ऐप थीम';

  @override
  String get recordWatchHistory => 'वॉच हिस्ट्री रिकॉर्ड करें';

  @override
  String get fullScreenMode => 'फ़ुल स्क्रीन मोड';

  @override
  String get fullScreenModeSubtitle =>
      'टीवी से जुड़े कंप्यूटर के लिए, फ़ुल स्क्रीन के साथ टीवी वाला बड़ा लेआउट भी मिलता है। बंद रहने पर ऐप विंडो में चलता है।';

  @override
  String get defaultHomeScreen => 'डिफ़ॉल्ट होम स्क्रीन';

  @override
  String get titlePosition => 'शीर्षक की स्थिति';

  @override
  String get lightGraphics => 'हल्के ग्राफ़िक्स';

  @override
  String get lightGraphicsAutoOn => 'ऑटो (इस डिवाइस पर चालू)';

  @override
  String get lightGraphicsAutoOff => 'ऑटो (इस डिवाइस पर बंद)';

  @override
  String get lightGraphicsOn => 'चालू';

  @override
  String get lightGraphicsOff => 'बंद';

  @override
  String get lightGraphicsOnSubtitle =>
      'चालू - कम इफ़ेक्ट, धीमी मशीनों पर ज़्यादा स्मूद';

  @override
  String get lightGraphicsOffSubtitle => 'बंद - सभी इफ़ेक्ट';

  @override
  String get lightGraphicsDescription =>
      'महंगे इफ़ेक्ट (बैनर फ़ेड और ब्लर, एनिमेटेड डॉट्स, बहुत बड़ी तस्वीरें) बंद करता है, ताकि टीवी बॉक्स और धीमे कंप्यूटरों पर स्क्रॉलिंग स्मूद रहे। ऐप फिर से शुरू होगा।';

  @override
  String get titlePositionBelowPoster => 'पोस्टर के नीचे';

  @override
  String get titlePositionInsidePoster => 'पोस्टर के अंदर';

  @override
  String get player => 'प्लेयर';

  @override
  String get defaultPlayer => 'डिफ़ॉल्ट प्लेयर';

  @override
  String get leftGesture => 'लेफ्ट जेस्चर';

  @override
  String get rightGesture => 'राइट जेस्चर';

  @override
  String get doubleTapToSeek => 'सीक करने के लिए डबल टैप करें';

  @override
  String get swipeToSeek => 'सीक करने के लिए स्वाइप करें';

  @override
  String get seekDuration => 'सीक अवधि';

  @override
  String get defaultResizeMode => 'डिफ़ॉल्ट रिसाइज मोड';

  @override
  String get hardwareDecoding => 'हार्डवेयर डिकोडिंग';

  @override
  String get network => 'नेटवर्क';

  @override
  String get dnsOverHttps => 'एचटीटीपी एस पर डीएनएस';

  @override
  String get dohProvider => 'DoH प्रदाता';

  @override
  String get githubProxy => 'GitHub प्रॉक्सी';

  @override
  String get githubProxySubtitle =>
      'ISP ब्लॉक से बचने के लिए एक्सटेंशन डाउनलोड jsDelivr से भेजें।';

  @override
  String get manageExtensions => 'एक्सटेंशन प्रबंधित करें';

  @override
  String get appData => 'ऐप डेटा';

  @override
  String get resetDataKeepExtensions => 'डेटा रीसेट करें (एक्सटेंशन रखें)';

  @override
  String get developer => 'डेवलपर';

  @override
  String get developerOptions => 'डेवलपर विकल्प';

  @override
  String get about => 'के बारे में';

  @override
  String get version => 'वर्शन';

  @override
  String get openSourceLicences => 'ओपन-सोर्स लाइसेंस';

  @override
  String get openSourceLicencesSubtitle =>
      'SkyStream, GNU GPL v3 के तहत मुफ़्त सॉफ़्टवेयर है';

  @override
  String get appLegalese =>
      'कॉपीराइट © 2025–2026 SkyStream योगदानकर्ता।\nSkyStream मुफ़्त सॉफ़्टवेयर है: आप इसे GNU जनरल पब्लिक लाइसेंस, संस्करण 3 की शर्तों के तहत फिर से वितरित और संशोधित कर सकते हैं। यह बिना किसी वारंटी के आता है। इसका सोर्स कोड github.com/akashdh11/skystream पर है।';

  @override
  String get enabled => 'सक्षम';

  @override
  String get disabled => 'अक्षम';

  @override
  String get discord => 'Discord';

  @override
  String get discordSubtitle => 'हमारे सर्वर से जुड़ें';

  @override
  String get telegram => 'Telegram';

  @override
  String get telegramSubtitle => 'हमारे चैनल से जुड़ें';

  @override
  String developedBy(String name) {
    return '$name द्वारा विकसित';
  }

  @override
  String get system => 'सिस्टम';

  @override
  String get dark => 'डार्क';

  @override
  String get light => 'लाइट';

  @override
  String get pink => 'गुलाबी';

  @override
  String get later => 'बाद में';

  @override
  String get updateNow => 'अभी अपडेट करें';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get viewDetails => 'विवरण देखें';

  @override
  String get clearAll => 'सभी साफ़ करें';

  @override
  String get clearAllHistory => 'सभी इतिहास साफ़ करें';

  @override
  String get all => 'सभी';

  @override
  String get none => 'कोई नहीं';

  @override
  String get confirmDownload => 'डाउनलोड की पुष्टि करें';

  @override
  String get downloadNow => 'अभी डाउनलोड करें';

  @override
  String get selectSource => 'स्रोत चुनें';

  @override
  String get downloadUnavailable => 'डाउनलोड अनुपलब्ध';

  @override
  String get selectAnotherSource => 'कोई अन्य स्रोत चुनें';

  @override
  String get watchHistoryCleared => 'वॉच हिस्ट्री साफ़ कर दी गई';

  @override
  String get downloadingUpdate => 'अपडेट डाउनलोड हो रहा है...';

  @override
  String errorPrefix(String message) {
    return 'त्रुटि: $message';
  }

  @override
  String updateAvailableTag(String tag) {
    return 'अपडेट उपलब्ध है: $tag';
  }

  @override
  String get selectProviderToStart => 'देखना शुरू करने के लिए एक प्रदाता चुनें';

  @override
  String get tapExtensionIcon => 'कोने में एक्सटेंशन आइकन पर टैप करें';

  @override
  String get continueWatching => 'देखना जारी रखें';

  @override
  String get noInternetConnection => 'कोई इंटरनेट कनेक्शन नहीं';

  @override
  String get siteNotReachable => 'साइट सुलभ नहीं है';

  @override
  String get checkConnectionOrDownloads =>
      'अपना कनेक्शन जांचें या अपनी डाउनलोड की गई सामग्री देखें।';

  @override
  String get tryVpnOrConnection =>
      'कृपया वीपीएन के साथ साइट तक पहुँचने का प्रयास करें या अपना इंटरनेट कनेक्शन जाँचें।';

  @override
  String errorDetails(String error) {
    return 'त्रुटि विवरण: $error';
  }

  @override
  String get goToDownloads => 'डाउनलोड पर जाएँ';

  @override
  String get selectProvider => 'प्रदाता चुनें';

  @override
  String get searchHint => 'फिल्में, सीरीज खोजें...';

  @override
  String get searchFavoriteContent => 'अपनी पसंदीदा सामग्री खोजें';

  @override
  String get pressSearchOrEnter =>
      ' शुरू करने के लिए सर्च की (Search key) या एंटर दबाएं';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String removeFromSearchHistory(String query) {
    return 'Remove $query from search history';
  }

  @override
  String get noResultsFound => 'कोई परिणाम नहीं मिला。';

  @override
  String get couldNotLoadTrending => 'ट्रेंडिंग आइटम लोड नहीं हो सके';

  @override
  String get popularMovies => 'लोकप्रिय फ़िल्में';

  @override
  String get popularTVShows => 'लोकप्रिय टीवी शो';

  @override
  String get newMovies => 'नई फ़िल्में';

  @override
  String get newTVShows => 'नए टीवी शो';

  @override
  String get featuredMovies => 'विशेष फ़िल्में';

  @override
  String get featuredTVShows => 'विशेष टीवी शो';

  @override
  String get lastVideosTVShows => 'हालिया टीवी शो';

  @override
  String get downloads => 'डाउनलोड';

  @override
  String get bookmarks => 'बुकमार्क';

  @override
  String get noDownloadsYet => 'अभी तक कोई डाउनलोड नहीं';

  @override
  String episodesCount(int count, int done) {
    return '$count एपिसोड • $done पूर्ण';
  }

  @override
  String get deleteAllEpisodes => 'सभी एपिसोड हटाएं';

  @override
  String confirmDeleteAllEpisodes(int count, String title) {
    return 'क्या आप निश्चित हैं कि आप \"$title\" के सभी $count एपिसोड और उनकी फ़ाइलें हटाना चाहते हैं?';
  }

  @override
  String get deleteAll => 'सभी हटाएं';

  @override
  String get completed => 'पूरा हुआ';

  @override
  String get statusQueued => 'कतारबद्ध...';

  @override
  String get statusDownloading => 'डाउनलोड हो रहा है...';

  @override
  String get statusFinished => 'पूर्ण';

  @override
  String get statusFailed => 'विफल';

  @override
  String get statusCanceled => 'रद्द';

  @override
  String get statusPaused => 'विराम';

  @override
  String get statusWaiting => 'प्रतीक्षा कर रहा है...';

  @override
  String get fileNotFoundRemoving =>
      'डिस्क पर फ़ाइल नहीं मिली। रिकॉर्ड हटाया जा रहा है।';

  @override
  String get fileNotFound => 'फ़ाइल नहीं मिली';

  @override
  String get deleteDownload => 'डाउनलोड हटाएं';

  @override
  String get confirmDeleteDownload =>
      'क्या आप निश्चित हैं कि आप इस डाउनलोड और इसकी फ़ाइल को हटाना चाहते हैं?';

  @override
  String get libraryEmpty => 'आपकी लाइब्रेरी खाली है';

  @override
  String get language => 'भाषा';

  @override
  String get english => 'अंग्रेजी (English)';

  @override
  String get hindi => 'हिंदी (Hindi)';

  @override
  String get kannada => 'कन्नड़ (ಕನ್ನಡ)';

  @override
  String get unknown => 'अज्ञात';

  @override
  String get recommended => 'अनुशंसित';

  @override
  String get on => 'चालू';

  @override
  String get off => 'बंद';

  @override
  String get installRemoveProviders => 'प्रदाता स्थापित करें या निकालें';

  @override
  String get resetDataSubtitle => 'सेटिंग्स और डेटाबेस साफ़ करें, प्लगइन रखें';

  @override
  String get factoryResetSubtitle => 'सभी डेटा, सेटिंग्स और एक्सटेंशन हटाएं';

  @override
  String get developerOptionsSubtitle => 'डिबग टूल और लोकल प्ले';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get sec => 'सेकंड';

  @override
  String get min => 'मिनट';

  @override
  String playerRewindSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेकंड पीछे जाएं',
      one: '1 सेकंड पीछे जाएं',
    );
    return '$_temp0';
  }

  @override
  String playerForwardSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेकंड आगे जाएं',
      one: '1 सेकंड आगे जाएं',
    );
    return '$_temp0';
  }

  @override
  String get internalPlayer => 'आंतरिक (VLC)';

  @override
  String get builtInPlayer => 'बिल्ट-इन प्लेयर';

  @override
  String get customNotSet => 'कस्टम (सेट नहीं)';

  @override
  String selectGesture(String side) {
    return '$side जेस्चर चुनें';
  }

  @override
  String get left => 'बायां';

  @override
  String get right => 'दायां';

  @override
  String get selectSeekDuration => 'सीक अवधि चुनें';

  @override
  String get subtitleSettings => 'उपशीर्षक सेटिंग्स';

  @override
  String size(int size) {
    return 'आकार: $size';
  }

  @override
  String get background => 'पृष्ठभूमि';

  @override
  String get customDohUrlLabel => 'कस्टम DoH URL';

  @override
  String get enterCustomDohUrl => 'अपना स्वयं का DoH URL दर्ज करें';

  @override
  String get chooseTheme => 'थीम चुनें';

  @override
  String get resetDataDialogTitle => 'डेटा रीसेट करें?';

  @override
  String get resetDataDialogContent =>
      'इससे सेटिंग्स, पसंदीदा और इतिहास साफ़ हो जाएगा। आपके स्थापित एक्सटेंशन नहीं हटाए जाएंगे।';

  @override
  String get factoryResetDialogTitle => 'फ़ैक्टरी रीसेट?';

  @override
  String get factoryResetDialogContent =>
      'यह सब कुछ हटा देगा: पसंदीदा, इतिहास, सेटिंग्स और सभी एक्सटेंशन। इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get synopsis => 'सारांश';

  @override
  String get noDescription => 'कोई विवरण उपलब्ध नहीं है।';

  @override
  String get videoAlreadyDownloadedPrompt =>
      'यह वीडियो पहले से ही डाउनलोड किया गया है। आप क्या करना चाहेंगे?';

  @override
  String get playNow => 'अभी चलाएं';

  @override
  String get caughtUp => 'सब देख लिया';

  @override
  String get newEpisode => 'नया एपिसोड';

  @override
  String get noNewEpisodeYet => 'अभी कोई नया एपिसोड नहीं';

  @override
  String get playerLookingForBackups => 'बैकअप लिंक खोजे जा रहे हैं…';

  @override
  String get upNext => 'आगे';

  @override
  String get deleteDownloadPrompt => 'डाउनलोड हटाएं?';

  @override
  String get deleteDownloadConfirmation =>
      'क्या आप वाकई इस फ़ाइल को हटाना चाहते हैं? इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get no => 'नहीं';

  @override
  String get yesDelete => 'हाँ, हटाएं';

  @override
  String get downloadPaused => 'डाउनलोड रुका हुआ';

  @override
  String get downloading => 'डाउनलोड हो रहा है';

  @override
  String get speed => 'गति';

  @override
  String get remaining => 'शेष';

  @override
  String get resume => 'फिर से शुरू करें';

  @override
  String get pause => 'रोकें';

  @override
  String get torrentContent => 'टोरेंट कंटेंट';

  @override
  String get audioTracks => 'ऑडियो ट्रैक';

  @override
  String get noAudioTracks => 'कोई ऑडियो ट्रैक नहीं मिला';

  @override
  String get subtitles => 'उपशीर्षक';

  @override
  String get options => 'विकल्प';

  @override
  String get noSubtitlesFound => 'कोई उपशीर्षक ट्रैक नहीं मिला';

  @override
  String get playbackSpeed => 'प्लेबैक स्पीड';

  @override
  String get subtitleOptions => 'उपशीर्षक विकल्प';

  @override
  String get hlsSubtitleWarning =>
      'इस प्लेटफॉर्म पर सक्रिय HLS प्लेयर पर बाहरी उपशीर्षक फाइलें समर्थಿತ नहीं हैं।';

  @override
  String get loadFromDevice => 'डिवाइस से लोड करें';

  @override
  String get syncDelay => 'सिंक / विलंब';

  @override
  String get styleSettings => 'स्टाइल सेटिंग्स';

  @override
  String get searchOnline => 'ऑनलाइन खोजें (उपशीर्षक खोज)';

  @override
  String get subtitleSync => 'उपशीर्षक सिंक';

  @override
  String get subtitleDelayWarning =>
      'सक्रिय प्लेबैक इंजन द्वारा उपशीर्षक विलंब समर्थित नहीं है।';

  @override
  String get resetDelay => 'विलंब रीसेट करें';

  @override
  String get subtitleStyles => 'उपशीर्षक स्टाइल';

  @override
  String get resetToDefault => 'डिफ़ॉल्ट पर रीसेट करें';

  @override
  String get fontSize => 'फ़ॉन्ट आकार';

  @override
  String get verticalPosition => 'लंबवत स्थिति';

  @override
  String get textColor => 'टेक्स्ट का रंग';

  @override
  String get backgroundColor => 'पृष्ठभूमि का रंग';

  @override
  String get backgroundOpacity => 'पृष्ठभूमि की अस्पष्टता';

  @override
  String get subtitleSearch => 'उपशीर्षक खोज';

  @override
  String get searchSubtitleNameHint => 'उपशीर्षक नाम खोजें...';

  @override
  String get enterSearchSubtitlePrompt =>
      'उपशीर्षक खोजने के लिए नाम दर्ज करें या खोजें।';

  @override
  String get noSubtitleResults => 'कोई परिणाम नहीं मिला। दूसरा प्रयास करें।';

  @override
  String get downloadingApplyingSubtitle =>
      'उपशीर्षक डाउनलोड और लागू किया जा रहा है...';

  @override
  String get failedToDownloadSubtitle => 'उपशीर्षक डाउनलोड करने में विफल।';

  @override
  String get failedToLoadSubtitles =>
      'उपशीर्षक लोड करने में विफल। कृपया पुन: प्रयास करें।';

  @override
  String get noReposFound => 'कोई रिपॉजिटरी या प्लगिन नहीं मिला';

  @override
  String get downloadAllProviders => 'सभी डाउनलोड करें';

  @override
  String get removeRepository => 'रिपॉजिटरी हटाएँ';

  @override
  String get addRepo => 'रिपॉजिटरी जोड़ें';

  @override
  String get extensionsNotInRepos => 'रिपॉजिटरी में नहीं एक्सटेंशन';

  @override
  String get noLongerInRepo => 'अब किसी भी रिपॉजिटरी में सूचीबद्ध नहीं है';

  @override
  String get addRepoToBrowse =>
      'प्लगिन ब्राउज़ करने और अपडेट करने के लिए एक रिपॉजिटरी जोड़ें';

  @override
  String get debugExtensions => 'डिबग एक्सटेंशन';

  @override
  String removeRepoConfirm(String repoName) {
    return '$repoName हटाएँ?';
  }

  @override
  String get removeRepoWarning =>
      'यह रिपॉजिटरी को हटा देगा और इसके सभी प्लगिन को अनइंस्टॉल कर देगा।';

  @override
  String get addRepository => 'रिपॉजिटरी जोड़ें';

  @override
  String get repoUrlOrShortcode => 'रिपॉजिटरी URL या शॉर्टकोड';

  @override
  String get assetPlugin => 'एसेट प्लगिन';

  @override
  String get installed => 'इंस्टॉल किया गया';

  @override
  String get repositories => 'रिपॉजिटरी';

  @override
  String get noExtensionsInstalled => 'कोई एक्सटेंशन इंस्टॉल नहीं है';

  @override
  String get browseRepositoriesToInstall =>
      'एक्सटेंशन खोजने और इंस्टॉल करने के लिए रिपॉजिटरी टैब देखें।';

  @override
  String get browseRepositories => 'रिपॉजिटरी ब्राउज़ करें';

  @override
  String get addRepoDescription =>
      'एक्सटेंशन प्लगइन खोजने और इंस्टॉल करने के लिए रिपॉजिटरी URL या शॉर्टकोड जोड़ें।';

  @override
  String updateTo(String version) {
    return '$version पर अपडेट करें';
  }

  @override
  String get install => 'इंस्टॉल करें';

  @override
  String get installFromThisRepository => 'इस रिपॉजिटरी से इंस्टॉल करें';

  @override
  String installFromThisRepositoryTitle(String pluginName) {
    return '$pluginName इस रिपॉजिटरी से इंस्टॉल करें?';
  }

  @override
  String installFromThisRepositoryMessage(
    String source,
    String version,
    String repoName,
  ) {
    return 'आपके पास मौजूद कॉपी $source से आई थी। यह उसकी जगह $repoName से संस्करण $version इंस्टॉल करेगा, और इसके बाद इसके अपडेट केवल $repoName से आएँगे।';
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
  String get error => 'त्रुटि';

  @override
  String get ok => 'ठीक है';

  @override
  String pluginSettings(String pluginName) {
    return '$pluginName सेटिंग्स';
  }

  @override
  String get movies => 'फिल्में';

  @override
  String get series => 'सीरीज';

  @override
  String get anime => 'एनीमे';

  @override
  String get liveStreams => 'लाइव स्ट्रीम';

  @override
  String get debug => 'डिबग';

  @override
  String extensionsUpdated(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सटेंशन अपडेट किए गए',
      one: '1 एक्सटेंशन अपडेट किया गया',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewRepositories(int count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$source में $count नई रिपॉजिटरी',
      one: '$source में 1 नई रिपॉजिटरी',
    );
    return '$_temp0';
  }

  @override
  String extensionsNewPlugins(int count, String repository) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$repository में $count नए प्लगिन',
      one: '$repository में 1 नया प्लगिन',
    );
    return '$_temp0';
  }

  @override
  String get invalidNavigation => 'अमान्य नेविगेशन। कृपया वापस जाएं।';

  @override
  String get startOver => 'शुरू से शुरू करें';

  @override
  String get goBack => 'पीछे जाएं';

  @override
  String get restartApp => 'ऐप पुनः आरंभ करें';

  @override
  String get resolving => 'समाधान हो रहा है...';

  @override
  String get downloaded => 'डाउनलोड किया गया';

  @override
  String get download => 'डाउनलोड करें';

  @override
  String get debugOnlyFeature => 'यह सुविधा केवल डिबग बिल्ड में उपलब्ध है';

  @override
  String get streamUrl => 'स्ट्रीम यूआरएल';

  @override
  String get play => 'चलाएं';

  @override
  String get verifyingSourceSize => 'स्रोत और आकार की पुष्टि की जा रही है...';

  @override
  String get fileSaveLocationNotification =>
      'फ़ाइल आपके डाउनलोड फ़ोल्डर में सहेजी जाएगी।';

  @override
  String get resumingPlayback => 'प्लेबैक फिर से शुरू हो रहा है';

  @override
  String pausedAt(String time) {
    return '$time पर रुका हुआ';
  }

  @override
  String resumesAutomatically(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेकंड में अपने आप फिर से शुरू हो जाएगा',
      one: '1 सेकंड में अपने आप फिर से शुरू हो जाएगा',
    );
    return '$_temp0';
  }

  @override
  String get resumeNow => 'अभी फिर से शुरू करें';

  @override
  String get playbackError => 'प्लेबैक त्रुटि';

  @override
  String get confirmClearHistory =>
      'क्या आप वाकई अपने वॉच हिस्ट्री से सभी आइटम हटाना चाहते हैं?';

  @override
  String seasonWithNumber(Object number) {
    return 'सीजन $number';
  }

  @override
  String get starting => 'शुरू हो रहा है...';

  @override
  String percentWatched(int percent) {
    return '$percent% देखा गया';
  }

  @override
  String get sub => 'सब';

  @override
  String get dub => 'डब';

  @override
  String playEpisode(String label, Object season, Object episode) {
    return '$label S$season E$episode';
  }

  @override
  String playEpisodeOnly(String label, int episode) {
    return '$label E$episode';
  }

  @override
  String get debugTools => 'डिबग टूल्स';

  @override
  String get playLocalVideo => 'स्थानीय वीडियो फ़ाइल चलाएं';

  @override
  String get playLocalVideoSubtitle => 'डिवाइस से कोई भी वीडियो चलाएं';

  @override
  String get streamUrlSubtitle => 'नेटवर्क यूआरएल से चलाएं';

  @override
  String get streamTorrent => 'टॉरेंट स्ट्रीम करें';

  @override
  String get streamTorrentSubtitle =>
      'चलाने के लिए एक स्थानीय टॉरेंट फ़ाइल चुनें';

  @override
  String get loadPluginFromAssets => 'एसेट से प्लगिन लोड करें';

  @override
  String get enterVideoUrlHint => 'वीडियो यूआरएल दर्ज करें (http, magnet, आदि)';

  @override
  String get networkStream => 'नेटवर्क स्ट्रीम';

  @override
  String removedFromHistory(String title) {
    return 'हिस्ट्री से $title हटा दिया गया';
  }

  @override
  String get custom => 'कस्टम';

  @override
  String get refreshingLiveStream => 'लाइव स्ट्रीम रीफ्रेश हो रहा है...';

  @override
  String get removeFromHistory => 'हिस्ट्री से हटाएं';

  @override
  String get live => 'लाइव';

  @override
  String get volume => 'आवाज़';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get brightness => 'ब्राइटनेस';

  @override
  String get fit => 'फिट';

  @override
  String get zoom => 'ज़ूम';

  @override
  String get stretch => 'स्ट्रेच';

  @override
  String titleWithParam(String title) {
    return 'शीर्षक: $title';
  }

  @override
  String sourceWithParam(String source) {
    return 'स्रोत: $source';
  }

  @override
  String sizeWithParam(String size) {
    return 'आकार: $size';
  }

  @override
  String usingInternalPlayerError(String error) {
    return 'त्रुटि: $error। आंतरिक प्लेयर का उपयोग किया जा रहा है।';
  }

  @override
  String externalPlayerCannotSendHeaders(String playerName, String headers) {
    return '$playerName $headers नहीं भेज सकता। आंतरिक प्लेयर का उपयोग किया जा रहा है।';
  }

  @override
  String playerNotDetected(String playerName) {
    return '$playerName का पता नहीं चला। आंतरिक प्लेयर शुरू हो रहा है।';
  }

  @override
  String seasonWithEpisodes(Object number, int count) {
    return 'सीजन $number ($count एपिसोड)';
  }

  @override
  String get cloudflare => 'क्लाउडफ़्लेयर';

  @override
  String get google => 'गूगल';

  @override
  String get adguard => 'एडगार्ड';

  @override
  String get dnsWatch => 'डीएनएस.वॉच';

  @override
  String get quad9 => 'क्वैड9';

  @override
  String get dnsSb => 'डीएनएस.एसबी';

  @override
  String get canadianShield => 'कैनेडियन शील्ड';

  @override
  String get tmdb => 'टीएमडीबी';

  @override
  String selectSourceForPlayer(String playerName) {
    return '$playerName के लिए स्रोत चुनें';
  }

  @override
  String get noPluginsInstalled => 'कोई प्लगिन इंस्टॉल नहीं है';

  @override
  String get noPluginsMessage =>
      'सामग्री ब्राउज़ और स्ट्रीम करने के लिए एक्सटेंशन इंस्टॉल करें।';

  @override
  String get goToExtensions => 'एक्सटेंशन पर जाएँ';

  @override
  String get availableSources => 'उपलब्ध स्रोत';

  @override
  String get seasons => 'सीजन';

  @override
  String get episodes => 'एपिसोड';

  @override
  String get selectSourceToPlay =>
      'कृपया खेलने के लिए ऊपर \'उपलब्ध स्रोत\' से एक स्रोत चुनें।';

  @override
  String episodeCountOnly(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एपिसोड',
      one: '1 एपिसोड',
    );
    return '$_temp0';
  }

  @override
  String get noEpisodesFound => 'कोई एपिसोड नहीं मिला';

  @override
  String get local => 'स्थानीय';

  @override
  String get remote => 'रिमोट';

  @override
  String get torrent => 'टोरेंट';

  @override
  String get unlock => 'अनलॉक';

  @override
  String get lock => 'लॉक';

  @override
  String get sources => 'स्रोत';

  @override
  String get tracks => 'ट्रैक';

  @override
  String get content => 'सामग्री';

  @override
  String get stats => 'आंकड़े';

  @override
  String get resize => 'आकार बदलें';

  @override
  String get next => 'अगला';

  @override
  String get previous => 'Previous';

  @override
  String get pip => 'पीआईपी';

  @override
  String get rotate => 'घुमाएं';

  @override
  String get windowed => 'विंडोड';

  @override
  String get fullscreen => 'फुलस्क्रीन';

  @override
  String get movieDetails => 'फिल्म विवरण';

  @override
  String get showDetails => 'शो विवरण';

  @override
  String get tagline => 'टैगलाइन';

  @override
  String get status => 'स्थिति';

  @override
  String get releaseDate => 'रिलीज़ की तारीख';

  @override
  String get firstAirDate => 'पहली एयर डेट';

  @override
  String get originalLanguage => 'मूल भाषा';

  @override
  String get originCountry => 'मूल देश';

  @override
  String get budgetLabel => 'बजट';

  @override
  String get revenueLabel => 'राजस्व';

  @override
  String get paused => 'रुका हुआ';

  @override
  String get watched => 'देखा गया';

  @override
  String get watching => 'देख रहे हैं';

  @override
  String get lastWatched => 'पिछली बार देखा गया';

  @override
  String get movie => 'फिल्म';

  @override
  String get tvShow => 'टीवी शो';

  @override
  String get failedToLoadContent => 'सामग्री लोड करने में विफल';

  @override
  String get director => 'निर्देशक';

  @override
  String get creator => 'निर्माता';

  @override
  String get showMore => 'अधिक दिखाएं';

  @override
  String get showLess => 'कम दिखाएं';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String seasonsCount(int count) {
    return '$count सीजन';
  }

  @override
  String get noInternetError => 'कोई इंटरनेट कनेक्शन नहीं';

  @override
  String get timeoutError =>
      'अनुरोध का समय समाप्त हो गया। कृपया पुन: प्रयास करें।';

  @override
  String get serverError => 'सर्वर त्रुटि। कृपया बाद में पुन: प्रयास करें।';

  @override
  String get contentNotFoundError => 'सामग्री नहीं मिली।';

  @override
  String get accessDeniedError => 'पहुंच अस्वीकृत। अपनी साख जांचें।';

  @override
  String get serviceUnavailableError =>
      'सर्वर अनुपलब्ध है। बाद में पुन: प्रयास करें।';

  @override
  String get generalError => 'कुछ गलत हो गया। कृपया पुन: प्रयास करें।';

  @override
  String get skip => 'छोड़ें';

  @override
  String get skipIntro => 'इंट्रो छोड़ें';

  @override
  String get skipOutro => 'आउट्रो छोड़ें';

  @override
  String get skipRecap => 'रीकैप छोड़ें';

  @override
  String get goLive => 'लाइव जाएं';

  @override
  String get dismiss => 'हटाएं';

  @override
  String get nextUp => 'आगे';

  @override
  String sourceAttempt(int index, int total) {
    return 'स्रोत $index का $total';
  }

  @override
  String get trying => 'कोशिश कर रहे हैं';

  @override
  String get failed => 'विफल';

  @override
  String get selected => 'चयनित';

  @override
  String get playing => 'चल रहा है';

  @override
  String get pending => 'पेंडिंग';

  @override
  String get openSubtitles => 'OpenSubtitles';

  @override
  String get subDl => 'SubDL';

  @override
  String get subSource => 'SubSource';

  @override
  String get unmeteredQualityPreference =>
      'Wi-Fi और वायर्ड गुणवत्ता प्राथमिकता';

  @override
  String get playerNotOnThisDevice => 'इस डिवाइस पर उपलब्ध नहीं';

  @override
  String get mobileQualityPreference => 'मोबाइल गुणवत्ता प्राथमिकता';

  @override
  String get anyNoPreference => 'कोई भी (कोई प्राथमिकता नहीं)';

  @override
  String get subtitleAccounts => 'उपशीर्षक खाते';

  @override
  String get accounts => 'खाते';

  @override
  String get notLoggedIn => 'लॉग इन नहीं है';

  @override
  String loggedInAs(String username) {
    return '$username के रूप में लॉग इन';
  }

  @override
  String get apiKeyConfigured => 'API कुंजी कॉन्फ़िगर की गई';

  @override
  String get keyNotSet => 'कुंजी सेट नहीं है';

  @override
  String get testConnection => 'कनेक्शन का परीक्षण करें';

  @override
  String get connectedSuccessfully => 'सफलतापूर्वक जुड़ा';

  @override
  String get connectionFailed => 'कनेक्शन विफल रहा';

  @override
  String get username => 'उपयोगकर्ता नाम';

  @override
  String get password => 'पासवर्ड';

  @override
  String get noAccountRegister => 'खाता नहीं है? यहाँ पंजीकरण करें';

  @override
  String get apiKey => 'API कुंजी';

  @override
  String get email => 'ईमेल';

  @override
  String get fetchMyApiKey => 'मेरी API कुंजी प्राप्त करें';

  @override
  String get keyVerified => 'कुंजी सत्यापित';

  @override
  String get invalidApiKey => 'अमान्य API कुंजी';

  @override
  String get openSubtitlesAuthSubtitle =>
      'उच्च सीमाओं और विज्ञापन-मुक्त उपशीर्षक के लिए अपने खाते के क्रेडेंशियल दर्ज करें।';

  @override
  String get subDlAuthSubtitle =>
      'अपनी SubDL API कुंजी सीधे दर्ज करें, या नीचे अपने खाते के क्रेडेंशियल का उपयोग करके इसे प्राप्त करें।';

  @override
  String get orFetchViaAccount => 'या खाते के माध्यम से प्राप्त करें';

  @override
  String get subSourceAuthSubtitle =>
      'SubSource बिना किसी अतिरिक्त सेटिंग के काम करता है, लेकिन बेहतर विश्वसनीयता के लिए आप डिफ़ॉल्ट को ओवरराइड करने के लिए एक व्यक्तिगत आधिकारिक API कुंजी जोड़ सकते हैं।';

  @override
  String get apiKeyOptionalOverride => 'API कुंजी (वैकल्पिक ओवरराइड)';

  @override
  String get enterKeyToOverrideDefault =>
      'डिफ़ॉल्ट को ओवरराइड करने के लिए कुंजी दर्ज करें';

  @override
  String get getApiKeyFromProfile =>
      'SubSource प्रोफ़ाइल से अपनी API कुंजी प्राप्त करें';

  @override
  String get qualityNotGuaranteed =>
      'गुणवत्ता की गारंटी नहीं है। स्रोत इसी पसंद के अनुसार क्रमबद्ध होते हैं, और कई गुणवत्ताओं वाली स्ट्रीम इसी गुणवत्ता में या इससे नीचे की सबसे नज़दीकी गुणवत्ता में चलती है। प्लेबैक इस पर निर्भर करता है कि प्रदाता वास्तव में क्या देता है।';

  @override
  String get keepSourcesOriginalOrder => 'स्रोतों को मूल क्रम में रखें';

  @override
  String get openLink => 'लिंक खोलें';

  @override
  String get diagnostics => 'डायग्नोस्टिक्स';

  @override
  String get viewLogs => 'लॉग देखें';

  @override
  String get viewLogsSubtitle => 'एप्लिकेशन गतिविधि और त्रुटियां देखें';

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
  String get showRotate => 'घुमाने का बटन';

  @override
  String get showPlaybackSpeed => 'Playback speed button';

  @override
  String get showVolume => 'आवाज़ का बटन';

  @override
  String get showEpisodeNavigation => 'पिछले / अगले एपिसोड के बटन';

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
  String get playerPreparingTorrent => 'टोरेंट तैयार हो रहा है…';

  @override
  String playerTorrentPeers(
    int connected,
    int total,
    String speed,
    String loaded,
  ) {
    return '$connected/$total पीयर · $speed · $loaded लोड हुआ';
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
  String get playerSourceReachable => 'उपलब्ध';

  @override
  String get playerReasonStreamEndedBeforePlaying =>
      'stream ended before it played';

  @override
  String playerFinished(String title) {
    return 'आपने $title पूरा कर लिया';
  }

  @override
  String get playerReconnecting => 'फिर से कनेक्ट हो रहा है…';

  @override
  String get playerWaitingForNetwork => 'नेटवर्क की प्रतीक्षा हो रही है…';

  @override
  String get playerSpeedNormal => 'Normal';

  @override
  String get torrentStats => 'Torrent stats';

  @override
  String get original => 'Original';

  @override
  String playerCouldNotReadTracks(String error) {
    return 'ट्रैक पढ़े नहीं जा सके: $error';
  }

  @override
  String playerTrackNumber(int id) {
    return 'ट्रैक $id';
  }

  @override
  String get subtitleDelay => 'उपशीर्षक विलंब';

  @override
  String get playerSourceRestoredPrevious =>
      'That source would not play. Restored the previous one.';

  @override
  String get playerTorrentFileNotReady =>
      'That file is not ready to stream yet.';

  @override
  String get torrentFiles => 'टॉरेंट फ़ाइलें';

  @override
  String get audio => 'ऑडियो';

  @override
  String get noAudioTracksReported => 'कोई ऑडियो ट्रैक रिपोर्ट नहीं हुआ';

  @override
  String get loadSubtitleFile => 'उपशीर्षक फ़ाइल लोड करें';

  @override
  String get searchSubtitlesOnline => 'ऑनलाइन खोजें';

  @override
  String get searchOnlineSubtitles => 'ऑनलाइन उपशीर्षक खोजें';

  @override
  String get subtitleLanguage => 'उपशीर्षक भाषा';

  @override
  String get subtitleDownloadFailed =>
      'यह उपशीर्षक डाउनलोड नहीं हो सका। कोई और परिणाम आज़माएँ।';

  @override
  String subtitleSearchFailed(String error) {
    return 'खोज विफल: $error';
  }

  @override
  String get subtitleSearchPrompt => 'उपशीर्षक खोजने के लिए कोई शीर्षक खोजें।';

  @override
  String get noSubtitlesFoundTryAnother =>
      'कोई उपशीर्षक नहीं मिला। कोई और शीर्षक या भाषा आज़माएँ।';

  @override
  String get seedsPeers => 'Seeds / Peers';

  @override
  String get subtitleAppearanceNote =>
      'Changes show at once. While a video plays, Subtitle style in the player\'s Subtitles tab changes them too.';

  @override
  String get textSize => 'टेक्स्ट का आकार';

  @override
  String get subtitleTextColour => 'टेक्स्ट का रंग';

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
  String get colorWhite => 'सफ़ेद';

  @override
  String get colorYellow => 'पीला';

  @override
  String get colorCyan => 'सियान';

  @override
  String get colorGreen => 'हरा';

  @override
  String get colorMagenta => 'मैजेंटा';

  @override
  String get colorRed => 'लाल';

  @override
  String get colorBlack => 'काला';

  @override
  String get colorDarkGrey => 'गहरा स्लेटी';

  @override
  String get subtitleStyle => 'उपशीर्षक शैली';

  @override
  String subtitleStyleSummary(int size, String color) {
    return '$size · $color';
  }

  @override
  String get subtitleBackgroundOpacity => 'पृष्ठभूमि की अपारदर्शिता';

  @override
  String get subtitleOutline => 'आउटलाइन';

  @override
  String get subtitleOutlineNone => 'कोई नहीं';

  @override
  String get subtitleOutlineThin => 'पतली';

  @override
  String get subtitleOutlineNormal => 'सामान्य';

  @override
  String get subtitleOutlineThick => 'मोटी';

  @override
  String get subtitlePosition => 'स्थिति';

  @override
  String get subtitlePositionBottom => 'नीचे';

  @override
  String subtitlePositionRaised(int percent) {
    return '+$percent%';
  }

  @override
  String get subtitleBold => 'बोल्ड';

  @override
  String get subtitleFont => 'फ़ॉन्ट';

  @override
  String get subtitleFontDefault => 'डिफ़ॉल्ट';

  @override
  String get subtitleFontSerif => 'सेरिफ़';

  @override
  String get subtitleFontMonospace => 'मोनोस्पेस';

  @override
  String get subtitleTextOpacity => 'टेक्स्ट की अपारदर्शिता';

  @override
  String subtitlePercent(int percent) {
    return '$percent%';
  }

  @override
  String get subtitleEncoding => 'एन्कोडिंग';

  @override
  String get subtitleEncodingAuto => 'स्वतः';

  @override
  String get subtitleEncodingCentralEuropean => 'मध्य यूरोपीय';

  @override
  String get subtitleEncodingCyrillic => 'सिरिलिक';

  @override
  String get subtitleEncodingWestern => 'पश्चिमी';

  @override
  String get subtitleEncodingGreek => 'यूनानी';

  @override
  String get subtitleEncodingTurkish => 'तुर्की';

  @override
  String get subtitleEncodingHebrew => 'हिब्रू';

  @override
  String get subtitleEncodingArabic => 'अरबी';

  @override
  String get subtitleEncodingBaltic => 'बाल्टिक';

  @override
  String get subtitleEncodingVietnamese => 'वियतनामी';

  @override
  String get subtitleNextTime => 'अगली बार प्लेयर खुलने पर';

  @override
  String get subtitleNextTimeNote =>
      'ये उपशीर्षक फ़ाइलों पर तुरंत लागू होते हैं, और वीडियो के अंदर के उपशीर्षकों पर अगली बार प्लेयर खुलने पर।';

  @override
  String get resetSubtitleStyle => 'उपशीर्षक शैली रीसेट करें';

  @override
  String get stepperDecrease => 'घटाएँ';

  @override
  String get stepperIncrease => 'बढ़ाएँ';

  @override
  String get playerNowPlaying => 'अभी चल रहा है';

  @override
  String get playerQualityFilterDropped =>
      'आपकी गुणवत्ता प्राथमिकता से कोई स्रोत नहीं मिला, इसलिए सभी स्रोत दिखाए गए हैं।';

  @override
  String playerSeeders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीडर',
      one: '1 सीडर',
    );
    return '$_temp0';
  }

  @override
  String get playerFiles => 'फ़ाइलें';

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
    return '$count मिनट';
  }

  @override
  String get audioDelay => 'ऑडियो विलंब';

  @override
  String get subtitleSearchTitleFallback =>
      'इस शीर्षक की ID से कुछ नहीं मिला। इसके बदले शीर्षक से मिले परिणाम दिखाए गए हैं।';

  @override
  String get subtitleSearchSeasonFallback =>
      'इस एपिसोड के लिए कोई उपशीर्षक नहीं मिला। ये पूरे सीजन के हैं, इसलिए फ़ाइल के नाम में एपिसोड नंबर जाँच लें।';

  @override
  String get sourcesSearching => 'स्क्रैपर खोजे जा रहे हैं…';

  @override
  String get sourcesEmptyFiltered =>
      'मौजूदा फ़िल्टर से कोई लिंक मेल नहीं खाता।';

  @override
  String get sourcesEmptyNoTmdbId =>
      'इस टाइटल की TMDB ID नहीं है। \'Search manually\' से डालें।';

  @override
  String get sourcesEmptyNoScrapers =>
      'कोई स्क्रैपर चालू नहीं है। \'Nuvio Plugins\' में एक जोड़ें।';

  @override
  String get sourcesEmptyAllFailed =>
      'सभी स्क्रैपर विफल रहे। अपना कनेक्शन जाँचें या स्क्रैपर अपडेट करें।';

  @override
  String sourcesEmptySomeFailed(int failed, int total) {
    return 'कोई लिंक नहीं मिला। $total में से $failed स्क्रैपर विफल रहे।';
  }

  @override
  String get sourcesEmptyNothingFound =>
      'आपके किसी भी स्क्रैपर के पास यह टाइटल नहीं है।';

  @override
  String get subtitleDefault => 'डिफ़ॉल्ट रूप से उपशीर्षक';

  @override
  String get subtitleDefaultAuto => 'स्वतः';

  @override
  String get subtitleDefaultAutoDetail =>
      'वीडियो उसी उपशीर्षक के साथ शुरू होता है जो उसका स्रोत चुनता है; स्रोत में उपलब्ध होने पर आपकी उपशीर्षक भाषा को प्राथमिकता दी जाती है।';

  @override
  String get subtitleDefaultOffDetail =>
      'वीडियो बिना किसी उपशीर्षक के शुरू होता है। आप प्लेयर के उपशीर्षक मेन्यू से इसे कभी भी चालू कर सकते हैं।';

  @override
  String get audioLanguage => 'ऑडियो भाषा';

  @override
  String get audioLanguageAuto => 'स्वतः';

  @override
  String get audioLanguageAutoDetail =>
      'वीडियो उसी ऑडियो के साथ शुरू होता है जो उसका स्रोत चुनता है।';

  @override
  String get networkBuffer => 'नेटवर्क बफ़र';

  @override
  String get networkBufferSubtitle =>
      'स्ट्रीम का कितना हिस्सा मेमोरी में रखा जाए। बड़ा बफ़र सीक को आसान बनाता है और कमज़ोर कनेक्शन को संभालता है, पर मेमोरी ज़्यादा लेता है।';

  @override
  String get selectNetworkBuffer => 'नेटवर्क बफ़र चुनें';

  @override
  String playerGettingLinks(String plugin) {
    return '$plugin से लिंक लिए जा रहे हैं…';
  }

  @override
  String get playerSourceChecking => 'जाँच हो रही है…';

  @override
  String get playerSourceOpening => 'खुल रहा है…';

  @override
  String get playerSourceNotChecked => 'जाँचा नहीं गया';

  @override
  String get playerReasonNoAnswer => 'लिंक से कोई जवाब नहीं मिला';

  @override
  String get playerSourceUnplayable => 'चल नहीं सका';

  @override
  String get playerSourceCannotSeek => 'सीक नहीं हो सकता';

  @override
  String get playerSourceNotVideo => 'वीडियो नहीं';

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
  String get searchNuvioSeriesFailed => 'इस सीरीज के एपिसोड लोड नहीं हो सके';

  @override
  String get cloudStreamExtensions => 'CloudStream एक्सटेंशन';

  @override
  String get cloudStreamExtensionsSubtitle =>
      'CloudStream (.cs3) एक्सटेंशन इंस्टॉल और प्रबंधित करें';

  @override
  String get cloudStreamOn =>
      'इंस्टॉल किए गए एक्सटेंशन के प्रोवाइडर होम, खोज और प्रोवाइडर सूची में दिखते हैं।';

  @override
  String get cloudStreamOff =>
      'बंद: कोई CloudStream एक्सटेंशन लोड नहीं होता, और उनके प्रोवाइडर हर जगह छिपे रहते हैं। कुछ भी अनइंस्टॉल नहीं होता।';

  @override
  String get cloudStreamCheckUpdates => 'अपडेट जांचें';

  @override
  String cloudStreamCheckUpdatesCount(int count) {
    return 'अपडेट जांचें ($count)';
  }

  @override
  String get cloudStreamChecking => 'जांच हो रही है…';

  @override
  String get cloudStreamAddRepositoryTitle => 'CloudStream रिपॉज़िटरी जोड़ें';

  @override
  String get cloudStreamAddRepositoryMessage =>
      'रिपॉज़िटरी URL (repo.json), प्लगइन सूची URL (plugins.json) या cloudstreamrepo:// लिंक पेस्ट करें, या megarepo जैसा शॉर्टकोड डालें।';

  @override
  String get cloudStreamAdd => 'जोड़ें';

  @override
  String cloudStreamRepositoryAdded(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name जोड़ा गया · $count एक्सटेंशन',
      one: '$name जोड़ा गया · 1 एक्सटेंशन',
    );
    return '$_temp0';
  }

  @override
  String cloudStreamCouldNotAdd(String error) {
    return 'रिपॉज़िटरी नहीं जोड़ी जा सकी: $error';
  }

  @override
  String get cloudStreamUpToDate => 'सब कुछ अप टू डेट है';

  @override
  String cloudStreamUpdatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपडेट उपलब्ध',
      one: '1 अपडेट उपलब्ध',
    );
    return '$_temp0';
  }

  @override
  String cloudStreamCouldNotCheck(String names) {
    return '$names की जांच नहीं हो सकी';
  }

  @override
  String cloudStreamCouldNotCheckRepository(String name, String error) {
    return '$name की जांच नहीं हो सकी: $error';
  }

  @override
  String get cloudStreamRemove => 'हटाएं';

  @override
  String cloudStreamCouldNotRemove(String name, String error) {
    return '$name नहीं हटाया जा सका: $error';
  }

  @override
  String get cloudStreamNoRepositories => 'अभी कोई रिपॉज़िटरी नहीं';

  @override
  String cloudStreamRepositorySummary(int count, int installed) {
    return '$count एक्सटेंशन · $installed इंस्टॉल';
  }

  @override
  String get cloudStreamLastCheckFailed => 'पिछली जांच विफल';

  @override
  String get cloudStreamRefreshRepository => 'रिपॉज़िटरी रीफ़्रेश करें';

  @override
  String cloudStreamProviders(String names) {
    return 'प्रोवाइडर: $names';
  }

  @override
  String cloudStreamCouldNotLoad(String error) {
    return 'लोड नहीं हो सका: $error';
  }

  @override
  String get cloudStreamUpdate => 'अपडेट करें';

  @override
  String get cloudStreamUninstall => 'अनइंस्टॉल करें';

  @override
  String cloudStreamInstalled(String name) {
    return '$name इंस्टॉल किया गया';
  }

  @override
  String cloudStreamUpdated(String name) {
    return '$name अपडेट किया गया';
  }

  @override
  String cloudStreamUninstalled(String name) {
    return '$name हटाया गया';
  }

  @override
  String cloudStreamInstalledNotLoading(String name, String error) {
    return '$name इंस्टॉल है, लेकिन लोड नहीं होता: $error';
  }

  @override
  String cloudStreamFailed(String error) {
    return 'विफल: $error';
  }

  @override
  String get cloudStreamStatusDown => 'बंद';

  @override
  String get cloudStreamStatusSlow => 'धीमा';

  @override
  String get cloudStreamStatusBeta => 'बीटा';

  @override
  String get clearanceVerify => 'सत्यापित करें';

  @override
  String checksCheckingAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साइटों की अपने आप जाँच हो रही है…',
      one: '1 साइट की अपने आप जाँच हो रही है…',
    );
    return '$_temp0';
  }

  @override
  String checksNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साइटों को आपकी ज़रूरत है',
      one: '1 साइट को आपकी ज़रूरत है',
    );
    return '$_temp0';
  }

  @override
  String checksCleared(int count) {
    return '$count की जाँच पूरी';
  }

  @override
  String checksChecking(int count) {
    return '$count की जाँच जारी';
  }

  @override
  String checksFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count की जाँच नहीं हो सकी',
      one: '1 की जाँच नहीं हो सकी',
    );
    return '$_temp0';
  }

  @override
  String checksOpening(String site) {
    return '$site की जाँच खोली जा रही है…';
  }

  @override
  String get checksVerifyAll => 'सभी सत्यापित करें';

  @override
  String get checksShow => 'साइटें दिखाएं';

  @override
  String get checksHide => 'साइटें छिपाएं';

  @override
  String checkStateChecking(int seconds) {
    return 'अपने आप जाँच हो रही है… $seconds सेकंड';
  }

  @override
  String get checkStateNeedsYou => 'आपसे एक छोटी जाँच चाहिए';

  @override
  String checkStateOpening(int seconds) {
    return 'जाँच खोली जा रही है… $seconds सेकंड';
  }

  @override
  String get checkStateCleared => 'जाँच पूरी हुई';

  @override
  String get checkStateSearchingAgain =>
      'जाँच पूरी हुई · फिर से खोजा जा रहा है…';

  @override
  String get checkStateUnreachable => 'साइट तक नहीं पहुँच सके';

  @override
  String get checkStateBlocked => 'साइट ने रोक दिया; बिना वीपीएन के कोशिश करें';

  @override
  String checkStateSentElsewhere(String host) {
    return 'ब्राउज़र को $host पर भेज देती है; एक्सटेंशन को अपडेट करने की ज़रूरत हो सकती है';
  }

  @override
  String get checkStateStillNotCleared => 'जाँच अब भी पूरी नहीं हुई';

  @override
  String get checkStateOutdated =>
      'इस साइट की जाँच पूरी करने के लिए Android System WebView अपडेट करें';

  @override
  String get checkStateTooOld =>
      'इस डिवाइस का ब्राउज़र इस साइट की जाँच के लिए बहुत पुराना है';

  @override
  String get checkStateIneffective =>
      'जाँच पूरी हो गई, पर यह साइट अब भी SkyStream को मना कर रही है। कुछ मिनटों में फिर कोशिश होगी।';

  @override
  String get checkStateKeepsAsking =>
      'यह साइट बार-बार जाँच माँग रही है। बाद में या बिना वीपीएन के कोशिश करें।';

  @override
  String get checkUpdateWebView => 'अपडेट करें';

  @override
  String get checkAskAgain => 'फिर से पूछें';

  @override
  String get checkQuietNote => 'अपने-आप नहीं खुलेगा';

  @override
  String checkMovedFrom(String site) {
    return 'पहले $site पर थी';
  }

  @override
  String get checkCloudStreamExtension => 'एक CloudStream एक्सटेंशन';

  @override
  String checkLineChecking(String site, int seconds) {
    return '$site की अपने आप जाँच हो रही है… $seconds सेकंड';
  }

  @override
  String checkLineNeedsYou(String site) {
    return '$site को एक छोटी जाँच चाहिए';
  }

  @override
  String get extensionSheetCantShow =>
      'यह हिस्सा अभी SkyStream में नहीं दिखाया जा सकता।';

  @override
  String get extensionSheetClose => 'बंद करें';

  @override
  String get extensionSheetForceClose => 'ज़बरदस्ती बंद करें';

  @override
  String get extensionSheetMore => 'और';

  @override
  String extensionSheetError(String error) {
    return 'एक्सटेंशन ने इसे स्वीकार नहीं किया: $error';
  }

  @override
  String get extensionCopied => 'कॉपी हो गया';

  @override
  String get extensionOpenLink => 'लिंक खोलें';

  @override
  String get cloudStreamSettings => 'सेटिंग्स';

  @override
  String get cloudStreamSettingsApplying => 'सेटिंग्स लागू की जा रही हैं…';

  @override
  String cloudStreamSettingsApplied(String name) {
    return '$name की सेटिंग्स लागू हो गईं';
  }

  @override
  String cloudStreamSettingsFailed(String name, String error) {
    return '$name की सेटिंग्स नहीं खुल सकीं: $error';
  }

  @override
  String cloudStreamSettingsApplyFailed(String name, String error) {
    return '$name की सेटिंग्स सहेजी गईं, पर यह फिर से लोड नहीं हुआ: $error';
  }

  @override
  String get cloudStreamSupport => 'समर्थन';

  @override
  String cloudStreamSupportFailed(String name, String error) {
    return '$name के संदेश नहीं खुल सके: $error';
  }

  @override
  String cloudStreamSettingsStopped(String name, String error) {
    return '$name की सेटिंग्स बंद हो गईं: $error';
  }

  @override
  String get swipeAgainToBoost =>
      '100% से आगे ले जाने के लिए फिर से ऊपर स्वाइप करें';

  @override
  String get showStatusOngoing => 'जारी';

  @override
  String get showStatusCompleted => 'पूर्ण';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String episodeAirsOn(String date) {
    return '$date को प्रसारण';
  }

  @override
  String seasonNumberAndName(Object number, String name) {
    return 'सीजन $number: $name';
  }

  @override
  String castLine(String names) {
    return 'कलाकार: $names';
  }

  @override
  String get actorRoleMain => 'मुख्य';

  @override
  String get actorRoleSupporting => 'सहायक';

  @override
  String get actorRoleBackground => 'गौण';

  @override
  String get playerQuality => 'गुणवत्ता';

  @override
  String get playerQualityAuto => 'स्वतः';

  @override
  String playerQualityAutoPlaying(String height) {
    return 'स्वतः · $height';
  }

  @override
  String get networkBufferAuto => 'स्वतः (सुझाया गया)';

  @override
  String get networkBufferAutoHint =>
      'हर वीडियो के लिए उसके बिटरेट और इस डिवाइस की मेमोरी के हिसाब से तय होता है।';

  @override
  String get devQoeLog => 'QoE लॉग';

  @override
  String get devQoeLogSubtitle => 'प्लेबैक के समय ऐप लॉग में लिखता है';

  @override
  String get playerGoLive => 'लाइव पर जाएँ';

  @override
  String playerBehindLive(String time) {
    return 'लाइव से $time पीछे';
  }

  @override
  String get providerSelectorSearchHint => 'प्रदाता खोजें…';

  @override
  String providerSelectorNoMatch(String query) {
    return '\"$query\" से कोई प्रदाता मेल नहीं खाता।';
  }

  @override
  String get categories => 'श्रेणियाँ';

  @override
  String categorySearchHint(String category) {
    return '$category में खोजें';
  }

  @override
  String get categorySort => 'क्रम';

  @override
  String get categoryReset => 'रीसेट करें';

  @override
  String get categoryEmpty => 'यहाँ अभी कुछ नहीं है';

  @override
  String get categoryEmptyHint => 'दूसरे फ़िल्टर या दूसरी खोज आज़माएँ।';

  @override
  String get categoryLoadFailed => 'यह श्रेणी लोड नहीं हो सकी';

  @override
  String get categoryLoadMoreFailed => 'और शीर्षक लोड नहीं हो सके';

  @override
  String get sync => 'सिंक';

  @override
  String get syncOffSubtitle =>
      'बंद - कंटिन्यू वॉचिंग और बुकमार्क इसी डिवाइस पर रहते हैं';

  @override
  String syncOnSubtitle(String time) {
    return 'चालू - आख़िरी सिंक $time';
  }

  @override
  String get syncNotYet => 'अभी नहीं';

  @override
  String get syncIntro =>
      'कंटिन्यू वॉचिंग और बुकमार्क अपने सभी डिवाइस पर एक जैसे रखें। एक ही सिंक कोड वाले डिवाइस इन्हें साझा करते हैं।';

  @override
  String get syncStart => 'सिंक शुरू करें';

  @override
  String get syncCodeHint => 'सिंक कोड';

  @override
  String get syncJoin => 'जुड़ें';

  @override
  String get syncUnknownCode => 'यह कोड नहीं मिला। जाँचकर फिर कोशिश करें।';

  @override
  String get syncPairBody =>
      'टीवी पर आसान: यहाँ पिन दिखाएँ, फिर पहले से सिंक हो रहे डिवाइस पर उसे स्कैन करें या डालें।';

  @override
  String get syncShowPin => 'पिन दिखाएँ';

  @override
  String get syncPinExpired => 'पिन की समय-सीमा ख़त्म हो गई। नया पिन दिखाएँ।';

  @override
  String get syncCodeNote =>
      'इसे अपने तक रखें: जिसके पास यह कोड है, वह आपका कंटिन्यू वॉचिंग और बुकमार्क देख सकता है।';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get syncAddDevice => 'डिवाइस जोड़ें';

  @override
  String get syncAddDeviceBody => 'दूसरे डिवाइस पर दिख रहा पिन डालें।';

  @override
  String get syncPinHint => 'पिन';

  @override
  String get syncAdd => 'जोड़ें';

  @override
  String get syncDeviceAdded => 'डिवाइस जुड़ गया। कुछ ही देर में सिंक होगा।';

  @override
  String get syncPinNotFound =>
      'यह पिन नहीं मिला या उसकी समय-सीमा ख़त्म हो गई।';

  @override
  String get syncStop => 'इस डिवाइस पर सिंक बंद करें';

  @override
  String syncFailed(String error) {
    return 'सिंक नहीं हो सका: $error';
  }

  @override
  String get syncDevicesTitle => 'इस सिंक में डिवाइस';

  @override
  String get syncDevicesNote =>
      'कोई डिवाइस मुख्य नहीं है: इनमें से कोई भी नया डिवाइस जोड़ सकता है या सिंक बंद कर सकता है।';

  @override
  String get syncThisDevice => 'यह डिवाइस';

  @override
  String get syncForget => 'सूची से हटाएँ';

  @override
  String get profilesTitle => 'कौन देख रहा है?';

  @override
  String get profileAdd => 'प्रोफ़ाइल जोड़ें';

  @override
  String get profileManage => 'प्रोफ़ाइल प्रबंधित करें';

  @override
  String get profileDone => 'हो गया';

  @override
  String get profileEditTitle => 'प्रोफ़ाइल बदलें';

  @override
  String get profileNewTitle => 'नई प्रोफ़ाइल';

  @override
  String get profileName => 'नाम';

  @override
  String get profileDefaultName => 'मैं';

  @override
  String get profilePicture => 'प्रोफ़ाइल चित्र';

  @override
  String get profilePinLock => 'पिन लॉक';

  @override
  String get profilePinOffHint =>
      'इस डिवाइस पर कोई भी यह प्रोफ़ाइल खोल सकता है।';

  @override
  String get profilePinOnHint =>
      'इस प्रोफ़ाइल पर जाते समय और ऐप खुलने पर 4 अंकों का पिन पूछा जाता है।';

  @override
  String get profileSetPin => 'पिन सेट करें';

  @override
  String get profileChangePin => 'पिन बदलें';

  @override
  String get profileRemovePin => 'पिन हटाएँ';

  @override
  String profileEnterPin(String name) {
    return '$name का पिन डालें';
  }

  @override
  String get profileNewPin => '4 अंकों का पिन चुनें';

  @override
  String get profileWrongPin => 'गलत पिन। फिर कोशिश करें।';

  @override
  String get profileSave => 'सहेजें';

  @override
  String get profileCancel => 'रद्द करें';

  @override
  String get profileDelete => 'प्रोफ़ाइल हटाएँ';

  @override
  String profileDeleteConfirm(String name) {
    return '$name को हटाएँ? उनका कंटिन्यू वॉचिंग और बुकमार्क हर सिंक डिवाइस से हट जाएँगे।';
  }

  @override
  String get profileSwitch => 'प्रोफ़ाइल बदलें';

  @override
  String profilesSettingsSubtitle(String name) {
    return '$name · प्रोफ़ाइल बदलें, जोड़ें या संपादित करें';
  }

  @override
  String get profileUnlock => 'अनलॉक करें';

  @override
  String get trackerNotInBuild => 'इस बिल्ड में उपलब्ध नहीं';

  @override
  String get volumeLevelling => 'वॉल्यूम संतुलन';

  @override
  String get volumeLevellingOn =>
      'चालू - धीमी आवाज़ वाले एपिसोड तेज़ होते हैं, तेज़ दृश्य काबू में रहते हैं';

  @override
  String get volumeLevellingOff => 'बंद - हर वीडियो अपनी आवाज़ में चलता है';

  @override
  String get cloudStreamRepoLinkTitle => 'यह रिपॉज़िटरी जोड़ें?';

  @override
  String get cloudStreamRepoLinkMessage =>
      'एक लिंक इस CloudStream रिपॉज़िटरी को जोड़ना चाहता है। केवल उन्हीं रिपॉज़िटरी को जोड़ें जिन पर आपको भरोसा है: उनके एक्सटेंशन ऐप के अंदर चलते हैं।';

  @override
  String cloudStreamRepoLinkAlreadyAdded(String name) {
    return '$name पहले से जोड़ा हुआ है';
  }

  @override
  String get profileAskAtLaunch => 'ऐप खुलने पर पूछें कौन देख रहा है';

  @override
  String get profileAskAtLaunchOn =>
      'चालू - ऐप खुलने पर हर बार प्रोफ़ाइल चुनें';

  @override
  String get profileAskAtLaunchOff =>
      'बंद - ऐप इस डिवाइस की पिछली प्रोफ़ाइल पर खुलता है';

  @override
  String get skyStreamDev => 'SkyStream Dev';

  @override
  String get skyStreamDevSubtitle =>
      'CS Asian द्वारा बदला गया · सोर्स GitHub पर';

  @override
  String get originalDeveloper => 'मूल डेवलपर';

  @override
  String get skyStreamDevLegalese =>
      'SkyStream Dev, SkyStream का बदला हुआ वर्शन है, जिसे CS Asian ने नवंबर 2026 से उसी लाइसेंस के तहत बदला है। इसका सोर्स कोड github.com/Latrixz/skystream-dev पर है।';

  @override
  String get syncScan => 'QR कोड स्कैन करें';

  @override
  String get syncScanBody =>
      'पहले से सिंक हो रहे डिवाइस पर सेटिंग्स > सिंक खोलें, फिर उस पर दिख रहा QR कोड स्कैन करें।';

  @override
  String get syncScanPinBody =>
      'अगर दूसरा डिवाइस पिन दिखा रहा है, तो उसका QR कोड स्कैन करें या पिन डालें।';

  @override
  String get syncScanHint =>
      'कैमरे को दूसरे डिवाइस के सिंक पेज के QR कोड की ओर रखें।';

  @override
  String get syncScanWrong => 'यह SkyStream का सिंक कोड नहीं है।';

  @override
  String get syncScanDenied =>
      'स्कैन करने के लिए SkyStream को कैमरा चाहिए। सिस्टम सेटिंग्स में अनुमति दें या कोड टाइप करें।';

  @override
  String get syncScanNoCamera =>
      'कैमरा उपलब्ध नहीं है। इसके बजाय कोड या पिन टाइप करें।';

  @override
  String get syncScanOpenSettings => 'सेटिंग्स खोलें';

  @override
  String get syncScanSame => 'यह यही सिंक है। यह डिवाइस पहले से इसमें है।';

  @override
  String get syncScanOther =>
      'यह डिवाइस पहले से किसी और सिंक में है। पहले यहाँ सिंक बंद करें, फिर दोबारा स्कैन करें।';

  @override
  String get syncScanPinFirst =>
      'वह डिवाइस अभी सिंक नहीं हो रहा। पहले यहाँ सिंक शुरू करें, फिर उसका पिन दोबारा स्कैन करें।';

  @override
  String get syncOr => 'या';

  @override
  String get syncFirstTitle => 'पहला डिवाइस';

  @override
  String get syncFirstBody =>
      'अभी कहीं सिंक नहीं हो रहा? यहाँ शुरू करें, फिर अपने बाकी डिवाइस जोड़ें।';

  @override
  String get syncAnotherTitle => 'अपने बाकी डिवाइस से जुड़ें';

  @override
  String get syncPinBody =>
      'पहले से सिंक हो रहे डिवाइस पर सेटिंग्स > सिंक खोलकर इसे स्कैन करें, या डिवाइस जोड़ें में पिन डालें।';

  @override
  String get syncStatusTitle => 'यह डिवाइस';

  @override
  String get syncShowQrBody =>
      'दूसरे डिवाइस पर सेटिंग्स > सिंक खोलकर इसे स्कैन करें, या कोड टाइप करें।';

  @override
  String get downloadStreamOnly => 'केवल स्ट्रीमिंग - डाउनलोड नहीं हो सकता';

  @override
  String get downloadStreamOnlyBody =>
      'यह स्रोत केवल स्ट्रीम करता है: इसका वीडियो फ़ाइल के बजाय कई छोटे टुकड़ों में आता है। कोई अन्य स्रोत आज़माएँ।';

  @override
  String get downloadNoAnswer =>
      'इस स्रोत ने डाउनलोड के लिए फ़ाइल नहीं दी, या अभी जवाब नहीं दे रहा। कोई अन्य स्रोत आज़माएँ।';

  @override
  String get downloadLive => 'यह लाइव प्रसारण है, जिसे सहेजा नहीं जा सकता।';

  @override
  String get downloadProtected =>
      'यह वीडियो कॉपी-सुरक्षित है, इसलिए सहेजा नहीं जा सकता। कोई अन्य स्रोत आज़माएँ।';

  @override
  String get party => 'वॉच पार्टी';

  @override
  String get partySubtitle => 'दूसरों के साथ एक साथ देखें, सब अपने डिवाइस पर';

  @override
  String partyActive(String code) {
    return 'पार्टी में: $code';
  }

  @override
  String get partyIntro =>
      'दूसरों के साथ एक साथ देखें। हर डिवाइस अपने स्रोत से चलाता है; केवल प्ले, पॉज़ और समय साझा होते हैं।';

  @override
  String get partyStart => 'वॉच पार्टी शुरू करें';

  @override
  String get partyCode => 'पार्टी कोड';

  @override
  String get partyCodeNote =>
      'दूसरे इसे स्कैन करें, या सेटिंग्स > वॉच पार्टी में कोड डालें।';

  @override
  String get partyConnecting => 'जुड़ रहा है…';

  @override
  String get partyReconnecting => 'पार्टी से दोबारा जुड़ रहा है…';

  @override
  String get partyEveryone => 'सभी प्लेबैक नियंत्रित कर सकते हैं';

  @override
  String get partyHostOnly => 'प्लेबैक होस्ट नियंत्रित करता है।';

  @override
  String get partyLeave => 'पार्टी छोड़ें';

  @override
  String get partyYou => 'आप';

  @override
  String get partyHost => 'होस्ट';

  @override
  String get partyLoading => 'लोड हो रहा है…';

  @override
  String partyWaiting(String names) {
    return '$names का इंतज़ार…';
  }

  @override
  String partyFinding(String title) {
    return '$title खुल रहा है…';
  }

  @override
  String partyNotFound(String title, String source) {
    return '$title आपके स्रोतों पर नहीं मिला। साथ देखने के लिए $source इंस्टॉल करें।';
  }

  @override
  String get partyUnknown => 'यह कोड नहीं मिला। जाँचकर फिर कोशिश करें।';

  @override
  String get partyFull => 'यह पार्टी भर चुकी है।';

  @override
  String get partyOver => 'पार्टी ख़त्म हो गई।';

  @override
  String get partyReplaced => 'यह डिवाइस कहीं और से पार्टी में जुड़ गया।';

  @override
  String get partyOffline =>
      'वॉच पार्टी सर्वर तक नहीं पहुँच सके। फिर कोशिश करें।';

  @override
  String get partyScanHint => 'कैमरे को वॉच पार्टी के QR कोड की ओर रखें।';

  @override
  String get partyScanWrong => 'यह वॉच पार्टी का कोड नहीं है।';

  @override
  String get partyPressWatch => 'कोड साझा करें, फिर तैयार होने पर शुरू करें।';

  @override
  String get partyNotStarted => 'होस्ट के शुरू करने का इंतज़ार।';

  @override
  String get partyAway => 'दूर हैं';

  @override
  String get partySlow => 'धीमा कनेक्शन - साथ आ रहे हैं';

  @override
  String get partyStillWatching => 'अब भी देख रहे हैं?';

  @override
  String get partyStillWatchingBody =>
      'पार्टी जारी रखने के लिए कोई भी बटन दबाएँ या टैप करें।';

  @override
  String get partyAsleep =>
      'पार्टी रुकी है। कोई बटन दबाएँ या टैप करें, फिर चलाएँ।';

  @override
  String partyRejoin(String code) {
    return 'आप वॉच पार्टी $code में थे। फिर जुड़ें?';
  }

  @override
  String get partyRejoinYes => 'फिर जुड़ें';

  @override
  String get partyChat => 'चैट';

  @override
  String get partyChatHint => 'कुछ कहें';

  @override
  String get partySend => 'भेजें';

  @override
  String get partyMute => 'इनके संदेश छिपाएँ';

  @override
  String get partyUnmute => 'इनके संदेश दिखाएँ';

  @override
  String get partyBullets => 'वीडियो पर संदेश';

  @override
  String get partyBulletsBody => 'केवल इस डिवाइस पर';

  @override
  String get partyBulletsShow => 'वीडियो पर दिखाएँ';

  @override
  String get partyBulletsSize => 'टेक्स्ट का आकार';

  @override
  String get partyBulletsSpeed => 'गति';

  @override
  String get partyBulletsOpacity => 'दृश्यता';

  @override
  String get partySmall => 'छोटा';

  @override
  String get partyMedium => 'मध्यम';

  @override
  String get partyLarge => 'बड़ा';

  @override
  String get partySlowSpeed => 'धीमी';

  @override
  String get partyFastSpeed => 'तेज़';

  @override
  String get partyPhraseHaha => 'हाहा';

  @override
  String get partyPhraseWow => 'वाह!';

  @override
  String get partyPhrasePause => 'ज़रा रोकें';

  @override
  String get partyPhraseBrb => 'अभी आया';

  @override
  String get partyPhraseBack => 'वापस आ गया';

  @override
  String get partyPhraseGood => 'बहुत बढ़िया';

  @override
  String get partyPhraseNo => 'नहींऽऽ';

  @override
  String get partyPhraseLove => 'मज़ा आ गया';

  @override
  String get partyMatching => 'होस्ट वाला वीडियो ढूंढा जा रहा है...';

  @override
  String get partyOtherCutShort =>
      'आपका वीडियो अलग संस्करण है, इसलिए आगे या पीछे हो सकता है। पार्टी विंडो में इसे ठीक करें।';

  @override
  String partyOtherCut(String mine, String theirs) {
    return 'आपका वीडियो अलग संस्करण है ($mine, होस्ट का $theirs), इसलिए एक ही समय पर अलग दृश्य हो सकता है। मेल होने तक अपना वीडियो खिसकाएं:';
  }

  @override
  String get checkForUpdates => 'अपडेट जांचें';

  @override
  String get checkForUpdatesSubtitle => 'SkyStream Dev का नया संस्करण देखें';

  @override
  String get checkingForUpdates => 'जांच हो रही है...';

  @override
  String get upToDate => 'आपका ऐप अप-टू-डेट है';

  @override
  String get updateCheckFailed =>
      'अपडेट की जांच नहीं हो सकी। बाद में फिर कोशिश करें।';

  @override
  String get partyChatEmpty => 'अभी कोई संदेश नहीं। नमस्ते कहें!';

  @override
  String partyWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count देख रहे हैं',
      one: '1 देख रहा है',
    );
    return '$_temp0';
  }

  @override
  String get partyJoining => 'वॉच पार्टी से जुड़ रहे हैं';

  @override
  String get partyStarting => 'वॉच पार्टी शुरू हो रही है';

  @override
  String partyWith(String names) {
    return '$names के साथ';
  }

  @override
  String partyWithMore(String names, int more) {
    return '$names और $more अन्य के साथ';
  }

  @override
  String get partyJustYou => 'अभी सिर्फ़ आप';

  @override
  String get partyCopy => 'कोड कॉपी करें';

  @override
  String get partyStartWatching => 'देखना शुरू करें';

  @override
  String get partyWatchNow => 'देखें';

  @override
  String get partyYoursToStart =>
      'शुरू करने के लिए कोई शीर्षक खोलें और चलाएं दबाएं';

  @override
  String get settingsProfileDevices => 'प्रोफ़ाइल और डिवाइस';

  @override
  String get settingsProfileSubtitle =>
      'प्रोफ़ाइल बदलें, जोड़ें या संपादित करें';

  @override
  String get settingsWatching => 'देखना';

  @override
  String get settingsAppearance => 'दिखावट';

  @override
  String get settingsNetworkStorage => 'नेटवर्क और स्टोरेज';

  @override
  String get settingsAccounts => 'खाते और सेवाएँ';

  @override
  String get settingsAccountsSubtitle =>
      'ट्रैकर, सबटाइटल सेवाएँ, TMDB और स्किप समय';

  @override
  String get settingsPlayerSubtitle =>
      'डिफ़ॉल्ट प्लेयर, जेस्चर, डिकोडिंग और गुणवत्ता';

  @override
  String get settingsDownloadsSubtitle => 'कहाँ सहेजे जाते हैं और एक साथ कितने';

  @override
  String get settingsNetworkSubtitle => 'सुरक्षित DNS और GitHub प्रॉक्सी';

  @override
  String get settingsAdvanced => 'रीसेट और डेवलपर';

  @override
  String get settingsAdvancedSubtitle =>
      'डेटा रीसेट, फ़ैक्टरी रीसेट और डेवलपर विकल्प';

  @override
  String get settingsReset => 'रीसेट';

  @override
  String get settingsTrackers => 'ट्रैकर';

  @override
  String get settingsMetadata => 'मेटाडेटा और स्किप समय';

  @override
  String get partyCannot =>
      'इसे साथ में नहीं देखा जा सकता: लाइव स्ट्रीम, टोरेंट, Stremio शीर्षक और इस डिवाइस की फ़ाइलें साझा नहीं की जा सकतीं।';

  @override
  String get partyNotWatching => 'अभी नहीं देख रहे';

  @override
  String partyHostLeft(String name) {
    return '$name ने वीडियो छोड़ दिया। उनके लौटने तक कोई भी इसे नियंत्रित कर सकता है।';
  }

  @override
  String playerSourceNotInstalled(String name) {
    return '$name इस डिवाइस पर इंस्टॉल नहीं है। इसे सेटिंग्स › एक्सटेंशन में जोड़ें।';
  }
}
