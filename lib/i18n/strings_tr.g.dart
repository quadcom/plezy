///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsTr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsTr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.tr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <tr>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsTr _root = this; // ignore: unused_field

	@override 
	TranslationsTr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsTr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$app$tr app = _Translations$app$tr._(_root);
	@override late final _Translations$serverRetry$tr serverRetry = _Translations$serverRetry$tr._(_root);
	@override late final _Translations$screensaver$tr screensaver = _Translations$screensaver$tr._(_root);
	@override late final _Translations$auth$tr auth = _Translations$auth$tr._(_root);
	@override late final _Translations$common$tr common = _Translations$common$tr._(_root);
	@override late final _Translations$screens$tr screens = _Translations$screens$tr._(_root);
	@override late final _Translations$update$tr update = _Translations$update$tr._(_root);
	@override late final _Translations$settings$tr settings = _Translations$settings$tr._(_root);
	@override late final _Translations$search$tr search = _Translations$search$tr._(_root);
	@override late final _Translations$hotkeys$tr hotkeys = _Translations$hotkeys$tr._(_root);
	@override late final _Translations$fileInfo$tr fileInfo = _Translations$fileInfo$tr._(_root);
	@override late final _Translations$mediaMenu$tr mediaMenu = _Translations$mediaMenu$tr._(_root);
	@override late final _Translations$rateSheet$tr rateSheet = _Translations$rateSheet$tr._(_root);
	@override late final _Translations$accessibility$tr accessibility = _Translations$accessibility$tr._(_root);
	@override late final _Translations$tooltips$tr tooltips = _Translations$tooltips$tr._(_root);
	@override late final _Translations$audioTracks$tr audioTracks = _Translations$audioTracks$tr._(_root);
	@override late final _Translations$videoControls$tr videoControls = _Translations$videoControls$tr._(_root);
	@override late final _Translations$messages$tr messages = _Translations$messages$tr._(_root);
	@override late final _Translations$subtitlingStyling$tr subtitlingStyling = _Translations$subtitlingStyling$tr._(_root);
	@override late final _Translations$mpvConfig$tr mpvConfig = _Translations$mpvConfig$tr._(_root);
	@override late final _Translations$dialog$tr dialog = _Translations$dialog$tr._(_root);
	@override late final _Translations$profiles$tr profiles = _Translations$profiles$tr._(_root);
	@override late final _Translations$connections$tr connections = _Translations$connections$tr._(_root);
	@override late final _Translations$accountPreferences$tr accountPreferences = _Translations$accountPreferences$tr._(_root);
	@override late final _Translations$discover$tr discover = _Translations$discover$tr._(_root);
	@override late final _Translations$errors$tr errors = _Translations$errors$tr._(_root);
	@override late final _Translations$libraries$tr libraries = _Translations$libraries$tr._(_root);
	@override late final _Translations$about$tr about = _Translations$about$tr._(_root);
	@override late final _Translations$hubDetail$tr hubDetail = _Translations$hubDetail$tr._(_root);
	@override late final _Translations$logs$tr logs = _Translations$logs$tr._(_root);
	@override late final _Translations$startup$tr startup = _Translations$startup$tr._(_root);
	@override late final _Translations$licenses$tr licenses = _Translations$licenses$tr._(_root);
	@override late final _Translations$navigation$tr navigation = _Translations$navigation$tr._(_root);
	@override late final _Translations$explore$tr explore = _Translations$explore$tr._(_root);
	@override late final _Translations$liveTv$tr liveTv = _Translations$liveTv$tr._(_root);
	@override late final _Translations$collections$tr collections = _Translations$collections$tr._(_root);
	@override late final _Translations$playlists$tr playlists = _Translations$playlists$tr._(_root);
	@override late final _Translations$watchTogether$tr watchTogether = _Translations$watchTogether$tr._(_root);
	@override late final _Translations$downloads$tr downloads = _Translations$downloads$tr._(_root);
	@override late final _Translations$shaders$tr shaders = _Translations$shaders$tr._(_root);
	@override late final _Translations$companionRemote$tr companionRemote = _Translations$companionRemote$tr._(_root);
	@override late final _Translations$videoSettings$tr videoSettings = _Translations$videoSettings$tr._(_root);
	@override late final _Translations$performanceOverlay$tr performanceOverlay = _Translations$performanceOverlay$tr._(_root);
	@override late final _Translations$externalPlayer$tr externalPlayer = _Translations$externalPlayer$tr._(_root);
	@override late final _Translations$metadataEdit$tr metadataEdit = _Translations$metadataEdit$tr._(_root);
	@override late final _Translations$seerr$tr seerr = _Translations$seerr$tr._(_root);
	@override late final _Translations$services$tr services = _Translations$services$tr._(_root);
	@override late final _Translations$addServer$tr addServer = _Translations$addServer$tr._(_root);
	@override late final _Translations$remoteVoice$tr remoteVoice = _Translations$remoteVoice$tr._(_root);
	@override late final _Translations$receiverVolume$tr receiverVolume = _Translations$receiverVolume$tr._(_root);
	@override late final _Translations$pictureTuning$tr pictureTuning = _Translations$pictureTuning$tr._(_root);
	@override late final _Translations$calibration$tr calibration = _Translations$calibration$tr._(_root);
	@override late final _Translations$plezyfinPeople$tr plezyfinPeople = _Translations$plezyfinPeople$tr._(_root);
}

// Path: app
class _Translations$app$tr extends Translations$app$en {
	_Translations$app$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Plezy';
}

// Path: serverRetry
class _Translations$serverRetry$tr extends Translations$serverRetry$en {
	_Translations$serverRetry$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String waitingFor({required Object name}) => '${name} bekleniyor…';
	@override String cantReach({required Object name}) => '${name} sunucusuna ulaşılamıyor';
	@override String get yourServer => 'sunucunuz';
	@override String get tryingAgainIn => 'Yeniden deneme:';
	@override String get secondsUnit => 'sn';
	@override String get tryingNow => 'Şimdi deneniyor…';
	@override String get reasonNoNetwork => 'Bu cihazın ağ bağlantısı yok.';
	@override String get reasonNoServer => 'Sunucu yanıt vermiyor. Yeniden başlıyor ya da kapalı olabilir.';
	@override String get reasonSignIn => 'Sunucu oturum açmayı reddetti. Ayarlar\'dan hesabınızı kontrol edin.';
	@override String get tryNow => 'Şimdi dene';
}

// Path: screensaver
class _Translations$screensaver$tr extends Translations$screensaver$en {
	_Translations$screensaver$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get paused => 'Duraklatıldı';
	@override String get played => 'İzlendi';
	@override String get left => 'Kalan';
	@override String get endsAt => 'Bitiş';
	@override String delayDefault({required Object value}) => 'Varsayılan (${value})';
	@override String get delayOff => 'Kapalı';
	@override String delayMinutes({required Object minutes}) => '${minutes} dk';
	@override String get settingTitle => 'Duraklatma ekran koruyucusu';
	@override String get settingDescription => 'Video bir süre duraklatıldığında, izlediğiniz kısmın slayt gösterisi üzerinde başlığı, afişi ve süreleri gösterir';
	@override String minutesLeft({required Object minutes}) => '${minutes} dk kaldı';
	@override String get openHint => 'Tamam: bu filmi aç';
	@override String get idleSettingTitle => 'Ekran koruyucu';
	@override String get idleSettingDescription => 'Bir süre tuşa basılmadığında kitaplıklarınızdaki filmleri ayrıntılarıyla göster';
	@override String get blackAfterTitle => 'Ekranı karart';
	@override String get blackAfterDescription => 'Ekran bütün gece açık kalmasın diye ekran koruyucuyu siyaha karart';
	@override String delayHours({required Object hours}) => '${hours} sa';
	@override String get never => 'Asla';
}

// Path: auth
class _Translations$auth$tr extends Translations$auth$en {
	_Translations$auth$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String connectToMediaBrowser({required Object product}) => '${product} ile Bağlan';
	@override String get quickConnect => 'Quick Connect';
	@override String get useQuickConnect => 'Hızlı Bağlantıyı Kullan';
	@override String get quickConnectInstructions => 'Jellyfin\'de Hızlı Bağlantı\'yı açın ve bu kodu girin.';
	@override String get quickConnectWaiting => 'Onay bekleniyor…';
	@override String get quickConnectCancel => 'İptal';
	@override String get quickConnectExpired => 'Hızlı Bağlantı süresi doldu. Tekrar deneyin.';
}

// Path: common
class _Translations$common$tr extends Translations$common$en {
	_Translations$common$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'İptal';
	@override String get save => 'Kaydet';
	@override String get close => 'Kapat';
	@override String get clear => 'Temizle';
	@override String get reset => 'Sıfırla';
	@override String get later => 'Daha Sonra';
	@override String get submit => 'Gönder';
	@override String get confirm => 'Onayla';
	@override String get retry => 'Tekrar Dene';
	@override String get logout => 'Çıkış Yap';
	@override String get unknown => 'Bilinmiyor';
	@override String get refresh => 'Yenile';
	@override String get yes => 'Evet';
	@override String get no => 'Hayır';
	@override String get delete => 'Sil';
	@override String get edit => 'Düzenle';
	@override String get shuffle => 'Karıştır';
	@override String get connect => 'Bağlan';
	@override String get disconnect => 'Bağlantıyı Kes';
	@override String get play => 'Oynat';
	@override String get pause => 'Duraklat';
	@override String get resume => 'Devam Et';
	@override String get error => 'Hata';
	@override String get search => 'Ara';
	@override String get home => 'Ana Sayfa';
	@override String get back => 'Geri';
	@override String get settings => 'Ayarlar';
	@override String get mute => 'Sesi Kapat';
	@override String get ok => 'Tamam';
	@override String get off => 'Kapalı';
	@override String get options => 'Seçenekler';
	@override String seasonNumber({required Object number}) => 'Sezon ${number}';
	@override String episodeNumberTitle({required Object number, required Object title}) => 'Bölüm ${number} - ${title}';
	@override String chapterNumber({required Object number}) => 'Kısım ${number}';
	@override String get reconnect => 'Yeniden Bağlan';
	@override String get viewAll => 'Tümünü Gör';
	@override String get checkingNetwork => 'Ağ kontrol ediliyor...';
	@override String get loadingServers => 'Sunucular yükleniyor...';
	@override String get connectingToServers => 'Sunuculara bağlanılıyor...';
	@override String get startingOfflineMode => 'Çevrimdışı mod başlatılıyor...';
	@override String get loading => 'Yükleniyor...';
	@override String get fullscreen => 'Tam Ekran';
	@override String get exitFullscreen => 'Tam Ekrandan Çık';
	@override String get pressBackAgainToExit => 'Çıkmak için tekrar geri tuşuna basın';
	@override late final _Translations$common$ratingSource$tr ratingSource = _Translations$common$ratingSource$tr._(_root);
	@override String get notAvailable => 'N/A';
	@override String get url => 'URL';
	@override String get letterKeys => 'ABC';
	@override late final _Translations$common$mediaKind$tr mediaKind = _Translations$common$mediaKind$tr._(_root);
}

// Path: screens
class _Translations$screens$tr extends Translations$screens$en {
	_Translations$screens$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get licenses => 'Lisanslar';
	@override String get switchProfile => 'Profil Değiştir';
	@override String get subtitleStyling => 'Altyazı Biçimlendirmesi';
	@override String get mpvConfig => 'mpv.conf';
	@override String get logs => 'Günlükler';
}

// Path: update
class _Translations$update$tr extends Translations$update$en {
	_Translations$update$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get available => 'Güncelleme Mevcut';
	@override String versionAvailable({required Object version}) => 'Sürüm ${version} kullanılabilir';
	@override String currentVersion({required Object version}) => 'Mevcut: ${version}';
	@override String get skipVersion => 'Bu Sürümü Atla';
	@override String get viewRelease => 'Sürümü Görüntüle';
	@override String get latestVersion => 'En son sürümü kullanıyorsunuz';
	@override String get checkFailed => 'Güncellemeler kontrol edilemedi';
}

// Path: settings
class _Translations$settings$tr extends Translations$settings$en {
	_Translations$settings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ayarlar';
	@override String get supportDeveloper => 'Plezy\'yi Destekleyin';
	@override String get supportDeveloperDescription => 'Geliştirmeyi fonlamak için Liberapay üzerinden bağış yapın';
	@override String get language => 'Dil';
	@override String get theme => 'Tema';
	@override String get appearance => 'Görünüm';
	@override String get videoPlayback => 'Video Oynatma';
	@override String get videoPlaybackDescription => 'Oynatma davranışını yapılandırın';
	@override String get advanced => 'Gelişmiş';
	@override String get episodePosterMode => 'Bölüm Afiş Stili';
	@override String get seriesPoster => 'Dizi Afişi';
	@override String get seasonPoster => 'Sezon Afişi';
	@override String get episodeThumbnail => 'Küçük Resim';
	@override String get showHeroSectionDescription => 'Ana ekranda öne çıkan içerik atlıkarıncasını göster';
	@override String get secondsLabel => 'Saniye';
	@override String get minutesLabel => 'Dakika';
	@override String get secondsShort => 'sn';
	@override String get minutesShort => 'dk';
	@override String durationHint({required Object min, required Object max}) => 'Süre girin (${min}-${max})';
	@override String get systemTheme => 'Sistem';
	@override String get lightTheme => 'Açık';
	@override String get darkTheme => 'Koyu';
	@override String get oledTheme => 'OLED';
	@override String get libraryDensity => 'Kitaplık Yoğunluğu';
	@override String get displayScale => 'Ekran ölçeği';
	@override String get compact => 'Sıkışık';
	@override String get comfortable => 'Rahat';
	@override String get gridSpacing => 'Izgara Aralığı';
	@override String get gridSpacingTight => 'Sıkı';
	@override String get gridSpacingNormal => 'Normal';
	@override String get gridSpacingSpacious => 'Geniş';
	@override String get tvCornerSpotlightBackdrop => 'Köşe Öne Çıkan Arka Plan';
	@override String get tvCornerSpotlightBackdropDescription => 'Arka planı ekranı kaplamak yerine sağ üst köşede göster';
	@override String get viewMode => 'Görünüm Modu';
	@override String get gridView => 'Izgara';
	@override String get listView => 'Liste';
	@override String get showHeroSection => 'Öne Çıkan Bölümünü Göster';
	@override String get continueWatchingAction => 'İzlemeye Devam Et Eylemi';
	@override String get continueWatchingPlay => 'Oynat';
	@override String get continueWatchingDetails => 'Detayları Aç';
	@override String get episodeAction => 'Bölüm Eylemi';
	@override String get episodePlay => 'Oynat';
	@override String get episodeDetails => 'Detayları Aç';
	@override String get groupLibrariesByServer => 'Kitaplıkları Sunucuya Göre Grupla';
	@override String get groupLibrariesByServerDescription => 'Yan menü kitaplıklarını her medya sunucusunun altında grupla.';
	@override String get alwaysKeepSidebarOpen => 'Yan Menüyü Her Zaman Açık Tut';
	@override String get alwaysKeepSidebarOpenDescription => 'Yan menü genişletilmiş kalır ve içerik alanı buna göre ayarlanır';
	@override String get showUnwatchedCount => 'İzlenmemiş Sayısını Göster';
	@override String get showUnwatchedCountDescription => 'Dizilerde ve sezonlarda izlenmemiş bölüm sayısını göster';
	@override String get showWatchedIndicators => 'İzlendi İşaretlerini Göster';
	@override String get showWatchedIndicatorsDescription => 'İzlenen film, dizi ve bölümlerde onay işareti göster';
	@override String get showEpisodeNumberOnCards => 'Kartlarda Bölüm Numarasını Göster';
	@override String get showEpisodeNumberOnCardsDescription => 'Bölüm kartlarında sezon ve bölüm numarasını göster';
	@override String get showSeasonPostersOnTabs => 'Sekmelerde Sezon Afişlerini Göster';
	@override String get showSeasonPostersOnTabsDescription => 'Her sezonun afişini sekmesinin üzerinde göster';
	@override String get tvFullCardLayout => 'Tam TV Kartları';
	@override String get tvFullCardLayoutDescription => 'Oyuncu isimleri üzerinde katmanlanmış yalnızca görsel içeren TV kartları kullan';
	@override String get focusGlow => 'Odak Parıltısı';
	@override String get focusGlowDescription => 'Odaklanılan kartın etrafına hafif bir parıltı çiz';
	@override String get visualEffects => 'Görsel Efektler';
	@override String get visualEffectsAuto => 'Otomatik';
	@override String get visualEffectsAutoDescription => 'Düşük güçlü cihazlarda efektleri otomatik olarak azalt';
	@override String get visualEffectsFull => 'Tam';
	@override String get visualEffectsReduced => 'Azaltılmış';
	@override String get visualEffectsReducedDescription => 'Daha az animasyon ve daha düşük çözünürlüklü görseller';
	@override String get hideSpoilers => 'İzlenmeyen Bölümler İçin Sürpriz Bozanları Gizle';
	@override String get hideSpoilersDescription => 'İzlenmeyen bölümler için küçük resimleri ve açıklamaları bulanıklaştır';
	@override String get playerBackend => 'Oynatıcı Altyapısı';
	@override String get exoPlayer => 'ExoPlayer';
	@override String get mpv => 'mpv';
	@override String get hardwareDecoding => 'Donanım Çözme';
	@override String get hardwareDecodingDescription => 'Mümkün olduğunda donanım hızlandırmasını kullan';
	@override String get playbackBuffer => 'Oynatma Tamponu';
	@override String get playbackBufferAuto => 'Otomatik (Önerilen)';
	@override String get playbackBufferLarge => 'Büyük';
	@override String get playbackBufferExtraLarge => 'Ekstra Büyük';
	@override String get playbackBufferDescription => 'Kararsız bağlantılara karşı daha fazla tamponlar. Tampon Boyutu ile de sınırlıdır.';
	@override String get defaultQualityTitle => 'Varsayılan Kalite';
	@override String get cellularQualityTitle => 'Hücresel Veride Varsayılan Kalite';
	@override String get cellularQualitySameAsDefault => 'Varsayılan Kaliteyle Aynı';
	@override String get subtitleStyling => 'Altyazı Biçimlendirmesi';
	@override String get subtitleStylingDescription => 'Altyazı görünümünü özelleştirin';
	@override String get smallSkipDuration => 'Küçük Atlama Süresi';
	@override String get largeSkipDuration => 'Büyük Atlama Süresi';
	@override String get rewindOnResume => 'Devam Ederken Geri Sar';
	@override String secondsUnit({required Object seconds}) => '${seconds} saniye';
	@override String get defaultSleepTimer => 'Varsayılan Uyku Zamanlayıcısı';
	@override String minutesUnit({required Object minutes}) => '${minutes} dakika';
	@override String get rememberTrackSelections => 'Dizi/film başına ses/altyazı seçimlerini hatırla';
	@override String get rememberTrackSelectionsDescription => 'İçerik başına ses ve altyazı tercihlerini hatırla';
	@override String get rememberTrackSelectionsBackendRule => 'PlezyFin her seçimi sunucuda kaydeder ve hesabın Seçimleri hatırla ayarını da açar';
	@override String get followServerTrackSelections => 'Sunucunun bölüm başına parça seçimlerini kullan';
	@override String get followServerTrackSelectionsDescription => 'Bölüm değiştiğinde geçerli seçimi taşımak yerine sunucuda seçilen ses ve altyazıyı uygula';
	@override String get showChapterMarkersOnTimeline => 'Zaman çubuğunda kısım işaretçilerini göster';
	@override String get showChapterMarkersOnTimelineDescription => 'Zaman çubuğunu kısım sınırlarına göre böl';
	@override String get specialsOrdering => 'Özel bölümler bölüm sırasına göre';
	@override String get specialsOrderingDescription => 'Özel bölümlerin dizinin izleme sırasındaki yeri';
	@override String get specialsOrderingServer => 'Sunucu sırasını izle';
	@override String get specialsOrderingAirDate => 'Yayın tarihine göre araya ekle';
	@override String get specialsOrderingLast => 'Normal sezonlardan sonra';
	@override String get clickVideoTogglesPlayback => 'Oynat/duraklat için videoya tıkla';
	@override String get clickVideoTogglesPlaybackDescription => 'Kontrolleri göstermek yerine oynatmak/duraklatmak için videoya tıkla.';
	@override String get videoPlayerControls => 'Video Oynatıcı Kontrolleri';
	@override String get keyboardShortcuts => 'Klavye Kısayolları';
	@override String get keyboardShortcutsDescription => 'Klavye kısayollarını özelleştirin';
	@override String get videoPlayerNavigation => 'Video Oynatıcı Gezinmesi';
	@override String get videoPlayerNavigationDescription => 'Video oynatıcı kontrollerinde gezinmek için yön tuşlarını kullanın';
	@override String get watchTogetherRelay => 'Birlikte İzle Aktarıcısı (Relay)';
	@override String get watchTogetherRelayDescription => 'Özel bir aktarıcı ayarlayın. Herkes aynı sunucuyu kullanmalıdır.';
	@override String get watchTogetherRelayHint => 'https://ornek-aktarici.com';
	@override String get watchTogetherRelayInvalid => 'Geçerli bir HTTP veya HTTPS aktarıcı adresi girin.';
	@override String get crashReporting => 'Çökme Bildirimi';
	@override String get crashReportingDescription => 'Uygulamanın geliştirilmesine yardımcı olmak için çökme raporları gönder';
	@override String get debugLogging => 'Hata Ayıklama Günlüğü';
	@override String get debugLoggingDescription => 'Sorun giderme için ayrıntılı günlük kaydını etkinleştir';
	@override String get viewLogs => 'Günlükleri Görüntüle';
	@override String get viewLogsDescription => 'Uygulama günlüklerini görüntüle';
	@override String get clearImageCache => 'Görsel Önbelleğini Temizle';
	@override String get clearImageCacheDescription => 'Önbelleğe alınan görselleri ve küçük resimleri temizler. Tekrar indirilene kadar görseller daha yavaş yüklenebilir.';
	@override String get clearImageCacheSuccess => 'Görsel önbelleği başarıyla temizlendi';
	@override String get resetSettings => 'Ayarları Sıfırla';
	@override String get resetSettingsDescription => 'Varsayılan ayarları geri yükler. Bu işlem geri alınamaz.';
	@override String get resetSettingsSuccess => 'Ayarlar başarıyla sıfırlandı';
	@override String get backup => 'Yedekle';
	@override String get exportSettings => 'Ayarları Dışa Aktar';
	@override String get exportSettingsDescription => 'Tercihlerinizi bir dosyaya kaydedin';
	@override String get exportSettingsSuccess => 'Ayarlar dışa aktarıldı';
	@override String get importSettings => 'Ayarları İçe Aktar';
	@override String get importSettingsDescription => 'Tercihleri bir dosyadan geri yükleyin';
	@override String get importSettingsConfirm => 'Bu işlem mevcut ayarlarınızın üzerine yazacak. Devam edilsin mi?';
	@override String get importSettingsSuccess => 'Ayarlar içe aktarıldı';
	@override String get importSettingsInvalidFile => 'Bu dosya geçerli bir Plezy ayar dosyası değil';
	@override String get importSettingsNoUser => 'Ayarları içe aktarmadan önce giriş yapın';
	@override String get shortcutsReset => 'Kısayollar varsayılana sıfırlandı';
	@override String get about => 'Hakkında';
	@override String get aboutDescription => 'Uygulama bilgileri ve lisanslar';
	@override String get updates => 'Güncellemeler';
	@override String get updateAvailable => 'Güncelleme Mevcut';
	@override String get checkForUpdates => 'Güncellemeleri Kontrol Et';
	@override String get autoCheckUpdatesOnStartup => 'Açılışta güncellemeleri otomatik kontrol et';
	@override String get autoCheckUpdatesOnStartupDescription => 'Açılışta bir güncelleme olduğunda bildir';
	@override String get validationErrorEnterNumber => 'Lütfen geçerli bir sayı girin';
	@override String validationErrorDuration({required Object min, required Object max, required Object unit}) => 'Süre ${min} ile ${max} ${unit} arasında olmalıdır';
	@override String shortcutAlreadyAssigned({required Object action}) => 'Kısayol zaten ${action} eylemine atanmış';
	@override String shortcutUpdated({required Object action}) => '${action} için kısayol güncellendi';
	@override String get saveFailed => 'Değişiklikler kaydedilemedi. Tekrar deneyin.';
	@override String get autoPlayAndSkip => 'Otomatik Oynat ve Atla';
	@override String get autoPlayNextEpisode => 'Sonraki Bölümü Otomatik Oynat';
	@override String get autoPlayNextEpisodeDescription => 'Bir bölüm bittiğinde sonraki bölümü otomatik başlat';
	@override String get shuffleStartsFromBeginning => 'Karışık Oynatma Baştan Başlar';
	@override String get shuffleStartsFromBeginningDescription => 'Karışık oynatmada her bölümü devam ettirmek yerine baştan başlat';
	@override String get playNextCountdown => 'Sonraki Bölüm Geri Sayımı';
	@override String get playNextCountdownImmediate => 'Hemen oynat';
	@override String get skipIntroMode => 'Jeneriği Atla';
	@override String get skipIntroModeOffDescription => 'Jenerikleri atlama düğmesi olmadan normal şekilde oynat';
	@override String get skipIntroModeButtonDescription => 'Jenerik başladığında atlama düğmesi göster';
	@override String get skipIntroModeAutoDescription => 'Jenerikleri aşağıdaki gecikmeden sonra otomatik olarak atla';
	@override String get skipCreditsMode => 'Emeği Geçenleri Atla';
	@override String get skipCreditsModeOffDescription => 'Emeği geçenleri atlama düğmesi olmadan normal şekilde oynat';
	@override String get skipCreditsModeButtonDescription => 'Emeği geçenler başladığında atlama düğmesi göster';
	@override String get skipCreditsModeAutoDescription => 'Emeği geçenleri otomatik olarak atla ve sonraki bölümü oynat';
	@override String get skipMarkerModeOff => 'Kapalı';
	@override String get skipMarkerModeButton => 'Düğme Göster';
	@override String get skipMarkerModeAuto => 'Otomatik';
	@override String get forceSkipMarkerFallback => 'Yedek İşaretçileri Zorla';
	@override String get forceSkipMarkerFallbackDescription => 'PlezyFin işaretçileri olsa bile kısım başlığı kalıplarını kullan';
	@override String get autoSkipDelay => 'Otomatik Atlama Gecikmesi';
	@override String autoSkipDelayDescription({required Object seconds}) => 'Otomatik atlamadan önce ${seconds} saniye bekle';
	@override String get introPattern => 'Jenerik İşaretçi Kalıbı';
	@override String get introPatternDescription => 'Kısım başlıklarındaki jenerik işaretçilerini eşleştirmek için Regex kalıbı';
	@override String get creditsPattern => 'Emeği Geçenler İşaretçi Kalıbı';
	@override String get creditsPatternDescription => 'Kısım başlıklarındaki emeği geçenler işaretçilerini eşleştirmek için Regex kalıbı';
	@override String get invalidRegex => 'Geçersiz düzenli ifade (Regex)';
	@override String get regex => 'Düzenli ifade (Regex)';
	@override String get downloads => 'İndirmeler';
	@override String get downloadLocationDescription => 'İndirilen içeriğin nerede saklanacağını seçin';
	@override String get downloadLocationDefault => 'Varsayılan (Uygulama Depolaması)';
	@override String get downloadLocationCustom => 'Özel Konum';
	@override String get selectFolder => 'Klasör Seç';
	@override String get resetToDefault => 'Varsayılana Sıfırla';
	@override String currentPath({required Object path}) => 'Mevcut: ${path}';
	@override String get downloadLocationChanged => 'İndirme konumu değiştirildi';
	@override String get downloadLocationReset => 'İndirme konumu varsayılana sıfırlandı';
	@override String get downloadLocationInvalid => 'Seçilen klasöre yazılamıyor';
	@override String get downloadLocationPickerUnavailable => 'Klasör seçimi bu cihazda kullanılamıyor';
	@override String get downloadOnWifiOnly => 'Yalnızca Wi-Fi üzerinden indir';
	@override String get downloadOnWifiOnlyDescription => 'Hücresel verideyken indirmeleri engelle';
	@override String get autoRemoveWatchedDownloads => 'İzlenen indirmeleri otomatik kaldır';
	@override String get autoRemoveWatchedDownloadsDescription => 'İzlenen indirmeleri otomatik olarak sil';
	@override String get cellularDownloadBlocked => 'Hücresel veride indirmeler engellendi. Wi-Fi kullanın veya ayarı değiştirin.';
	@override String get maxVolume => 'Maksimum Ses';
	@override String get maxVolumeDescription => 'Kısık sesli medyalar için %100\'ün üzerinde ses yükseltmeye izin ver';
	@override String maxVolumePercent({required Object percent}) => '%${percent}';
	@override String get discordRichPresence => 'Discord Rich Presence';
	@override String get discordRichPresenceDescription => 'Discord\'da ne izlediğinizi gösterin';
	@override String get services => 'Servisler';
	@override String get servicesDescription => 'Seerr ve diğer hizmetleri bağla';
	@override String get manageLibrariesDescription => 'Kitaplıkları yeniden sıralayın ve gizleyin';
	@override String get companionRemoteServer => 'Yardımcı Uzaktan Kumanda Sunucusu';
	@override String get companionRemoteServerDescription => 'Ağınızdaki mobil cihazların bu uygulamayı kontrol etmesine izin verin';
	@override String get companionRemoteServerStartFailed => 'Yardımcı sunucu başlatılamadı';
	@override String get companionRemoteServerStopFailed => 'Yardımcı sunucu durdurulamadı';
	@override String get autoPip => 'Otomatik Pencere İçinde Pencere (PiP)';
	@override String get autoPipDescription => 'Oynatma sırasında uygulamadan çıktığınızda otomatik olarak pencere içinde pencere moduna geç';
	@override String get matchContentFrameRate => 'İçerik Kare Hızını Eşitle';
	@override String get matchContentFrameRateDescription => 'Ekran yenileme hızını video içeriğiyle eşitle';
	@override String get matchContentResolution => 'İçerik çözünürlüğüne uyarla';
	@override String get matchContentResolutionDescription => 'Ekranı videonun kendi çözünürlüğüne geçirir, böylece ölçeklendirmeyi televizyonunuz yapar. Oynatma sırasında menüler ve altyazılar da ölçeklendirilir';
	@override String get matchRefreshRate => 'Yenileme Hızını Eşitle';
	@override String get matchRefreshRateDescription => 'Tam ekranda ekran yenileme hızını eşitle';
	@override String get matchDynamicRange => 'Dinamik Aralığı Eşitle';
	@override String get matchDynamicRangeDescription => 'HDR içerik için HDR\'yi aç, ardından SDR\'ye geri dön';
	@override String get displaySwitchDelay => 'Ekran Değiştirme Gecikmesi';
	@override String get tunneledPlayback => 'Tünelli Oynatma';
	@override String get tunneledPlaybackDescription => 'Video tünellemeyi kullan. HDR oynatmada siyah ekran görünüyorsa veya hareket takılıyorsa devre dışı bırakın.';
	@override String get audioPassthrough => 'Ses Doğrudan Geçişi (Passthrough)';
	@override String get audioPassthroughDescription => 'Dolby/DTS sesleri yeniden kodlamadan alıcınıza veya TV\'nize göndererek çevreleyen sesi korur. Ses gelmiyorsa kapatın.';
	@override String get audioPassthroughOverriddenByNormalization => 'Ses normalleştirme açıkken kapalıdır';
	@override String get audioDownmix => 'Stereo\'ya Dönüştür (Downmix)';
	@override String get audioDownmixDescription => 'Çevreleyen sesi stereo hoparlörler veya kulaklıklar için iki kanala dönüştürür';
	@override String get downmixCenterBoost => 'Merkez Kanal Yükseltme';
	@override String downmixCenterBoostValue({required Object db}) => '${db} dB';
	@override String get downmixCenterBoostLabel => 'Yükseltme (dB)';
	@override String get downmixCenterBoostShort => 'dB';
	@override String get audioDownmixNormalize => 'Dönüştürmede Sesi Normalleştir';
	@override String get audioDownmixNormalizeDescription => 'Ses patlamalarını önlemek için karışımı düşürün. Orijinal sesi korumak için kapatın (yüksek sesli sahnelerde bozulma yapabilir).';
	@override String get dvConversionMode => 'Dolby Vision Dönüştürme';
	@override String get dvConversionModeDescription => 'Dolby Vision Profile 7 dosyalarının nasıl işleneceğini seçin.';
	@override String get dvConversionAuto => 'Otomatik';
	@override String get dvConversionNative => 'Yerel / Devre Dışı';
	@override String get dvConversionDv81 => 'P7 → P8.1';
	@override String get dvConversionHevcStrip => 'P7 → HEVC';
	@override String get dvConversionAutoDescription => 'Cihaz yeteneği algılamasını ve normal geri çekilme davranışını kullan';
	@override String get dvConversionNativeDescription => 'Yerel DV7\'yi zorla ve DV dönüştürme yeniden denemesini engelle';
	@override String get dvConversionDv81Description => 'Dolby Vision profile 8.1\'e satır içi RPU dönüştürmeyi zorla';
	@override String get dvConversionHevcStripDescription => 'Dolby Vision RPU/EL katmanlarını soy ve düz HEVC olarak sun';
	@override String get deinterlace => 'Deinterlacing';
	@override String get deinterlaceDescription => 'Geçmeli videolardaki taraklanma bozukluklarını giderir (yalnızca mpv oynatıcı)';
	@override String get requireProfileSelectionOnOpen => 'Uygulama açılışında profil sor';
	@override String get requireProfileSelectionOnOpenDescription => 'Uygulama her açıldığında profil seçimini göster';
	@override String get forceTvMode => 'TV modunu zorla';
	@override String get forceTvModeDescription => 'TV düzenini zorla. Otomatik algılamayan cihazlar içindir. Yeniden başlatma gerektirir.';
	@override String get startInFullscreen => 'Tam ekranda başlat';
	@override String get startInFullscreenDescription => 'Plezy\'yi açılışta tam ekran modunda aç';
	@override String get exitFullscreenOnPlayerClose => 'Oynatıcı kapandığında tam ekrandan çık';
	@override String get exitFullscreenOnPlayerCloseDescription => 'Video oynatıcıyı kapatırken otomatik olarak tam ekrandan çık';
	@override String get autoHidePerformanceOverlay => 'Performans Katmanını Otomatik Gizle';
	@override String get autoHidePerformanceOverlayDescription => 'Performans katmanını oynatma kontrolleriyle birlikte soluklaştır';
	@override String get showNavBarLabels => 'Gezinme Çubuğu Etiketlerini Göster';
	@override String get showNavBarLabelsDescription => 'Gezinme çubuğu simgelerinin altında metin etiketlerini göster';
	@override String get startupSection => 'Başlangıç Bölümü';
	@override String get showExploreTab => 'Keşfet sekmesini göster';
	@override String get showExploreTabDescription => 'Keşfet sekmesini Seerr içerikleriyle göster';
	@override String get liveTvDefaultFavorites => 'Canlı TV\'de Favorileri Varsayılan Yap';
	@override String get liveTvDefaultFavoritesDescription => 'Canlı TV açıldığında yalnızca favori kanalları göster';
	@override String get general => 'Genel';
	@override String get generalDescription => 'Dil, başlangıç ve pencere davranışı';
	@override String get languageAndRegion => 'Dil ve Bölge';
	@override String get startup => 'Başlangıç';
	@override String get display => 'Ekran';
	@override String get libraryAndCards => 'Kitaplık ve Kartlar';
	@override String get homeScreen => 'Ana Ekran';
	@override String get navigation => 'Gezinme';
	@override String get window => 'Pencere';
	@override String get liveTv => 'Canlı TV';
	@override String get player => 'Oynatıcı';
	@override String get videoAndDisplay => 'Video ve Ekran';
	@override String get audio => 'Ses';
	@override String get quality => 'Kalite';
	@override String get subtitles => 'Altyazılar';
	@override String get seekAndTiming => 'Sarılma ve Zamanlama';
	@override String get behavior => 'Davranış';
	@override String get gestures => 'Hareketler';
	@override String get gestureBrightnessSwipe => 'Parlaklık Kaydırması';
	@override String get gestureBrightnessSwipeDescription => 'Parlaklığı ayarlamak için sol kenarda yukarı veya aşağı kaydırın';
	@override String get gestureVolumeSwipe => 'Ses Kaydırması';
	@override String get gestureVolumeSwipeDescription => 'Sesi ayarlamak için sağ kenarda yukarı veya aşağı kaydırın';
	@override String get gesturePinchToZoom => 'Kıstırarak Yakınlaştır';
	@override String get gesturePinchToZoomDescription => 'Yakınlaştırmak veya uzaklaştırmak için videoyu kıstırın';
	@override String get rememberBrightnessLevel => 'Parlaklık Seviyesini Hatırla';
	@override String get rememberBrightnessLevelDescription => 'Oynatmayı son kaydırmayla ayarlanan parlaklıkta başlat';
	@override String get controls => 'Kontroller';
	@override String get rememberPlayerChanges => 'Oynatıcı değişikliklerini hatırla';
	@override String get rememberPlayerChangesDescription => 'Oynatma sırasında yapılan değişikliklerin kaydedilip yeniden uygulanacağı yer';
	@override String get scopePlaybackSpeed => 'Oynatma hızı';
	@override String get scopeShaderPreset => 'Gölgelendirici ön ayarı';
	@override String get scopeAspectRatio => 'En-boy oranı';
	@override String get scopeSyncOffsets => 'Ses ve altyazı senkronizasyonu';
	@override String get playerScopeOff => 'Kaydetme';
	@override String get playerScopeGlobal => 'Her yerde';
	@override String get playerScopeLibrary => 'Kitaplık başına';
	@override String get playerScopeTitle => 'Dizi veya film başına';
	@override String get exportDialogTitle => 'Plezy ayarlarını dışa aktar';
}

// Path: search
class _Translations$search$tr extends Translations$search$en {
	_Translations$search$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get tryDifferentTerm => 'Farklı bir arama terimi deneyin';
	@override String get searchYourMedia => 'Medyanızda arayın';
}

// Path: hotkeys
class _Translations$hotkeys$tr extends Translations$hotkeys$en {
	_Translations$hotkeys$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String setShortcutFor({required Object actionName}) => '${actionName} için Kısayol Ayarla';
	@override String get clearShortcut => 'Kısayolu temizle';
	@override String get noShortcutSet => 'Kısayol ayarlanmadı';
	@override String get currentShortcut => 'Mevcut kısayol:';
	@override String get pressToRecord => 'Kısayol kaydetmek için seçin';
	@override String get recordingShortcut => 'Şimdi kısayol tuşuna basın';
	@override late final _Translations$hotkeys$actions$tr actions = _Translations$hotkeys$actions$tr._(_root);
}

// Path: fileInfo
class _Translations$fileInfo$tr extends Translations$fileInfo$en {
	_Translations$fileInfo$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Dosya Bilgisi';
	@override String get overview => 'Genel Bakış';
	@override String get video => 'Video';
	@override String get audio => 'Ses';
	@override String get subtitles => 'Altyazılar';
	@override String get images => 'Gömülü Görseller';
	@override String get dataStreams => 'Veri Akışları';
	@override String get lyrics => 'Şarkı Sözleri';
	@override String get file => 'Dosya';
	@override String get attachments => 'Ekler';
	@override String get delivery => 'Teslimat';
	@override String versionCounter({required Object index, required Object count}) => 'Sürüm ${index} / ${count}';
	@override String fileCounter({required Object index, required Object count}) => 'Dosya ${index} / ${count}';
	@override String get noStreams => 'Sunucu bu dosya için hiçbir akış bildirmedi.';
	@override String get copyPath => 'Yolu Kopyala';
	@override String get pathCopied => 'Dosya yolu kopyalandı';
	@override String get codec => 'Kodek';
	@override String get codecTag => 'Codec Etiketi';
	@override String get resolution => 'Çözünürlük';
	@override String get codedResolution => 'Kodlanmış Çözünürlük';
	@override String get bitrate => 'Bit Hızı (Bitrate)';
	@override String get frameRate => 'Kare Hızı';
	@override String get rotation => 'Döndürme';
	@override String get comment => 'Yorum';
	@override String get audioDescription => 'Sesli Betimleme';
	@override String get headerCompression => 'Başlık Sıkıştırması';
	@override String get sidecarFile => 'Yan Dosya';
	@override String get transportTimestamp => 'İletim Zaman Damgası';
	@override String get displayOffset => 'Görüntü Ofseti';
	@override String get previewFailureCode => 'Önizleme Hata Kodu';
	@override String get previewRetries => 'Önizleme Denemeleri';
	@override String get aspectRatio => 'En Boy Oranı';
	@override String get pixelAspectRatio => 'Piksel En Boy Oranı';
	@override String get profile => 'Profil';
	@override String get level => 'Seviye';
	@override String get bitDepth => 'Bit Derinliği';
	@override String get pixelFormat => 'Piksel Biçimi';
	@override String get colorSpace => 'Renk Alanı';
	@override String get colorRange => 'Renk Aralığı';
	@override String get colorPrimaries => 'Ana Renkler';
	@override String get colorTransfer => 'Renk Aktarımı';
	@override String get chromaSubsampling => 'Renk Alt Örneklemesi';
	@override String get chromaLocation => 'Chroma Konumu';
	@override String get scanType => 'Tarama Türü';
	@override String get interlaced => 'Geçmeli';
	@override String get anamorphic => 'Anamorfik';
	@override String get referenceFrames => 'Referans Kareler';
	@override String get dynamicRange => 'Dinamik Aralık';
	@override String get dolbyVision => 'Dolby Vision';
	@override String get dolbyVisionLevel => 'Dolby Vision Seviyesi';
	@override String get dolbyVisionVersion => 'Dolby Vision Sürümü';
	@override String get dolbyVisionLayers => 'Dolby Vision Katmanları';
	@override String get baseLayerCompatibility => 'Temel Katman Uyumluluğu';
	@override String get avcBitstream => 'AVC Bit Akışı';
	@override String get nalLengthSize => 'NAL Uzunluk Boyutu';
	@override String get scalingMatrix => 'Özel Ölçekleme Matrisi';
	@override String get streamIdentifier => 'Akış Tanımlayıcısı';
	@override String get streamIndex => 'Akış Dizini';
	@override String get streamId => 'Akış Kimliği';
	@override String get language => 'Dil';
	@override String get languageCode => 'Dil Kodu';
	@override String get streamTitle => 'Parça Başlığı';
	@override String get channels => 'Kanallar';
	@override String get sampleRate => 'Örnekleme Hızı';
	@override String get spatialAudio => 'Uzamsal Ses';
	@override String get textBased => 'Metin Tabanlı';
	@override String get subtitleFormat => 'Yan Dosya Biçimi';
	@override String get provider => 'Sağlayıcı';
	@override String get matchScore => 'Eşleşme Puanı';
	@override String get externalDelivery => 'Ayrı Olarak Sunulabilir';
	@override String get sidecarPath => 'Yan Dosya Yolu';
	@override String get sourceStream => 'Kopyalandığı Yer';
	@override String get temporary => 'Geçici';
	@override String get timeBase => 'Zaman Tabanı';
	@override String get overallBitrate => 'Genel Bit Hızı';
	@override String get path => 'Yol';
	@override String get fileName => 'Dosya Adı';
	@override String get size => 'Boyut';
	@override String get totalSize => 'Toplam Boyut';
	@override String get container => 'Kapsayıcı';
	@override String get duration => 'Süre';
	@override String get previewThumbnails => 'Önizleme Küçük Resimleri';
	@override String get previewIndex => 'Önizleme Dizini';
	@override String get packetLength => 'Paket Uzunluğu';
	@override String get filePresent => 'Dosya Mevcut';
	@override String get fileReadable => 'Sunucu Tarafından Okunabilir';
	@override String get streamPath => 'Akış Yolu';
	@override String get optimizedForStreaming => 'Akış İçin Optimize Edilmiş';
	@override String get has64bitOffsets => '64-bit Ofsetler';
	@override String get protocol => 'Protokol';
	@override String get mediaType => 'Medya Türü';
	@override String get sourceKind => 'Kaynak Türü';
	@override String get optimizedVersion => 'Optimize Edilmiş Sürüm';
	@override String get optimizationTarget => 'Optimizasyon Hedefi';
	@override String get deletedAt => 'Silindi';
	@override String get remoteSource => 'Uzak Kaynak';
	@override String get infiniteStream => 'Sonsuz Akış';
	@override String get directPlay => 'Doğrudan Oynatma';
	@override String get directStream => 'Doğrudan Akış';
	@override String get transcoding => 'Kod Dönüştürme';
	@override String get etag => 'ETag';
	@override String get versionId => 'Sürüm Kimliği';
	@override String get fileId => 'Dosya Kimliği';
	@override String get defaultAudioTrack => 'Varsayılan Ses Parçası';
	@override String get defaultSubtitleTrack => 'Varsayılan Altyazı Parçası';
	@override String get subtitlesOff => 'Kapalı';
	@override String get flagDefault => 'Varsayılan';
	@override String get flagForced => 'Zorunlu';
	@override String get flagSelected => 'Seçili';
	@override String get flagExternal => 'Harici';
	@override String get flagHearingImpaired => 'İşitme Engelliler İçin';
	@override String get flagDub => 'Dublaj';
	@override String get flagOriginal => 'Orijinal';
	@override String get channelsMono => 'Mono';
	@override String dolbyVisionProfile({required Object profile}) => 'Profil ${profile}';
}

// Path: mediaMenu
class _Translations$mediaMenu$tr extends Translations$mediaMenu$en {
	_Translations$mediaMenu$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get markAsWatched => 'İzlendi Olarak İşaretle';
	@override String get markAsUnwatched => 'İzlenmedi Olarak İşaretle';
	@override String get removeFromContinueWatching => 'İzlemeye Devam Et\'ten Kaldır';
	@override String get viewDetails => 'Detayları görüntüle';
	@override String get goToSeries => 'Diziye git';
	@override String get shufflePlay => 'Karışık Oynat';
	@override String get shuffleNotAvailableOffline => 'Karışık oynatma çevrimdışıyken kullanılamaz';
	@override String get fileInfo => 'Dosya Bilgisi';
	@override String get deleteEpisodeFromServer => 'Bölümü sunucudan sil';
	@override String get deleteSeasonFromServer => 'Sezonu sunucudan sil';
	@override String get deleteShowFromServer => 'Diziyi sunucudan sil';
	@override String get deleteMovieFromServer => 'Filmi sunucudan sil';
	@override String get deleteEpisodeTitle => 'Bu bölüm silinsin mi?';
	@override String get deleteSeasonTitle => 'Bu sezon silinsin mi?';
	@override String get deleteShowTitle => 'Bu dizi silinsin mi?';
	@override String get deleteMovieTitle => 'Bu film silinsin mi?';
	@override String get deleteEpisodeConfirm => 'Bölümü Sil';
	@override String get deleteSeasonConfirm => 'Sezonu Sil';
	@override String get deleteShowConfirm => 'Diziyi Sil';
	@override String get deleteMovieConfirm => 'Filmi Sil';
	@override String get deleteAnyway => 'Yine de Sil';
	@override String confirmDeleteTarget({required Object title}) => '${title} sunucunuzdan kalıcı olarak silinsin mi?';
	@override String get deleteMultipleWarning => 'Bu işlem tüm bölümleri ve dosyalarını içerir.';
	@override String deleteEpisodeCountWarning({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Bu, içindeki ${n} bölümü ve dosyasını siler.',
		other: 'Bu, içindeki ${n} bölümü ve dosyalarını siler.',
	);
	@override String deleteMultiPartWarning({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Bu öge ${n} dosya olarak saklanıyor ve silinecek.',
		other: 'Bu öge ${n} dosyaya bölünmüş olarak saklanıyor ve hepsi silinecek.',
	);
	@override String deleteSharedFileHeading({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} başka bölüm aynı dosyada saklanıyor ve o da silinecek:',
		other: '${n} başka bölüm aynı dosyada saklanıyor ve onlar da silinecek:',
	);
	@override String get deleteScopeUnverifiedProbeFailed => 'Plezy bunun hangi dosyaları sileceğini kontrol edemedi, bu yüzden yukarıda adı geçen ögeden daha fazlasını silebilir. İptal edip tekrar deneyin veya yine de silin.';
	@override String get deleteScopeUnverifiedNoFileInfo => 'Sunucunuz bu öge için dosya ayrıntıları sağlamadı, bu yüzden Plezy bunun hangi dosyaları sileceğini kontrol edemiyor. Yukarıda adı geçen ögeden daha fazlasını silebilir.';
	@override String get mediaDeletedSuccessfully => 'Medya ögesi başarıyla silindi';
	@override String get mediaFailedToDelete => 'Medya ögesi silinemedi';
	@override String get rate => 'Oyla';
	@override String get playFromBeginning => 'Baştan Oynat';
	@override String get playVersion => 'Sürümü Oynat...';
}

// Path: rateSheet
class _Translations$rateSheet$tr extends Translations$rateSheet$en {
	_Translations$rateSheet$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Oyla';
	@override String get server => 'Sunucu';
	@override String get favorite => 'Favori';
	@override String get favorited => 'Favorilere Eklendi';
	@override String get saved => 'Kaydedildi';
	@override String get noConnectedServices => 'Orada oylamak için Ayarlar\'dan bir servis bağlayın.';
}

// Path: accessibility
class _Translations$accessibility$tr extends Translations$accessibility$en {
	_Translations$accessibility$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String mediaCardMovie({required Object title}) => '${title}, film';
	@override String mediaCardShow({required Object title}) => '${title}, TV dizisi';
	@override String mediaCardEpisode({required Object title, required Object episodeInfo}) => '${title}, ${episodeInfo}';
	@override String mediaCardSeason({required Object title, required Object seasonInfo}) => '${title}, ${seasonInfo}';
	@override String get mediaCardWatched => 'izlendi';
	@override String mediaCardPartiallyWatched({required Object percent}) => '%${percent} izlendi';
	@override String get mediaCardUnwatched => 'izlenmedi';
	@override String get tapToPlay => 'Oynatmak için dokunun';
	@override String get decrease => 'Azalt';
	@override String get increase => 'Artır';
	@override String decreaseValue({required Object label}) => '${label} değerini azalt';
	@override String increaseValue({required Object label}) => '${label} değerini artır';
	@override String get hue => 'Renk Tonu';
	@override String get saturation => 'Doygunluk';
	@override String get brightness => 'Parlaklık';
	@override String get hexColor => 'Hex rengi';
	@override String get expandText => 'Metni genişlet';
	@override String get collapseText => 'Metni daralt';
	@override String get alphabetNavigation => 'Alfabe gezinmesi';
	@override String rowColumnPosition({required Object row, required Object rowCount, required Object column, required Object columnCount}) => 'Satır ${row} / ${rowCount}, sütun ${column} / ${columnCount}';
	@override String rowPosition({required Object row, required Object rowCount}) => 'Satır ${row} / ${rowCount}';
	@override String get autoScrollPlay => 'Otomatik kaydırmayı başlat';
	@override String get autoScrollPause => 'Otomatik kaydırmayı duraklat';
	@override String get hueShort => 'H';
	@override String get saturationShort => 'S';
	@override String get valueShort => 'V';
}

// Path: tooltips
class _Translations$tooltips$tr extends Translations$tooltips$en {
	_Translations$tooltips$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get shufflePlay => 'Karışık oynat';
	@override String get playTrailer => 'Fragmanı oynat';
	@override String get markAsWatched => 'İzlendi olarak işaretle';
	@override String get markAsUnwatched => 'İzlenmedi olarak işaretle';
}

// Path: audioTracks
class _Translations$audioTracks$tr extends Translations$audioTracks$en {
	_Translations$audioTracks$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String track({required Object n}) => 'Ses Parçası ${n}';
}

// Path: videoControls
class _Translations$videoControls$tr extends Translations$videoControls$en {
	_Translations$videoControls$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get audioLabel => 'Ses';
	@override String get subtitlesLabel => 'Altyazı';
	@override String addTime({required Object amount, required Object unit}) => '+${amount}${unit}';
	@override String get letterbox => 'Geniş Ekran (Letterbox)';
	@override String get fillScreen => 'Ekrana Doldur';
	@override String get stretch => 'Uzat';
	@override String get lockRotation => 'Döndürmeyi kilitle';
	@override String get unlockRotation => 'Döndürme kilidini aç';
	@override String get timerActive => 'Zamanlayıcı Aktif';
	@override String playbackWillPauseIn({required Object duration}) => 'Oynatma ${duration} sonra duraklatılacak';
	@override String get sleepTimerEndOfVideo => 'Mevcut videonun sonu';
	@override String get sleepTimerStopAtHeader => 'Durma zamanı';
	@override String get sleepTimerDurationHeader => 'Zamanlayıcı';
	@override String get playbackWillPauseAtEnd => 'Oynatma bu videonun sonunda duraklatılacak';
	@override String get stillWatching => 'Hâlâ izliyor musunuz?';
	@override String pausingIn({required Object seconds}) => '${seconds}sn içinde duraklatılıyor';
	@override String get continueWatching => 'Devam Et';
	@override String get autoPlayNext => 'Sonrakini Otomatik Oynat';
	@override String get playNext => 'Sonrakini Oynat';
	@override String get playButton => 'Oynat';
	@override String get pauseButton => 'Duraklat';
	@override String get playbackPaused => 'Duraklatıldı';
	@override String get playbackResumed => 'Oynatılıyor';
	@override String get loadingVideo => 'Video yükleniyor';
	@override String get showPlaybackControls => 'Oynatma kontrollerini göster';
	@override String get hidePlaybackControls => 'Oynatma kontrollerini gizle';
	@override String seekBackwardButton({required Object seconds}) => '${seconds} saniye geri sar';
	@override String seekForwardButton({required Object seconds}) => '${seconds} saniye ileri sar';
	@override String get previousButton => 'Önceki bölüm';
	@override String get nextButton => 'Sonraki bölüm';
	@override String get previousChapterButton => 'Önceki kısım';
	@override String get nextChapterButton => 'Sonraki kısım';
	@override String get muteButton => 'Sesi Kıs';
	@override String get unmuteButton => 'Sesi Aç';
	@override String get settingsButton => 'Oynatma Ayarları';
	@override String get tracksButton => 'Ses ve Altyazı';
	@override String get chaptersButton => 'Kısımlar';
	@override String get versionQualityButton => 'Sürüm ve Kalite';
	@override String get versionColumnHeader => 'Sürüm';
	@override String get qualityColumnHeader => 'Kalite';
	@override String get qualityOriginal => 'Orijinal';
	@override String qualityPresetLabel({required Object resolution, required Object bitrate}) => '${resolution}p ${bitrate} Mbps';
	@override String get transcodeUnavailableFallback => 'Kod dönüştürme kullanılamıyor — orijinal kalitede oynatılıyor';
	@override String get playingOriginalAboveSource => 'Bu dosya zaten bu kalitede veya daha düşük — orijinal oynatılıyor';
	@override String get serverConverted => 'Sunucu tarafından dönüştürüldü';
	@override String get conversionReasonBitrateLimit => 'ev dışı sınırı';
	@override String get conversionReasonSound => 'ses dönüştürüldü';
	@override String get conversionReasonPicture => 'görüntü biçimi desteklenmiyor';
	@override String get conversionReasonSubtitles => 'altyazılar görüntüye gömüldü';
	@override String get conversionReasonDiscImage => 'disk görüntüsü';
	@override String get subtitleUnavailableFallback => 'Seçilen altyazı yüklenemedi — altyazısız devam ediliyor';
	@override String get pipButton => 'Pencere İçinde Pencere modu';
	@override String get aspectRatioButton => 'En boy oranı';
	@override String get ambientLighting => 'Ortam aydınlatması';
	@override String get fullscreenButton => 'Tam ekrana geç';
	@override String get exitFullscreenButton => 'Tam ekrandan çık';
	@override String get alwaysOnTopButton => 'Her zaman üstte';
	@override String get rotationLockButton => 'Döndürme kilidi';
	@override String get lockScreen => 'Ekranı kilitle';
	@override String get screenLockButton => 'Ekran kilidi';
	@override String get longPressToUnlock => 'Kilidi açmak için uzun basın';
	@override String get timelineSlider => 'Video zaman çubuğu';
	@override String get volumeSlider => 'Ses seviyesi';
	@override String endsAt({required Object time}) => 'Bitiş saati: ${time}';
	@override String get pipActive => 'Pencere İçinde Pencere modunda oynatılıyor';
	@override String get pipFailed => 'Pencere içinde pencere modu başlatılamadı';
	@override String get screenshotSaved => 'Ekran görüntüsü kaydedildi';
	@override String zoomPercent({required Object percent}) => 'Yakınlaştırma %${percent}';
	@override String volumePercent({required Object percent}) => 'Ses %${percent}';
	@override late final _Translations$videoControls$pipErrors$tr pipErrors = _Translations$videoControls$pipErrors$tr._(_root);
	@override String get chapters => 'Kısımlar';
	@override String get noChaptersAvailable => 'Kısım bulunmuyor';
	@override String get queue => 'Kuyruk';
	@override String get noQueueItems => 'Kuyrukta öge yok';
	@override String get noAudioDevicesAvailable => 'Kullanılabilir ses cihazı yok';
	@override String get searchSubtitles => 'Altyazı Ara';
	@override String get language => 'Dil';
	@override String get noSubtitlesFound => 'Altyazı bulunamadı';
	@override String get subtitleDownloaded => 'Altyazı indirildi';
	@override String get subtitleDownloadedNotApplied => 'Altyazı indirildi ancak seçilemedi';
	@override String get subtitleDownloadFailed => 'Altyazı indirilemedi';
	@override String get searchLanguages => 'Dillerde ara...';
	@override String get skipIntro => 'İntroyu atla';
	@override String get skipCredits => 'Jeneriği atla';
	@override String get nextEpisode => 'Sonraki bölüm';
	@override String subtitleTrack({required Object n}) => 'Parça ${n}';
	@override String subtitleFile({required Object name}) => 'Altyazı ${name}';
	@override String forcedTrack({required Object label}) => '${label} (Zorunlu)';
	@override String get osdSubtitlesOff => 'Altyazı: Kapalı';
	@override String osdSubtitles({required Object track}) => 'Altyazı: ${track}';
	@override String osdAudio({required Object track}) => 'Ses: ${track}';
}

// Path: messages
class _Translations$messages$tr extends Translations$messages$en {
	_Translations$messages$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get markedAsWatched => 'İzlendi olarak işaretlendi';
	@override String get markedAsUnwatched => 'İzlenmedi olarak işaretlendi';
	@override String get markedAsWatchedOffline => 'İzlendi olarak işaretlendi (çevrimiçi olunca senkronize edilecek)';
	@override String get markedAsUnwatchedOffline => 'İzlenmedi olarak işaretlendi (çevrimiçi olunca senkronize edilecek)';
	@override String autoRemovedWatchedDownload({required Object title}) => 'Otomatik kaldırıldı: ${title}';
	@override String autoRemovedWatchedDownloads({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'İzlenen ${n} indirme otomatik kaldırıldı',
		other: 'İzlenen ${n} indirme otomatik kaldırıldı',
	);
	@override String get removedFromContinueWatching => 'İzlemeye Devam Et\'ten kaldırıldı';
	@override String errorLoading({required Object error}) => 'Hata: ${error}';
	@override String get searchPartialResults => 'Bazı medya sunucularında arama yapılamadı. Kullanılabilir sonuçlar gösteriliyor.';
	@override String get streamInterrupted => 'Akış kesintiye uğradı. Tekrar denemek için oynatın veya sarın.';
	@override String get liveStreamInterrupted => 'Canlı akış kesintiye uğradı. Tekrar denemek için oynatın.';
	@override String get fileInfoNotAvailable => 'Dosya bilgisi mevcut değil';
	@override String get playbackAuthenticationRequired => 'Bu ögeyi oynatmak için medya sunucusuna tekrar giriş yapın.';
	@override String get playbackServerUnavailable => 'Medya sunucusu kullanılabilir değil. Daha sonra tekrar deneyin.';
	@override String get playbackDataInvalid => 'Sunucu geçersiz oynatma bilgisi döndürdü.';
	@override String get playbackCancelled => 'Oynatma iptal edildi.';
	@override String get playbackFailed => 'Oynatma başlatılamadı.';
	@override String playbackFailedDetail({required Object error}) => 'Oynatma başlatılamadı: ${error}';
	@override String get audioOutputFailed => 'Ses çıkışı yanıt vermeyi durdurdu. TV\'nin veya alıcının ses bağlantısını kontrol edin; diğer uygulamalarda da ses yoksa cihazı yeniden başlatın.';
	@override String get mediaUnavailable => 'Bu içerik artık mevcut değil.';
	@override String errorLoadingFileInfo({required Object error}) => 'Dosya bilgisi yüklenirken hata: ${error}';
	@override String get errorLoadingSeries => 'Dizi yüklenirken hata';
	@override String get musicNotSupported => 'Müzik oynatma henüz desteklenmiyor';
	@override String get noDescriptionAvailable => 'Açıklama mevcut değil';
	@override String get noProfilesAvailable => 'Profil bulunmuyor';
	@override String get contactAdminForProfiles => 'Profil eklemek için sunucu yöneticinizle iletişime geçin';
	@override String get logsCleared => 'Günlükler temizlendi';
	@override String get logsCopied => 'Günlükler panoya kopyalandı';
	@override String get noLogsAvailable => 'Günlük yok';
	@override String metadataRefreshing({required Object title}) => '"${title}" için meta veriler yenileniyor...';
	@override String metadataRefreshStarted({required Object title}) => '"${title}" için meta veri yenilemesi başladı';
	@override String metadataRefreshFailed({required Object error}) => 'Meta veriler yenilenemedi: ${error}';
	@override String get logoutConfirm => 'Çıkış yapmak istediğinizden emin misiniz?';
	@override String get noSeasonsFound => 'Sezon bulunamadı';
	@override String get seasonsLoadFailed => 'Sezonlar yüklenemedi';
	@override String get noEpisodesFound => 'İlk sezonda bölüm bulunamadı';
	@override String get noEpisodesFoundGeneral => 'Bölüm bulunamadı';
	@override String get episodesLoadFailed => 'Bölümler yüklenemedi';
	@override String get noResultsFound => 'Sonuç bulunamadı';
	@override String sleepTimerSet({required Object label}) => 'Uyku zamanlayıcısı ${label} için ayarlandı';
	@override String get noItemsAvailable => 'Öge bulunmuyor';
	@override String get failedToCreatePlayQueueNoItems => 'Oynatma kuyruğu oluşturulamadı — öge yok';
	@override String failedPlayback({required Object action, required Object error}) => '${action} başarısız oldu: ${error}';
	@override String get switchingToCompatiblePlayer => 'Uyumlu oynatıcıya geçiliyor...';
	@override String get serverLimitTitle => 'Oynatma başarısız oldu';
	@override String get serverLimitBody => 'Sunucu hatası (HTTP 500). Muhtemelen bir bant genişliği/kod dönüştürme sınırı bu oturumu reddetti. Sunucu sahibinden bunu ayarlamasını isteyin.';
	@override String get mediaUnreadableTitle => 'Dosya kullanılamıyor';
	@override String get mediaUnreadableBody => 'Sunucu bu ögeyi buldu ancak dosyasını okuyamadı (HTTP 404). Dosya büyük olasılıkla taşındı, silindi veya depolama alanı çevrimdışı. Sunucu sahibinden dosyayı kontrol edip kitaplığı yeniden taramasını isteyin.';
	@override String get serverBusyTitle => 'Akış kullanılamıyor';
	@override String get serverBusyBody => 'Sunucu bu dosyayı yayınlamayı sürekli reddetti (HTTP 503). Sunucu yeniden başlatılıyor veya meşgul olabilir ya da dosyanın bulunduğu depolama birimi çevrim dışı olabilir. Kısa süre sonra tekrar deneyin — sorun devam ederse sunucu sahibinden sunucuyu ve dosyanın bulunduğu depolama birimini kontrol etmesini isteyin.';
	@override String get logsUploaded => 'Günlükler yüklendi';
	@override String get logsUploadFailed => 'Günlükler yüklenemedi';
	@override String get logId => 'Günlük Kimliği (ID)';
	@override String get burnedSubtitlesUseMenu => 'Altyazılar bu akışın görüntüsüne gömülü. Bunları altyazı menüsünden değiştirin.';
	@override String get noVideoUrl => 'Kullanılabilir video URL\'si yok';
	@override String get playbackNoMediaSources => 'Sunucu oynatılabilir medya kaynağı döndürmedi';
	@override String get playbackDataNotPrepared => 'Oynatma, veriler hazır olmadan başlatıldı';
	@override String get trackSelectionNotRemembered => 'Bu parça seçimi yalnızca mevcut oynatma için geçerlidir.';
	@override String get serverUnavailableForProfile => 'Etkin profil için kullanılabilir sunucu yok';
}

// Path: subtitlingStyling
class _Translations$subtitlingStyling$tr extends Translations$subtitlingStyling$en {
	_Translations$subtitlingStyling$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get text => 'Metin';
	@override String get border => 'Kenarlık';
	@override String get background => 'Arka Plan';
	@override String get fontSize => 'Yazı Boyutu';
	@override String get textColor => 'Metin Rengi';
	@override String get borderSize => 'Kenarlık Boyutu';
	@override String get borderColor => 'Kenarlık Rengi';
	@override String get backgroundOpacity => 'Arka Plan Saydamlığı';
	@override String get backgroundColor => 'Arka Plan Rengi';
	@override String get position => 'Konum';
	@override String get assOverride => 'ASS Geçersiz Kılma';
	@override String get overrideScale => 'Ölçekle';
	@override String get overrideForce => 'Zorla';
	@override String get overrideStrip => 'Biçimlendirmeyi kaldır';
	@override String get positionTop => 'Üst';
	@override String get positionBottom => 'Alt';
	@override String get useMargins => 'Kenar boşluklarını kullan';
	@override String get useMarginsDescription => 'Metin altyazılarına videonun dışındaki alanda izin ver. Biçimlendirilmiş altyazılar orijinal konumlarını koruyabilir.';
	@override String get anchorToScreen => 'Ekrana sabitle';
	@override String get anchorToScreenDescription => 'Metin altyazılarını geniş ekran videonun altındaki siyah çubuklarda göster';
	@override String get bold => 'Kalın';
	@override String get italic => 'İtalik';
	@override String get renderResolution => 'İşleme Çözünürlüğü';
	@override String get renderResolutionScreen => 'Ekran çözünürlüğü';
	@override String get renderResolutionVideo => 'Video çözünürlüğü';
}

// Path: mpvConfig
class _Translations$mpvConfig$tr extends Translations$mpvConfig$en {
	_Translations$mpvConfig$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'mpv.conf';
	@override String get description => 'Gelişmiş video oynatıcı ayarları';
	@override String get presets => 'Önayarlar';
	@override String get noPresets => 'Kayıtlı önayar yok';
	@override String get saveAsPreset => 'Önayar Olarak Kaydet...';
	@override String get presetName => 'Önayar Adı';
	@override String get presetNameHint => 'Bu önayar için bir isim girin';
	@override String get loadPreset => 'Yükle';
	@override String get deletePreset => 'Sil';
	@override String get presetSaved => 'Önayar kaydedildi';
	@override String get presetLoaded => 'Önayar yüklendi';
	@override String get presetDeleted => 'Önayar silindi';
	@override String get confirmDeletePreset => 'Bu önayarı silmek istediğinizden emin misiniz?';
	@override String get configPlaceholder => 'gpu-api=vulkan\nhwdec=auto\n# yorum';
	@override String get lineHint => 'option=value';
	@override String get addLine => 'Satır Ekle';
	@override String get removeLine => 'Satırı Kaldır';
	@override String get embeddedVoHint => 'vo, gpu-context ve gpu-api Linux\'ta yok sayılır: gömülü video her zaman video düzleminde vo=libmpv üzerinden işlenir ve gpu-next (ArtCNN gibi compute shader\'ların ihtiyaç duyduğu) gömülü olarak çalışamaz.';
}

// Path: dialog
class _Translations$dialog$tr extends Translations$dialog$en {
	_Translations$dialog$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get confirmAction => 'Eylemi Onayla';
}

// Path: profiles
class _Translations$profiles$tr extends Translations$profiles$en {
	_Translations$profiles$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get addPlezyProfile => 'Plezy profili ekle';
	@override String get switchingProfile => 'Profil değiştiriliyor…';
	@override String get deleteThisProfileTitle => 'Bu profil silinsin mi?';
	@override String deleteThisProfileMessage({required Object displayName}) => '${displayName} kişisi kaldırılacak. Bağlantılar etkilenmez.';
	@override String get active => 'Aktif';
	@override String get manage => 'Yönet';
	@override String get delete => 'Sil';
	@override String get sectionTitle => 'Profiller';
	@override String get summarySingle => 'Yönetilen kullanıcıları ve yerel kimlikleri karıştırmak için profiller ekleyin';
	@override String summaryMultipleWithActive({required Object count, required Object activeName}) => '${count} profil · aktif: ${activeName}';
	@override String summaryMultiple({required Object count}) => '${count} profil';
	@override String get removeConnectionTitle => 'Bağlantı kaldırılsın mı?';
	@override String removeConnectionMessage({required Object displayName, required Object connectionLabel}) => '${displayName} kullanıcısının ${connectionLabel} erişimi kaldırılacak. Diğer profiller bunu tutar.';
	@override String get deleteProfileTitle => 'Profil silinsin mi?';
	@override String deleteProfileMessage({required Object displayName}) => '${displayName} ve bağlantıları kaldırılacak. Sunucular kullanılabilir kalır.';
	@override String get profileNameLabel => 'Profil adı';
	@override String get pinProtectionLabel => 'PIN koruması';
	@override String get setPin => 'PIN Ayarla';
	@override String get setPinTitle => 'PIN Ayarla';
	@override String get confirmPinTitle => 'PIN\'i Onayla';
	@override String get pinSet => 'PIN ayarlandı';
	@override String get changePin => 'Değiştir';
	@override String get removePin => 'Kaldır';
	@override String get connectionsLabel => 'Bağlantılar';
	@override String get add => 'Ekle';
	@override String get deleteProfileButton => 'Profili sil';
	@override String get noConnectionsHint => 'Bağlantı yok — bu profili kullanmak için bir tane ekleyin.';
	@override String get noConnections => 'Bağlantı yok';
	@override String get connectionDefault => 'Varsayılan';
	@override String get makeDefault => 'Varsayılan yap';
	@override String get removeConnection => 'Kaldır';
	@override String get profileRenamed => 'Profil yeniden adlandırıldı.';
	@override String borrowAddTo({required Object displayName}) => '${displayName} profiline ekle';
	@override String get borrowExplain => 'Başka bir profilin bağlantısını ödünç alın. PIN korumalı profiller bir PIN gerektirir.';
	@override String get borrowEmpty => 'Henüz ödünç alınacak bir şey yok.';
	@override String get borrowEmptySubtitle => 'Önce başka bir profile PlezyFin bağlayın.';
	@override String get borrowLoadFailed => 'Mevcut bağlantılar yüklenemedi. Tekrar deneyin.';
	@override String borrowFromProfile({required Object displayName}) => '${displayName} profilinden';
	@override String get borrowConnectionBorrowed => 'Bağlantı ödünç alındı.';
	@override String get borrowFailed => 'Bağlantı ödünç alınamadı.';
	@override String get incorrectPin => 'Yanlış PIN.';
	@override String get incorrectPinTryAgain => 'Yanlış PIN. Lütfen tekrar deneyin.';
	@override String get newProfile => 'Yeni profil';
	@override String get profileNameHint => 'ör. Misafirler, Çocuklar, Oturma Odası';
	@override String get pinProtectionOptional => 'PIN koruması (isteğe bağlı)';
	@override String get pinExplain => 'Profiller arasında geçiş yapmak için 4 haneli PIN gereklidir.';
	@override String get continueButton => 'Devam Et';
	@override String get pinsDontMatch => 'PIN\'ler eşleşmiyor';
}

// Path: connections
class _Translations$connections$tr extends Translations$connections$en {
	_Translations$connections$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get sectionTitle => 'Bağlantılar';
	@override String get addConnection => 'Bağlantı ekle';
	@override String get addConnectionSubtitleNoProfile => 'Bir PlezyFin sunucusu bağlayın';
	@override String addConnectionSubtitleScoped({required Object displayName}) => '${displayName} profiline ekle: PlezyFin veya başka bir profil bağlantısı';
	@override String sessionExpiredOne({required Object name}) => '${name} için oturum süresi doldu';
	@override String sessionExpiredMany({required Object count}) => '${count} sunucu için oturum süresi doldu';
	@override String get signInAgain => 'Tekrar giriş yap';
	@override String editMediaBrowserTitle({required Object product}) => '${product} bağlantısını düzenle';
	@override String editMediaBrowserIntro({required Object serverName}) => '${serverName} için URL ekleyin veya kaldırın. Plezy, erişilebilir olan en düşük gecikmeli URL\'yi kullanacak.';
}

// Path: accountPreferences
class _Translations$accountPreferences$tr extends Translations$accountPreferences$en {
	_Translations$accountPreferences$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get sectionTitle => 'Hesap tercihleri';
	@override String hubSubtitleSingle({required Object account}) => 'Ses, altyazı ve kitaplık seçenekleri ${account} hesabına kaydedildi';
	@override String hubSubtitleMultiple({required Object count}) => 'Ses, altyazı ve kitaplık seçenekleri ${count} hesaba kaydedildi';
	@override String get pickAccount => 'Her hesap kendi tercihlerini saklar. Düzenlemek için birini seçin.';
	@override String get storedOnAccount => 'Bu seçenekler hesabın kendisine kaydedilir; böylece hesaba giriş yapan her uygulama bunları kullanır — diğer cihazlarınızdaki Plezy dahil.';
	@override String get noAccounts => 'Yapılandırılacak hesap yok';
	@override String get noAccountsHint => 'Bir PlezyFin sunucusu bağlayın; o hesapta saklanan tercihler burada görünür.';
	@override String get unavailable => 'Bu hesaba ulaşılamıyor';
	@override String get loadFailed => 'Bu tercihler yüklenemedi';
	@override String get noPreference => 'Tercih yok';
	@override String get notSet => 'Ayarlanmadı';
	@override late final _Translations$accountPreferences$groups$tr groups = _Translations$accountPreferences$groups$tr._(_root);
	@override String get preferredAudioLanguage => 'Tercih Edilen Ses Dili';
	@override String get autoSelectAudio => 'Sesi dile göre seç';
	@override String get autoSelectAudioDescription => 'Kapalıyken dosyanın varsayılan olarak işaretlediği ses parçası kullanılır.';
	@override String get preferredSubtitleLanguage => 'Tercih Edilen Altyazı Dili';
	@override String get subtitleMode => 'Altyazıları aç';
	@override late final _Translations$accountPreferences$subtitleModes$tr subtitleModes = _Translations$accountPreferences$subtitleModes$tr._(_root);
	@override String get subtitleAccessibility => 'SDH altyazılar';
	@override late final _Translations$accountPreferences$subtitleAccessibilityOptions$tr subtitleAccessibilityOptions = _Translations$accountPreferences$subtitleAccessibilityOptions$tr._(_root);
	@override String get forcedSubtitles => 'Zorunlu altyazılar';
	@override late final _Translations$accountPreferences$forcedSubtitleOptions$tr forcedSubtitleOptions = _Translations$accountPreferences$forcedSubtitleOptions$tr._(_root);
	@override String get displayMissingEpisodes => 'Eksik bölümleri göster';
	@override String get displayMissingEpisodesDescription => 'Sunucunun bildiği ancak dosyası olmayan bölümleri listele.';
	@override String get hidePlayedInLatest => 'Son Eklenenler\'de izlenen ögeleri gizle';
	@override String get hidePlayedInLatestDescription => 'Sunucunun Son Eklenenler satırlarında daha önce izlediğiniz ögeleri gösterme.';
	@override String get displayCollectionsView => 'Koleksiyonlar görünümünü göster';
	@override String get displayCollectionsViewDescription => 'Sunucunun Koleksiyonlar görünümünü kitaplıklarınızın yanında sunun.';
	@override String get rewatchingInNextUp => 'Tekrar izlenen dizileri Sıradaki\'de tut';
	@override String get rewatchingInNextUpDescription => 'Bir diziyi bitirip tekrar başlattığınızda, Sıradaki diziyi bırakmak yerine tekrar izlemeyi takip eder.';
	@override String get watchedIndicator => 'İzlenme göstergeleri';
	@override late final _Translations$accountPreferences$watchedIndicatorOptions$tr watchedIndicatorOptions = _Translations$accountPreferences$watchedIndicatorOptions$tr._(_root);
	@override String get mediaReviewsVisibility => 'Puanlar ve yorumlar';
	@override late final _Translations$accountPreferences$mediaReviewsOptions$tr mediaReviewsOptions = _Translations$accountPreferences$mediaReviewsOptions$tr._(_root);
}

// Path: discover
class _Translations$discover$tr extends Translations$discover$en {
	_Translations$discover$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Keşfet';
	@override String get noContentAvailable => 'İçerik bulunmuyor';
	@override String get addMediaToLibraries => 'Kitaplıklarınıza biraz medya ekleyin';
	@override String get continueWatching => 'İzlemeye Devam Et';
	@override String continueWatchingIn({required Object library}) => '${library} içinde İzlemeye Devam Et';
	@override String get nextUp => 'Sıradaki';
	@override String nextUpIn({required Object library}) => '${library} içinde Sıradaki';
	@override String get recentlyAdded => 'Son Eklenenler';
	@override String recentlyAddedIn({required Object library}) => '${library} içinde Son Eklenenler';
	@override String latestAlbumsIn({required Object library}) => '${library} içinde Son Albümler';
	@override String recentlyPlayedIn({required Object library}) => '${library} içinde Son Oynatılanlar';
	@override String mostPlayedIn({required Object library}) => '${library} içinde En Çok Oynatılanlar';
	@override String playEpisode({required Object season, required Object episode}) => 'S${season}B${episode}';
	@override String get overview => 'Genel Bakış';
	@override String get cast => 'Oyuncular';
	@override String get extras => 'Fragmanlar ve Ekstralar';
	@override String get studio => 'Stüdyo';
	@override String get rating => 'Derecelendirme';
	@override String get director => 'Yönetmen';
	@override String get directors => 'Yönetmenler';
	@override String get movie => 'Film';
	@override String get tvShow => 'TV Dizisi';
	@override String minutesLeft({required Object minutes}) => '${minutes} dk kaldı';
	@override String get moreLikeThis => 'Buna Benzerler';
	@override String titleCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} başlık',
		other: '${n} başlık',
	);
}

// Path: errors
class _Translations$errors$tr extends Translations$errors$en {
	_Translations$errors$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String searchFailed({required Object error}) => 'Arama başarısız: ${error}';
	@override String get searchUnavailable => 'Arama hiçbir medya sunucusuna ulaşamadı.';
	@override String connectionTimeout({required Object context}) => '${context} yüklenirken bağlantı zaman aşımına uğradı';
	@override String get connectionFailed => 'Medya sunucusuna bağlanılamıyor';
	@override String unableToLoad({required Object context}) => '${context} yüklenemedi. Lütfen tekrar deneyin.';
	@override String get noClientAvailable => 'Kullanılabilir istemci yok';
	@override String failedToSwitchProfile({required Object displayName}) => '${displayName} profiline geçilemedi';
	@override String failedToDeleteProfile({required Object displayName}) => '${displayName} profili silinemedi';
	@override String get failedToRate => 'Puan güncellenemedi';
	@override String get reasonTimedOut => 'bağlantı zaman aşımına uğradı';
	@override String get reasonUnreachable => 'sunucuya ulaşılamadı';
	@override String get reasonRefused => 'sunucu isteği reddetti';
	@override String get reasonNotFound => 'öğe artık sunucuda değil';
	@override String get reasonServerError => 'sunucu bir hata bildirdi';
	@override String get reasonCancelled => 'istek iptal edildi';
	@override String get reasonUnexpected => 'beklenmeyen bir hata oluştu';
}

// Path: libraries
class _Translations$libraries$tr extends Translations$libraries$en {
	_Translations$libraries$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kitaplıklar';
	@override String get fallbackTitle => 'Kitaplık';
	@override String get refreshMetadata => 'Meta Verileri Yenile';
	@override String get noLibrariesFound => 'Kitaplık bulunamadı';
	@override String get allLibrariesHidden => 'Tüm kitaplıklar gizli';
	@override String hiddenLibrariesCount({required Object count}) => 'Gizli kitaplıklar (${count})';
	@override String get thisLibraryIsEmpty => 'Bu kitaplık boş';
	@override String get noItemsMatchFilters => 'Etkin filtrelerle eşleşen öge yok';
	@override String get resetFilters => 'Filtreleri sıfırla';
	@override String get all => 'Tümü';
	@override String get clearAll => 'Tümünü Temizle';
	@override String refreshMetadataConfirm({required Object title}) => '"${title}" kitaplığı için meta verileri yenilemek istediğinizden emin misiniz?';
	@override String get manageLibraries => 'Kitaplıkları Yönet';
	@override String get sort => 'Sırala';
	@override String get sortBy => 'Sıralama Ölçütü';
	@override String get filters => 'Filtreler';
	@override String get confirmActionMessage => 'Bu eylemi gerçekleştirmek istediğinizden emin misiniz?';
	@override String get libraryOptions => 'Kitaplık seçenekleri';
	@override String get content => 'kitaplık içeriği';
	@override String get selectLibrary => 'Kitaplık seç';
	@override String filtersWithCount({required Object count}) => 'Filtreler (${count})';
	@override String get noRecommendations => 'Öneri bulunmuyor';
	@override String get noCollections => 'Bu kitaplıkta koleksiyon yok';
	@override String get noFoldersFound => 'Klasör bulunamadı';
	@override String get folders => 'klasörler';
	@override late final _Translations$libraries$tabs$tr tabs = _Translations$libraries$tabs$tr._(_root);
	@override late final _Translations$libraries$groupings$tr groupings = _Translations$libraries$groupings$tr._(_root);
	@override late final _Translations$libraries$filterCategories$tr filterCategories = _Translations$libraries$filterCategories$tr._(_root);
	@override late final _Translations$libraries$sortLabels$tr sortLabels = _Translations$libraries$sortLabels$tr._(_root);
}

// Path: about
class _Translations$about$tr extends Translations$about$en {
	_Translations$about$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hakkında';
	@override String get openSourceLicenses => 'Açık Kaynak Lisansları';
	@override String versionLabel({required Object version}) => 'Sürüm ${version}';
	@override String get appDescription => 'Flutter için şık bir PlezyFin istemcisi';
	@override String get viewLicensesDescription => 'Üçüncü taraf kütüphanelerin lisanslarını görüntüleyin';
}

// Path: hubDetail
class _Translations$hubDetail$tr extends Translations$hubDetail$en {
	_Translations$hubDetail$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Başlık';
	@override String get releaseYear => 'Yayın Yılı';
	@override String get dateAdded => 'Ekleme Tarihi';
	@override String get rating => 'Puan';
	@override String get noItemsFound => 'Öge bulunamadı';
}

// Path: logs
class _Translations$logs$tr extends Translations$logs$en {
	_Translations$logs$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get clearLogs => 'Günlükleri Temizle';
	@override String get copyLogs => 'Günlükleri Kopyala';
	@override String get uploadLogs => 'Günlükleri Yükle';
}

// Path: startup
class _Translations$startup$tr extends Translations$startup$en {
	_Translations$startup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get failedTitle => 'Plezy başlatılamadı';
	@override String get failedBody => 'Başlatma sırasında bir şeyler ters gitti. Aşağıdaki ayrıntılar neyin başarısız olduğunu gösteriyor.';
	@override String get failedBodyRepairable => 'Plezy\'nin kayıtlı ayar dosyası hasarlı ve Plezy başlamadan önce yeniden oluşturulması gerekiyor. Tekrar denemek işe yaramaz — Depolama Alanını Onar\'ı seçin.';
	@override String get phaseLabel => 'Adım';
	@override String get showDetails => 'Ayrıntıları göster';
	@override String get hideDetails => 'Ayrıntıları gizle';
	@override String get copyDetails => 'Ayrıntıları kopyala';
	@override String get detailsCopied => 'Ayrıntılar panoya kopyalandı';
	@override String get uploadDetails => 'Ayrıntıları yükle';
	@override String get repairStorage => 'Depolama Alanını Onar';
	@override String get repairTitle => 'Kayıtlı veriler onarılsın mı?';
	@override String get repairBodyCommon => 'Plezy\'nin ayar dosyası hasarlı ve okunamıyor. Onarım, her ayarı varsayılanına sıfırlar.';
	@override String get repairBodyOneCredential => 'Kayıtlı bir giriş hasarlı ve okunamıyor. Onarım yalnızca onu kaldırır; diğer ayarlarınıza dokunulmaz.';
	@override String get repairBodySignInsKept => 'Sunucularınız ve profilleriniz giriş yapılı kalmalı.';
	@override String get repairBodySignInsLost => 'Kayıtlı girişlerinizi koruyan anahtar bu dosyadan kurtarılamıyor, bu yüzden her sunucuya ve profile yeniden giriş yapmanız gerekecek. Medya sunucunuzdaki hiçbir şey etkilenmez.';
	@override String get repairBodySessionsUncertain => 'Seerr ayrı saklanır ve korunmayabilir. Plezy neyi koruduğunu sana tam olarak söyleyecek.';
	@override String get repairConfirm => 'Onar';
	@override String get repairSucceeded => 'Depolama alanı onarıldı';
	@override String get repairNeedsRestart => 'Depolama alanı onarıldı — yeniden başlatma gerekli';
	@override String get restartRequiredBody => 'Verileriniz onarıldı, ancak Plezy\'nin bunları kullanabilmesi için temiz bir başlangıç yapması gerekiyor. Plezy\'yi kapatıp yeniden açın.';
	@override String get quitPlezy => 'Plezy\'den Çık';
	@override String get repairFailed => 'Onarım başarısız oldu';
	@override String get repairKeptSignIns => 'Sunucularınız ve profilleriniz hâlâ giriş yapılı.';
	@override String get repairLostSignIns => 'Kayıtlı girişlerinizi koruyan anahtar kurtarılamadı. Her sunucuya ve profile yeniden giriş yapmanız gerekecek.';
	@override String get repairLostSessions => 'Seerr bağlantısı kaybedildi ve yeniden bağlanması gerekiyor.';
	@override String get backupTitle => 'Hasarlı dosyanın bir kopyası saklandı';
	@override String get backupWarning => 'Giriş bilgilerinizi içerir. Yüklemeyin veya paylaşmayın.';
	@override String get deleteBackup => 'Kopyayı Sil';
	@override String get backupDeleted => 'Kopya silindi.';
	@override String get previousFailureTitle => 'Plezy geçen sefer başlatılamadı';
}

// Path: licenses
class _Translations$licenses$tr extends Translations$licenses$en {
	_Translations$licenses$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get relatedPackages => 'İlgili Paketler';
	@override String get license => 'Lisans';
	@override String licenseNumber({required Object number}) => 'Lisans ${number}';
	@override String licensesCount({required Object count}) => '${count} lisans';
}

// Path: navigation
class _Translations$navigation$tr extends Translations$navigation$en {
	_Translations$navigation$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get libraries => 'Kitaplıklar';
	@override String get downloads => 'İndirmeler';
	@override String get liveTv => 'Canlı TV';
	@override String get explore => 'Keşfet';
}

// Path: explore
class _Translations$explore$tr extends Translations$explore$en {
	_Translations$explore$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Keşfet';
	@override String get selectSource => 'Kaynak seçin';
	@override late final _Translations$explore$rows$tr rows = _Translations$explore$rows$tr._(_root);
	@override late final _Translations$explore$status$tr status = _Translations$explore$status$tr._(_root);
	@override String episodeCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} bölüm',
		other: '${n} bölüm',
	);
	@override String get cast => 'Oyuncular';
	@override String get characters => 'Karakterler';
	@override String get addToWatchlist => 'İzleme Listesine Ekle';
	@override String get removeFromWatchlist => 'İzleme Listesinden Kaldır';
	@override String get addedToWatchlist => 'İzleme listesine eklendi';
	@override String get removedFromWatchlist => 'İzleme listesinden kaldırıldı';
	@override String get watchlistUpdateFailed => 'İzleme listesi güncellenemedi';
	@override String get watchlistNoMatch => 'Bu öğe bir izleme listesiyle eşleştirilemedi';
	@override String get notInLibrary => 'Kitaplığınızda yok';
	@override String get inTheseLibraries => 'Bu kitaplıklarda var';
	@override String get checkingLibrary => 'Kitaplığınız kontrol ediliyor...';
	@override String libraryCheckFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} sunucu kontrol edilemedi',
		other: '${n} sunucu kontrol edilemedi',
	);
	@override String get emptyTitle => 'Henüz burada bir şey yok';
	@override String emptyMessage({required Object source}) => '${source} kaynağındaki satırlar içerik bulunduğunda burada görünecektir.';
	@override String searchHint({required Object source}) => '${source} üzerinde ara';
	@override String searchEmpty({required Object query}) => '"${query}" için sonuç bulunamadı';
	@override String searchPrompt({required Object source}) => '${source} üzerinde film ve dizileri arayın.';
	@override String get searchFailed => 'Arama başarısız. Bağlantınızı kontrol edip tekrar deneyin.';
	@override late final _Translations$explore$badge$tr badge = _Translations$explore$badge$tr._(_root);
	@override late final _Translations$explore$stats$tr stats = _Translations$explore$stats$tr._(_root);
	@override late final _Translations$explore$season$tr season = _Translations$explore$season$tr._(_root);
	@override late final _Translations$explore$format$tr format = _Translations$explore$format$tr._(_root);
	@override late final _Translations$explore$sourceMaterial$tr sourceMaterial = _Translations$explore$sourceMaterial$tr._(_root);
	@override late final _Translations$explore$creditRole$tr creditRole = _Translations$explore$creditRole$tr._(_root);
	@override late final _Translations$explore$relation$tr relation = _Translations$explore$relation$tr._(_root);
	@override String broadcast({required Object day, required Object time}) => '${day} ${time} yayınlanır';
	@override String broadcastWithZone({required Object day, required Object time, required Object timezone}) => '${day} ${time} ${timezone} yayınlanır';
	@override late final _Translations$explore$detail$tr detail = _Translations$explore$detail$tr._(_root);
	@override String totalResults({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} sonuç',
		other: '${n} sonuç',
	);
}

// Path: liveTv
class _Translations$liveTv$tr extends Translations$liveTv$en {
	_Translations$liveTv$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Canlı TV';
	@override String get guide => 'Rehber';
	@override String get noChannels => 'Kullanılabilir kanal yok';
	@override String get noDvr => 'Hiçbir sunucuda DVR yapılandırılmadı';
	@override String get serverUnavailable => 'Canlı TV sunucusu kullanılabilir değil.';
	@override String get serverNotConnected => 'Canlı TV sunucusu bağlı değil.';
	@override String get noPrograms => 'Program verisi bulunmuyor';
	@override String get liveStreamFailed => 'Canlı akış başarısız oldu';
	@override String get unknownProgram => 'Bilinmeyen Program';
	@override String channelNumber({required Object number}) => 'Kanal ${number}';
	@override String get unknownChannel => 'Bilinmeyen kanal';
	@override String get live => 'CANLI';
	@override String get reloadGuide => 'Rehberi Yeniden Yükle';
	@override String get searchGuide => 'Rehberde Ara';
	@override String get searchHint => 'Kanal ve program ara';
	@override String searchNoResults({required Object query}) => '"${query}" için eşleşme bulunamadı';
	@override String get channelsSection => 'Kanallar';
	@override String get programsSection => 'Programlar';
	@override String get now => 'Şimdi';
	@override String get today => 'Bugün';
	@override String get tomorrow => 'Yarın';
	@override String get midnight => 'Gece Yarısı';
	@override String get overnight => 'Gece Boyunca';
	@override String get morning => 'Sabah';
	@override String get daytime => 'Gündüz';
	@override String get evening => 'Akşam';
	@override String get lateNight => 'Gece Geç Saatler';
	@override String get watchChannel => 'Kanalı İzle';
	@override String get favorites => 'Favoriler';
	@override String get watchlist => 'İzleme Listesi';
	@override String get reorderFavorites => 'Favorileri Yeniden Sırala';
	@override String get noFavoriteChannels => 'Favori kanal yok';
	@override String get noFavoriteChannelsHint => 'Tüm kanalları gösterin, ardından favorilerinize eklemek için bir kanalı basılı tutun.';
	@override String get showAllChannels => 'Tüm kanalları göster';
	@override String get favoritesLoadFailed => 'Favoriler yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';
	@override String get favoritesUpdateFailed => 'Favoriler güncellenemedi. Bağlantınızı kontrol edip tekrar deneyin.';
	@override String get joinSession => 'Devam Eden Oturuma Katıl';
	@override String watchFromStart({required Object minutes}) => 'Baştan izle (${minutes} dk önce)';
	@override String get watchLive => 'Canlı İzle';
	@override String get goToLive => 'Canlıya Git';
	@override String get record => 'Kaydet';
	@override String get recordEpisode => 'Bölümü Kaydet';
	@override String get recordSeries => 'Diziyi Kaydet';
	@override String get recordOptions => 'Kayıt Seçenekleri';
	@override String get saveTo => 'Şuraya kaydet';
	@override String get recordings => 'Kayıtlar';
	@override String get scheduledRecordings => 'Planlananlar';
	@override String get recordingRules => 'Kayıt Kuralları';
	@override String get noScheduledRecordings => 'Kaydedilecek planlanmış bir şey yok';
	@override String get manageRecording => 'Kaydı yönet';
	@override String get cancelRecording => 'Kaydı iptal et';
	@override String get cancelRecordingTitle => 'Bu kayıt iptal edilsin mi?';
	@override String cancelRecordingMessage({required Object title}) => '${title} artık kaydedilmeyecek.';
	@override String get deleteRule => 'Kuralı sil';
	@override String get deleteRuleTitle => 'Kayıt kuralı silinsin mi?';
	@override String deleteRuleMessage({required Object title}) => '${title} dizisinin gelecek bölümleri kaydedilmeyecek.';
	@override String get recordingScheduled => 'Kayıt planlandı';
	@override String get alreadyScheduled => 'Bu program zaten planlanmış';
	@override String get dvrAdminRequired => 'DVR ayarları bir yönetici hesabı gerektirir';
	@override String get recordingFailed => 'Kayıt planlanamadı';
	@override String get recordingTargetMissing => 'Kayıt kitaplığı belirlenemedi';
	@override String get recordNotAvailable => 'Bu program için kayıt kullanılamıyor';
	@override String get recordingCancelled => 'Kayıt iptal edildi';
	@override String get recordingRuleDeleted => 'Kayıt kuralı silindi';
	@override String get processRecordingRules => 'Kuralları yeniden değerlendir';
	@override String get recordingInProgress => 'Şimdi kaydediliyor';
	@override String recordingsCount({required Object count}) => '${count} planlandı';
	@override String get editRule => 'Kuralı düzenle';
	@override String get editRuleAction => 'Düzenle';
	@override String get recordingRuleUpdated => 'Kayıt kuralı güncellendi';
	@override String get guideReloadRequested => 'Rehber yenilemesi istendi';
	@override String get guideReloadFailed => 'Rehber yenilenemedi';
	@override String get rulesProcessRequested => 'Kuralın yeniden değerlendirilmesi istendi';
	@override String get rulesProcessFailed => 'Kayıt kuralları yeniden değerlendirilemedi';
	@override late final _Translations$liveTv$recordSettings$tr recordSettings = _Translations$liveTv$recordSettings$tr._(_root);
	@override String invalidPlaybackData({required Object product}) => '${product} geçersiz Canlı TV oynatma verileri döndürdü';
	@override String get failedToStartChannel => 'Canlı kanal başlatılamadı';
	@override String get failedToBuildStreamUrl => 'Akış URL\'si oluşturulamadı';
	@override String playbackStartFailed({required Object reason}) => 'Kanal başlatılamadı: ${reason}';
	@override String channelSwitchFailed({required Object reason}) => 'Kanal değiştirilemedi: ${reason}';
}

// Path: collections
class _Translations$collections$tr extends Translations$collections$en {
	_Translations$collections$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Koleksiyonlar';
	@override String get collection => 'Koleksiyon';
	@override String get empty => 'Koleksiyon boş';
	@override String get deleteCollection => 'Koleksiyonu Sil';
	@override String deleteConfirm({required Object title}) => '"${title}" silinsin mi? Bu işlem geri alınamaz.';
	@override String get deleted => 'Koleksiyon silindi';
	@override String get deleteFailed => 'Koleksiyon silinemedi';
	@override String deleteFailedWithError({required Object error}) => 'Koleksiyon silinemedi: ${error}';
}

// Path: playlists
class _Translations$playlists$tr extends Translations$playlists$en {
	_Translations$playlists$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Oynatma Listeleri';
	@override String get playlist => 'Oynatma Listesi';
	@override String get noPlaylists => 'Oynatma listesi bulunamadı';
	@override String get delete => 'Oynatma Listesini Sil';
	@override String get removeItem => 'Oynatma Listesinden Kaldır';
	@override String itemCount({required Object count}) => '${count} öge';
	@override String get oneItem => '1 öge';
	@override String get emptyPlaylist => 'Bu oynatma listesi boş';
	@override String get deleteConfirm => 'Oynatma Listesi Silinsin mi?';
	@override String deleteMessage({required Object name}) => '"${name}" listesini silmek istediğinizden emin misiniz?';
	@override String get deleted => 'Oynatma listesi silindi';
	@override String get itemRemoved => 'Oynatma listesinden kaldırıldı';
	@override String get errorDeleting => 'Oynatma listesi silinemedi';
	@override String get errorReordering => 'Oynatma listesi ögesi yeniden sıralanamadı';
	@override String get errorRemoving => 'Oynatma listesinden kaldırılamadı';
}

// Path: watchTogether
class _Translations$watchTogether$tr extends Translations$watchTogether$en {
	_Translations$watchTogether$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Birlikte İzle';
	@override String get description => 'Arkadaşlarınızla ve ailenizle eş zamanlı içerik izleyin';
	@override String get createSession => 'Oturum Oluştur';
	@override String get creating => 'Oluşturuluyor...';
	@override String get joinSession => 'Oturuma Katıl';
	@override String get joining => 'Katılınıyor...';
	@override String get controlMode => 'Kontrol Modu';
	@override String get controlModeQuestion => 'Oynatmayı kimler kontrol edebilir?';
	@override String get hostOnly => 'Yalnızca Kurucu';
	@override String get anyone => 'Herkes';
	@override String get hostingSession => 'Oturum Sunuluyor';
	@override String get inSession => 'Oturumda';
	@override String get sessionCode => 'Oturum Kodu';
	@override String get openSessionControls => 'Birlikte İzle oturum kontrollerini aç';
	@override String get copySessionCode => 'Oturum kodunu kopyala';
	@override String get hostControlsPlayback => 'Oynatmayı kurucu kontrol eder';
	@override String get anyoneCanControl => 'Oynatmayı herkes kontrol edebilir';
	@override String get hostControls => 'Kurucu kontrol eder';
	@override String get anyoneControls => 'Herkes kontrol eder';
	@override String get participants => 'Katılımcılar';
	@override String get host => 'Kurucu';
	@override String get hostBadge => 'KURUCU';
	@override String get youAreHost => 'Kurucu sizsiniz';
	@override String get makeHost => 'Kurucu Yap';
	@override String get makeHostQuestion => 'Kuruculuk Aktarılsın mı?';
	@override String makeHostConfirm({required Object name}) => '${name} oynatmayı kontrol edecek ve oturumu herkes için yönetecek.';
	@override String get transfer => 'Aktar';
	@override String hostChangedTo({required Object name}) => '${name} artık kurucu';
	@override String get youAreNowHost => 'Artık kurucu sizsiniz';
	@override String hostTransferFailed({required Object name}) => '${name} kurucu yapılamadı';
	@override String get watchingWithOthers => 'Başkalarıyla birlikte izleniyor';
	@override String get endSession => 'Oturumu Bitir';
	@override String get leaveSession => 'Oturumdan Ayrıl';
	@override String get endSessionQuestion => 'Oturum Bitirilsin mi?';
	@override String get leaveSessionQuestion => 'Oturumdan Ayrılınsın mı?';
	@override String get endSessionConfirm => 'Bu işlem tüm katılımcılar için oturumu bitirecektir.';
	@override String get leaveSessionConfirm => 'Oturumdan çıkarılacaksınız.';
	@override String get endSessionConfirmOverlay => 'Bu işlem tüm katılımcılar için izleme oturumunu bitirecektir.';
	@override String get leaveSessionConfirmOverlay => 'İzleme oturumuyla bağlantınız kesilecek.';
	@override String get end => 'Bitir';
	@override String get leave => 'Ayrıl';
	@override String get syncing => 'Eşitleniyor...';
	@override String get joinWatchSession => 'İzleme Oturumuna Katıl';
	@override String get enterCodeHint => '5 karakterlik kodu girin';
	@override String get pasteFromClipboard => 'Panodan yapıştır';
	@override String get pleaseEnterCode => 'Lütfen bir oturum kodu girin';
	@override String get codeMustBe5Chars => 'Oturum kodu 5 karakter olmalıdır';
	@override String get joinInstructions => 'Katılmak için kurucunun oturum kodunu girin.';
	@override String get failedToCreate => 'Oturum oluşturulamadı';
	@override String get failedToJoin => 'Oturuma katılınamadı';
	@override String get sessionCodeCopied => 'Oturum kodu panoya kopyalandı';
	@override String get relayUnreachable => 'Aktarıcı sunucusuna ulaşılamıyor. İSS engellemesi Birlikte İzle\'yi önleyebilir.';
	@override String get reconnectingToHost => 'Kurucuya yeniden bağlanılıyor...';
	@override String get currentPlayback => 'Mevcut Oynatma';
	@override String get joinCurrentPlayback => 'Mevcut Oynatmaya Katıl';
	@override String get joinCurrentPlaybackDescription => 'Kurucunun şu anda izlediği şeye doğrudan atlayın';
	@override String get failedToOpenCurrentPlayback => 'Mevcut oynatma açılamadı';
	@override String participantJoined({required Object name}) => '${name} katıldı';
	@override String participantLeft({required Object name}) => '${name} ayrıldı';
	@override String participantPaused({required Object name}) => '${name} duraklattı';
	@override String participantResumed({required Object name}) => '${name} devam ettirdi';
	@override String participantSeeked({required Object name}) => '${name} oynatma konumunu değiştirdi';
	@override String participantChangedSpeed({required Object name, required Object speed}) => '${name} hızı ${speed} olarak ayarladı';
	@override String participantBuffering({required Object name}) => '${name} arabelleğe alıyor';
	@override String participantNeedsUpdate({required Object name}) => '${name} eski bir uygulama sürümünde — eşitleme kullanılamıyor';
	@override String resumingWithout({required Object name}) => '${name} olmadan devam ediliyor';
	@override String get waitingForParticipants => 'Diğerlerinin yüklemesi bekleniyor...';
	@override String waitingForName({required Object name}) => '${name} bekleniyor...';
	@override String get recentRooms => 'Son Odalar';
	@override String get renameRoom => 'Odayı Yeniden Adlandır';
	@override String get removeRoom => 'Kaldır';
	@override String get guestSwitchUnavailable => 'Geçiş yapılamadı — eşitleme için sunucu mevcut değil';
	@override String get guestSwitchFailed => 'Geçiş yapılamadı — içerik bu sunucuda bulunamadı';
	@override String get defaultDisplayName => 'Kullanıcı';
	@override late final _Translations$watchTogether$errors$tr errors = _Translations$watchTogether$errors$tr._(_root);
}

// Path: downloads
class _Translations$downloads$tr extends Translations$downloads$en {
	_Translations$downloads$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'İndirmeler';
	@override String get manage => 'Yönet';
	@override String get tvShows => 'TV Dizileri';
	@override String get movies => 'Filmler';
	@override String tracksQueued({required Object count}) => 'İndirmek için ${count} parça kuyruğa alındı';
	@override String get noDownloads => 'Henüz indirme yok';
	@override String get noDownloadsDescription => 'İndirilen içerik çevrimdışı izlemek için burada görünecektir';
	@override String get downloadNow => 'İndir';
	@override String get deleteDownload => 'İndirmeyi sil';
	@override String get retryDownload => 'İndirmeyi tekrar dene';
	@override String get downloadQueued => 'İndirme kuyruğa alındı';
	@override String get downloadResumed => 'İndirme devam ettirildi';
	@override String get serverErrorBitrate => 'Sunucu hatası: dosya uzak bit hızı sınırını aşıyor olabilir';
	@override String get storageFull => 'Kullanılabilir depolama alanını korumak için indirmeler durduruldu. Alan boşaltın veya başka bir indirme konumu seçin, ardından tekrar deneyin.';
	@override String get storageUnavailable => 'Kullanılabilir depolama alanı kontrol edilemediği için indirmeler durduruldu. İndirme konumunu kontrol edip tekrar deneyin.';
	@override String episodesQueued({required Object count}) => 'İndirmek için ${count} bölüm kuyruğa alındı';
	@override String get downloadDeleted => 'İndirme silindi';
	@override String deleteConfirm({required Object title}) => '"${title}" bu cihazdan silinsin mi?';
	@override String get cancelledDownloadTitle => 'İptal Edilen İndirme';
	@override String get cancelledDownloadMessage => 'Bu indirme iptal edildi. Ne yapmak istersiniz?';
	@override String get allEpisodesAlreadyDownloaded => 'Tüm bölümler zaten indirildi';
	@override String get resumeDownload => 'İndirmeyi devam ettir';
	@override String get cancelledDownload => 'İptal edilen indirme';
	@override String syncingFile({required Object file, required Object status}) => '${file} (${status} eşitleniyor)';
	@override String downloadedFileClickToComplete({required Object file}) => 'İndirildi ${file} - Tamamlamak için tıklayın';
	@override String get partialDownloadClickToComplete => 'Kısmen indirildi - Tamamlamak için tıklayın';
	@override String get deleting => 'Siliniyor...';
	@override String deletingWithProgress({required Object title, required Object current, required Object total}) => '${title} siliniyor... (${current} / ${total})';
	@override String get queuedTooltip => 'Kuyrukta';
	@override String queuedFilesTooltip({required Object files}) => 'Kuyruğa alınan dosyalar: ${files}';
	@override String get downloadingTooltip => 'İndiriliyor...';
	@override String downloadingFilesTooltip({required Object files}) => 'İndirilen dosyalar: ${files}';
	@override String get noDownloadsTree => 'İndirme yok';
	@override String get pauseAll => 'Tümünü duraklat';
	@override String get resumeAll => 'Tümünü devam ettir';
	@override String get deleteAll => 'Tümünü sil';
	@override String get selectVersion => 'Sürüm Seç';
	@override String get allEpisodes => 'Tüm bölümler';
	@override String get unwatchedOnly => 'Yalnızca izlenmeyenler';
	@override String nextNUnwatched({required Object count}) => 'Sonraki ${count} izlenmeyen';
	@override String get customAmount => 'Özel miktar...';
	@override String get includeSpecials => 'Özel Bölümleri Dahil Et';
	@override String get howManyEpisodes => 'Kaç bölüm?';
	@override String get invalidEpisodeCount => 'Geçerli bir bölüm sayısı girin.';
	@override String get keepSynced => 'Eşitlenmiş tut';
	@override String get downloadOnce => 'Bir kez indir';
	@override String keepNUnwatched({required Object count}) => '${count} izlenmeyen bölümü tut';
	@override String get editSyncRule => 'Eşitleme kuralını düzenle';
	@override String get removeSyncRule => 'Eşitleme kuralını kaldır';
	@override String removeSyncRuleConfirm({required Object title}) => '"${title}" eşitlemesi durdurulsun mu? İndirilen bölümler saklanacaktır.';
	@override String removeListSyncRuleConfirm({required Object title}) => '"${title}" eşitlemesi durdurulsun mu?';
	@override String get deleteSyncRuleDownloads => 'İlişkili indirmeleri de sil';
	@override String get deleteSyncRuleDownloadsDescription => 'Başka bir eşitleme kuralı veya profil tarafından kullanılan indirmeler saklanır.';
	@override String syncRuleCreated({required Object count}) => 'Eşitleme kuralı oluşturuldu — ${count} izlenmeyen bölüm saklanıyor';
	@override String get syncRuleUpdated => 'Eşitleme kuralı güncellendi';
	@override String get syncRuleRemoved => 'Eşitleme kuralı kaldırıldı';
	@override String get syncRuleAndDownloadsRemoved => 'Eşitleme kuralı ve ilişkili indirmeler kaldırıldı';
	@override String get syncRuleCleanupBusy => 'Eşitleme kuralları şu anda güncelleniyor. Birazdan tekrar deneyin.';
	@override String get syncRuleCleanupUnavailable => 'İlişkili indirmeler güvenli biçimde belirlenemedi. Sunucuya yeniden bağlanıp tekrar deneyin veya kuralı indirmeleri silmeden kaldırın.';
	@override String syncedNewEpisodes({required Object title, required Object count}) => '${title} için ${count} yeni bölüm eşitlendi';
	@override String get activeSyncRules => 'Eşitleme kuralları';
	@override String get noSyncRules => 'Eşitleme kuralı yok';
	@override String get manageSyncRule => 'Eşitlemeyi yönet';
	@override String get editEpisodeCount => 'Bölüm sayısı';
	@override String get editSyncFilter => 'Eşitleme filtresi';
	@override String get syncAllItems => 'Tüm ögeler eşitleniyor';
	@override String get syncUnwatchedItems => 'İzlenmeyen ögeler eşitleniyor';
	@override String syncRuleServerContext({required Object server, required Object status}) => 'Sunucu: ${server} • ${status}';
	@override String get syncRuleAvailable => 'Kullanılabilir';
	@override String get syncRuleOffline => 'Çevrimdışı';
	@override String get syncRuleSignInRequired => 'Giriş gerekli';
	@override String get syncRuleNotAvailableForProfile => 'Mevcut profil için kullanılamaz';
	@override String get syncRuleUnknownServer => 'Bilinmeyen sunucu';
	@override String get syncRuleListCreated => 'Eşitleme kuralı oluşturuldu';
	@override late final _Translations$downloads$backgroundWarning$tr backgroundWarning = _Translations$downloads$backgroundWarning$tr._(_root);
	@override String get options => 'İndirme seçenekleri';
	@override late final _Translations$downloads$groupings$tr groupings = _Translations$downloads$groupings$tr._(_root);
	@override String get unknownLibrary => 'Bilinmeyen kitaplık';
	@override String get unknownShow => 'Bilinmeyen Dizi';
	@override String get unknownSeason => 'Bilinmeyen Sezon';
	@override String get unknownAlbum => 'Bilinmeyen Albüm';
	@override String completedOfTotal({required Object completed, required Object total}) => '${completed}/${total} tamamlandı';
	@override String get errorFileNotFound => 'Dosya bulunamadı (404)';
	@override String get errorDownloadFailed => 'İndirme başarısız oldu';
	@override String errorPostProcessing({required Object error}) => 'Son işleme başarısız oldu: ${error}';
	@override String get notificationDownloading => 'İndiriliyor...';
	@override String get notificationComplete => 'İndirme tamamlandı';
	@override String get notificationPaused => 'İndirme duraklatıldı';
}

// Path: shaders
class _Translations$shaders$tr extends Translations$shaders$en {
	_Translations$shaders$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gölgelendiriciler';
	@override String get noShaderDescription => 'Video iyileştirmesi yok';
	@override String get nvscalerDescription => 'Daha keskin video için NVIDIA görsel ölçekleme';
	@override String get artcnnVariantNeutral => 'Nötr';
	@override String get artcnnVariantDenoise => 'Parazit Giderme';
	@override String get artcnnVariantDenoiseSharpen => 'Parazit Giderme + Keskinleştirme';
	@override String get qualityFast => 'Hızlı';
	@override String get qualityHQ => 'Yüksek Kalite';
	@override String get mode => 'Mod';
	@override String get importShader => 'Gölgelendirici İçe Aktar';
	@override String get customShaderDescription => 'Özel GLSL gölgelendirici';
	@override String get shaderImported => 'Gölgelendirici içe aktarıldı';
	@override String get shaderImportFailed => 'Gölgelendirici içe aktarılamadı';
	@override String get deleteShader => 'Gölgelendiriciyi Sil';
	@override String deleteShaderConfirm({required Object name}) => '"${name}" silinsin mi?';
}

// Path: companionRemote
class _Translations$companionRemote$tr extends Translations$companionRemote$en {
	_Translations$companionRemote$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yardımcı Kumanda';
	@override String connectedTo({required Object name}) => '${name} cihazına bağlandı';
	@override String get unknownDevice => 'Bilinmeyen Cihaz';
	@override late final _Translations$companionRemote$session$tr session = _Translations$companionRemote$session$tr._(_root);
	@override late final _Translations$companionRemote$pairing$tr pairing = _Translations$companionRemote$pairing$tr._(_root);
	@override late final _Translations$companionRemote$remote$tr remote = _Translations$companionRemote$remote$tr._(_root);
	@override late final _Translations$companionRemote$errors$tr errors = _Translations$companionRemote$errors$tr._(_root);
	@override String get closedBeforeAuth => 'Bağlantı, kimlik doğrulamadan önce kapandı';
}

// Path: videoSettings
class _Translations$videoSettings$tr extends Translations$videoSettings$en {
	_Translations$videoSettings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get playbackSpeed => 'Oynatma Hızı';
	@override String get normalSpeed => 'Normal';
	@override String sleepTimerActive({required Object duration}) => 'Aktif (${duration})';
	@override String get zoom => 'Yakınlaştırma';
	@override String get sleepTimer => 'Uyku Zamanlayıcısı';
	@override String get audioSync => 'Ses Senkronizasyonu';
	@override String get subtitleSync => 'Altyazı Senkronizasyonu';
	@override String get hdr => 'HDR';
	@override String get hdrUnsupported => 'HDR burada kullanılamıyor — bu masaüstü birleştiricisi veya video çıkışı HDR\'yi taşıyamıyor.';
	@override String get hdrToneMapping => 'HDR ton eşleme';
	@override String get hdrToneMappingCompositor => 'Birleştirici';
	@override String get hdrToneMappingCompositorDescription => 'Kaynağın HDR meta verilerini olduğu gibi iletip eşlemeyi masaüstü birleştiricisine bırakın.';
	@override String get hdrToneMappingPlayer => 'Oynatıcı';
	@override String get hdrToneMappingPlayerDescription => 'Oynatıcıda ekranın en yüksek parlaklığına göre eşleyin, ardından sonucu birleştiriciye bildirin.';
	@override String get hdrToneMappingFailed => 'HDR ton eşleme değiştirilemedi — önceki mod hâlâ etkin.';
	@override String get audioOutput => 'Ses Çıkışı';
	@override String get performanceOverlay => 'Performans Katmanı';
	@override String get audioOutputStereo => 'Stereo';
	@override String get audioNormalization => 'Ses Yüksekliğini Normalleştir';
	@override String get audioNormalizationDisablesPassthrough => 'Sesi PCM\'e çözer; bu açıkken doğrudan geçiş kapalıdır';
	@override String get audioNormalizationStereoMix => 'Sesi stereo karışıma çözer; bu açıkken doğrudan geçiş kapalıdır';
	@override String get audioDownmix => 'Stereo\'ya Dönüştür';
}

// Path: performanceOverlay
class _Translations$performanceOverlay$tr extends Translations$performanceOverlay$en {
	_Translations$performanceOverlay$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get color => 'Renk';
	@override String get performance => 'Performans';
	@override String get buffer => 'Arabellek';
	@override String get app => 'Uygulama';
	@override String get decoder => 'Çözücü';
	@override String get rawDecoder => 'Ham Çözücü';
	@override String get tunneling => 'Tünelleme';
	@override String get passthrough => 'Doğrudan geçiş';
	@override String get aspect => 'Oran';
	@override String get rotation => 'Döndürme';
	@override String get dvSource => 'DV Kaynağı';
	@override String get dvPath => 'DV Yolu';
	@override String get p7Conversion => 'P7 Dönüştürme';
	@override String get sampleRate => 'Örnekleme Hızı';
	@override String get pixelFormat => 'Piksel Biçimi';
	@override String get hwFormat => 'HW Biçimi';
	@override String get matrix => 'Matris';
	@override String get primaries => 'Ana Renkler';
	@override String get transfer => 'Aktarım';
	@override String get renderFps => 'İşleme FPS';
	@override String get displayFps => 'Ekran FPS';
	@override String get avSync => 'A/V Eşitleme';
	@override String get dropped => 'Kare Kaybı';
	@override String get dvRpus => 'DV RPU\'ları';
	@override String get dvRpuAverage => 'DV RPU Ort.';
	@override String get dvSampleAverage => 'DV Örnek Ort.';
	@override String get maxLuma => 'Maks Luma';
	@override String get minLuma => 'Min Luma';
	@override String get maxCll => 'MaxCLL';
	@override String get maxFall => 'MaxFALL';
	@override String get cacheUsed => 'Kullanılan Önbellek';
	@override String get cacheLimit => 'Önbellek Sınırı';
	@override String get speed => 'Hız';
	@override String get player => 'Oynatıcı';
	@override String get memory => 'Bellek';
	@override String get uiFps => 'Arayüz (UI) FPS';
	@override String get fps => 'FPS';
	@override String get decoderAndroidHw => 'Android Donanım';
	@override String get decoderNvidiaHw => 'NVIDIA Donanım';
	@override String get decoderQualcommHw => 'Qualcomm Donanım';
	@override String get decoderMediatekHw => 'MediaTek Donanım';
	@override String get decoderExynosHw => 'Exynos Donanım';
	@override String get decoderSoftware => 'Yazılım';
	@override String get decoderHardware => 'Donanım';
	@override String get tunnelingActive => 'Etkin';
	@override String dvRpuFailed({required Object converted, required Object failures}) => '${converted} (${failures} başarısız)';
}

// Path: externalPlayer
class _Translations$externalPlayer$tr extends Translations$externalPlayer$en {
	_Translations$externalPlayer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Harici Oynatıcı';
	@override String get useExternalPlayer => 'Harici Oynatıcı Kullan';
	@override String get useExternalPlayerDescription => 'Videoları başka bir uygulamada açın';
	@override String get selectPlayer => 'Oynatıcı Seç';
	@override String get customPlayers => 'Özel Oynatıcılar';
	@override String get systemDefault => 'Sistem Varsayılanı';
	@override String get addCustomPlayer => 'Özel Oynatıcı Ekle';
	@override String get playerName => 'Oynatıcı Adı';
	@override String get playerNameHint => 'Oynatıcım';
	@override String get playerCommand => 'Komut';
	@override String get playerPackage => 'Paket Adı';
	@override String get playerUrlScheme => 'URL Şeması';
	@override String get off => 'Kapalı';
	@override String get launchFailed => 'Harici oynatıcı açılamadı';
	@override String appNotInstalled({required Object name}) => '${name} yüklü değil';
	@override String get playInExternalPlayer => 'Harici Oynatıcıda Oynat';
}

// Path: metadataEdit
class _Translations$metadataEdit$tr extends Translations$metadataEdit$en {
	_Translations$metadataEdit$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get editMetadata => 'Düzenle...';
	@override String get screenTitle => 'Meta Verileri Düzenle';
	@override String get basicInfo => 'Temel Bilgiler';
	@override String get artwork => 'Görseller';
	@override String get title => 'Başlık';
	@override String get sortTitle => 'Sıralama Başlığı';
	@override String get originalTitle => 'Orijinal Başlık';
	@override String get releaseDate => 'Yayınlanma Tarihi';
	@override String get contentRating => 'İçerik Derecelendirmesi';
	@override String get studio => 'Stüdyo';
	@override String get tagline => 'Slogan';
	@override String get summary => 'Özet';
	@override String get poster => 'Afiş';
	@override String get background => 'Arka Plan';
	@override String get logo => 'Logo';
	@override String get squareArt => 'Kare Görsel';
	@override String get selectPoster => 'Afiş Seç';
	@override String get selectBackground => 'Arka Plan Seç';
	@override String get selectLogo => 'Logo Seç';
	@override String get selectSquareArt => 'Kare Görsel Seç';
	@override String get fromUrl => 'URL\'den';
	@override String get uploadFile => 'Dosya Yükle';
	@override String get enterImageUrl => 'Görsel URL\'si girin';
	@override String get imageUrl => 'Görsel URL\'si';
	@override String get metadataUpdated => 'Meta veriler güncellendi';
	@override String get metadataUpdateFailed => 'Meta veriler güncellenemedi';
	@override String get artworkUpdated => 'Görseller güncellendi';
	@override String get artworkUpdateFailed => 'Görseller güncellenemedi';
	@override String get noArtworkAvailable => 'Görsel bulunmuyor';
	@override String artworkOption({required Object index}) => 'Görsel seçeneği ${index}';
	@override String selectedArtworkOption({required Object index}) => 'Görsel seçeneği ${index}, seçildi';
	@override String get notSet => 'Ayarlanmadı';
	@override String get tags => 'Etiketler';
	@override String get addTag => 'Etiket ekle';
	@override String get genre => 'Tür';
	@override String get director => 'Yönetmen';
	@override String get writer => 'Yazar';
	@override String get producer => 'Yapımcı';
	@override String get country => 'Ülke';
	@override String get label => 'Etiket';
	@override String get quickTag => 'Hızlı etiket...';
}

// Path: seerr
class _Translations$seerr$tr extends Translations$seerr$en {
	_Translations$seerr$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Seerr';
	@override String get connectTitle => 'Seerr Bağla';
	@override String get serverUrl => 'Sunucu URL\'si';
	@override String get serverUrlHelper => 'Seerr örneğinizin adresi';
	@override String get checkServer => 'Devam Et';
	@override String get signInWithJellyfin => 'Jellyfin ile Giriş Yap';
	@override String get signInWithEmby => 'Emby ile Giriş Yap';
	@override String get signInWithLocal => 'Yerel hesap kullan';
	@override String get email => 'E-posta';
	@override String get noSignInMethods => 'Bu Seerr örneği Plezy\'nin desteklediği bir giriş yöntemi sunmuyor.';
	@override String get instance => 'Örnek (Instance)';
	@override String get disconnectConfirm => 'Seerr bağlantısı kesilsin mi?';
	@override String get disconnectConfirmBody => 'Plezy bu Seerr örneğini unutacak. İstediğiniz zaman yeniden bağlanabilirsiniz.';
	@override String get request => 'İstek Gönder';
	@override String get request4k => '4K İstek Gönder';
	@override String get seasons => 'Sezonlar';
	@override String get allSeasons => 'Tüm sezonlar';
	@override String get advancedOptions => 'Gelişmiş';
	@override String get destinationServer => 'Hedef sunucu';
	@override String get qualityProfile => 'Kalite profili';
	@override String get rootFolder => 'Kök klasör';
	@override String get languageProfile => 'Dil profili';
	@override String get tags => 'Etiketler';
	@override String get noTags => 'Etiket yok';
	@override String defaultOption({required Object name}) => '${name} (Varsayılan)';
	@override String get animeNote => 'Bu dizi bir anime.';
	@override String get requestSubmitted => 'İstek gönderildi';
	@override String requestFailed({required Object error}) => 'İstek başarısız oldu: ${error}';
	@override String get requestsLoadFailed => 'İstek seçenekleri yüklenemedi';
	@override String get nothingToRequest => 'Her şey zaten mevcut veya istendi.';
	@override String get statusAvailable => 'Mevcut';
	@override String get statusPartiallyAvailable => 'Kısmen mevcut';
	@override String get statusRequested => 'İstendi';
	@override String get statusProcessing => 'İşleniyor';
	@override String get statusBlocklisted => 'Engelleme listesinde';
	@override String couldNotReach({required Object url, required Object error}) => '${url} adresine ulaşılamadı: ${error}';
	@override String noInstanceAtUrl({required Object url, required Object status}) => '${url} adresinde Seerr örneği bulunamadı (HTTP ${status})';
	@override String get behindAuthProxy => 'Seerr yerine kimlik doğrulayan bir ters proxy (SSO veya HTTP kimlik doğrulaması) yanıt verdi. Plezy bunun üzerinden giriş yapamaz: bu uygulama için Seerr\'in /api/v1 yolunun proxy\'yi atlamasına izin verin veya Seerr\'e doğrudan ulaşan bir adres kullanın.';
	@override String get invalidUrl => 'https://seerr.example.com gibi bir sunucu adresi girin';
	@override String get quickConnectUnsupported => 'Bu Seerr örneği Quick Connect\'i desteklemiyor. Seerr 3.4 veya daha yenisini gerektiriyor.';
	@override String get notInitialized => 'Bu Seerr örneği ilk çalıştırma kurulumunu tamamlamadı';
	@override String get noStoredCredentials => 'Yeniden giriş yapmak için kullanılabilir kayıtlı kimlik bilgisi yok';
	@override String get signInRejected => 'Giriş reddedildi';
	@override String get noSessionCookie => 'Seerr bir oturum çerezi oluşturmadı';
	@override String get freshCookieRejected => 'Seerr yeni oturum çerezini reddetti';
	@override String get noUserInformation => 'Seerr kullanıcı bilgilerini döndürmedi';
	@override String get sessionRejectedAfterReauth => 'Yeniden giriş yapıldıktan sonra oturum reddedildi';
	@override String get permissionDenied => 'Seerr bu eylemi reddetti: hesabınız artık gerekli izne sahip değil';
	@override String get permissionRevoked => 'Bunu isteme izniniz artık yok';
}

// Path: services
class _Translations$services$tr extends Translations$services$en {
	_Translations$services$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Servisler';
	@override String get hubSubtitle => 'Yeni başlıklar iste ve entegrasyonları bağla.';
	@override String get integrations => 'Entegrasyonlar';
	@override String get notConnected => 'Bağlı değil';
	@override String connectedAs({required Object username}) => '@${username} olarak bağlandı';
	@override late final _Translations$services$names$tr names = _Translations$services$names$tr._(_root);
}

// Path: addServer
class _Translations$addServer$tr extends Translations$addServer$en {
	_Translations$addServer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String addMediaBrowserTitle({required Object product}) => '${product} sunucusu ekle';
	@override String get serverUrls => 'Sunucu URL\'leri';
	@override String get serverUrlsHelper => 'Virgülle ayrılmış birden fazla URL\'ye izin verilir.';
	@override String get findServer => 'Sunucu bul';
	@override String searchingLocalMediaBrowserServers({required Object product}) => 'Yerel ${product} sunucuları aranıyor...';
	@override String localMediaBrowserServers({required Object product}) => 'Yerel ${product} sunucuları';
	@override String get username => 'Kullanıcı adı';
	@override String get password => 'Şifre';
	@override String get signIn => 'Giriş Yap';
	@override String get change => 'Değiştir';
	@override String get required => 'Gerekli';
	@override String couldNotReachServer({required Object error}) => 'Sunucuya ulaşılamadı: ${error}';
	@override String signInFailed({required Object error}) => 'Giriş başarısız: ${error}';
	@override String quickConnectFailed({required Object error}) => 'Hızlı Bağlantı başarısız: ${error}';
	@override String enterMediaBrowserUrlError({required Object product}) => '${product} sunucu URL\'nizi girin';
	@override String get addConnectionTitle => 'Bağlantı ekle';
	@override String addConnectionTitleScoped({required Object name}) => '${name} profiline ekle';
	@override String connectToMediaBrowserCard({required Object product}) => '${product} ile Bağlan';
	@override String get connectToMediaBrowserCardSubtitle => 'Sunucu URL\'nizi, kullanıcı adınızı ve şifrenizi girin.';
	@override String connectToMediaBrowserCardSubtitleScoped({required Object product, required Object name}) => '${product} sunucunuza giriş yapın. ${name} profiline bağlanır.';
	@override String get borrowFromAnotherProfile => 'Başka bir profilden ödünç al';
	@override String get borrowFromAnotherProfileSubtitle => 'Başka bir profilin bağlantısını yeniden kullanın. PIN korumalı profiller bir PIN gerektirir.';
	@override String get invalidCredentials => 'Geçersiz kullanıcı adı veya şifre';
	@override String get authResponseNotJson => 'Kimlik doğrulama yanıtı geçerli bir JSON değildi';
	@override String get authResponseIncomplete => 'Sunucudan gelen oturum açma yanıtı eksikti';
	@override String get quickConnectRejected => 'Quick Connect sunucu tarafından reddedildi';
	@override String get quickConnectNotJson => 'Quick Connect yanıtı geçerli bir JSON değildi';
	@override String get quickConnectMissingFields => 'Quick Connect yanıtında kod veya gizli anahtar eksik';
	@override String get quickConnectPollRejected => 'Quick Connect yoklaması sunucu tarafından reddedildi';
	@override String get serverTimedOut => 'Sunucu zamanında yanıt vermedi';
	@override String get responseNotJson => 'Sunucu yanıtı geçerli bir JSON değildi';
	@override String responseMissingIdentity({required Object product}) => 'Yanıtta kimlik veya sunucu adı eksik — bu bir ${product} sunucusu mu?';
	@override String embyNotSupported({required Object product}) => 'Bu bir Emby sunucusu. Plezy yalnızca ${product} sunucularına bağlanır.';
	@override String probeFailed({required Object error}) => 'Sunucuya ulaşılamadı: ${error}';
	@override String enterAtLeastOneUrl({required Object product}) => 'En az bir ${product} sunucu URL\'si girin';
	@override String noReachableServer({required Object product}) => 'Ulaşılabilir ${product} sunucusu bulunamadı';
	@override String urlsPointToDifferentServers({required Object product}) => 'Bu URL\'ler farklı ${product} sunucularını gösteriyor';
	@override String urlDoesNotMatchServer({required Object product}) => 'Bu URL, ${product} sunucusuyla eşleşmiyor';
	@override String get redirectUnsupported => 'Sunucu desteklenmeyen bir URL\'ye yönlendirdi';
	@override String redirectDifferentHost({required Object product}) => 'Sunucu farklı bir ana makineye yönlendirdi. Nihai ${product} URL\'sini doğrudan girin.';
	@override String get redirectInsecure => 'Sunucu HTTPS\'den güvenli olmayan bir URL\'ye yönlendirdi';
	@override String redirectUnsupportedEnterFinal({required Object product}) => 'Sunucu desteklenmeyen bir URL\'ye yönlendirdi. Nihai ${product} URL\'sini doğrudan girin.';
}

// Path: remoteVoice
class _Translations$remoteVoice$tr extends Translations$remoteVoice$en {
	_Translations$remoteVoice$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kumandayla sesli arama';
	@override String get description => 'TV kumandasının mikrofon düğmesi için konuşma tanıma';
	@override String get engine => 'Yerleşik konuşma tanıma';
	@override String engineNotDownloaded({required Object size}) => 'Henüz indirilmedi (${size} MB). Bir TV kumandası bağlandığında kendiliğinden iner';
	@override String engineDownloading({required Object percent}) => 'İndiriliyor… %${percent}';
	@override String get engineReady => 'İndirildi. Kumandanın mikrofonu kullanıldığında başlar';
	@override String get engineStarting => 'Başlatılıyor…';
	@override String get engineRunning => 'Çalışıyor';
	@override String get engineFailed => 'Çalışmıyor. Yeniden denemek için dokunun; ayrıntılar günlüklerde';
	@override String get engineCertificates => 'İndirilemiyor: Windows sertifika listesi güncel değil. Windows Update\'i çalıştırıp yeniden deneyin';
	@override String get engineNeedsRuntime => 'Başlatılamıyor: Microsoft Visual C++ çalışma zamanı gerekli';
	@override String get engineNotUsed => 'Kullanılmıyor: aşağıda bir konuşma sunucusu adresi ayarlı';
	@override String get downloadFailed => 'Konuşma tanıma indirilemedi';
	@override String get removeTitle => 'Konuşma tanıma silinsin mi?';
	@override String get removeMessage => 'Bir dahaki sefere bir TV kumandası bağlandığında yeniden iner.';
	@override String get model => 'Konuşma modeli';
	@override String modelStandard({required Object size}) => 'Standart (${size} MB)';
	@override String get modelStandardHint => 'Hızlı, çoğu başlık için yeterli';
	@override String modelAccurate({required Object size}) => 'Daha doğru (${size} MB)';
	@override String get modelAccurateHint => 'Alışılmadık adlarda daha iyi, biraz daha yavaş';
	@override String get server => 'Konuşma sunucusu adresi';
	@override String get serverAutomatic => 'Otomatik: yerleşik tanıma ya da çalışıyorsa OpenWhispr';
	@override String get serverHint => 'http://127.0.0.1:8178/inference';
	@override String get serverInvalid => 'http:// veya https:// ile başlayan bir adres girin';
}

// Path: receiverVolume
class _Translations$receiverVolume$tr extends Translations$receiverVolume$en {
	_Translations$receiverVolume$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Alıcı ses düzeyi';
	@override String get description => 'Kumandanın ses tuşlarını bir Onkyo veya Integra alıcıya gönder';
	@override String get keysTarget => 'Ses tuşları şunu kontrol eder';
	@override String get targetWindows => 'Windows ses düzeyi';
	@override String get targetWindowsHint => 'Windows masaüstü yokken (ev sineması kiosku) Plezy Windows ses düzeyini kendisi değiştirir';
	@override String get keepWindowsFull => 'Windows ses düzeyini %100\'de tut';
	@override String get keepWindowsFullHint => 'Plezy başladığında bilgisayarın ses düzeyini %100 yapar ve düşerse geri getirir. Ev sineması bilgisayarında açın; diğer bilgisayarlarda kapalı bırakın.';
	@override String get targetReceiver => 'Onkyo veya Integra alıcı';
	@override String get enableHint => 'Ses +, Ses - ve Sessiz, Windows yerine alıcıyı kontrol eder';
	@override String get address => 'Alıcı adresi';
	@override String get addressHint => 'IP adresi veya ad, ör. 192.168.1.50';
	@override String get addressNotSet => 'Ayarlanmadı';
	@override String get addressInvalid => 'http:// olmadan bir IP adresi veya ad girin';
	@override String get port => 'Bağlantı noktası';
	@override String get find => 'Alıcıyı bul';
	@override String get findHint => 'Bu ağda Onkyo ve Integra alıcıları ara';
	@override String get searching => 'Aranıyor…';
	@override String get noneFound => 'Hiçbir alıcı yanıt vermedi';
	@override String get pickTitle => 'Bir alıcı seçin';
	@override String get test => 'Test et';
	@override String get testHint => 'Alıcıdan ses düzeyini iste';
	@override String testOk({required Object volume}) => 'Alıcıya ulaşıldı, ses ${volume}';
	@override String get testMuted => 'Alıcıya ulaşıldı, sessiz';
	@override String get unreachable => 'Alıcıya ulaşılamadı';
	@override String get muted => 'Sessiz';
	@override String badgeLabel({required Object volume}) => 'Alıcı ses düzeyi ${volume}';
	@override String windowsBadgeLabel({required Object volume}) => 'Windows ses düzeyi ${volume}';
	@override String get maxVolume => 'Maksimum ses';
	@override String maxVolumeHint({required Object volume}) => 'Plezy alıcının sesini asla ${volume} üzerine çıkarmaz';
	@override String atMax({required Object volume}) => '${volume} (maks.)';
	@override String get receiverControls => 'Alıcıdan ayarlanır';
}

// Path: pictureTuning
class _Translations$pictureTuning$tr extends Translations$pictureTuning$en {
	_Translations$pictureTuning$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get settingTitle => 'Gelişmiş görüntü';
	@override String get settingDescription => 'Oynatıcıya görüntü ayarı ekler: gpu-next için ton eşleme ve çıkış ayarları';
	@override String get title => 'Görüntü ayarı';
	@override String get preset => 'Ön ayar';
	@override String get notSet => 'Varsayılan';
	@override late final _Translations$pictureTuning$groups$tr groups = _Translations$pictureTuning$groups$tr._(_root);
	@override late final _Translations$pictureTuning$rows$tr rows = _Translations$pictureTuning$rows$tr._(_root);
	@override String get typeSdr => 'SDR';
	@override String get typeHdr => 'HDR10';
	@override String get typeHdr10Plus => 'HDR10+';
	@override String get typeDolbyVision => 'Dolby Vision';
	@override String get waiting => 'Görüntü bekleniyor…';
	@override String mastered({required Object nits}) => '${nits} nit ile masterlandı';
	@override String maxCll({required Object value}) => 'MaxCLL ${value}';
	@override String get outputHdr => 'Çıkış: HDR';
	@override String get outputSdr => 'Çıkış: SDR';
	@override String get hdrHintNote => 'Windows HDR açık, bu yüzden hedef renkler ve gama yalnızca ipucudur';
	@override String get gpuPerFrame => 'Kare başına GPU';
	@override String gpuTime({required Object used, required Object budget}) => '${used} ms / ${budget} ms';
	@override String get tooHeavy => 'Kareler düşüyor. Bu ayarlar bu bilgisayar için fazla ağır olabilir.';
	@override String get compare => 'A/B karşılaştır';
	@override String get showingEdits => 'Gösterilen: değişiklikleriniz (A)';
	@override String get showingSaved => 'Gösterilen: kayıtlı görünüm (B)';
	@override String get showCurve => 'Eğriyi göster';
	@override String get save => 'Kaydet';
	@override String get saveAs => 'Farklı kaydet…';
	@override String get saveForFilm => 'Bu film için kaydet';
	@override String get forgetFilm => 'Bu filmin ayarlarını unut';
	@override String get filmHasOwn => 'Bu filmin kendi ayarları var';
	@override String get savedForFilm => 'Bu film için kaydedildi';
	@override String get forgotFilm => 'Bu filmin ayarları unutuldu';
	@override String get saveAsTitle => 'Yeni ön ayar olarak kaydet';
	@override String get presetName => 'Ön ayar adı';
	@override String get reset => 'Sıfırla';
	@override String saved({required Object name}) => '${name} içine kaydedildi';
	@override String get okResetsHint => 'Bir sayıda OK onu varsayılana döndürür';
	@override String get mostUseful => 'En kullanışlı';
	@override String get advanced => 'Gelişmiş';
	@override late final _Translations$pictureTuning$help$tr help = _Translations$pictureTuning$help$tr._(_root);
	@override late final _Translations$pictureTuning$projector$tr projector = _Translations$pictureTuning$projector$tr._(_root);
}

// Path: calibration
class _Translations$calibration$tr extends Translations$calibration$en {
	_Translations$calibration$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get settingTitle => 'Projektörü kalibre et';
	@override String get settingDescription => 'Ekranı USB ölçerle ölç ve görüntüyü düzelt';
	@override String get calibrate => 'Kalibre et';
	@override String get title => 'Görüntüyü kalibre et';
	@override String get subtitle => 'Plezy test alanlarını film yolundan gösterir ve ölçerinizi okur.';
	@override String get meter => 'Ölçer';
	@override String get meterSearching => 'Ölçerler aranıyor…';
	@override String get meterNone => 'Ölçer bulunamadı';
	@override String get meterAfterDownload => 'ArgyllCMS indirilince bulunur';
	@override String get meterSimulated => 'Benzetilmiş ölçer (geliştirici)';
	@override String get correction => 'Düzeltme';
	@override String get correctionDefault => 'Ölçer varsayılanı';
	@override String get patchSet => 'Test seti';
	@override String get setQuick => 'Hızlı';
	@override String get setFull => 'Tam';
	@override String setSummary({required Object name, required Object count, required Object minutes}) => '${name} · ${count} alan · ~${minutes} dk';
	@override String get start => 'Başlat';
	@override String get findMeters => 'Ölçer bul';
	@override String get cancel => 'İptal';
	@override String get beforeYouStart => 'Başlamadan önce';
	@override String get tipTripod => 'Ölçer ana koltukta tripod üzerinde, ekranın ortasına bakıyor';
	@override String get tipDark => 'Oda karanlık';
	@override String get tipWarm => 'Projektör en az 30 dakikadır açık';
	@override String get tipProjector => 'Projektörde: görüntü iyileştirmeleri ve Dynamic Control (lazer karartma) kapalı';
	@override String get toolReady => 'ArgyllCMS hazır';
	@override String toolMissing({required Object mb}) => 'ArgyllCMS argyllcms.com\'dan indirilecek (${mb} MB)';
	@override String toolDownloading({required Object percent}) => 'ArgyllCMS indiriliyor… %${percent}';
	@override String get certificates => 'ArgyllCMS indirilemiyor: Windows sertifika listesi güncel değil. Windows Update\'i çalıştırıp yeniden deneyin';
	@override String get lastCalibration => 'Son kalibrasyon';
	@override String lastSummary({required Object date, required Object deltaE, required Object nits}) => '${date} · ort. ΔE ${deltaE} · beyaz ${nits} nit';
	@override String get noneYet => 'Henüz yok';
	@override String get aimChecking => 'Nişan kontrolü: alan boyutu bulunuyor…';
	@override String aimPassed({required Object percent}) => 'Nişan tamam · alan boyutu %${percent}';
	@override String get aimUnsteady => 'Ölçümler oynuyor: tripodu kontrol edin';
	@override String get aimDim => 'Çok az ışık: ölçer ekrana bakıyor mu?';
	@override String patchOf({required Object index, required Object count}) => 'Alan ${index} / ${count}';
	@override String timeLeft({required Object minutes}) => '~${minutes} dk kaldı';
	@override String get backCancels => 'Geri = iptal';
	@override String get patchWhite => 'Beyaz';
	@override String get patchBlack => 'Siyah';
	@override String patchGrey({required Object percent}) => 'Gri %${percent}';
	@override String patchRed({required Object percent}) => 'Kırmızı %${percent}';
	@override String patchGreen({required Object percent}) => 'Yeşil %${percent}';
	@override String patchBlue({required Object percent}) => 'Mavi %${percent}';
	@override String get patchCyan => 'Camgöbeği';
	@override String get patchMagenta => 'Eflatun';
	@override String get patchYellow => 'Sarı';
	@override String patchColour({required Object index}) => 'Renk ${index}';
	@override String get resultTitle => 'Kalibrasyon bitti';
	@override String resultSub({required Object meter, required Object target, required Object count, required Object minutes}) => '${meter} · ${target} · ${count} alan · ${minutes} dk';
	@override String get greyError => 'Gri ölçek hatası (ΔE)';
	@override String get gammaChart => 'Gama';
	@override String get measured => 'Ölçülen';
	@override String get before => 'önce';
	@override String get after => 'sonra';
	@override String get afterPending => 'sonra: Doğrula\'ya basın';
	@override String get white => 'Beyaz';
	@override String get black => 'Siyah';
	@override String get contrast => 'Kontrast';
	@override String get avgGreys => 'Ort. ΔE gri';
	@override String get avgColours => 'Ort. ΔE renk';
	@override String get maxError => 'Maks. ΔE';
	@override String goesInto({required Object name}) => '“${name}” ön ayarına gider';
	@override String get lutFile => 'Düzeltme LUT\'u';
	@override String nits({required Object value}) => '${value} nit';
	@override String get use => 'Bu kalibrasyonu kullan';
	@override String get verify => 'Doğrula';
	@override String get discard => 'Vazgeç';
	@override String stopped({required Object error}) => 'Kalibrasyon durdu: ${error}';
	@override String get noModel => 'Ölçümler ekranı tanımlayamıyor. Ölçerin nereye baktığını kontrol edip yeniden deneyin.';
	@override late final _Translations$calibration$checklist$tr checklist = _Translations$calibration$checklist$tr._(_root);
	@override String get useAnyway => 'Yine de kullan';
	@override late final _Translations$calibration$checks$tr checks = _Translations$calibration$checks$tr._(_root);
	@override late final _Translations$calibration$report$tr report = _Translations$calibration$report$tr._(_root);
	@override late final _Translations$calibration$modes$tr modes = _Translations$calibration$modes$tr._(_root);
}

// Path: plezyfinPeople
class _Translations$plezyfinPeople$tr extends Translations$plezyfinPeople$en {
	_Translations$plezyfinPeople$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String title({required Object server}) => '${server} üzerindeki kişiler';
	@override String lockedUntil({required Object time}) => '${time} saatine kadar kilitli';
	@override String get lockedNoTime => 'Şimdilik kilitli. Daha sonra tekrar deneyin.';
	@override String get adminNeedsPin => 'Birinin bu kişiye geçebilmesi için önce bir PIN gerekli.';
	@override String get pinMustBe4 => 'PIN 4 haneli olmalıdır.';
	@override String get personGone => 'Bu kişi artık sunucuda değil.';
	@override String get requestFailed => 'PlezyFin\'e ulaşılamadı. Tekrar deneyin.';
	@override String get pinSectionTitle => 'PlezyFin PIN\'i';
	@override String get pinSectionHint => 'Biri sizi ortak bir ekranda seçtiğinde sorulur.';
	@override String get currentPinTitle => 'Mevcut PIN';
	@override String get pinSaved => 'PIN kaydedildi';
	@override String get pinRemoved => 'PIN kaldırıldı';
	@override String confirmSwitchTitle({required Object name}) => '${name} hesabına geçilsin mi?';
	@override String confirmSwitchMessage({required Object name}) => 'Bu Plezy profili PlezyFin\'e ${name} olarak giriş yapacak. Buradan geri geçebilirsiniz.';
	@override String get confirmSwitchAction => 'Geç';
	@override String get setPinFirstTitle => 'Önce PIN belirleyin';
	@override String setPinFirstMessage({required Object name}) => 'PlezyFin PIN\'i olmayan bir yöneticisiniz. Daha sonra ${name} hesabına geri dönebilmek için önce bir PIN belirleyin.';
	@override String get setPinAction => 'PIN belirle';
}

// Path: common.ratingSource
class _Translations$common$ratingSource$tr extends Translations$common$ratingSource$en {
	_Translations$common$ratingSource$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get critic => 'Eleştirmenler';
	@override String get audience => 'İzleyiciler';
	@override String get imdb => 'IMDb';
	@override String get tmdb => 'TMDB';
	@override String get rottenTomatoes => 'Rotten Tomatoes';
	@override String get simkl => 'Simkl';
	@override String get mal => 'MyAnimeList';
	@override String get anilist => 'AniList';
	@override String get trakt => 'Trakt';
	@override String get rottenTomatoesCritic => 'Rotten Tomatoes eleştirmenleri';
	@override String get rottenTomatoesAudience => 'Rotten Tomatoes izleyicileri';
}

// Path: common.mediaKind
class _Translations$common$mediaKind$tr extends Translations$common$mediaKind$en {
	_Translations$common$mediaKind$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get movie => 'Film';
	@override String get show => 'Dizi';
	@override String get season => 'Sezon';
	@override String get episode => 'Bölüm';
	@override String get artist => 'Sanatçı';
	@override String get album => 'Albüm';
	@override String get track => 'Parça';
	@override String get collection => 'Koleksiyon';
	@override String get playlist => 'Oynatma listesi';
	@override String get clip => 'Klip';
	@override String get photo => 'Fotoğraf';
	@override String get folder => 'Klasör';
}

// Path: hotkeys.actions
class _Translations$hotkeys$actions$tr extends Translations$hotkeys$actions$en {
	_Translations$hotkeys$actions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get playPause => 'Oynat/Duraklat';
	@override String get volumeUp => 'Sesi Yükselt';
	@override String get volumeDown => 'Sesi Kıs';
	@override String seekForward({required Object seconds}) => 'İleri Sar (${seconds}s)';
	@override String seekBackward({required Object seconds}) => 'Geri Sar (${seconds}s)';
	@override String get fullscreenToggle => 'Tam Ekranı Aç/Kapat';
	@override String get muteToggle => 'Sesi Aç/Kapat';
	@override String get subtitleToggle => 'Altyazıyı Aç/Kapat';
	@override String get audioTrackNext => 'Sonraki Ses Parçası';
	@override String get subtitleTrackNext => 'Sonraki Altyazı Parçası';
	@override String get chapterNext => 'Sonraki Kısım';
	@override String get chapterPrevious => 'Önceki Kısım';
	@override String get episodeNext => 'Sonraki Bölüm';
	@override String get episodePrevious => 'Önceki Bölüm';
	@override String get speedIncrease => 'Hızı Artır';
	@override String get speedDecrease => 'Hızı Azalt';
	@override String get speedReset => 'Hızı Sıfırla';
	@override String get zoomIn => 'Yakınlaştır';
	@override String get zoomOut => 'Uzaklaştır';
	@override String get zoomReset => 'Yakınlaştırmayı Sıfırla';
	@override String get subSeekNext => 'Sonraki Altyazıya Sar';
	@override String get subSeekPrev => 'Önceki Altyazıya Sar';
	@override String get shaderToggle => 'Gölgelendiricileri Aç/Kapat';
	@override String get skipMarker => 'Jenerik/Emeği Geçenleri Atla';
	@override String get screenshot => 'Ekran Görüntüsü Al';
}

// Path: videoControls.pipErrors
class _Translations$videoControls$pipErrors$tr extends Translations$videoControls$pipErrors$en {
	_Translations$videoControls$pipErrors$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get androidVersion => 'Android 8.0 veya daha yenisini gerektirir';
	@override String get iosVersion => 'iOS 15.0 veya daha yenisini gerektirir';
	@override String get permissionDisabled => 'Pencere içinde pencere devre dışı. Sistem ayarlarından etkinleştirin.';
	@override String get notSupported => 'Cihaz pencere içinde pencere modunu desteklemiyor';
	@override String get voSwitchFailed => 'Pencere içinde pencere için video çıkışı değiştirilemedi';
	@override String get failed => 'Pencere içinde pencere başlatılamadı';
	@override String get prepareFailed => 'Pencere içinde pencere hazırlanamadı';
	@override String unknown({required Object error}) => 'Bir hata oluştu: ${error}';
}

// Path: accountPreferences.groups
class _Translations$accountPreferences$groups$tr extends Translations$accountPreferences$groups$en {
	_Translations$accountPreferences$groups$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get audioAndSubtitles => 'Ses ve altyazılar';
	@override String get libraryDisplay => 'Kitaplık';
	@override String get personalMedia => 'Kişisel medya';
}

// Path: accountPreferences.subtitleModes
class _Translations$accountPreferences$subtitleModes$tr extends Translations$accountPreferences$subtitleModes$en {
	_Translations$accountPreferences$subtitleModes$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get none => 'Elle seçilir';
	@override String get noneDescription => 'Altyazıları kendiliğinden asla açma.';
	@override String get defaultMode => 'Parça bayraklarını izle';
	@override String get defaultModeDescription => 'Her altyazı parçasında saklanan varsayılan ve zorunlu bayrakları kullan.';
	@override String get always => 'Her zaman açık';
	@override String get alwaysDescription => 'Bir altyazı parçası varsa, tercih edilen dilde her zaman aç.';
	@override String get onlyForced => 'Yalnızca zorunlu altyazılar';
	@override String get onlyForcedDescription => 'Yalnızca zorunlu olarak işaretlenen parçaları yükle.';
	@override String get smart => 'Yabancı sesle gösterilen';
	@override String get smartDescription => 'Altyazıları yalnızca ses başka bir dildeyken aç.';
}

// Path: accountPreferences.subtitleAccessibilityOptions
class _Translations$accountPreferences$subtitleAccessibilityOptions$tr extends Translations$accountPreferences$subtitleAccessibilityOptions$en {
	_Translations$accountPreferences$subtitleAccessibilityOptions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get preferNonSdh => 'SDH olmayan altyazıları tercih et';
	@override String get preferSdh => 'SDH altyazıları tercih et';
	@override String get onlySdh => 'Yalnızca SDH altyazılar';
	@override String get onlyNonSdh => 'Yalnızca SDH olmayan altyazılar';
}

// Path: accountPreferences.forcedSubtitleOptions
class _Translations$accountPreferences$forcedSubtitleOptions$tr extends Translations$accountPreferences$forcedSubtitleOptions$en {
	_Translations$accountPreferences$forcedSubtitleOptions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get preferNonForced => 'Zorunlu olmayan altyazıları tercih et';
	@override String get preferForced => 'Zorunlu altyazıları tercih et';
	@override String get onlyForced => 'Yalnızca zorunlu altyazılar';
	@override String get onlyNonForced => 'Yalnızca zorunlu olmayan altyazılar';
}

// Path: accountPreferences.watchedIndicatorOptions
class _Translations$accountPreferences$watchedIndicatorOptions$tr extends Translations$accountPreferences$watchedIndicatorOptions$en {
	_Translations$accountPreferences$watchedIndicatorOptions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get none => 'Asla';
	@override String get moviesAndShows => 'Filmler ve TV dizileri';
	@override String get movies => 'Yalnızca filmler';
	@override String get shows => 'Yalnızca TV dizileri';
}

// Path: accountPreferences.mediaReviewsOptions
class _Translations$accountPreferences$mediaReviewsOptions$tr extends Translations$accountPreferences$mediaReviewsOptions$en {
	_Translations$accountPreferences$mediaReviewsOptions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get usersAndCritics => 'Kullanıcılar ve eleştirmenler';
	@override String get usersOnly => 'Yalnızca kullanıcılar';
	@override String get criticsOnly => 'Yalnızca eleştirmenler';
	@override String get nobody => 'Gizli';
}

// Path: libraries.tabs
class _Translations$libraries$tabs$tr extends Translations$libraries$tabs$en {
	_Translations$libraries$tabs$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get recommended => 'Önerilenler';
	@override String get browse => 'Göz At';
	@override String get collections => 'Koleksiyonlar';
	@override String get playlists => 'Oynatma Listeleri';
}

// Path: libraries.groupings
class _Translations$libraries$groupings$tr extends Translations$libraries$groupings$en {
	_Translations$libraries$groupings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gruplama';
	@override String get all => 'Tümü';
	@override String get movies => 'Filmler';
	@override String get shows => 'TV Dizileri';
	@override String get seasons => 'Sezonlar';
	@override String get episodes => 'Bölümler';
	@override String get artists => 'Sanatçılar';
	@override String get albums => 'Albümler';
	@override String get tracks => 'Parçalar';
	@override String get folders => 'Klasörler';
}

// Path: libraries.filterCategories
class _Translations$libraries$filterCategories$tr extends Translations$libraries$filterCategories$en {
	_Translations$libraries$filterCategories$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get genre => 'Tür';
	@override String get year => 'Yıl';
	@override String get contentRating => 'İçerik Derecelendirmesi';
	@override String get tag => 'Etiket';
	@override String get unwatched => 'İzlenmemiş';
	@override String get unplayed => 'Oynatılmamış';
	@override String get favorites => 'Favoriler';
}

// Path: libraries.sortLabels
class _Translations$libraries$sortLabels$tr extends Translations$libraries$sortLabels$en {
	_Translations$libraries$sortLabels$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Başlık';
	@override String get dateAdded => 'Ekleme Tarihi';
	@override String get releaseDate => 'Yayınlanma Tarihi';
	@override String get rating => 'Puan';
	@override String get communityRating => 'Topluluk Puanı';
	@override String get criticRating => 'Eleştirmen Puanı';
	@override String get datePlayed => 'Oynatılma Tarihi';
	@override String get playCount => 'Oynatma Sayısı';
	@override String get productionYear => 'Yapım Yılı';
	@override String get runtime => 'Çalışma Süresi';
	@override String get officialRating => 'Resmi Puan';
	@override String get premiereDate => 'Prömiyer Tarihi';
	@override String get startDate => 'Başlangıç Tarihi';
	@override String get airTime => 'Yayın Zamanı';
	@override String get studio => 'Stüdyo';
	@override String get random => 'Rastgele';
	@override String get lastEpisodeDateAdded => 'Eklenen Son Bölüm Tarihi';
	@override String get dateDownloaded => 'İndirme Tarihi';
	@override String get size => 'Boyut';
	@override String get library => 'Kitaplık';
}

// Path: explore.rows
class _Translations$explore$rows$tr extends Translations$explore$rows$en {
	_Translations$explore$rows$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get watchlist => 'İzleme Listesi';
	@override String get recommendedMovies => 'Önerilen Filmler';
	@override String get recommendedShows => 'Önerilen Diziler';
	@override String get trendingMovies => 'Trend Filmler';
	@override String get trendingShows => 'Trend Diziler';
	@override String get popularMovies => 'Popüler Filmler';
	@override String get popularShows => 'Popüler Diziler';
	@override String get trendingAnime => 'Trend Animeler';
	@override String get suggestedAnime => 'Önerilen Animeler';
	@override String get airingAnime => 'En İyi Yayınlanan Animeler';
	@override String get popularAnime => 'En Popüler Animeler';
	@override String get trending => 'Trendler';
	@override String get upcomingMovies => 'Gelecek Filmler';
	@override String get upcomingShows => 'Gelecek Diziler';
}

// Path: explore.status
class _Translations$explore$status$tr extends Translations$explore$status$en {
	_Translations$explore$status$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get airing => 'Yayınlanıyor';
	@override String get ended => 'Bitti';
	@override String get canceled => 'İptal Edildi';
	@override String get upcoming => 'Gelecek';
}

// Path: explore.badge
class _Translations$explore$badge$tr extends Translations$explore$badge$en {
	_Translations$explore$badge$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String rankPopular({required Object n}) => 'Popülerde #${n}';
	@override String rankAiring({required Object n}) => 'Yayında #${n}';
	@override String rankRated({required Object n}) => 'Puanlarda #${n}';
	@override String rankTrending({required Object n}) => 'Trendde #${n}';
	@override String rankSeasonal({required Object n, required Object season}) => '#${n} ${season} sezonunda';
	@override String watchingNow({required Object n}) => '${n} izliyor';
	@override String get available => 'Mevcut';
	@override String get partiallyAvailable => 'Kısmen mevcut';
	@override String get availableIn4k => '4K mevcut';
	@override String get requested => 'İstendi';
	@override String get pendingApproval => 'Onay bekliyor';
	@override String get processing => 'İşleniyor';
	@override String get declined => 'Reddedildi';
	@override String get requestFailed => 'İstek başarısız oldu';
	@override String get requested4k => '4K istendi';
	@override String seasonsAvailable({required Object available, required Object total}) => '${available}/${total} sezon';
	@override String nextEpisodeIn({required Object episode, required Object duration}) => 'Bölüm ${episode}, ${duration} içinde';
	@override String nextAiringIn({required Object duration}) => 'Sıradaki ${duration} içinde';
	@override String episodesShort({required Object n}) => '${n} blm';
	@override String minutesPerEpisode({required Object n}) => '${n} dk/blm';
	@override String get adult => '18+';
}

// Path: explore.stats
class _Translations$explore$stats$tr extends Translations$explore$stats$en {
	_Translations$explore$stats$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String listed({required Object n}) => '${n} listede';
	@override String viewersDay({required Object n}) => '${n} bugün izledi';
	@override String viewersWeek({required Object n}) => '${n} bu hafta izledi';
	@override String viewersMonth({required Object n}) => '${n} bu ay izledi';
	@override String viewersYear({required Object n}) => '${n} bu yıl izledi';
	@override String viewersAllTime({required Object n}) => '${n} izleyici';
	@override String planning({required Object n}) => '${n} izlemeyi planlıyor';
	@override String favorited({required Object n}) => '${n} favori';
	@override String dropRate({required Object percent}) => '${percent} bıraktı';
	@override String comments({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} yorum',
		other: '${n} yorum',
	);
	@override String votes({required Object n}) => '${n} oy';
	@override String watching({required Object n}) => '${n} izliyor';
	@override String completed({required Object n}) => '${n} tamamladı';
	@override String onHold({required Object n}) => '${n} bekletiyor';
	@override String dropped({required Object n}) => '${n} bıraktı';
}

// Path: explore.season
class _Translations$explore$season$tr extends Translations$explore$season$en {
	_Translations$explore$season$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get winter => 'Kış';
	@override String get spring => 'İlkbahar';
	@override String get summer => 'Yaz';
	@override String get fall => 'Sonbahar';
	@override String withYear({required Object season, required Object year}) => '${season} ${year}';
}

// Path: explore.format
class _Translations$explore$format$tr extends Translations$explore$format$en {
	_Translations$explore$format$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get tv => 'TV';
	@override String get tvShort => 'TV Kısa';
	@override String get movie => 'Film';
	@override String get special => 'Özel';
	@override String get ova => 'OVA';
	@override String get ona => 'ONA';
	@override String get music => 'Müzik';
	@override String get other => 'Diğer';
}

// Path: explore.sourceMaterial
class _Translations$explore$sourceMaterial$tr extends Translations$explore$sourceMaterial$en {
	_Translations$explore$sourceMaterial$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get original => 'Orijinal';
	@override String get manga => 'Manga';
	@override String get lightNovel => 'Light novel';
	@override String get novel => 'Roman';
	@override String get visualNovel => 'Görsel roman';
	@override String get game => 'Oyun';
	@override String get webComic => 'Web çizgi romanı';
	@override String get musicRelease => 'Müzik';
	@override String get otherMedia => 'Diğer';
}

// Path: explore.creditRole
class _Translations$explore$creditRole$tr extends Translations$explore$creditRole$en {
	_Translations$explore$creditRole$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get director => 'Yönetmen';
	@override String get writer => 'Senarist';
	@override String get producer => 'Yapımcı';
	@override String get creator => 'Yaratıcı';
	@override String get composer => 'Besteci';
}

// Path: explore.relation
class _Translations$explore$relation$tr extends Translations$explore$relation$en {
	_Translations$explore$relation$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get prequel => 'Prequel';
	@override String get sequel => 'Sequel';
	@override String get sideStory => 'Yan hikâye';
	@override String get spinOff => 'Spin-off';
	@override String get alternativeVersion => 'Alternatif versiyon';
	@override String get summary => 'Özet';
	@override String get parentStory => 'Ana hikâye';
	@override String get adaptation => 'Uyarlama';
	@override String get other => 'İlgili';
}

// Path: explore.detail
class _Translations$explore$detail$tr extends Translations$explore$detail$en {
	_Translations$explore$detail$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get originalTitle => 'Orijinal başlık';
	@override String get alsoKnownAs => 'Ayrıca bilinen adlar';
	@override String get studios => 'Stüdyolar';
	@override String get country => 'Ülke';
	@override String get language => 'Dil';
	@override String get released => 'Yayınlanma';
	@override String get physicalRelease => 'Diskte';
	@override String get ended => 'Sona erdi';
	@override String addedOn({required Object date}) => '${date} eklendi';
	@override String get yourRating => 'Puanınız';
	@override String get budget => 'Bütçe';
	@override String get revenue => 'Gişe';
	@override String get contentAdvisory => 'Yaş sınırı';
	@override String get tags => 'Etiketler';
	@override String get revealSpoilerTags => 'Spoiler etiketlerini göster';
	@override String get links => 'Bağlantılar';
	@override String get watchOn => 'İzle';
	@override String get watchTrailer => 'Fragmanı izle';
	@override String openOn({required Object site}) => '${site}\'de aç';
	@override String get crew => 'Ekip';
	@override String get ratings => 'Puanlar';
	@override String get schedule => 'Yayın takvimi';
	@override String recommendedByUsers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} kullanıcı önerdi',
		other: '${n} kullanıcı önerdi',
	);
	@override String recommendedBy({required Object who}) => '${who} tarafından önerildi';
	@override String favoritedBy({required Object who}) => '${who} tarafından favorilendi';
	@override String unairedEpisodes({required Object n}) => '${n} henüz yayınlanmadı';
	@override String recommendedByPercent({required Object percent}) => 'İzleyicilerin ${percent} tarafından önerildi';
	@override String get relatedTitles => 'İlgili yapımlar';
	@override String get background => 'Arka plan';
}

// Path: liveTv.recordSettings
class _Translations$liveTv$recordSettings$tr extends Translations$liveTv$recordSettings$en {
	_Translations$liveTv$recordSettings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get startEarly => 'Erken başlat (saniye)';
	@override String get endLate => 'Geç bitir (saniye)';
	@override String get newOnly => 'Yalnızca yeni bölümler';
	@override String get anyChannel => 'Herhangi bir kanalda kaydet';
	@override String get anyTime => 'Herhangi bir saatte kaydet';
	@override String get skipInLibrary => 'Kitaplıkta zaten bulunan bölümleri atla';
	@override String get keepUpTo => 'Saklanacak bölüm sayısı';
	@override String get keepUpToHint => '0 tüm bölümleri saklar';
}

// Path: watchTogether.errors
class _Translations$watchTogether$errors$tr extends Translations$watchTogether$errors$en {
	_Translations$watchTogether$errors$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get timedOut => 'Aktarıcı sunucusu zamanında yanıt vermedi';
	@override String get connectionLost => 'Oturum hazır olmadan bağlantı kapandı';
	@override String get invalidRelayResponse => 'Aktarıcı sunucusu beklenmeyen bir yanıt gönderdi';
	@override String get sessionEnded => 'Kurucu oturumu sonlandırdı';
	@override String get sessionUnavailable => 'Bu oturum sürdürülemiyor. Devam etmek için bir odaya katılın veya oda oluşturun.';
}

// Path: downloads.backgroundWarning
class _Translations$downloads$backgroundWarning$tr extends Translations$downloads$backgroundWarning$en {
	_Translations$downloads$backgroundWarning$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get bannerBlocked => 'Uygulamadan çıktığınızda indirmeler duracak';
	@override String get bannerDegraded => 'Arka plan indirmeleri sınırlı olabilir';
	@override String get bannerAction => 'Detaylar';
	@override String get sheetTitle => 'Arka plan indirmeleri engellendi';
	@override String get sheetTitleDegraded => 'Arka plan indirmeleri sınırlı olabilir';
	@override String get sheetIntro => 'Android, Plezy\'nin arka planda güvenilir şekilde indirme yapmasını engelliyor.';
	@override String get sheetIntroDegraded => 'Cihazınız, Plezy\'nin arka planda ne zaman indirme yapabileceğini sınırlıyor.';
	@override String get reasonBackgroundRestricted => 'Plezy\'nin arka plan kullanımı kısıtlanmış. Pil veya arka plan kullanımını "Kısıtlanmamış" olarak ayarlayın.';
	@override String get reasonStandbyRestricted => 'Android, Plezy\'yi kısıtlı bekleme durumuna aldı. Pil kullanımını "Kısıtlanmamış" olarak ayarlayın.';
	@override String get reasonDownloadChannelBlocked => 'İndirme bildirimleri kapalı; bu nedenle ilerleme ve kontroller kullanılamayabilir.';
	@override String get reasonNotificationsDisabled => 'Bildirimler kapalı. Android 13 ve sonraki sürümlerde uzun arka plan indirmeleri için gereklidir.';
	@override String get reasonDataSaver => 'Veri Tasarrufu açık; bu, mobil veride arka plan indirmelerini engeller. Wi-Fi üzerinde indirmeler yine de çalışır.';
	@override String get reasonOemUnknown => 'Plezy arka plandayken indirmeler tekrar tekrar durdu. Plezy\'nin pil veya arka plan kullanım ayarlarını kontrol edin.';
	@override String get openSettings => 'Ayarları aç';
	@override String get stillNotWorking => 'Cihaza özel yardım';
	@override String get stillNotWorkingDescription => 'Cihazınıza yönelik adımlara bakın veya sorun sürerse Ayarlar › Günlükleri Görüntüle bölümünden bir günlük gönderin.';
	@override String get dialogTitle => 'İndirmeler tamamlanmayabilir';
	@override String get dialogDownloadAnyway => 'Yine de indir';
	@override String get dialogFixFirst => 'Önce bunu düzelt';
	@override String get statusTile => 'Arka plan indirmeleri';
	@override String get statusOk => 'Arka planda çalışmasına izin veriliyor';
	@override String get statusBlocked => 'Sistem ayarları tarafından engellendi';
	@override String get statusDegraded => 'Sistem ayarları tarafından sınırlandırıldı';
	@override String get statusUnknown => 'Henüz kontrol edilmedi';
	@override String get settingsUnavailable => 'Bu cihazda sistem ayarları açılamadı';
	@override String get linkUnavailable => 'Bu cihazda dontkillmyapp.com açılamadı';
}

// Path: downloads.groupings
class _Translations$downloads$groupings$tr extends Translations$downloads$groupings$en {
	_Translations$downloads$groupings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get library => 'Kitaplık';
}

// Path: companionRemote.session
class _Translations$companionRemote$session$tr extends Translations$companionRemote$session$en {
	_Translations$companionRemote$session$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get startingServer => 'Uzaktan kumanda sunucusu başlatılıyor...';
	@override String get hostAddress => 'Ana Bilgisayar Adresi';
	@override String get connected => 'Bağlandı';
	@override String get serverRunning => 'Uzaktan kumanda sunucusu aktif';
	@override String get serverStopped => 'Uzaktan kumanda sunucusu durduruldu';
	@override String get serverRunningDescription => 'Ağınızdaki mobil cihazlar bu uygulamaya bağlanabilir';
	@override String get serverStoppedDescription => 'Mobil cihazların bağlanmasına izin vermek için sunucuyu başlatın';
	@override String get usePhoneToControl => 'Bu uygulamayı kontrol etmek için mobil cihazınızı kullanın';
	@override String get startServer => 'Sunucuyu Başlat';
	@override String get stopServer => 'Sunucuyu Durdur';
	@override String get minimize => 'Küçült';
	@override String get manualAddressHint => 'Manuel bağlantı adresi:';
}

// Path: companionRemote.pairing
class _Translations$companionRemote$pairing$tr extends Translations$companionRemote$pairing$en {
	_Translations$companionRemote$pairing$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get discoveryDescription => 'Aynı PlezyFin hesabına sahip Plezy cihazları burada görünür';
	@override String get hostAddressHint => '192.168.1.100:48632';
	@override String get connecting => 'Bağlanılıyor...';
	@override String get searchingForDevices => 'Cihazlar aranıyor...';
	@override String get noDevicesFound => 'Ağınızda cihaz bulunamadı';
	@override String get noDevicesHint => 'Masaüstünde Plezy\'yi açın ve aynı Wi-Fi ağını kullanın';
	@override String get availableDevices => 'Kullanılabilir Cihazlar';
	@override String get manualConnection => 'Manuel Bağlantı';
	@override String get cryptoInitFailed => 'Güvenli bağlantı başlatılamadı. Önce PlezyFin\'e giriş yapın.';
	@override String get validationHostRequired => 'Lütfen ana bilgisayar adresini girin';
	@override String get validationHostFormat => 'Biçim IP:port şeklinde olmalıdır (ör. 192.168.1.100:48632)';
	@override String get connectionTimedOut => 'Bağlantı zaman aşımına uğradı. Her iki cihazda da aynı ağı kullanın.';
	@override String get sessionNotFound => 'Cihaz bulunamadı. Plezy\'nin ana bilgisayarda çalıştığından emin olun.';
	@override String get authFailed => 'Kimlik doğrulama başarısız oldu. Her iki cihazın da aynı PlezyFin hesabına ihtiyacı var.';
	@override String failedToConnect({required Object error}) => 'Bağlantı başarısız: ${error}';
}

// Path: companionRemote.remote
class _Translations$companionRemote$remote$tr extends Translations$companionRemote$remote$en {
	_Translations$companionRemote$remote$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get disconnectConfirm => 'Uzaktan kumanda oturumundan ayrılmak istiyor musunuz?';
	@override String get reconnecting => 'Yeniden bağlanılıyor...';
	@override String attemptOf({required Object current}) => 'Deneme ${current} / 5';
	@override String get retryNow => 'Şimdi Tekrar Dene';
	@override String get tabRemote => 'Kumanda';
	@override String get tabPlay => 'Oynat';
	@override String get tabMore => 'Daha Fazla';
	@override String get menu => 'Menü';
	@override String get tabNavigation => 'Sekme Gezinmesi';
	@override String get tabDiscover => 'Keşfet';
	@override String get tabLibraries => 'Kitaplıklar';
	@override String get tabSearch => 'Ara';
	@override String get tabDownloads => 'İndirmeler';
	@override String get tabSettings => 'Ayarlar';
	@override String get previous => 'Önceki';
	@override String get playPause => 'Oynat/Duraklat';
	@override String get next => 'Sonraki';
	@override String get seekBack => 'Geri Sar';
	@override String get stop => 'Durdur';
	@override String get seekForward => 'İleri Sar';
	@override String get volume => 'Ses';
	@override String get volumeDown => 'Kıs';
	@override String get volumeUp => 'Aç';
	@override String get fullscreen => 'Tam Ekran';
	@override String get subtitles => 'Altyazılar';
	@override String get audio => 'Ses';
	@override String get searchHint => 'Masaüstünde ara...';
}

// Path: companionRemote.errors
class _Translations$companionRemote$errors$tr extends Translations$companionRemote$errors$en {
	_Translations$companionRemote$errors$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get noNetworkInterface => 'Ağ arabirimi bulunamadı';
	@override String get authenticationFailed => 'Kimlik doğrulama başarısız oldu';
	@override String serverStartFailed({required Object error}) => 'Uzaktan kumanda sunucusu başlatılamadı: ${error}';
	@override String commandFailed({required Object error}) => 'Uzaktan komut gönderilemedi: ${error}';
	@override String get joinTimedOut => 'Oturuma katılma zaman aşımına uğradı';
	@override String get failedToConnectAnyAddress => 'Hiçbir adrese bağlanılamadı';
	@override String connectionLostAfterAttempts({required Object attempts}) => '${attempts} denemeden sonra bağlantı kesildi';
	@override String get connectionLost => 'Bağlantı kesildi';
}

// Path: services.names
class _Translations$services$names$tr extends Translations$services$names$en {
	_Translations$services$names$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get seerr => 'Seerr';
}

// Path: pictureTuning.groups
class _Translations$pictureTuning$groups$tr extends Translations$pictureTuning$groups$en {
	_Translations$pictureTuning$groups$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get output => 'Çıkış';
	@override String get toneCurve => 'Ton eğrisi';
	@override String get sceneMeasuring => 'Sahne ölçümü';
	@override String get contrast => 'Kontrast';
	@override String get colour => 'Renk';
	@override String get cleanUp => 'Temizleme';
	@override String get basic => 'Temel';
}

// Path: pictureTuning.rows
class _Translations$pictureTuning$rows$tr extends Translations$pictureTuning$rows$en {
	_Translations$pictureTuning$rows$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get targetPeak => 'Hedef tepe';
	@override String get targetContrast => 'Hedef kontrast';
	@override String get targetPrim => 'Hedef renkler';
	@override String get targetTrc => 'Hedef gama';
	@override String get toneMapping => 'Eğri';
	@override String get toneMappingParam => 'Eğri gücü';
	@override String get hdrComputePeak => 'Her sahneyi ölç';
	@override String get hdrPeakPercentile => 'Tepe yüzdeliği';
	@override String get hdrPeakDecayRate => 'Tepe yumuşatma';
	@override String get hdrSceneThresholdLow => 'Sahne geçişi, alt';
	@override String get hdrSceneThresholdHigh => 'Sahne geçişi, üst';
	@override String get hdrContrastRecovery => 'Kontrast kurtarma';
	@override String get hdrContrastSmoothness => 'Kurtarma yumuşaklığı';
	@override String get gamutMappingMode => 'Gamut eşleme';
	@override String get deband => 'Debanding';
	@override String get debandIterations => 'Debanding geçişleri';
	@override String get debandThreshold => 'Debanding gücü';
	@override String get brightness => 'Parlaklık';
	@override String get contrast => 'Kontrast';
	@override String get saturation => 'Doygunluk';
	@override String get gamma => 'Gama';
}

// Path: pictureTuning.help
class _Translations$pictureTuning$help$tr extends Translations$pictureTuning$help$en {
	_Translations$pictureTuning$help$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get preset => 'Kaydettiğin görünümler. Sol veya sağ değiştirir; gösterilen bu türdeki her filmde kullanılır.';
	@override String get targetPeak => 'Ekranının beyazının ne kadar parlak olduğu, nit cinsinden. HDR parlak noktaları bunun altına sığdırılır. Kalibrasyon bunu ayarlar; yoksa auto ile başla.';
	@override String get targetContrast => 'Ekranının kontrastı (beyaz bölü siyah). Karanlık sahnelerin gölge ayrıntısını korumasına yardım eder. Kalibrasyon ayarlar; yoksa auto bırak.';
	@override String get targetPrim => 'Plezy\'nin gönderdiği renk aralığı. Projektörün Color Space ayarıyla eşle (BT.709 veya BT.2020); yalnızca farklıysa ayarla.';
	@override String get targetTrc => 'Plezy\'nin gönderdiği gama eğrisi. Projektörün Gamma Correction ayarıyla eşle; karanlık oda için 2.4 veya BT.1886 uygundur.';
	@override String get toneMapping => 'HDR parlaklığının ekranın gösterebileceğine nasıl sıkıştırıldığı. Spline (auto) iyi bir başlangıç; bt.2446a biraz daha parlak görünür.';
	@override String get toneMappingParam => 'Seçilen eğriyi ince ayarlar; etkisi eğriye bağlıdır. Bir eğri neredeyse uymuyorsa default bırak.';
	@override String get hdrComputePeak => 'Her sahnenin gerçekte ne kadar parlak olduğunu ölçer, böylece karanlık filmler boşuna sıkıştırılmaz. Yes genelde daha iyi görünür, biraz GPU harcar.';
	@override String get hdrPeakPercentile => 'Ölçerken en parlak noktaları yok sayar, böylece tek bir lamba tüm görüntüyü karartmaz. 99.995 iyi bir başlangıç.';
	@override String get hdrPeakDecayRate => 'Ölçülen parlaklığın filmi ne kadar hızlı izlediği. Yüksek daha yumuşak ama yavaş; 20 civarı iyi bir başlangıç.';
	@override String get hdrSceneThresholdLow => 'Bundan küçük (dB) parlaklık değişimleri yavaşça izlenir. Düşük daha erken tepki verir; varsayılan 1.';
	@override String get hdrSceneThresholdHigh => 'Bundan büyük (dB) değişimler sahne geçişi sayılır ve hemen izlenir. Varsayılan 3.';
	@override String get hdrContrastRecovery => 'Ton eşlemenin parlak alanlarda düzleştirdiği ince ayrıntıyı geri getirir. 0 kapalı; 0.3 dene. Çok yüksek aşırı keskin görünür.';
	@override String get hdrContrastSmoothness => 'Kontrast geri kazanımının ne kadar geniş alanda çalıştığı. Yüksek daha yumuşak; varsayılan 3.5.';
	@override String get gamutMappingMode => 'Ekranın gösterebileceğinden zengin renklere ne olduğu. Perceptual (auto) doğal tutar; warn aralık dışı alanları işaretler.';
	@override String get deband => 'Gökyüzü ve gölgelerdeki renk bantlarını yumuşatır. Bant görürsen aç; biraz GPU harcar.';
	@override String get debandIterations => 'Debanding\'in kaç geçiş yaptığı. Fazlası daha güçlü ve yavaş; 1 ile 4 yeterli.';
	@override String get debandThreshold => 'Debanding\'in gücü. Çok yüksek ayrıntıyı bulanıklaştırır; olağan başlangıç 48.';
	@override String get brightness => 'Görüntünün karanlık kısımlarını açar veya koyulaştırır. Önce siyahı projektörde ayarla, bunu küçük rötuşlar için kullan; 0 nötr.';
	@override String get contrast => 'Karanlık ile aydınlık arasındaki farkı açar veya daraltır. Yalnızca küçük değişiklikler; 0 nötr.';
	@override String get saturation => 'Renklerin ne kadar güçlü göründüğü. 0 nötr; küçük adımlarla değiştir.';
	@override String get gamma => 'Siyahı veya beyazı kaydırmadan ara tonları açar veya koyulaştırır. 0 nötr.';
}

// Path: pictureTuning.projector
class _Translations$pictureTuning$projector$tr extends Translations$pictureTuning$projector$en {
	_Translations$pictureTuning$projector$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get pictureMode => 'Görüntü modu';
	@override String get filmPictureMode => 'Bu film için görüntü modu';
	@override String get calibrationApplied => 'Kalibrasyon uygulandı';
	@override String get notCalibrated => 'Kalibre edilmedi – düzeltme yok';
	@override String get needsHomeAssistant => 'Home Assistant gerekli – görüntü modu değişmedi';
	@override String get rowLabel => 'Projektör görüntü modu';
	@override String get help => 'Projektörün görüntü modunu Home Assistant ile değiştirir; o modun kalibrasyonu da gelir. "Bu film için kaydet" modu bu film için saklar ve bitince geri döner.';
}

// Path: calibration.checklist
class _Translations$calibration$checklist$tr extends Translations$calibration$checklist$en {
	_Translations$calibration$checklist$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get subtitle => 'Her maddeyi işaretlemek için OK\'a bas. Plezy hatırlar, bir dahaki sefere tek basış yeter.';
	@override String get groupProjector => 'Projektör';
	@override String get groupRoom => 'Oda ve Plezy';
	@override String get meterTitle => 'Ölçeri tak ve X-Rite veya Calibrite uygulamalarını kapat';
	@override String get meterWhy => 'Ölçeri aynı anda yalnızca bir program kullanabilir.';
	@override String meterFound({required Object name}) => 'Bulundu: ${name}';
	@override String meterToolFirst({required Object mb}) => 'Yeniden denetle önce ArgyllCMS\'i (${mb} MB) indirir';
	@override String get checkAgain => 'Yeniden denetle';
	@override String get tripodWhy => 'Ölçer ekranı senin gördüğün gibi görmeli. Gölge düşürmemesi için ışık hüzmesinin dışında tut.';
	@override String get warmWhy => 'Lazer ısınırken parlaklık ve renk kayar.';
	@override String get presetTitle => 'Film izlediğin görüntü modunu seç';
	@override String get presetWhy => 'Bir kalibrasyon yalnızca ölçüldüğü moda uyar. Reference iyi bir başlangıçtır. Ölçüm bitene kadar değiştirmeyin.';
	@override String get dynamicTitle => 'Lazer karartma kapalı';
	@override String get dynamicWhy => 'Dynamic Control parlaklığı kendisi değiştirir, ölçümler yanlış olur.';
	@override String get dynamicHaWaiting => 'Home Assistant\'tan kapatması isteniyor…';
	@override String get dynamicHaOff => 'Kapalı - Home Assistant ayarladı';
	@override String dynamicHaNotOff({required Object value}) => 'Home Assistant ${value} diyor: projektör menüsünde Off yapın';
	@override String get dynamicHaNoAnswer => 'Home Assistant yanıt vermedi: projektör menüsünden ayarlayın';
	@override String get enhancersTitle => 'Görüntü iyileştiriciler kapalı';
	@override String get enhancersWhy => 'Test alanlarını değiştirirler, Plezy yanlış şeyi düzeltir.';
	@override String get colourTempTitle => 'Renk sıcaklığı D65';
	@override String get colourTempWhy => 'D65 filmlerin yapıldığı beyazdır.';
	@override String spaceTitle({required Object space, required Object gamma}) => 'Renk alanı ${space}, gama ${gamma}';
	@override String get spaceWhy => 'Sonra seçeceğin hedefle eşleşmeli. Başka hedef seçersen bunları değiştir.';
	@override String get darkWhy => 'Ekrana düşen ışık siyahın fazla açık ölçülmesine yol açar.';
	@override String hdrTitle({required Object state}) => 'Plezy HDR çıkışı: ${state}';
	@override String get hdrWhy => 'Filmlerin oynatıldığı ayarla ölç. Ayarlar › Video oynatma bölümünden değiştir.';
	@override String get hdrOn => 'açık';
	@override String get hdrOff => 'kapalı';
	@override String ticked({required Object count, required Object done}) => '${count} maddeden ${done} tamam';
	@override String get continueAction => 'Devam';
	@override String sonyMenu({required Object path}) => 'Sony menüsü: ${path}';
	@override String get dynamicHaOnContinue => 'Devam\'a bastığınızda Home Assistant bunu kapatır';
}

// Path: calibration.checks
class _Translations$calibration$checks$tr extends Translations$calibration$checks$en {
	_Translations$calibration$checks$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kontroller';
	@override String get ok => 'Sorun bulunamadı. Düzeltme kullanılabilir.';
	@override String afterWorse({required Object before, required Object after}) => 'Düzeltme grileri kötüleştirdi (${before} → ${after}). Kullanmayın.';
	@override String afterHigh({required Object value}) => 'Düzeltmeyle bile griler çok sapıyor (ortalama ${value}). Kurulumda bir sorun var.';
	@override String blackHigh({required Object black, required Object contrast}) => 'Siyah ${black} cd/m² ölçüldü (kontrast ${contrast} : 1). Oda karanlık mı, ölçer ekrana düz mü dayalı, ekran kartı tam aralıkta mı?';
	@override String get greysNotRising => 'Bazı griler alttaki adımdan daha koyu ölçüldü: ölçümler kararsızdı.';
	@override String get primaryOutside => 'Bir ana renk görünür renklerin dışında çıktı: ölçer yanlış okudu.';
	@override String get notVerified => 'Düzeltme açıkken kontrol edilmedi. Kullanmadan önce Doğrula\'yı çalıştırın.';
	@override String whiteOff({required Object kelvin}) => 'Düzeltmeden önce beyaz D65\'ten uzaktı (${kelvin} K).';
}

// Path: calibration.report
class _Translations$calibration$report$tr extends Translations$calibration$report$en {
	_Translations$calibration$report$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get gamutTitle => 'Renk aralığı (CIE 1931)';
	@override String get measuredGamut => 'Yeşil üçgen: bu ekran';
	@override String coverage({required Object name, required Object percent}) => '${name} kapsamı: %${percent}';
	@override String get gamutTip => 'Bu, ekranın o andaki modundaki aralıktır. Projektörün en geniş aralığı için bir ölçümde renk alanını BT.2020 yapın.';
	@override String get whitePoint => 'Beyaz noktası';
	@override String kelvin({required Object value}) => '${value} K';
	@override String get offD65 => 'D65\'ten sapma (Δu′v′)';
	@override String get changeTitle => 'Önce → sonra';
	@override String get deltaLegend => 'Renk hatası (ΔE): 1\'in altı görünmez, 3\'ün altı zor fark edilir, 5\'in üstü belirgindir.';
	@override String get greySteps => 'Gri adımları';
	@override String get save => 'Raporu kaydet';
	@override String saved({required Object path}) => 'Rapor kaydedildi: ${path}';
	@override String get readings => 'Tüm ölçümler';
}

// Path: calibration.modes
class _Translations$calibration$modes$tr extends Translations$calibration$modes$en {
	_Translations$calibration$modes$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get label => 'Görüntü modları';
	@override String thisMode({required Object mode}) => 'Bu mod (${mode})';
	@override String get thisModeUnknown => 'Bu mod';
	@override String all({required Object count}) => 'Tüm modlar (${count})';
	@override String picked({required Object count}) => 'Seçilen modlar (${count})';
	@override String get pick => 'Mod seç';
	@override String get pickTitle => 'Kalibre edilecek modlar';
	@override String get done => 'Bitti';
	@override String get dimming => 'Lazer karartma';
	@override String projectorSays({required Object mode}) => 'Projektör diyor ki: ${mode}';
	@override String runOf({required Object index, required Object total, required Object mode}) => 'Mod ${index}/${total}: ${mode}';
	@override String switching({required Object mode}) => 'Projektör ${mode} moduna geçiyor…';
	@override String get settling => 'Görüntünün oturması bekleniyor…';
	@override String backTo({required Object mode}) => 'Projektör ${mode} moduna geri alınıyor…';
	@override String changedByHand({required Object mode}) => 'Ölçüm sırasında görüntü modu değişti, bu yüzden ${mode} için hiçbir şey kaydedilmedi.';
	@override String switchFailed({required Object mode}) => 'Projektör ${mode} moduna geçmedi, bu yüzden atlandı.';
	@override String get summaryTitle => 'Kalibrasyon sonuçları';
	@override String summarySub({required Object count}) => '${count} görüntü modu ölçüldü. Her biri için bir rapor kaydedildi.';
	@override String get useAllGood => 'Geçenlerin hepsini kullan';
	@override String get used => 'Kullanımda';
	@override String get usedAll => 'Kalibrasyonlar görüntü modlarına kaydedildi';
	@override String greys({required Object before, required Object after}) => 'Griler ${before} → ${after}';
	@override String colours({required Object before, required Object after}) => 'Renkler ${before} → ${after}';
	@override String lastFor({required Object mode, required Object date, required Object deltaE, required Object nits}) => '${mode}: ${date} · ort. ΔE ${deltaE} · beyaz ${nits} nit';
	@override String get unnamed => 'Home Assistant olmadan';
	@override String savedFor({required Object mode}) => 'Kalibrasyon ${mode} için kaydedildi';
	@override String settled({required Object seconds}) => 'Geçişten ${seconds} sn sonra oturdu';
	@override String notSettled({required Object seconds}) => '${seconds} sn sonra hâlâ değişiyor; yine de ölçüldü';
	@override String settleFixed({required Object seconds}) => 'Ölçer bunu anlayamadı, bu yüzden ${seconds} sn beklendi';
	@override String get projectorOff => 'Projektör kapalı: Home Assistant ona ulaşamıyor';
}

/// The flat map containing all translations for locale <tr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsTr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'Plezy',
			'serverRetry.waitingFor' => ({required Object name}) => '${name} bekleniyor…',
			'serverRetry.cantReach' => ({required Object name}) => '${name} sunucusuna ulaşılamıyor',
			'serverRetry.yourServer' => 'sunucunuz',
			'serverRetry.tryingAgainIn' => 'Yeniden deneme:',
			'serverRetry.secondsUnit' => 'sn',
			'serverRetry.tryingNow' => 'Şimdi deneniyor…',
			'serverRetry.reasonNoNetwork' => 'Bu cihazın ağ bağlantısı yok.',
			'serverRetry.reasonNoServer' => 'Sunucu yanıt vermiyor. Yeniden başlıyor ya da kapalı olabilir.',
			'serverRetry.reasonSignIn' => 'Sunucu oturum açmayı reddetti. Ayarlar\'dan hesabınızı kontrol edin.',
			'serverRetry.tryNow' => 'Şimdi dene',
			'screensaver.paused' => 'Duraklatıldı',
			'screensaver.played' => 'İzlendi',
			'screensaver.left' => 'Kalan',
			'screensaver.endsAt' => 'Bitiş',
			'screensaver.delayDefault' => ({required Object value}) => 'Varsayılan (${value})',
			'screensaver.delayOff' => 'Kapalı',
			'screensaver.delayMinutes' => ({required Object minutes}) => '${minutes} dk',
			'screensaver.settingTitle' => 'Duraklatma ekran koruyucusu',
			'screensaver.settingDescription' => 'Video bir süre duraklatıldığında, izlediğiniz kısmın slayt gösterisi üzerinde başlığı, afişi ve süreleri gösterir',
			'screensaver.minutesLeft' => ({required Object minutes}) => '${minutes} dk kaldı',
			'screensaver.openHint' => 'Tamam: bu filmi aç',
			'screensaver.idleSettingTitle' => 'Ekran koruyucu',
			'screensaver.idleSettingDescription' => 'Bir süre tuşa basılmadığında kitaplıklarınızdaki filmleri ayrıntılarıyla göster',
			'screensaver.blackAfterTitle' => 'Ekranı karart',
			'screensaver.blackAfterDescription' => 'Ekran bütün gece açık kalmasın diye ekran koruyucuyu siyaha karart',
			'screensaver.delayHours' => ({required Object hours}) => '${hours} sa',
			'screensaver.never' => 'Asla',
			'auth.connectToMediaBrowser' => ({required Object product}) => '${product} ile Bağlan',
			'auth.quickConnect' => 'Quick Connect',
			'auth.useQuickConnect' => 'Hızlı Bağlantıyı Kullan',
			'auth.quickConnectInstructions' => 'Jellyfin\'de Hızlı Bağlantı\'yı açın ve bu kodu girin.',
			'auth.quickConnectWaiting' => 'Onay bekleniyor…',
			'auth.quickConnectCancel' => 'İptal',
			'auth.quickConnectExpired' => 'Hızlı Bağlantı süresi doldu. Tekrar deneyin.',
			'common.cancel' => 'İptal',
			'common.save' => 'Kaydet',
			'common.close' => 'Kapat',
			'common.clear' => 'Temizle',
			'common.reset' => 'Sıfırla',
			'common.later' => 'Daha Sonra',
			'common.submit' => 'Gönder',
			'common.confirm' => 'Onayla',
			'common.retry' => 'Tekrar Dene',
			'common.logout' => 'Çıkış Yap',
			'common.unknown' => 'Bilinmiyor',
			'common.refresh' => 'Yenile',
			'common.yes' => 'Evet',
			'common.no' => 'Hayır',
			'common.delete' => 'Sil',
			'common.edit' => 'Düzenle',
			'common.shuffle' => 'Karıştır',
			'common.connect' => 'Bağlan',
			'common.disconnect' => 'Bağlantıyı Kes',
			'common.play' => 'Oynat',
			'common.pause' => 'Duraklat',
			'common.resume' => 'Devam Et',
			'common.error' => 'Hata',
			'common.search' => 'Ara',
			'common.home' => 'Ana Sayfa',
			'common.back' => 'Geri',
			'common.settings' => 'Ayarlar',
			'common.mute' => 'Sesi Kapat',
			'common.ok' => 'Tamam',
			'common.off' => 'Kapalı',
			'common.options' => 'Seçenekler',
			'common.seasonNumber' => ({required Object number}) => 'Sezon ${number}',
			'common.episodeNumberTitle' => ({required Object number, required Object title}) => 'Bölüm ${number} - ${title}',
			'common.chapterNumber' => ({required Object number}) => 'Kısım ${number}',
			'common.reconnect' => 'Yeniden Bağlan',
			'common.viewAll' => 'Tümünü Gör',
			'common.checkingNetwork' => 'Ağ kontrol ediliyor...',
			'common.loadingServers' => 'Sunucular yükleniyor...',
			'common.connectingToServers' => 'Sunuculara bağlanılıyor...',
			'common.startingOfflineMode' => 'Çevrimdışı mod başlatılıyor...',
			'common.loading' => 'Yükleniyor...',
			'common.fullscreen' => 'Tam Ekran',
			'common.exitFullscreen' => 'Tam Ekrandan Çık',
			'common.pressBackAgainToExit' => 'Çıkmak için tekrar geri tuşuna basın',
			'common.ratingSource.critic' => 'Eleştirmenler',
			'common.ratingSource.audience' => 'İzleyiciler',
			'common.ratingSource.imdb' => 'IMDb',
			'common.ratingSource.tmdb' => 'TMDB',
			'common.ratingSource.rottenTomatoes' => 'Rotten Tomatoes',
			'common.ratingSource.simkl' => 'Simkl',
			'common.ratingSource.mal' => 'MyAnimeList',
			'common.ratingSource.anilist' => 'AniList',
			'common.ratingSource.trakt' => 'Trakt',
			'common.ratingSource.rottenTomatoesCritic' => 'Rotten Tomatoes eleştirmenleri',
			'common.ratingSource.rottenTomatoesAudience' => 'Rotten Tomatoes izleyicileri',
			'common.notAvailable' => 'N/A',
			'common.url' => 'URL',
			'common.letterKeys' => 'ABC',
			'common.mediaKind.movie' => 'Film',
			'common.mediaKind.show' => 'Dizi',
			'common.mediaKind.season' => 'Sezon',
			'common.mediaKind.episode' => 'Bölüm',
			'common.mediaKind.artist' => 'Sanatçı',
			'common.mediaKind.album' => 'Albüm',
			'common.mediaKind.track' => 'Parça',
			'common.mediaKind.collection' => 'Koleksiyon',
			'common.mediaKind.playlist' => 'Oynatma listesi',
			'common.mediaKind.clip' => 'Klip',
			'common.mediaKind.photo' => 'Fotoğraf',
			'common.mediaKind.folder' => 'Klasör',
			'screens.licenses' => 'Lisanslar',
			'screens.switchProfile' => 'Profil Değiştir',
			'screens.subtitleStyling' => 'Altyazı Biçimlendirmesi',
			'screens.mpvConfig' => 'mpv.conf',
			'screens.logs' => 'Günlükler',
			'update.available' => 'Güncelleme Mevcut',
			'update.versionAvailable' => ({required Object version}) => 'Sürüm ${version} kullanılabilir',
			'update.currentVersion' => ({required Object version}) => 'Mevcut: ${version}',
			'update.skipVersion' => 'Bu Sürümü Atla',
			'update.viewRelease' => 'Sürümü Görüntüle',
			'update.latestVersion' => 'En son sürümü kullanıyorsunuz',
			'update.checkFailed' => 'Güncellemeler kontrol edilemedi',
			'settings.title' => 'Ayarlar',
			'settings.supportDeveloper' => 'Plezy\'yi Destekleyin',
			'settings.supportDeveloperDescription' => 'Geliştirmeyi fonlamak için Liberapay üzerinden bağış yapın',
			'settings.language' => 'Dil',
			'settings.theme' => 'Tema',
			'settings.appearance' => 'Görünüm',
			'settings.videoPlayback' => 'Video Oynatma',
			'settings.videoPlaybackDescription' => 'Oynatma davranışını yapılandırın',
			'settings.advanced' => 'Gelişmiş',
			'settings.episodePosterMode' => 'Bölüm Afiş Stili',
			'settings.seriesPoster' => 'Dizi Afişi',
			'settings.seasonPoster' => 'Sezon Afişi',
			'settings.episodeThumbnail' => 'Küçük Resim',
			'settings.showHeroSectionDescription' => 'Ana ekranda öne çıkan içerik atlıkarıncasını göster',
			'settings.secondsLabel' => 'Saniye',
			'settings.minutesLabel' => 'Dakika',
			'settings.secondsShort' => 'sn',
			'settings.minutesShort' => 'dk',
			'settings.durationHint' => ({required Object min, required Object max}) => 'Süre girin (${min}-${max})',
			'settings.systemTheme' => 'Sistem',
			'settings.lightTheme' => 'Açık',
			'settings.darkTheme' => 'Koyu',
			'settings.oledTheme' => 'OLED',
			'settings.libraryDensity' => 'Kitaplık Yoğunluğu',
			'settings.displayScale' => 'Ekran ölçeği',
			'settings.compact' => 'Sıkışık',
			'settings.comfortable' => 'Rahat',
			'settings.gridSpacing' => 'Izgara Aralığı',
			'settings.gridSpacingTight' => 'Sıkı',
			'settings.gridSpacingNormal' => 'Normal',
			'settings.gridSpacingSpacious' => 'Geniş',
			'settings.tvCornerSpotlightBackdrop' => 'Köşe Öne Çıkan Arka Plan',
			'settings.tvCornerSpotlightBackdropDescription' => 'Arka planı ekranı kaplamak yerine sağ üst köşede göster',
			'settings.viewMode' => 'Görünüm Modu',
			'settings.gridView' => 'Izgara',
			'settings.listView' => 'Liste',
			'settings.showHeroSection' => 'Öne Çıkan Bölümünü Göster',
			'settings.continueWatchingAction' => 'İzlemeye Devam Et Eylemi',
			'settings.continueWatchingPlay' => 'Oynat',
			'settings.continueWatchingDetails' => 'Detayları Aç',
			'settings.episodeAction' => 'Bölüm Eylemi',
			'settings.episodePlay' => 'Oynat',
			'settings.episodeDetails' => 'Detayları Aç',
			'settings.groupLibrariesByServer' => 'Kitaplıkları Sunucuya Göre Grupla',
			'settings.groupLibrariesByServerDescription' => 'Yan menü kitaplıklarını her medya sunucusunun altında grupla.',
			'settings.alwaysKeepSidebarOpen' => 'Yan Menüyü Her Zaman Açık Tut',
			'settings.alwaysKeepSidebarOpenDescription' => 'Yan menü genişletilmiş kalır ve içerik alanı buna göre ayarlanır',
			'settings.showUnwatchedCount' => 'İzlenmemiş Sayısını Göster',
			'settings.showUnwatchedCountDescription' => 'Dizilerde ve sezonlarda izlenmemiş bölüm sayısını göster',
			'settings.showWatchedIndicators' => 'İzlendi İşaretlerini Göster',
			'settings.showWatchedIndicatorsDescription' => 'İzlenen film, dizi ve bölümlerde onay işareti göster',
			'settings.showEpisodeNumberOnCards' => 'Kartlarda Bölüm Numarasını Göster',
			'settings.showEpisodeNumberOnCardsDescription' => 'Bölüm kartlarında sezon ve bölüm numarasını göster',
			'settings.showSeasonPostersOnTabs' => 'Sekmelerde Sezon Afişlerini Göster',
			'settings.showSeasonPostersOnTabsDescription' => 'Her sezonun afişini sekmesinin üzerinde göster',
			'settings.tvFullCardLayout' => 'Tam TV Kartları',
			'settings.tvFullCardLayoutDescription' => 'Oyuncu isimleri üzerinde katmanlanmış yalnızca görsel içeren TV kartları kullan',
			'settings.focusGlow' => 'Odak Parıltısı',
			'settings.focusGlowDescription' => 'Odaklanılan kartın etrafına hafif bir parıltı çiz',
			'settings.visualEffects' => 'Görsel Efektler',
			'settings.visualEffectsAuto' => 'Otomatik',
			'settings.visualEffectsAutoDescription' => 'Düşük güçlü cihazlarda efektleri otomatik olarak azalt',
			'settings.visualEffectsFull' => 'Tam',
			'settings.visualEffectsReduced' => 'Azaltılmış',
			'settings.visualEffectsReducedDescription' => 'Daha az animasyon ve daha düşük çözünürlüklü görseller',
			'settings.hideSpoilers' => 'İzlenmeyen Bölümler İçin Sürpriz Bozanları Gizle',
			'settings.hideSpoilersDescription' => 'İzlenmeyen bölümler için küçük resimleri ve açıklamaları bulanıklaştır',
			'settings.playerBackend' => 'Oynatıcı Altyapısı',
			'settings.exoPlayer' => 'ExoPlayer',
			'settings.mpv' => 'mpv',
			'settings.hardwareDecoding' => 'Donanım Çözme',
			'settings.hardwareDecodingDescription' => 'Mümkün olduğunda donanım hızlandırmasını kullan',
			'settings.playbackBuffer' => 'Oynatma Tamponu',
			'settings.playbackBufferAuto' => 'Otomatik (Önerilen)',
			'settings.playbackBufferLarge' => 'Büyük',
			'settings.playbackBufferExtraLarge' => 'Ekstra Büyük',
			'settings.playbackBufferDescription' => 'Kararsız bağlantılara karşı daha fazla tamponlar. Tampon Boyutu ile de sınırlıdır.',
			'settings.defaultQualityTitle' => 'Varsayılan Kalite',
			'settings.cellularQualityTitle' => 'Hücresel Veride Varsayılan Kalite',
			'settings.cellularQualitySameAsDefault' => 'Varsayılan Kaliteyle Aynı',
			'settings.subtitleStyling' => 'Altyazı Biçimlendirmesi',
			'settings.subtitleStylingDescription' => 'Altyazı görünümünü özelleştirin',
			'settings.smallSkipDuration' => 'Küçük Atlama Süresi',
			'settings.largeSkipDuration' => 'Büyük Atlama Süresi',
			'settings.rewindOnResume' => 'Devam Ederken Geri Sar',
			'settings.secondsUnit' => ({required Object seconds}) => '${seconds} saniye',
			'settings.defaultSleepTimer' => 'Varsayılan Uyku Zamanlayıcısı',
			'settings.minutesUnit' => ({required Object minutes}) => '${minutes} dakika',
			'settings.rememberTrackSelections' => 'Dizi/film başına ses/altyazı seçimlerini hatırla',
			'settings.rememberTrackSelectionsDescription' => 'İçerik başına ses ve altyazı tercihlerini hatırla',
			'settings.rememberTrackSelectionsBackendRule' => 'PlezyFin her seçimi sunucuda kaydeder ve hesabın Seçimleri hatırla ayarını da açar',
			'settings.followServerTrackSelections' => 'Sunucunun bölüm başına parça seçimlerini kullan',
			'settings.followServerTrackSelectionsDescription' => 'Bölüm değiştiğinde geçerli seçimi taşımak yerine sunucuda seçilen ses ve altyazıyı uygula',
			'settings.showChapterMarkersOnTimeline' => 'Zaman çubuğunda kısım işaretçilerini göster',
			'settings.showChapterMarkersOnTimelineDescription' => 'Zaman çubuğunu kısım sınırlarına göre böl',
			'settings.specialsOrdering' => 'Özel bölümler bölüm sırasına göre',
			'settings.specialsOrderingDescription' => 'Özel bölümlerin dizinin izleme sırasındaki yeri',
			'settings.specialsOrderingServer' => 'Sunucu sırasını izle',
			'settings.specialsOrderingAirDate' => 'Yayın tarihine göre araya ekle',
			'settings.specialsOrderingLast' => 'Normal sezonlardan sonra',
			'settings.clickVideoTogglesPlayback' => 'Oynat/duraklat için videoya tıkla',
			'settings.clickVideoTogglesPlaybackDescription' => 'Kontrolleri göstermek yerine oynatmak/duraklatmak için videoya tıkla.',
			'settings.videoPlayerControls' => 'Video Oynatıcı Kontrolleri',
			'settings.keyboardShortcuts' => 'Klavye Kısayolları',
			'settings.keyboardShortcutsDescription' => 'Klavye kısayollarını özelleştirin',
			'settings.videoPlayerNavigation' => 'Video Oynatıcı Gezinmesi',
			'settings.videoPlayerNavigationDescription' => 'Video oynatıcı kontrollerinde gezinmek için yön tuşlarını kullanın',
			'settings.watchTogetherRelay' => 'Birlikte İzle Aktarıcısı (Relay)',
			'settings.watchTogetherRelayDescription' => 'Özel bir aktarıcı ayarlayın. Herkes aynı sunucuyu kullanmalıdır.',
			'settings.watchTogetherRelayHint' => 'https://ornek-aktarici.com',
			'settings.watchTogetherRelayInvalid' => 'Geçerli bir HTTP veya HTTPS aktarıcı adresi girin.',
			'settings.crashReporting' => 'Çökme Bildirimi',
			'settings.crashReportingDescription' => 'Uygulamanın geliştirilmesine yardımcı olmak için çökme raporları gönder',
			'settings.debugLogging' => 'Hata Ayıklama Günlüğü',
			'settings.debugLoggingDescription' => 'Sorun giderme için ayrıntılı günlük kaydını etkinleştir',
			'settings.viewLogs' => 'Günlükleri Görüntüle',
			'settings.viewLogsDescription' => 'Uygulama günlüklerini görüntüle',
			'settings.clearImageCache' => 'Görsel Önbelleğini Temizle',
			'settings.clearImageCacheDescription' => 'Önbelleğe alınan görselleri ve küçük resimleri temizler. Tekrar indirilene kadar görseller daha yavaş yüklenebilir.',
			'settings.clearImageCacheSuccess' => 'Görsel önbelleği başarıyla temizlendi',
			'settings.resetSettings' => 'Ayarları Sıfırla',
			'settings.resetSettingsDescription' => 'Varsayılan ayarları geri yükler. Bu işlem geri alınamaz.',
			'settings.resetSettingsSuccess' => 'Ayarlar başarıyla sıfırlandı',
			'settings.backup' => 'Yedekle',
			'settings.exportSettings' => 'Ayarları Dışa Aktar',
			'settings.exportSettingsDescription' => 'Tercihlerinizi bir dosyaya kaydedin',
			'settings.exportSettingsSuccess' => 'Ayarlar dışa aktarıldı',
			'settings.importSettings' => 'Ayarları İçe Aktar',
			'settings.importSettingsDescription' => 'Tercihleri bir dosyadan geri yükleyin',
			'settings.importSettingsConfirm' => 'Bu işlem mevcut ayarlarınızın üzerine yazacak. Devam edilsin mi?',
			'settings.importSettingsSuccess' => 'Ayarlar içe aktarıldı',
			'settings.importSettingsInvalidFile' => 'Bu dosya geçerli bir Plezy ayar dosyası değil',
			'settings.importSettingsNoUser' => 'Ayarları içe aktarmadan önce giriş yapın',
			'settings.shortcutsReset' => 'Kısayollar varsayılana sıfırlandı',
			'settings.about' => 'Hakkında',
			'settings.aboutDescription' => 'Uygulama bilgileri ve lisanslar',
			'settings.updates' => 'Güncellemeler',
			'settings.updateAvailable' => 'Güncelleme Mevcut',
			'settings.checkForUpdates' => 'Güncellemeleri Kontrol Et',
			'settings.autoCheckUpdatesOnStartup' => 'Açılışta güncellemeleri otomatik kontrol et',
			'settings.autoCheckUpdatesOnStartupDescription' => 'Açılışta bir güncelleme olduğunda bildir',
			'settings.validationErrorEnterNumber' => 'Lütfen geçerli bir sayı girin',
			'settings.validationErrorDuration' => ({required Object min, required Object max, required Object unit}) => 'Süre ${min} ile ${max} ${unit} arasında olmalıdır',
			'settings.shortcutAlreadyAssigned' => ({required Object action}) => 'Kısayol zaten ${action} eylemine atanmış',
			'settings.shortcutUpdated' => ({required Object action}) => '${action} için kısayol güncellendi',
			'settings.saveFailed' => 'Değişiklikler kaydedilemedi. Tekrar deneyin.',
			'settings.autoPlayAndSkip' => 'Otomatik Oynat ve Atla',
			'settings.autoPlayNextEpisode' => 'Sonraki Bölümü Otomatik Oynat',
			'settings.autoPlayNextEpisodeDescription' => 'Bir bölüm bittiğinde sonraki bölümü otomatik başlat',
			'settings.shuffleStartsFromBeginning' => 'Karışık Oynatma Baştan Başlar',
			'settings.shuffleStartsFromBeginningDescription' => 'Karışık oynatmada her bölümü devam ettirmek yerine baştan başlat',
			'settings.playNextCountdown' => 'Sonraki Bölüm Geri Sayımı',
			'settings.playNextCountdownImmediate' => 'Hemen oynat',
			'settings.skipIntroMode' => 'Jeneriği Atla',
			'settings.skipIntroModeOffDescription' => 'Jenerikleri atlama düğmesi olmadan normal şekilde oynat',
			'settings.skipIntroModeButtonDescription' => 'Jenerik başladığında atlama düğmesi göster',
			'settings.skipIntroModeAutoDescription' => 'Jenerikleri aşağıdaki gecikmeden sonra otomatik olarak atla',
			'settings.skipCreditsMode' => 'Emeği Geçenleri Atla',
			'settings.skipCreditsModeOffDescription' => 'Emeği geçenleri atlama düğmesi olmadan normal şekilde oynat',
			'settings.skipCreditsModeButtonDescription' => 'Emeği geçenler başladığında atlama düğmesi göster',
			'settings.skipCreditsModeAutoDescription' => 'Emeği geçenleri otomatik olarak atla ve sonraki bölümü oynat',
			'settings.skipMarkerModeOff' => 'Kapalı',
			'settings.skipMarkerModeButton' => 'Düğme Göster',
			'settings.skipMarkerModeAuto' => 'Otomatik',
			'settings.forceSkipMarkerFallback' => 'Yedek İşaretçileri Zorla',
			'settings.forceSkipMarkerFallbackDescription' => 'PlezyFin işaretçileri olsa bile kısım başlığı kalıplarını kullan',
			'settings.autoSkipDelay' => 'Otomatik Atlama Gecikmesi',
			'settings.autoSkipDelayDescription' => ({required Object seconds}) => 'Otomatik atlamadan önce ${seconds} saniye bekle',
			'settings.introPattern' => 'Jenerik İşaretçi Kalıbı',
			'settings.introPatternDescription' => 'Kısım başlıklarındaki jenerik işaretçilerini eşleştirmek için Regex kalıbı',
			'settings.creditsPattern' => 'Emeği Geçenler İşaretçi Kalıbı',
			'settings.creditsPatternDescription' => 'Kısım başlıklarındaki emeği geçenler işaretçilerini eşleştirmek için Regex kalıbı',
			'settings.invalidRegex' => 'Geçersiz düzenli ifade (Regex)',
			'settings.regex' => 'Düzenli ifade (Regex)',
			'settings.downloads' => 'İndirmeler',
			'settings.downloadLocationDescription' => 'İndirilen içeriğin nerede saklanacağını seçin',
			'settings.downloadLocationDefault' => 'Varsayılan (Uygulama Depolaması)',
			'settings.downloadLocationCustom' => 'Özel Konum',
			'settings.selectFolder' => 'Klasör Seç',
			'settings.resetToDefault' => 'Varsayılana Sıfırla',
			'settings.currentPath' => ({required Object path}) => 'Mevcut: ${path}',
			'settings.downloadLocationChanged' => 'İndirme konumu değiştirildi',
			'settings.downloadLocationReset' => 'İndirme konumu varsayılana sıfırlandı',
			'settings.downloadLocationInvalid' => 'Seçilen klasöre yazılamıyor',
			'settings.downloadLocationPickerUnavailable' => 'Klasör seçimi bu cihazda kullanılamıyor',
			'settings.downloadOnWifiOnly' => 'Yalnızca Wi-Fi üzerinden indir',
			'settings.downloadOnWifiOnlyDescription' => 'Hücresel verideyken indirmeleri engelle',
			'settings.autoRemoveWatchedDownloads' => 'İzlenen indirmeleri otomatik kaldır',
			'settings.autoRemoveWatchedDownloadsDescription' => 'İzlenen indirmeleri otomatik olarak sil',
			'settings.cellularDownloadBlocked' => 'Hücresel veride indirmeler engellendi. Wi-Fi kullanın veya ayarı değiştirin.',
			'settings.maxVolume' => 'Maksimum Ses',
			'settings.maxVolumeDescription' => 'Kısık sesli medyalar için %100\'ün üzerinde ses yükseltmeye izin ver',
			'settings.maxVolumePercent' => ({required Object percent}) => '%${percent}',
			'settings.discordRichPresence' => 'Discord Rich Presence',
			'settings.discordRichPresenceDescription' => 'Discord\'da ne izlediğinizi gösterin',
			'settings.services' => 'Servisler',
			'settings.servicesDescription' => 'Seerr ve diğer hizmetleri bağla',
			'settings.manageLibrariesDescription' => 'Kitaplıkları yeniden sıralayın ve gizleyin',
			'settings.companionRemoteServer' => 'Yardımcı Uzaktan Kumanda Sunucusu',
			'settings.companionRemoteServerDescription' => 'Ağınızdaki mobil cihazların bu uygulamayı kontrol etmesine izin verin',
			'settings.companionRemoteServerStartFailed' => 'Yardımcı sunucu başlatılamadı',
			'settings.companionRemoteServerStopFailed' => 'Yardımcı sunucu durdurulamadı',
			'settings.autoPip' => 'Otomatik Pencere İçinde Pencere (PiP)',
			'settings.autoPipDescription' => 'Oynatma sırasında uygulamadan çıktığınızda otomatik olarak pencere içinde pencere moduna geç',
			'settings.matchContentFrameRate' => 'İçerik Kare Hızını Eşitle',
			'settings.matchContentFrameRateDescription' => 'Ekran yenileme hızını video içeriğiyle eşitle',
			'settings.matchContentResolution' => 'İçerik çözünürlüğüne uyarla',
			'settings.matchContentResolutionDescription' => 'Ekranı videonun kendi çözünürlüğüne geçirir, böylece ölçeklendirmeyi televizyonunuz yapar. Oynatma sırasında menüler ve altyazılar da ölçeklendirilir',
			'settings.matchRefreshRate' => 'Yenileme Hızını Eşitle',
			'settings.matchRefreshRateDescription' => 'Tam ekranda ekran yenileme hızını eşitle',
			'settings.matchDynamicRange' => 'Dinamik Aralığı Eşitle',
			'settings.matchDynamicRangeDescription' => 'HDR içerik için HDR\'yi aç, ardından SDR\'ye geri dön',
			'settings.displaySwitchDelay' => 'Ekran Değiştirme Gecikmesi',
			'settings.tunneledPlayback' => 'Tünelli Oynatma',
			'settings.tunneledPlaybackDescription' => 'Video tünellemeyi kullan. HDR oynatmada siyah ekran görünüyorsa veya hareket takılıyorsa devre dışı bırakın.',
			'settings.audioPassthrough' => 'Ses Doğrudan Geçişi (Passthrough)',
			'settings.audioPassthroughDescription' => 'Dolby/DTS sesleri yeniden kodlamadan alıcınıza veya TV\'nize göndererek çevreleyen sesi korur. Ses gelmiyorsa kapatın.',
			'settings.audioPassthroughOverriddenByNormalization' => 'Ses normalleştirme açıkken kapalıdır',
			'settings.audioDownmix' => 'Stereo\'ya Dönüştür (Downmix)',
			'settings.audioDownmixDescription' => 'Çevreleyen sesi stereo hoparlörler veya kulaklıklar için iki kanala dönüştürür',
			'settings.downmixCenterBoost' => 'Merkez Kanal Yükseltme',
			'settings.downmixCenterBoostValue' => ({required Object db}) => '${db} dB',
			'settings.downmixCenterBoostLabel' => 'Yükseltme (dB)',
			'settings.downmixCenterBoostShort' => 'dB',
			'settings.audioDownmixNormalize' => 'Dönüştürmede Sesi Normalleştir',
			'settings.audioDownmixNormalizeDescription' => 'Ses patlamalarını önlemek için karışımı düşürün. Orijinal sesi korumak için kapatın (yüksek sesli sahnelerde bozulma yapabilir).',
			'settings.dvConversionMode' => 'Dolby Vision Dönüştürme',
			'settings.dvConversionModeDescription' => 'Dolby Vision Profile 7 dosyalarının nasıl işleneceğini seçin.',
			'settings.dvConversionAuto' => 'Otomatik',
			'settings.dvConversionNative' => 'Yerel / Devre Dışı',
			'settings.dvConversionDv81' => 'P7 → P8.1',
			'settings.dvConversionHevcStrip' => 'P7 → HEVC',
			'settings.dvConversionAutoDescription' => 'Cihaz yeteneği algılamasını ve normal geri çekilme davranışını kullan',
			'settings.dvConversionNativeDescription' => 'Yerel DV7\'yi zorla ve DV dönüştürme yeniden denemesini engelle',
			'settings.dvConversionDv81Description' => 'Dolby Vision profile 8.1\'e satır içi RPU dönüştürmeyi zorla',
			'settings.dvConversionHevcStripDescription' => 'Dolby Vision RPU/EL katmanlarını soy ve düz HEVC olarak sun',
			'settings.deinterlace' => 'Deinterlacing',
			'settings.deinterlaceDescription' => 'Geçmeli videolardaki taraklanma bozukluklarını giderir (yalnızca mpv oynatıcı)',
			'settings.requireProfileSelectionOnOpen' => 'Uygulama açılışında profil sor',
			'settings.requireProfileSelectionOnOpenDescription' => 'Uygulama her açıldığında profil seçimini göster',
			'settings.forceTvMode' => 'TV modunu zorla',
			'settings.forceTvModeDescription' => 'TV düzenini zorla. Otomatik algılamayan cihazlar içindir. Yeniden başlatma gerektirir.',
			'settings.startInFullscreen' => 'Tam ekranda başlat',
			'settings.startInFullscreenDescription' => 'Plezy\'yi açılışta tam ekran modunda aç',
			'settings.exitFullscreenOnPlayerClose' => 'Oynatıcı kapandığında tam ekrandan çık',
			'settings.exitFullscreenOnPlayerCloseDescription' => 'Video oynatıcıyı kapatırken otomatik olarak tam ekrandan çık',
			'settings.autoHidePerformanceOverlay' => 'Performans Katmanını Otomatik Gizle',
			'settings.autoHidePerformanceOverlayDescription' => 'Performans katmanını oynatma kontrolleriyle birlikte soluklaştır',
			'settings.showNavBarLabels' => 'Gezinme Çubuğu Etiketlerini Göster',
			'settings.showNavBarLabelsDescription' => 'Gezinme çubuğu simgelerinin altında metin etiketlerini göster',
			'settings.startupSection' => 'Başlangıç Bölümü',
			'settings.showExploreTab' => 'Keşfet sekmesini göster',
			'settings.showExploreTabDescription' => 'Keşfet sekmesini Seerr içerikleriyle göster',
			'settings.liveTvDefaultFavorites' => 'Canlı TV\'de Favorileri Varsayılan Yap',
			'settings.liveTvDefaultFavoritesDescription' => 'Canlı TV açıldığında yalnızca favori kanalları göster',
			'settings.general' => 'Genel',
			'settings.generalDescription' => 'Dil, başlangıç ve pencere davranışı',
			'settings.languageAndRegion' => 'Dil ve Bölge',
			'settings.startup' => 'Başlangıç',
			'settings.display' => 'Ekran',
			'settings.libraryAndCards' => 'Kitaplık ve Kartlar',
			'settings.homeScreen' => 'Ana Ekran',
			'settings.navigation' => 'Gezinme',
			'settings.window' => 'Pencere',
			'settings.liveTv' => 'Canlı TV',
			'settings.player' => 'Oynatıcı',
			'settings.videoAndDisplay' => 'Video ve Ekran',
			'settings.audio' => 'Ses',
			'settings.quality' => 'Kalite',
			'settings.subtitles' => 'Altyazılar',
			'settings.seekAndTiming' => 'Sarılma ve Zamanlama',
			'settings.behavior' => 'Davranış',
			'settings.gestures' => 'Hareketler',
			'settings.gestureBrightnessSwipe' => 'Parlaklık Kaydırması',
			'settings.gestureBrightnessSwipeDescription' => 'Parlaklığı ayarlamak için sol kenarda yukarı veya aşağı kaydırın',
			'settings.gestureVolumeSwipe' => 'Ses Kaydırması',
			'settings.gestureVolumeSwipeDescription' => 'Sesi ayarlamak için sağ kenarda yukarı veya aşağı kaydırın',
			'settings.gesturePinchToZoom' => 'Kıstırarak Yakınlaştır',
			'settings.gesturePinchToZoomDescription' => 'Yakınlaştırmak veya uzaklaştırmak için videoyu kıstırın',
			'settings.rememberBrightnessLevel' => 'Parlaklık Seviyesini Hatırla',
			'settings.rememberBrightnessLevelDescription' => 'Oynatmayı son kaydırmayla ayarlanan parlaklıkta başlat',
			'settings.controls' => 'Kontroller',
			'settings.rememberPlayerChanges' => 'Oynatıcı değişikliklerini hatırla',
			'settings.rememberPlayerChangesDescription' => 'Oynatma sırasında yapılan değişikliklerin kaydedilip yeniden uygulanacağı yer',
			'settings.scopePlaybackSpeed' => 'Oynatma hızı',
			'settings.scopeShaderPreset' => 'Gölgelendirici ön ayarı',
			'settings.scopeAspectRatio' => 'En-boy oranı',
			'settings.scopeSyncOffsets' => 'Ses ve altyazı senkronizasyonu',
			'settings.playerScopeOff' => 'Kaydetme',
			'settings.playerScopeGlobal' => 'Her yerde',
			'settings.playerScopeLibrary' => 'Kitaplık başına',
			'settings.playerScopeTitle' => 'Dizi veya film başına',
			'settings.exportDialogTitle' => 'Plezy ayarlarını dışa aktar',
			'search.tryDifferentTerm' => 'Farklı bir arama terimi deneyin',
			'search.searchYourMedia' => 'Medyanızda arayın',
			'hotkeys.setShortcutFor' => ({required Object actionName}) => '${actionName} için Kısayol Ayarla',
			'hotkeys.clearShortcut' => 'Kısayolu temizle',
			'hotkeys.noShortcutSet' => 'Kısayol ayarlanmadı',
			'hotkeys.currentShortcut' => 'Mevcut kısayol:',
			'hotkeys.pressToRecord' => 'Kısayol kaydetmek için seçin',
			'hotkeys.recordingShortcut' => 'Şimdi kısayol tuşuna basın',
			'hotkeys.actions.playPause' => 'Oynat/Duraklat',
			'hotkeys.actions.volumeUp' => 'Sesi Yükselt',
			'hotkeys.actions.volumeDown' => 'Sesi Kıs',
			'hotkeys.actions.seekForward' => ({required Object seconds}) => 'İleri Sar (${seconds}s)',
			'hotkeys.actions.seekBackward' => ({required Object seconds}) => 'Geri Sar (${seconds}s)',
			'hotkeys.actions.fullscreenToggle' => 'Tam Ekranı Aç/Kapat',
			'hotkeys.actions.muteToggle' => 'Sesi Aç/Kapat',
			'hotkeys.actions.subtitleToggle' => 'Altyazıyı Aç/Kapat',
			'hotkeys.actions.audioTrackNext' => 'Sonraki Ses Parçası',
			'hotkeys.actions.subtitleTrackNext' => 'Sonraki Altyazı Parçası',
			'hotkeys.actions.chapterNext' => 'Sonraki Kısım',
			'hotkeys.actions.chapterPrevious' => 'Önceki Kısım',
			'hotkeys.actions.episodeNext' => 'Sonraki Bölüm',
			'hotkeys.actions.episodePrevious' => 'Önceki Bölüm',
			'hotkeys.actions.speedIncrease' => 'Hızı Artır',
			'hotkeys.actions.speedDecrease' => 'Hızı Azalt',
			'hotkeys.actions.speedReset' => 'Hızı Sıfırla',
			'hotkeys.actions.zoomIn' => 'Yakınlaştır',
			'hotkeys.actions.zoomOut' => 'Uzaklaştır',
			'hotkeys.actions.zoomReset' => 'Yakınlaştırmayı Sıfırla',
			'hotkeys.actions.subSeekNext' => 'Sonraki Altyazıya Sar',
			'hotkeys.actions.subSeekPrev' => 'Önceki Altyazıya Sar',
			'hotkeys.actions.shaderToggle' => 'Gölgelendiricileri Aç/Kapat',
			'hotkeys.actions.skipMarker' => 'Jenerik/Emeği Geçenleri Atla',
			'hotkeys.actions.screenshot' => 'Ekran Görüntüsü Al',
			'fileInfo.title' => 'Dosya Bilgisi',
			'fileInfo.overview' => 'Genel Bakış',
			'fileInfo.video' => 'Video',
			'fileInfo.audio' => 'Ses',
			'fileInfo.subtitles' => 'Altyazılar',
			'fileInfo.images' => 'Gömülü Görseller',
			'fileInfo.dataStreams' => 'Veri Akışları',
			'fileInfo.lyrics' => 'Şarkı Sözleri',
			'fileInfo.file' => 'Dosya',
			'fileInfo.attachments' => 'Ekler',
			'fileInfo.delivery' => 'Teslimat',
			'fileInfo.versionCounter' => ({required Object index, required Object count}) => 'Sürüm ${index} / ${count}',
			'fileInfo.fileCounter' => ({required Object index, required Object count}) => 'Dosya ${index} / ${count}',
			'fileInfo.noStreams' => 'Sunucu bu dosya için hiçbir akış bildirmedi.',
			'fileInfo.copyPath' => 'Yolu Kopyala',
			'fileInfo.pathCopied' => 'Dosya yolu kopyalandı',
			'fileInfo.codec' => 'Kodek',
			'fileInfo.codecTag' => 'Codec Etiketi',
			'fileInfo.resolution' => 'Çözünürlük',
			'fileInfo.codedResolution' => 'Kodlanmış Çözünürlük',
			'fileInfo.bitrate' => 'Bit Hızı (Bitrate)',
			'fileInfo.frameRate' => 'Kare Hızı',
			'fileInfo.rotation' => 'Döndürme',
			'fileInfo.comment' => 'Yorum',
			'fileInfo.audioDescription' => 'Sesli Betimleme',
			'fileInfo.headerCompression' => 'Başlık Sıkıştırması',
			'fileInfo.sidecarFile' => 'Yan Dosya',
			'fileInfo.transportTimestamp' => 'İletim Zaman Damgası',
			'fileInfo.displayOffset' => 'Görüntü Ofseti',
			'fileInfo.previewFailureCode' => 'Önizleme Hata Kodu',
			'fileInfo.previewRetries' => 'Önizleme Denemeleri',
			'fileInfo.aspectRatio' => 'En Boy Oranı',
			'fileInfo.pixelAspectRatio' => 'Piksel En Boy Oranı',
			'fileInfo.profile' => 'Profil',
			'fileInfo.level' => 'Seviye',
			'fileInfo.bitDepth' => 'Bit Derinliği',
			'fileInfo.pixelFormat' => 'Piksel Biçimi',
			'fileInfo.colorSpace' => 'Renk Alanı',
			'fileInfo.colorRange' => 'Renk Aralığı',
			'fileInfo.colorPrimaries' => 'Ana Renkler',
			'fileInfo.colorTransfer' => 'Renk Aktarımı',
			'fileInfo.chromaSubsampling' => 'Renk Alt Örneklemesi',
			'fileInfo.chromaLocation' => 'Chroma Konumu',
			'fileInfo.scanType' => 'Tarama Türü',
			'fileInfo.interlaced' => 'Geçmeli',
			'fileInfo.anamorphic' => 'Anamorfik',
			'fileInfo.referenceFrames' => 'Referans Kareler',
			'fileInfo.dynamicRange' => 'Dinamik Aralık',
			'fileInfo.dolbyVision' => 'Dolby Vision',
			'fileInfo.dolbyVisionLevel' => 'Dolby Vision Seviyesi',
			'fileInfo.dolbyVisionVersion' => 'Dolby Vision Sürümü',
			'fileInfo.dolbyVisionLayers' => 'Dolby Vision Katmanları',
			'fileInfo.baseLayerCompatibility' => 'Temel Katman Uyumluluğu',
			'fileInfo.avcBitstream' => 'AVC Bit Akışı',
			'fileInfo.nalLengthSize' => 'NAL Uzunluk Boyutu',
			'fileInfo.scalingMatrix' => 'Özel Ölçekleme Matrisi',
			'fileInfo.streamIdentifier' => 'Akış Tanımlayıcısı',
			'fileInfo.streamIndex' => 'Akış Dizini',
			'fileInfo.streamId' => 'Akış Kimliği',
			'fileInfo.language' => 'Dil',
			'fileInfo.languageCode' => 'Dil Kodu',
			'fileInfo.streamTitle' => 'Parça Başlığı',
			'fileInfo.channels' => 'Kanallar',
			'fileInfo.sampleRate' => 'Örnekleme Hızı',
			'fileInfo.spatialAudio' => 'Uzamsal Ses',
			'fileInfo.textBased' => 'Metin Tabanlı',
			'fileInfo.subtitleFormat' => 'Yan Dosya Biçimi',
			'fileInfo.provider' => 'Sağlayıcı',
			'fileInfo.matchScore' => 'Eşleşme Puanı',
			_ => null,
		} ?? switch (path) {
			'fileInfo.externalDelivery' => 'Ayrı Olarak Sunulabilir',
			'fileInfo.sidecarPath' => 'Yan Dosya Yolu',
			'fileInfo.sourceStream' => 'Kopyalandığı Yer',
			'fileInfo.temporary' => 'Geçici',
			'fileInfo.timeBase' => 'Zaman Tabanı',
			'fileInfo.overallBitrate' => 'Genel Bit Hızı',
			'fileInfo.path' => 'Yol',
			'fileInfo.fileName' => 'Dosya Adı',
			'fileInfo.size' => 'Boyut',
			'fileInfo.totalSize' => 'Toplam Boyut',
			'fileInfo.container' => 'Kapsayıcı',
			'fileInfo.duration' => 'Süre',
			'fileInfo.previewThumbnails' => 'Önizleme Küçük Resimleri',
			'fileInfo.previewIndex' => 'Önizleme Dizini',
			'fileInfo.packetLength' => 'Paket Uzunluğu',
			'fileInfo.filePresent' => 'Dosya Mevcut',
			'fileInfo.fileReadable' => 'Sunucu Tarafından Okunabilir',
			'fileInfo.streamPath' => 'Akış Yolu',
			'fileInfo.optimizedForStreaming' => 'Akış İçin Optimize Edilmiş',
			'fileInfo.has64bitOffsets' => '64-bit Ofsetler',
			'fileInfo.protocol' => 'Protokol',
			'fileInfo.mediaType' => 'Medya Türü',
			'fileInfo.sourceKind' => 'Kaynak Türü',
			'fileInfo.optimizedVersion' => 'Optimize Edilmiş Sürüm',
			'fileInfo.optimizationTarget' => 'Optimizasyon Hedefi',
			'fileInfo.deletedAt' => 'Silindi',
			'fileInfo.remoteSource' => 'Uzak Kaynak',
			'fileInfo.infiniteStream' => 'Sonsuz Akış',
			'fileInfo.directPlay' => 'Doğrudan Oynatma',
			'fileInfo.directStream' => 'Doğrudan Akış',
			'fileInfo.transcoding' => 'Kod Dönüştürme',
			'fileInfo.etag' => 'ETag',
			'fileInfo.versionId' => 'Sürüm Kimliği',
			'fileInfo.fileId' => 'Dosya Kimliği',
			'fileInfo.defaultAudioTrack' => 'Varsayılan Ses Parçası',
			'fileInfo.defaultSubtitleTrack' => 'Varsayılan Altyazı Parçası',
			'fileInfo.subtitlesOff' => 'Kapalı',
			'fileInfo.flagDefault' => 'Varsayılan',
			'fileInfo.flagForced' => 'Zorunlu',
			'fileInfo.flagSelected' => 'Seçili',
			'fileInfo.flagExternal' => 'Harici',
			'fileInfo.flagHearingImpaired' => 'İşitme Engelliler İçin',
			'fileInfo.flagDub' => 'Dublaj',
			'fileInfo.flagOriginal' => 'Orijinal',
			'fileInfo.channelsMono' => 'Mono',
			'fileInfo.dolbyVisionProfile' => ({required Object profile}) => 'Profil ${profile}',
			'mediaMenu.markAsWatched' => 'İzlendi Olarak İşaretle',
			'mediaMenu.markAsUnwatched' => 'İzlenmedi Olarak İşaretle',
			'mediaMenu.removeFromContinueWatching' => 'İzlemeye Devam Et\'ten Kaldır',
			'mediaMenu.viewDetails' => 'Detayları görüntüle',
			'mediaMenu.goToSeries' => 'Diziye git',
			'mediaMenu.shufflePlay' => 'Karışık Oynat',
			'mediaMenu.shuffleNotAvailableOffline' => 'Karışık oynatma çevrimdışıyken kullanılamaz',
			'mediaMenu.fileInfo' => 'Dosya Bilgisi',
			'mediaMenu.deleteEpisodeFromServer' => 'Bölümü sunucudan sil',
			'mediaMenu.deleteSeasonFromServer' => 'Sezonu sunucudan sil',
			'mediaMenu.deleteShowFromServer' => 'Diziyi sunucudan sil',
			'mediaMenu.deleteMovieFromServer' => 'Filmi sunucudan sil',
			'mediaMenu.deleteEpisodeTitle' => 'Bu bölüm silinsin mi?',
			'mediaMenu.deleteSeasonTitle' => 'Bu sezon silinsin mi?',
			'mediaMenu.deleteShowTitle' => 'Bu dizi silinsin mi?',
			'mediaMenu.deleteMovieTitle' => 'Bu film silinsin mi?',
			'mediaMenu.deleteEpisodeConfirm' => 'Bölümü Sil',
			'mediaMenu.deleteSeasonConfirm' => 'Sezonu Sil',
			'mediaMenu.deleteShowConfirm' => 'Diziyi Sil',
			'mediaMenu.deleteMovieConfirm' => 'Filmi Sil',
			'mediaMenu.deleteAnyway' => 'Yine de Sil',
			'mediaMenu.confirmDeleteTarget' => ({required Object title}) => '${title} sunucunuzdan kalıcı olarak silinsin mi?',
			'mediaMenu.deleteMultipleWarning' => 'Bu işlem tüm bölümleri ve dosyalarını içerir.',
			'mediaMenu.deleteEpisodeCountWarning' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Bu, içindeki ${n} bölümü ve dosyasını siler.', other: 'Bu, içindeki ${n} bölümü ve dosyalarını siler.', ), 
			'mediaMenu.deleteMultiPartWarning' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Bu öge ${n} dosya olarak saklanıyor ve silinecek.', other: 'Bu öge ${n} dosyaya bölünmüş olarak saklanıyor ve hepsi silinecek.', ), 
			'mediaMenu.deleteSharedFileHeading' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} başka bölüm aynı dosyada saklanıyor ve o da silinecek:', other: '${n} başka bölüm aynı dosyada saklanıyor ve onlar da silinecek:', ), 
			'mediaMenu.deleteScopeUnverifiedProbeFailed' => 'Plezy bunun hangi dosyaları sileceğini kontrol edemedi, bu yüzden yukarıda adı geçen ögeden daha fazlasını silebilir. İptal edip tekrar deneyin veya yine de silin.',
			'mediaMenu.deleteScopeUnverifiedNoFileInfo' => 'Sunucunuz bu öge için dosya ayrıntıları sağlamadı, bu yüzden Plezy bunun hangi dosyaları sileceğini kontrol edemiyor. Yukarıda adı geçen ögeden daha fazlasını silebilir.',
			'mediaMenu.mediaDeletedSuccessfully' => 'Medya ögesi başarıyla silindi',
			'mediaMenu.mediaFailedToDelete' => 'Medya ögesi silinemedi',
			'mediaMenu.rate' => 'Oyla',
			'mediaMenu.playFromBeginning' => 'Baştan Oynat',
			'mediaMenu.playVersion' => 'Sürümü Oynat...',
			'rateSheet.title' => 'Oyla',
			'rateSheet.server' => 'Sunucu',
			'rateSheet.favorite' => 'Favori',
			'rateSheet.favorited' => 'Favorilere Eklendi',
			'rateSheet.saved' => 'Kaydedildi',
			'rateSheet.noConnectedServices' => 'Orada oylamak için Ayarlar\'dan bir servis bağlayın.',
			'accessibility.mediaCardMovie' => ({required Object title}) => '${title}, film',
			'accessibility.mediaCardShow' => ({required Object title}) => '${title}, TV dizisi',
			'accessibility.mediaCardEpisode' => ({required Object title, required Object episodeInfo}) => '${title}, ${episodeInfo}',
			'accessibility.mediaCardSeason' => ({required Object title, required Object seasonInfo}) => '${title}, ${seasonInfo}',
			'accessibility.mediaCardWatched' => 'izlendi',
			'accessibility.mediaCardPartiallyWatched' => ({required Object percent}) => '%${percent} izlendi',
			'accessibility.mediaCardUnwatched' => 'izlenmedi',
			'accessibility.tapToPlay' => 'Oynatmak için dokunun',
			'accessibility.decrease' => 'Azalt',
			'accessibility.increase' => 'Artır',
			'accessibility.decreaseValue' => ({required Object label}) => '${label} değerini azalt',
			'accessibility.increaseValue' => ({required Object label}) => '${label} değerini artır',
			'accessibility.hue' => 'Renk Tonu',
			'accessibility.saturation' => 'Doygunluk',
			'accessibility.brightness' => 'Parlaklık',
			'accessibility.hexColor' => 'Hex rengi',
			'accessibility.expandText' => 'Metni genişlet',
			'accessibility.collapseText' => 'Metni daralt',
			'accessibility.alphabetNavigation' => 'Alfabe gezinmesi',
			'accessibility.rowColumnPosition' => ({required Object row, required Object rowCount, required Object column, required Object columnCount}) => 'Satır ${row} / ${rowCount}, sütun ${column} / ${columnCount}',
			'accessibility.rowPosition' => ({required Object row, required Object rowCount}) => 'Satır ${row} / ${rowCount}',
			'accessibility.autoScrollPlay' => 'Otomatik kaydırmayı başlat',
			'accessibility.autoScrollPause' => 'Otomatik kaydırmayı duraklat',
			'accessibility.hueShort' => 'H',
			'accessibility.saturationShort' => 'S',
			'accessibility.valueShort' => 'V',
			'tooltips.shufflePlay' => 'Karışık oynat',
			'tooltips.playTrailer' => 'Fragmanı oynat',
			'tooltips.markAsWatched' => 'İzlendi olarak işaretle',
			'tooltips.markAsUnwatched' => 'İzlenmedi olarak işaretle',
			'audioTracks.track' => ({required Object n}) => 'Ses Parçası ${n}',
			'videoControls.audioLabel' => 'Ses',
			'videoControls.subtitlesLabel' => 'Altyazı',
			'videoControls.addTime' => ({required Object amount, required Object unit}) => '+${amount}${unit}',
			'videoControls.letterbox' => 'Geniş Ekran (Letterbox)',
			'videoControls.fillScreen' => 'Ekrana Doldur',
			'videoControls.stretch' => 'Uzat',
			'videoControls.lockRotation' => 'Döndürmeyi kilitle',
			'videoControls.unlockRotation' => 'Döndürme kilidini aç',
			'videoControls.timerActive' => 'Zamanlayıcı Aktif',
			'videoControls.playbackWillPauseIn' => ({required Object duration}) => 'Oynatma ${duration} sonra duraklatılacak',
			'videoControls.sleepTimerEndOfVideo' => 'Mevcut videonun sonu',
			'videoControls.sleepTimerStopAtHeader' => 'Durma zamanı',
			'videoControls.sleepTimerDurationHeader' => 'Zamanlayıcı',
			'videoControls.playbackWillPauseAtEnd' => 'Oynatma bu videonun sonunda duraklatılacak',
			'videoControls.stillWatching' => 'Hâlâ izliyor musunuz?',
			'videoControls.pausingIn' => ({required Object seconds}) => '${seconds}sn içinde duraklatılıyor',
			'videoControls.continueWatching' => 'Devam Et',
			'videoControls.autoPlayNext' => 'Sonrakini Otomatik Oynat',
			'videoControls.playNext' => 'Sonrakini Oynat',
			'videoControls.playButton' => 'Oynat',
			'videoControls.pauseButton' => 'Duraklat',
			'videoControls.playbackPaused' => 'Duraklatıldı',
			'videoControls.playbackResumed' => 'Oynatılıyor',
			'videoControls.loadingVideo' => 'Video yükleniyor',
			'videoControls.showPlaybackControls' => 'Oynatma kontrollerini göster',
			'videoControls.hidePlaybackControls' => 'Oynatma kontrollerini gizle',
			'videoControls.seekBackwardButton' => ({required Object seconds}) => '${seconds} saniye geri sar',
			'videoControls.seekForwardButton' => ({required Object seconds}) => '${seconds} saniye ileri sar',
			'videoControls.previousButton' => 'Önceki bölüm',
			'videoControls.nextButton' => 'Sonraki bölüm',
			'videoControls.previousChapterButton' => 'Önceki kısım',
			'videoControls.nextChapterButton' => 'Sonraki kısım',
			'videoControls.muteButton' => 'Sesi Kıs',
			'videoControls.unmuteButton' => 'Sesi Aç',
			'videoControls.settingsButton' => 'Oynatma Ayarları',
			'videoControls.tracksButton' => 'Ses ve Altyazı',
			'videoControls.chaptersButton' => 'Kısımlar',
			'videoControls.versionQualityButton' => 'Sürüm ve Kalite',
			'videoControls.versionColumnHeader' => 'Sürüm',
			'videoControls.qualityColumnHeader' => 'Kalite',
			'videoControls.qualityOriginal' => 'Orijinal',
			'videoControls.qualityPresetLabel' => ({required Object resolution, required Object bitrate}) => '${resolution}p ${bitrate} Mbps',
			'videoControls.transcodeUnavailableFallback' => 'Kod dönüştürme kullanılamıyor — orijinal kalitede oynatılıyor',
			'videoControls.playingOriginalAboveSource' => 'Bu dosya zaten bu kalitede veya daha düşük — orijinal oynatılıyor',
			'videoControls.serverConverted' => 'Sunucu tarafından dönüştürüldü',
			'videoControls.conversionReasonBitrateLimit' => 'ev dışı sınırı',
			'videoControls.conversionReasonSound' => 'ses dönüştürüldü',
			'videoControls.conversionReasonPicture' => 'görüntü biçimi desteklenmiyor',
			'videoControls.conversionReasonSubtitles' => 'altyazılar görüntüye gömüldü',
			'videoControls.conversionReasonDiscImage' => 'disk görüntüsü',
			'videoControls.subtitleUnavailableFallback' => 'Seçilen altyazı yüklenemedi — altyazısız devam ediliyor',
			'videoControls.pipButton' => 'Pencere İçinde Pencere modu',
			'videoControls.aspectRatioButton' => 'En boy oranı',
			'videoControls.ambientLighting' => 'Ortam aydınlatması',
			'videoControls.fullscreenButton' => 'Tam ekrana geç',
			'videoControls.exitFullscreenButton' => 'Tam ekrandan çık',
			'videoControls.alwaysOnTopButton' => 'Her zaman üstte',
			'videoControls.rotationLockButton' => 'Döndürme kilidi',
			'videoControls.lockScreen' => 'Ekranı kilitle',
			'videoControls.screenLockButton' => 'Ekran kilidi',
			'videoControls.longPressToUnlock' => 'Kilidi açmak için uzun basın',
			'videoControls.timelineSlider' => 'Video zaman çubuğu',
			'videoControls.volumeSlider' => 'Ses seviyesi',
			'videoControls.endsAt' => ({required Object time}) => 'Bitiş saati: ${time}',
			'videoControls.pipActive' => 'Pencere İçinde Pencere modunda oynatılıyor',
			'videoControls.pipFailed' => 'Pencere içinde pencere modu başlatılamadı',
			'videoControls.screenshotSaved' => 'Ekran görüntüsü kaydedildi',
			'videoControls.zoomPercent' => ({required Object percent}) => 'Yakınlaştırma %${percent}',
			'videoControls.volumePercent' => ({required Object percent}) => 'Ses %${percent}',
			'videoControls.pipErrors.androidVersion' => 'Android 8.0 veya daha yenisini gerektirir',
			'videoControls.pipErrors.iosVersion' => 'iOS 15.0 veya daha yenisini gerektirir',
			'videoControls.pipErrors.permissionDisabled' => 'Pencere içinde pencere devre dışı. Sistem ayarlarından etkinleştirin.',
			'videoControls.pipErrors.notSupported' => 'Cihaz pencere içinde pencere modunu desteklemiyor',
			'videoControls.pipErrors.voSwitchFailed' => 'Pencere içinde pencere için video çıkışı değiştirilemedi',
			'videoControls.pipErrors.failed' => 'Pencere içinde pencere başlatılamadı',
			'videoControls.pipErrors.prepareFailed' => 'Pencere içinde pencere hazırlanamadı',
			'videoControls.pipErrors.unknown' => ({required Object error}) => 'Bir hata oluştu: ${error}',
			'videoControls.chapters' => 'Kısımlar',
			'videoControls.noChaptersAvailable' => 'Kısım bulunmuyor',
			'videoControls.queue' => 'Kuyruk',
			'videoControls.noQueueItems' => 'Kuyrukta öge yok',
			'videoControls.noAudioDevicesAvailable' => 'Kullanılabilir ses cihazı yok',
			'videoControls.searchSubtitles' => 'Altyazı Ara',
			'videoControls.language' => 'Dil',
			'videoControls.noSubtitlesFound' => 'Altyazı bulunamadı',
			'videoControls.subtitleDownloaded' => 'Altyazı indirildi',
			'videoControls.subtitleDownloadedNotApplied' => 'Altyazı indirildi ancak seçilemedi',
			'videoControls.subtitleDownloadFailed' => 'Altyazı indirilemedi',
			'videoControls.searchLanguages' => 'Dillerde ara...',
			'videoControls.skipIntro' => 'İntroyu atla',
			'videoControls.skipCredits' => 'Jeneriği atla',
			'videoControls.nextEpisode' => 'Sonraki bölüm',
			'videoControls.subtitleTrack' => ({required Object n}) => 'Parça ${n}',
			'videoControls.subtitleFile' => ({required Object name}) => 'Altyazı ${name}',
			'videoControls.forcedTrack' => ({required Object label}) => '${label} (Zorunlu)',
			'videoControls.osdSubtitlesOff' => 'Altyazı: Kapalı',
			'videoControls.osdSubtitles' => ({required Object track}) => 'Altyazı: ${track}',
			'videoControls.osdAudio' => ({required Object track}) => 'Ses: ${track}',
			'messages.markedAsWatched' => 'İzlendi olarak işaretlendi',
			'messages.markedAsUnwatched' => 'İzlenmedi olarak işaretlendi',
			'messages.markedAsWatchedOffline' => 'İzlendi olarak işaretlendi (çevrimiçi olunca senkronize edilecek)',
			'messages.markedAsUnwatchedOffline' => 'İzlenmedi olarak işaretlendi (çevrimiçi olunca senkronize edilecek)',
			'messages.autoRemovedWatchedDownload' => ({required Object title}) => 'Otomatik kaldırıldı: ${title}',
			'messages.autoRemovedWatchedDownloads' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'İzlenen ${n} indirme otomatik kaldırıldı', other: 'İzlenen ${n} indirme otomatik kaldırıldı', ), 
			'messages.removedFromContinueWatching' => 'İzlemeye Devam Et\'ten kaldırıldı',
			'messages.errorLoading' => ({required Object error}) => 'Hata: ${error}',
			'messages.searchPartialResults' => 'Bazı medya sunucularında arama yapılamadı. Kullanılabilir sonuçlar gösteriliyor.',
			'messages.streamInterrupted' => 'Akış kesintiye uğradı. Tekrar denemek için oynatın veya sarın.',
			'messages.liveStreamInterrupted' => 'Canlı akış kesintiye uğradı. Tekrar denemek için oynatın.',
			'messages.fileInfoNotAvailable' => 'Dosya bilgisi mevcut değil',
			'messages.playbackAuthenticationRequired' => 'Bu ögeyi oynatmak için medya sunucusuna tekrar giriş yapın.',
			'messages.playbackServerUnavailable' => 'Medya sunucusu kullanılabilir değil. Daha sonra tekrar deneyin.',
			'messages.playbackDataInvalid' => 'Sunucu geçersiz oynatma bilgisi döndürdü.',
			'messages.playbackCancelled' => 'Oynatma iptal edildi.',
			'messages.playbackFailed' => 'Oynatma başlatılamadı.',
			'messages.playbackFailedDetail' => ({required Object error}) => 'Oynatma başlatılamadı: ${error}',
			'messages.audioOutputFailed' => 'Ses çıkışı yanıt vermeyi durdurdu. TV\'nin veya alıcının ses bağlantısını kontrol edin; diğer uygulamalarda da ses yoksa cihazı yeniden başlatın.',
			'messages.mediaUnavailable' => 'Bu içerik artık mevcut değil.',
			'messages.errorLoadingFileInfo' => ({required Object error}) => 'Dosya bilgisi yüklenirken hata: ${error}',
			'messages.errorLoadingSeries' => 'Dizi yüklenirken hata',
			'messages.musicNotSupported' => 'Müzik oynatma henüz desteklenmiyor',
			'messages.noDescriptionAvailable' => 'Açıklama mevcut değil',
			'messages.noProfilesAvailable' => 'Profil bulunmuyor',
			'messages.contactAdminForProfiles' => 'Profil eklemek için sunucu yöneticinizle iletişime geçin',
			'messages.logsCleared' => 'Günlükler temizlendi',
			'messages.logsCopied' => 'Günlükler panoya kopyalandı',
			'messages.noLogsAvailable' => 'Günlük yok',
			'messages.metadataRefreshing' => ({required Object title}) => '"${title}" için meta veriler yenileniyor...',
			'messages.metadataRefreshStarted' => ({required Object title}) => '"${title}" için meta veri yenilemesi başladı',
			'messages.metadataRefreshFailed' => ({required Object error}) => 'Meta veriler yenilenemedi: ${error}',
			'messages.logoutConfirm' => 'Çıkış yapmak istediğinizden emin misiniz?',
			'messages.noSeasonsFound' => 'Sezon bulunamadı',
			'messages.seasonsLoadFailed' => 'Sezonlar yüklenemedi',
			'messages.noEpisodesFound' => 'İlk sezonda bölüm bulunamadı',
			'messages.noEpisodesFoundGeneral' => 'Bölüm bulunamadı',
			'messages.episodesLoadFailed' => 'Bölümler yüklenemedi',
			'messages.noResultsFound' => 'Sonuç bulunamadı',
			'messages.sleepTimerSet' => ({required Object label}) => 'Uyku zamanlayıcısı ${label} için ayarlandı',
			'messages.noItemsAvailable' => 'Öge bulunmuyor',
			'messages.failedToCreatePlayQueueNoItems' => 'Oynatma kuyruğu oluşturulamadı — öge yok',
			'messages.failedPlayback' => ({required Object action, required Object error}) => '${action} başarısız oldu: ${error}',
			'messages.switchingToCompatiblePlayer' => 'Uyumlu oynatıcıya geçiliyor...',
			'messages.serverLimitTitle' => 'Oynatma başarısız oldu',
			'messages.serverLimitBody' => 'Sunucu hatası (HTTP 500). Muhtemelen bir bant genişliği/kod dönüştürme sınırı bu oturumu reddetti. Sunucu sahibinden bunu ayarlamasını isteyin.',
			'messages.mediaUnreadableTitle' => 'Dosya kullanılamıyor',
			'messages.mediaUnreadableBody' => 'Sunucu bu ögeyi buldu ancak dosyasını okuyamadı (HTTP 404). Dosya büyük olasılıkla taşındı, silindi veya depolama alanı çevrimdışı. Sunucu sahibinden dosyayı kontrol edip kitaplığı yeniden taramasını isteyin.',
			'messages.serverBusyTitle' => 'Akış kullanılamıyor',
			'messages.serverBusyBody' => 'Sunucu bu dosyayı yayınlamayı sürekli reddetti (HTTP 503). Sunucu yeniden başlatılıyor veya meşgul olabilir ya da dosyanın bulunduğu depolama birimi çevrim dışı olabilir. Kısa süre sonra tekrar deneyin — sorun devam ederse sunucu sahibinden sunucuyu ve dosyanın bulunduğu depolama birimini kontrol etmesini isteyin.',
			'messages.logsUploaded' => 'Günlükler yüklendi',
			'messages.logsUploadFailed' => 'Günlükler yüklenemedi',
			'messages.logId' => 'Günlük Kimliği (ID)',
			'messages.burnedSubtitlesUseMenu' => 'Altyazılar bu akışın görüntüsüne gömülü. Bunları altyazı menüsünden değiştirin.',
			'messages.noVideoUrl' => 'Kullanılabilir video URL\'si yok',
			'messages.playbackNoMediaSources' => 'Sunucu oynatılabilir medya kaynağı döndürmedi',
			'messages.playbackDataNotPrepared' => 'Oynatma, veriler hazır olmadan başlatıldı',
			'messages.trackSelectionNotRemembered' => 'Bu parça seçimi yalnızca mevcut oynatma için geçerlidir.',
			'messages.serverUnavailableForProfile' => 'Etkin profil için kullanılabilir sunucu yok',
			'subtitlingStyling.text' => 'Metin',
			'subtitlingStyling.border' => 'Kenarlık',
			'subtitlingStyling.background' => 'Arka Plan',
			'subtitlingStyling.fontSize' => 'Yazı Boyutu',
			'subtitlingStyling.textColor' => 'Metin Rengi',
			'subtitlingStyling.borderSize' => 'Kenarlık Boyutu',
			'subtitlingStyling.borderColor' => 'Kenarlık Rengi',
			'subtitlingStyling.backgroundOpacity' => 'Arka Plan Saydamlığı',
			'subtitlingStyling.backgroundColor' => 'Arka Plan Rengi',
			'subtitlingStyling.position' => 'Konum',
			'subtitlingStyling.assOverride' => 'ASS Geçersiz Kılma',
			'subtitlingStyling.overrideScale' => 'Ölçekle',
			'subtitlingStyling.overrideForce' => 'Zorla',
			'subtitlingStyling.overrideStrip' => 'Biçimlendirmeyi kaldır',
			'subtitlingStyling.positionTop' => 'Üst',
			'subtitlingStyling.positionBottom' => 'Alt',
			'subtitlingStyling.useMargins' => 'Kenar boşluklarını kullan',
			'subtitlingStyling.useMarginsDescription' => 'Metin altyazılarına videonun dışındaki alanda izin ver. Biçimlendirilmiş altyazılar orijinal konumlarını koruyabilir.',
			'subtitlingStyling.anchorToScreen' => 'Ekrana sabitle',
			'subtitlingStyling.anchorToScreenDescription' => 'Metin altyazılarını geniş ekran videonun altındaki siyah çubuklarda göster',
			'subtitlingStyling.bold' => 'Kalın',
			'subtitlingStyling.italic' => 'İtalik',
			'subtitlingStyling.renderResolution' => 'İşleme Çözünürlüğü',
			'subtitlingStyling.renderResolutionScreen' => 'Ekran çözünürlüğü',
			'subtitlingStyling.renderResolutionVideo' => 'Video çözünürlüğü',
			'mpvConfig.title' => 'mpv.conf',
			'mpvConfig.description' => 'Gelişmiş video oynatıcı ayarları',
			'mpvConfig.presets' => 'Önayarlar',
			'mpvConfig.noPresets' => 'Kayıtlı önayar yok',
			'mpvConfig.saveAsPreset' => 'Önayar Olarak Kaydet...',
			'mpvConfig.presetName' => 'Önayar Adı',
			'mpvConfig.presetNameHint' => 'Bu önayar için bir isim girin',
			'mpvConfig.loadPreset' => 'Yükle',
			'mpvConfig.deletePreset' => 'Sil',
			'mpvConfig.presetSaved' => 'Önayar kaydedildi',
			'mpvConfig.presetLoaded' => 'Önayar yüklendi',
			'mpvConfig.presetDeleted' => 'Önayar silindi',
			'mpvConfig.confirmDeletePreset' => 'Bu önayarı silmek istediğinizden emin misiniz?',
			'mpvConfig.configPlaceholder' => 'gpu-api=vulkan\nhwdec=auto\n# yorum',
			'mpvConfig.lineHint' => 'option=value',
			'mpvConfig.addLine' => 'Satır Ekle',
			'mpvConfig.removeLine' => 'Satırı Kaldır',
			'mpvConfig.embeddedVoHint' => 'vo, gpu-context ve gpu-api Linux\'ta yok sayılır: gömülü video her zaman video düzleminde vo=libmpv üzerinden işlenir ve gpu-next (ArtCNN gibi compute shader\'ların ihtiyaç duyduğu) gömülü olarak çalışamaz.',
			'dialog.confirmAction' => 'Eylemi Onayla',
			'profiles.addPlezyProfile' => 'Plezy profili ekle',
			'profiles.switchingProfile' => 'Profil değiştiriliyor…',
			'profiles.deleteThisProfileTitle' => 'Bu profil silinsin mi?',
			'profiles.deleteThisProfileMessage' => ({required Object displayName}) => '${displayName} kişisi kaldırılacak. Bağlantılar etkilenmez.',
			'profiles.active' => 'Aktif',
			'profiles.manage' => 'Yönet',
			'profiles.delete' => 'Sil',
			'profiles.sectionTitle' => 'Profiller',
			'profiles.summarySingle' => 'Yönetilen kullanıcıları ve yerel kimlikleri karıştırmak için profiller ekleyin',
			'profiles.summaryMultipleWithActive' => ({required Object count, required Object activeName}) => '${count} profil · aktif: ${activeName}',
			'profiles.summaryMultiple' => ({required Object count}) => '${count} profil',
			'profiles.removeConnectionTitle' => 'Bağlantı kaldırılsın mı?',
			'profiles.removeConnectionMessage' => ({required Object displayName, required Object connectionLabel}) => '${displayName} kullanıcısının ${connectionLabel} erişimi kaldırılacak. Diğer profiller bunu tutar.',
			'profiles.deleteProfileTitle' => 'Profil silinsin mi?',
			'profiles.deleteProfileMessage' => ({required Object displayName}) => '${displayName} ve bağlantıları kaldırılacak. Sunucular kullanılabilir kalır.',
			'profiles.profileNameLabel' => 'Profil adı',
			'profiles.pinProtectionLabel' => 'PIN koruması',
			'profiles.setPin' => 'PIN Ayarla',
			'profiles.setPinTitle' => 'PIN Ayarla',
			'profiles.confirmPinTitle' => 'PIN\'i Onayla',
			'profiles.pinSet' => 'PIN ayarlandı',
			'profiles.changePin' => 'Değiştir',
			'profiles.removePin' => 'Kaldır',
			'profiles.connectionsLabel' => 'Bağlantılar',
			'profiles.add' => 'Ekle',
			'profiles.deleteProfileButton' => 'Profili sil',
			'profiles.noConnectionsHint' => 'Bağlantı yok — bu profili kullanmak için bir tane ekleyin.',
			'profiles.noConnections' => 'Bağlantı yok',
			'profiles.connectionDefault' => 'Varsayılan',
			'profiles.makeDefault' => 'Varsayılan yap',
			'profiles.removeConnection' => 'Kaldır',
			'profiles.profileRenamed' => 'Profil yeniden adlandırıldı.',
			'profiles.borrowAddTo' => ({required Object displayName}) => '${displayName} profiline ekle',
			'profiles.borrowExplain' => 'Başka bir profilin bağlantısını ödünç alın. PIN korumalı profiller bir PIN gerektirir.',
			'profiles.borrowEmpty' => 'Henüz ödünç alınacak bir şey yok.',
			'profiles.borrowEmptySubtitle' => 'Önce başka bir profile PlezyFin bağlayın.',
			'profiles.borrowLoadFailed' => 'Mevcut bağlantılar yüklenemedi. Tekrar deneyin.',
			'profiles.borrowFromProfile' => ({required Object displayName}) => '${displayName} profilinden',
			'profiles.borrowConnectionBorrowed' => 'Bağlantı ödünç alındı.',
			'profiles.borrowFailed' => 'Bağlantı ödünç alınamadı.',
			'profiles.incorrectPin' => 'Yanlış PIN.',
			'profiles.incorrectPinTryAgain' => 'Yanlış PIN. Lütfen tekrar deneyin.',
			'profiles.newProfile' => 'Yeni profil',
			'profiles.profileNameHint' => 'ör. Misafirler, Çocuklar, Oturma Odası',
			'profiles.pinProtectionOptional' => 'PIN koruması (isteğe bağlı)',
			'profiles.pinExplain' => 'Profiller arasında geçiş yapmak için 4 haneli PIN gereklidir.',
			'profiles.continueButton' => 'Devam Et',
			'profiles.pinsDontMatch' => 'PIN\'ler eşleşmiyor',
			'connections.sectionTitle' => 'Bağlantılar',
			'connections.addConnection' => 'Bağlantı ekle',
			'connections.addConnectionSubtitleNoProfile' => 'Bir PlezyFin sunucusu bağlayın',
			'connections.addConnectionSubtitleScoped' => ({required Object displayName}) => '${displayName} profiline ekle: PlezyFin veya başka bir profil bağlantısı',
			'connections.sessionExpiredOne' => ({required Object name}) => '${name} için oturum süresi doldu',
			'connections.sessionExpiredMany' => ({required Object count}) => '${count} sunucu için oturum süresi doldu',
			'connections.signInAgain' => 'Tekrar giriş yap',
			'connections.editMediaBrowserTitle' => ({required Object product}) => '${product} bağlantısını düzenle',
			'connections.editMediaBrowserIntro' => ({required Object serverName}) => '${serverName} için URL ekleyin veya kaldırın. Plezy, erişilebilir olan en düşük gecikmeli URL\'yi kullanacak.',
			'accountPreferences.sectionTitle' => 'Hesap tercihleri',
			'accountPreferences.hubSubtitleSingle' => ({required Object account}) => 'Ses, altyazı ve kitaplık seçenekleri ${account} hesabına kaydedildi',
			'accountPreferences.hubSubtitleMultiple' => ({required Object count}) => 'Ses, altyazı ve kitaplık seçenekleri ${count} hesaba kaydedildi',
			'accountPreferences.pickAccount' => 'Her hesap kendi tercihlerini saklar. Düzenlemek için birini seçin.',
			'accountPreferences.storedOnAccount' => 'Bu seçenekler hesabın kendisine kaydedilir; böylece hesaba giriş yapan her uygulama bunları kullanır — diğer cihazlarınızdaki Plezy dahil.',
			'accountPreferences.noAccounts' => 'Yapılandırılacak hesap yok',
			'accountPreferences.noAccountsHint' => 'Bir PlezyFin sunucusu bağlayın; o hesapta saklanan tercihler burada görünür.',
			'accountPreferences.unavailable' => 'Bu hesaba ulaşılamıyor',
			'accountPreferences.loadFailed' => 'Bu tercihler yüklenemedi',
			'accountPreferences.noPreference' => 'Tercih yok',
			'accountPreferences.notSet' => 'Ayarlanmadı',
			'accountPreferences.groups.audioAndSubtitles' => 'Ses ve altyazılar',
			'accountPreferences.groups.libraryDisplay' => 'Kitaplık',
			'accountPreferences.groups.personalMedia' => 'Kişisel medya',
			'accountPreferences.preferredAudioLanguage' => 'Tercih Edilen Ses Dili',
			'accountPreferences.autoSelectAudio' => 'Sesi dile göre seç',
			'accountPreferences.autoSelectAudioDescription' => 'Kapalıyken dosyanın varsayılan olarak işaretlediği ses parçası kullanılır.',
			'accountPreferences.preferredSubtitleLanguage' => 'Tercih Edilen Altyazı Dili',
			'accountPreferences.subtitleMode' => 'Altyazıları aç',
			'accountPreferences.subtitleModes.none' => 'Elle seçilir',
			'accountPreferences.subtitleModes.noneDescription' => 'Altyazıları kendiliğinden asla açma.',
			'accountPreferences.subtitleModes.defaultMode' => 'Parça bayraklarını izle',
			'accountPreferences.subtitleModes.defaultModeDescription' => 'Her altyazı parçasında saklanan varsayılan ve zorunlu bayrakları kullan.',
			'accountPreferences.subtitleModes.always' => 'Her zaman açık',
			'accountPreferences.subtitleModes.alwaysDescription' => 'Bir altyazı parçası varsa, tercih edilen dilde her zaman aç.',
			'accountPreferences.subtitleModes.onlyForced' => 'Yalnızca zorunlu altyazılar',
			'accountPreferences.subtitleModes.onlyForcedDescription' => 'Yalnızca zorunlu olarak işaretlenen parçaları yükle.',
			'accountPreferences.subtitleModes.smart' => 'Yabancı sesle gösterilen',
			'accountPreferences.subtitleModes.smartDescription' => 'Altyazıları yalnızca ses başka bir dildeyken aç.',
			'accountPreferences.subtitleAccessibility' => 'SDH altyazılar',
			'accountPreferences.subtitleAccessibilityOptions.preferNonSdh' => 'SDH olmayan altyazıları tercih et',
			'accountPreferences.subtitleAccessibilityOptions.preferSdh' => 'SDH altyazıları tercih et',
			'accountPreferences.subtitleAccessibilityOptions.onlySdh' => 'Yalnızca SDH altyazılar',
			'accountPreferences.subtitleAccessibilityOptions.onlyNonSdh' => 'Yalnızca SDH olmayan altyazılar',
			'accountPreferences.forcedSubtitles' => 'Zorunlu altyazılar',
			'accountPreferences.forcedSubtitleOptions.preferNonForced' => 'Zorunlu olmayan altyazıları tercih et',
			'accountPreferences.forcedSubtitleOptions.preferForced' => 'Zorunlu altyazıları tercih et',
			'accountPreferences.forcedSubtitleOptions.onlyForced' => 'Yalnızca zorunlu altyazılar',
			'accountPreferences.forcedSubtitleOptions.onlyNonForced' => 'Yalnızca zorunlu olmayan altyazılar',
			'accountPreferences.displayMissingEpisodes' => 'Eksik bölümleri göster',
			'accountPreferences.displayMissingEpisodesDescription' => 'Sunucunun bildiği ancak dosyası olmayan bölümleri listele.',
			'accountPreferences.hidePlayedInLatest' => 'Son Eklenenler\'de izlenen ögeleri gizle',
			'accountPreferences.hidePlayedInLatestDescription' => 'Sunucunun Son Eklenenler satırlarında daha önce izlediğiniz ögeleri gösterme.',
			'accountPreferences.displayCollectionsView' => 'Koleksiyonlar görünümünü göster',
			'accountPreferences.displayCollectionsViewDescription' => 'Sunucunun Koleksiyonlar görünümünü kitaplıklarınızın yanında sunun.',
			'accountPreferences.rewatchingInNextUp' => 'Tekrar izlenen dizileri Sıradaki\'de tut',
			'accountPreferences.rewatchingInNextUpDescription' => 'Bir diziyi bitirip tekrar başlattığınızda, Sıradaki diziyi bırakmak yerine tekrar izlemeyi takip eder.',
			'accountPreferences.watchedIndicator' => 'İzlenme göstergeleri',
			'accountPreferences.watchedIndicatorOptions.none' => 'Asla',
			'accountPreferences.watchedIndicatorOptions.moviesAndShows' => 'Filmler ve TV dizileri',
			'accountPreferences.watchedIndicatorOptions.movies' => 'Yalnızca filmler',
			'accountPreferences.watchedIndicatorOptions.shows' => 'Yalnızca TV dizileri',
			'accountPreferences.mediaReviewsVisibility' => 'Puanlar ve yorumlar',
			'accountPreferences.mediaReviewsOptions.usersAndCritics' => 'Kullanıcılar ve eleştirmenler',
			'accountPreferences.mediaReviewsOptions.usersOnly' => 'Yalnızca kullanıcılar',
			'accountPreferences.mediaReviewsOptions.criticsOnly' => 'Yalnızca eleştirmenler',
			'accountPreferences.mediaReviewsOptions.nobody' => 'Gizli',
			'discover.title' => 'Keşfet',
			'discover.noContentAvailable' => 'İçerik bulunmuyor',
			'discover.addMediaToLibraries' => 'Kitaplıklarınıza biraz medya ekleyin',
			'discover.continueWatching' => 'İzlemeye Devam Et',
			'discover.continueWatchingIn' => ({required Object library}) => '${library} içinde İzlemeye Devam Et',
			'discover.nextUp' => 'Sıradaki',
			'discover.nextUpIn' => ({required Object library}) => '${library} içinde Sıradaki',
			'discover.recentlyAdded' => 'Son Eklenenler',
			'discover.recentlyAddedIn' => ({required Object library}) => '${library} içinde Son Eklenenler',
			'discover.latestAlbumsIn' => ({required Object library}) => '${library} içinde Son Albümler',
			'discover.recentlyPlayedIn' => ({required Object library}) => '${library} içinde Son Oynatılanlar',
			'discover.mostPlayedIn' => ({required Object library}) => '${library} içinde En Çok Oynatılanlar',
			'discover.playEpisode' => ({required Object season, required Object episode}) => 'S${season}B${episode}',
			'discover.overview' => 'Genel Bakış',
			'discover.cast' => 'Oyuncular',
			'discover.extras' => 'Fragmanlar ve Ekstralar',
			'discover.studio' => 'Stüdyo',
			'discover.rating' => 'Derecelendirme',
			'discover.director' => 'Yönetmen',
			'discover.directors' => 'Yönetmenler',
			'discover.movie' => 'Film',
			'discover.tvShow' => 'TV Dizisi',
			'discover.minutesLeft' => ({required Object minutes}) => '${minutes} dk kaldı',
			'discover.moreLikeThis' => 'Buna Benzerler',
			'discover.titleCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} başlık', other: '${n} başlık', ), 
			'errors.searchFailed' => ({required Object error}) => 'Arama başarısız: ${error}',
			'errors.searchUnavailable' => 'Arama hiçbir medya sunucusuna ulaşamadı.',
			'errors.connectionTimeout' => ({required Object context}) => '${context} yüklenirken bağlantı zaman aşımına uğradı',
			'errors.connectionFailed' => 'Medya sunucusuna bağlanılamıyor',
			'errors.unableToLoad' => ({required Object context}) => '${context} yüklenemedi. Lütfen tekrar deneyin.',
			'errors.noClientAvailable' => 'Kullanılabilir istemci yok',
			'errors.failedToSwitchProfile' => ({required Object displayName}) => '${displayName} profiline geçilemedi',
			'errors.failedToDeleteProfile' => ({required Object displayName}) => '${displayName} profili silinemedi',
			'errors.failedToRate' => 'Puan güncellenemedi',
			'errors.reasonTimedOut' => 'bağlantı zaman aşımına uğradı',
			'errors.reasonUnreachable' => 'sunucuya ulaşılamadı',
			'errors.reasonRefused' => 'sunucu isteği reddetti',
			'errors.reasonNotFound' => 'öğe artık sunucuda değil',
			'errors.reasonServerError' => 'sunucu bir hata bildirdi',
			'errors.reasonCancelled' => 'istek iptal edildi',
			'errors.reasonUnexpected' => 'beklenmeyen bir hata oluştu',
			'libraries.title' => 'Kitaplıklar',
			'libraries.fallbackTitle' => 'Kitaplık',
			'libraries.refreshMetadata' => 'Meta Verileri Yenile',
			'libraries.noLibrariesFound' => 'Kitaplık bulunamadı',
			'libraries.allLibrariesHidden' => 'Tüm kitaplıklar gizli',
			'libraries.hiddenLibrariesCount' => ({required Object count}) => 'Gizli kitaplıklar (${count})',
			'libraries.thisLibraryIsEmpty' => 'Bu kitaplık boş',
			'libraries.noItemsMatchFilters' => 'Etkin filtrelerle eşleşen öge yok',
			'libraries.resetFilters' => 'Filtreleri sıfırla',
			'libraries.all' => 'Tümü',
			'libraries.clearAll' => 'Tümünü Temizle',
			'libraries.refreshMetadataConfirm' => ({required Object title}) => '"${title}" kitaplığı için meta verileri yenilemek istediğinizden emin misiniz?',
			'libraries.manageLibraries' => 'Kitaplıkları Yönet',
			'libraries.sort' => 'Sırala',
			'libraries.sortBy' => 'Sıralama Ölçütü',
			'libraries.filters' => 'Filtreler',
			'libraries.confirmActionMessage' => 'Bu eylemi gerçekleştirmek istediğinizden emin misiniz?',
			'libraries.libraryOptions' => 'Kitaplık seçenekleri',
			'libraries.content' => 'kitaplık içeriği',
			'libraries.selectLibrary' => 'Kitaplık seç',
			'libraries.filtersWithCount' => ({required Object count}) => 'Filtreler (${count})',
			'libraries.noRecommendations' => 'Öneri bulunmuyor',
			'libraries.noCollections' => 'Bu kitaplıkta koleksiyon yok',
			'libraries.noFoldersFound' => 'Klasör bulunamadı',
			'libraries.folders' => 'klasörler',
			'libraries.tabs.recommended' => 'Önerilenler',
			'libraries.tabs.browse' => 'Göz At',
			'libraries.tabs.collections' => 'Koleksiyonlar',
			'libraries.tabs.playlists' => 'Oynatma Listeleri',
			'libraries.groupings.title' => 'Gruplama',
			'libraries.groupings.all' => 'Tümü',
			'libraries.groupings.movies' => 'Filmler',
			'libraries.groupings.shows' => 'TV Dizileri',
			'libraries.groupings.seasons' => 'Sezonlar',
			'libraries.groupings.episodes' => 'Bölümler',
			'libraries.groupings.artists' => 'Sanatçılar',
			'libraries.groupings.albums' => 'Albümler',
			'libraries.groupings.tracks' => 'Parçalar',
			'libraries.groupings.folders' => 'Klasörler',
			'libraries.filterCategories.genre' => 'Tür',
			_ => null,
		} ?? switch (path) {
			'libraries.filterCategories.year' => 'Yıl',
			'libraries.filterCategories.contentRating' => 'İçerik Derecelendirmesi',
			'libraries.filterCategories.tag' => 'Etiket',
			'libraries.filterCategories.unwatched' => 'İzlenmemiş',
			'libraries.filterCategories.unplayed' => 'Oynatılmamış',
			'libraries.filterCategories.favorites' => 'Favoriler',
			'libraries.sortLabels.title' => 'Başlık',
			'libraries.sortLabels.dateAdded' => 'Ekleme Tarihi',
			'libraries.sortLabels.releaseDate' => 'Yayınlanma Tarihi',
			'libraries.sortLabels.rating' => 'Puan',
			'libraries.sortLabels.communityRating' => 'Topluluk Puanı',
			'libraries.sortLabels.criticRating' => 'Eleştirmen Puanı',
			'libraries.sortLabels.datePlayed' => 'Oynatılma Tarihi',
			'libraries.sortLabels.playCount' => 'Oynatma Sayısı',
			'libraries.sortLabels.productionYear' => 'Yapım Yılı',
			'libraries.sortLabels.runtime' => 'Çalışma Süresi',
			'libraries.sortLabels.officialRating' => 'Resmi Puan',
			'libraries.sortLabels.premiereDate' => 'Prömiyer Tarihi',
			'libraries.sortLabels.startDate' => 'Başlangıç Tarihi',
			'libraries.sortLabels.airTime' => 'Yayın Zamanı',
			'libraries.sortLabels.studio' => 'Stüdyo',
			'libraries.sortLabels.random' => 'Rastgele',
			'libraries.sortLabels.lastEpisodeDateAdded' => 'Eklenen Son Bölüm Tarihi',
			'libraries.sortLabels.dateDownloaded' => 'İndirme Tarihi',
			'libraries.sortLabels.size' => 'Boyut',
			'libraries.sortLabels.library' => 'Kitaplık',
			'about.title' => 'Hakkında',
			'about.openSourceLicenses' => 'Açık Kaynak Lisansları',
			'about.versionLabel' => ({required Object version}) => 'Sürüm ${version}',
			'about.appDescription' => 'Flutter için şık bir PlezyFin istemcisi',
			'about.viewLicensesDescription' => 'Üçüncü taraf kütüphanelerin lisanslarını görüntüleyin',
			'hubDetail.title' => 'Başlık',
			'hubDetail.releaseYear' => 'Yayın Yılı',
			'hubDetail.dateAdded' => 'Ekleme Tarihi',
			'hubDetail.rating' => 'Puan',
			'hubDetail.noItemsFound' => 'Öge bulunamadı',
			'logs.clearLogs' => 'Günlükleri Temizle',
			'logs.copyLogs' => 'Günlükleri Kopyala',
			'logs.uploadLogs' => 'Günlükleri Yükle',
			'startup.failedTitle' => 'Plezy başlatılamadı',
			'startup.failedBody' => 'Başlatma sırasında bir şeyler ters gitti. Aşağıdaki ayrıntılar neyin başarısız olduğunu gösteriyor.',
			'startup.failedBodyRepairable' => 'Plezy\'nin kayıtlı ayar dosyası hasarlı ve Plezy başlamadan önce yeniden oluşturulması gerekiyor. Tekrar denemek işe yaramaz — Depolama Alanını Onar\'ı seçin.',
			'startup.phaseLabel' => 'Adım',
			'startup.showDetails' => 'Ayrıntıları göster',
			'startup.hideDetails' => 'Ayrıntıları gizle',
			'startup.copyDetails' => 'Ayrıntıları kopyala',
			'startup.detailsCopied' => 'Ayrıntılar panoya kopyalandı',
			'startup.uploadDetails' => 'Ayrıntıları yükle',
			'startup.repairStorage' => 'Depolama Alanını Onar',
			'startup.repairTitle' => 'Kayıtlı veriler onarılsın mı?',
			'startup.repairBodyCommon' => 'Plezy\'nin ayar dosyası hasarlı ve okunamıyor. Onarım, her ayarı varsayılanına sıfırlar.',
			'startup.repairBodyOneCredential' => 'Kayıtlı bir giriş hasarlı ve okunamıyor. Onarım yalnızca onu kaldırır; diğer ayarlarınıza dokunulmaz.',
			'startup.repairBodySignInsKept' => 'Sunucularınız ve profilleriniz giriş yapılı kalmalı.',
			'startup.repairBodySignInsLost' => 'Kayıtlı girişlerinizi koruyan anahtar bu dosyadan kurtarılamıyor, bu yüzden her sunucuya ve profile yeniden giriş yapmanız gerekecek. Medya sunucunuzdaki hiçbir şey etkilenmez.',
			'startup.repairBodySessionsUncertain' => 'Seerr ayrı saklanır ve korunmayabilir. Plezy neyi koruduğunu sana tam olarak söyleyecek.',
			'startup.repairConfirm' => 'Onar',
			'startup.repairSucceeded' => 'Depolama alanı onarıldı',
			'startup.repairNeedsRestart' => 'Depolama alanı onarıldı — yeniden başlatma gerekli',
			'startup.restartRequiredBody' => 'Verileriniz onarıldı, ancak Plezy\'nin bunları kullanabilmesi için temiz bir başlangıç yapması gerekiyor. Plezy\'yi kapatıp yeniden açın.',
			'startup.quitPlezy' => 'Plezy\'den Çık',
			'startup.repairFailed' => 'Onarım başarısız oldu',
			'startup.repairKeptSignIns' => 'Sunucularınız ve profilleriniz hâlâ giriş yapılı.',
			'startup.repairLostSignIns' => 'Kayıtlı girişlerinizi koruyan anahtar kurtarılamadı. Her sunucuya ve profile yeniden giriş yapmanız gerekecek.',
			'startup.repairLostSessions' => 'Seerr bağlantısı kaybedildi ve yeniden bağlanması gerekiyor.',
			'startup.backupTitle' => 'Hasarlı dosyanın bir kopyası saklandı',
			'startup.backupWarning' => 'Giriş bilgilerinizi içerir. Yüklemeyin veya paylaşmayın.',
			'startup.deleteBackup' => 'Kopyayı Sil',
			'startup.backupDeleted' => 'Kopya silindi.',
			'startup.previousFailureTitle' => 'Plezy geçen sefer başlatılamadı',
			'licenses.relatedPackages' => 'İlgili Paketler',
			'licenses.license' => 'Lisans',
			'licenses.licenseNumber' => ({required Object number}) => 'Lisans ${number}',
			'licenses.licensesCount' => ({required Object count}) => '${count} lisans',
			'navigation.libraries' => 'Kitaplıklar',
			'navigation.downloads' => 'İndirmeler',
			'navigation.liveTv' => 'Canlı TV',
			'navigation.explore' => 'Keşfet',
			'explore.title' => 'Keşfet',
			'explore.selectSource' => 'Kaynak seçin',
			'explore.rows.watchlist' => 'İzleme Listesi',
			'explore.rows.recommendedMovies' => 'Önerilen Filmler',
			'explore.rows.recommendedShows' => 'Önerilen Diziler',
			'explore.rows.trendingMovies' => 'Trend Filmler',
			'explore.rows.trendingShows' => 'Trend Diziler',
			'explore.rows.popularMovies' => 'Popüler Filmler',
			'explore.rows.popularShows' => 'Popüler Diziler',
			'explore.rows.trendingAnime' => 'Trend Animeler',
			'explore.rows.suggestedAnime' => 'Önerilen Animeler',
			'explore.rows.airingAnime' => 'En İyi Yayınlanan Animeler',
			'explore.rows.popularAnime' => 'En Popüler Animeler',
			'explore.rows.trending' => 'Trendler',
			'explore.rows.upcomingMovies' => 'Gelecek Filmler',
			'explore.rows.upcomingShows' => 'Gelecek Diziler',
			'explore.status.airing' => 'Yayınlanıyor',
			'explore.status.ended' => 'Bitti',
			'explore.status.canceled' => 'İptal Edildi',
			'explore.status.upcoming' => 'Gelecek',
			'explore.episodeCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} bölüm', other: '${n} bölüm', ), 
			'explore.cast' => 'Oyuncular',
			'explore.characters' => 'Karakterler',
			'explore.addToWatchlist' => 'İzleme Listesine Ekle',
			'explore.removeFromWatchlist' => 'İzleme Listesinden Kaldır',
			'explore.addedToWatchlist' => 'İzleme listesine eklendi',
			'explore.removedFromWatchlist' => 'İzleme listesinden kaldırıldı',
			'explore.watchlistUpdateFailed' => 'İzleme listesi güncellenemedi',
			'explore.watchlistNoMatch' => 'Bu öğe bir izleme listesiyle eşleştirilemedi',
			'explore.notInLibrary' => 'Kitaplığınızda yok',
			'explore.inTheseLibraries' => 'Bu kitaplıklarda var',
			'explore.checkingLibrary' => 'Kitaplığınız kontrol ediliyor...',
			'explore.libraryCheckFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} sunucu kontrol edilemedi', other: '${n} sunucu kontrol edilemedi', ), 
			'explore.emptyTitle' => 'Henüz burada bir şey yok',
			'explore.emptyMessage' => ({required Object source}) => '${source} kaynağındaki satırlar içerik bulunduğunda burada görünecektir.',
			'explore.searchHint' => ({required Object source}) => '${source} üzerinde ara',
			'explore.searchEmpty' => ({required Object query}) => '"${query}" için sonuç bulunamadı',
			'explore.searchPrompt' => ({required Object source}) => '${source} üzerinde film ve dizileri arayın.',
			'explore.searchFailed' => 'Arama başarısız. Bağlantınızı kontrol edip tekrar deneyin.',
			'explore.badge.rankPopular' => ({required Object n}) => 'Popülerde #${n}',
			'explore.badge.rankAiring' => ({required Object n}) => 'Yayında #${n}',
			'explore.badge.rankRated' => ({required Object n}) => 'Puanlarda #${n}',
			'explore.badge.rankTrending' => ({required Object n}) => 'Trendde #${n}',
			'explore.badge.rankSeasonal' => ({required Object n, required Object season}) => '#${n} ${season} sezonunda',
			'explore.badge.watchingNow' => ({required Object n}) => '${n} izliyor',
			'explore.badge.available' => 'Mevcut',
			'explore.badge.partiallyAvailable' => 'Kısmen mevcut',
			'explore.badge.availableIn4k' => '4K mevcut',
			'explore.badge.requested' => 'İstendi',
			'explore.badge.pendingApproval' => 'Onay bekliyor',
			'explore.badge.processing' => 'İşleniyor',
			'explore.badge.declined' => 'Reddedildi',
			'explore.badge.requestFailed' => 'İstek başarısız oldu',
			'explore.badge.requested4k' => '4K istendi',
			'explore.badge.seasonsAvailable' => ({required Object available, required Object total}) => '${available}/${total} sezon',
			'explore.badge.nextEpisodeIn' => ({required Object episode, required Object duration}) => 'Bölüm ${episode}, ${duration} içinde',
			'explore.badge.nextAiringIn' => ({required Object duration}) => 'Sıradaki ${duration} içinde',
			'explore.badge.episodesShort' => ({required Object n}) => '${n} blm',
			'explore.badge.minutesPerEpisode' => ({required Object n}) => '${n} dk/blm',
			'explore.badge.adult' => '18+',
			'explore.stats.listed' => ({required Object n}) => '${n} listede',
			'explore.stats.viewersDay' => ({required Object n}) => '${n} bugün izledi',
			'explore.stats.viewersWeek' => ({required Object n}) => '${n} bu hafta izledi',
			'explore.stats.viewersMonth' => ({required Object n}) => '${n} bu ay izledi',
			'explore.stats.viewersYear' => ({required Object n}) => '${n} bu yıl izledi',
			'explore.stats.viewersAllTime' => ({required Object n}) => '${n} izleyici',
			'explore.stats.planning' => ({required Object n}) => '${n} izlemeyi planlıyor',
			'explore.stats.favorited' => ({required Object n}) => '${n} favori',
			'explore.stats.dropRate' => ({required Object percent}) => '${percent} bıraktı',
			'explore.stats.comments' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} yorum', other: '${n} yorum', ), 
			'explore.stats.votes' => ({required Object n}) => '${n} oy',
			'explore.stats.watching' => ({required Object n}) => '${n} izliyor',
			'explore.stats.completed' => ({required Object n}) => '${n} tamamladı',
			'explore.stats.onHold' => ({required Object n}) => '${n} bekletiyor',
			'explore.stats.dropped' => ({required Object n}) => '${n} bıraktı',
			'explore.season.winter' => 'Kış',
			'explore.season.spring' => 'İlkbahar',
			'explore.season.summer' => 'Yaz',
			'explore.season.fall' => 'Sonbahar',
			'explore.season.withYear' => ({required Object season, required Object year}) => '${season} ${year}',
			'explore.format.tv' => 'TV',
			'explore.format.tvShort' => 'TV Kısa',
			'explore.format.movie' => 'Film',
			'explore.format.special' => 'Özel',
			'explore.format.ova' => 'OVA',
			'explore.format.ona' => 'ONA',
			'explore.format.music' => 'Müzik',
			'explore.format.other' => 'Diğer',
			'explore.sourceMaterial.original' => 'Orijinal',
			'explore.sourceMaterial.manga' => 'Manga',
			'explore.sourceMaterial.lightNovel' => 'Light novel',
			'explore.sourceMaterial.novel' => 'Roman',
			'explore.sourceMaterial.visualNovel' => 'Görsel roman',
			'explore.sourceMaterial.game' => 'Oyun',
			'explore.sourceMaterial.webComic' => 'Web çizgi romanı',
			'explore.sourceMaterial.musicRelease' => 'Müzik',
			'explore.sourceMaterial.otherMedia' => 'Diğer',
			'explore.creditRole.director' => 'Yönetmen',
			'explore.creditRole.writer' => 'Senarist',
			'explore.creditRole.producer' => 'Yapımcı',
			'explore.creditRole.creator' => 'Yaratıcı',
			'explore.creditRole.composer' => 'Besteci',
			'explore.relation.prequel' => 'Prequel',
			'explore.relation.sequel' => 'Sequel',
			'explore.relation.sideStory' => 'Yan hikâye',
			'explore.relation.spinOff' => 'Spin-off',
			'explore.relation.alternativeVersion' => 'Alternatif versiyon',
			'explore.relation.summary' => 'Özet',
			'explore.relation.parentStory' => 'Ana hikâye',
			'explore.relation.adaptation' => 'Uyarlama',
			'explore.relation.other' => 'İlgili',
			'explore.broadcast' => ({required Object day, required Object time}) => '${day} ${time} yayınlanır',
			'explore.broadcastWithZone' => ({required Object day, required Object time, required Object timezone}) => '${day} ${time} ${timezone} yayınlanır',
			'explore.detail.originalTitle' => 'Orijinal başlık',
			'explore.detail.alsoKnownAs' => 'Ayrıca bilinen adlar',
			'explore.detail.studios' => 'Stüdyolar',
			'explore.detail.country' => 'Ülke',
			'explore.detail.language' => 'Dil',
			'explore.detail.released' => 'Yayınlanma',
			'explore.detail.physicalRelease' => 'Diskte',
			'explore.detail.ended' => 'Sona erdi',
			'explore.detail.addedOn' => ({required Object date}) => '${date} eklendi',
			'explore.detail.yourRating' => 'Puanınız',
			'explore.detail.budget' => 'Bütçe',
			'explore.detail.revenue' => 'Gişe',
			'explore.detail.contentAdvisory' => 'Yaş sınırı',
			'explore.detail.tags' => 'Etiketler',
			'explore.detail.revealSpoilerTags' => 'Spoiler etiketlerini göster',
			'explore.detail.links' => 'Bağlantılar',
			'explore.detail.watchOn' => 'İzle',
			'explore.detail.watchTrailer' => 'Fragmanı izle',
			'explore.detail.openOn' => ({required Object site}) => '${site}\'de aç',
			'explore.detail.crew' => 'Ekip',
			'explore.detail.ratings' => 'Puanlar',
			'explore.detail.schedule' => 'Yayın takvimi',
			'explore.detail.recommendedByUsers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} kullanıcı önerdi', other: '${n} kullanıcı önerdi', ), 
			'explore.detail.recommendedBy' => ({required Object who}) => '${who} tarafından önerildi',
			'explore.detail.favoritedBy' => ({required Object who}) => '${who} tarafından favorilendi',
			'explore.detail.unairedEpisodes' => ({required Object n}) => '${n} henüz yayınlanmadı',
			'explore.detail.recommendedByPercent' => ({required Object percent}) => 'İzleyicilerin ${percent} tarafından önerildi',
			'explore.detail.relatedTitles' => 'İlgili yapımlar',
			'explore.detail.background' => 'Arka plan',
			'explore.totalResults' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} sonuç', other: '${n} sonuç', ), 
			'liveTv.title' => 'Canlı TV',
			'liveTv.guide' => 'Rehber',
			'liveTv.noChannels' => 'Kullanılabilir kanal yok',
			'liveTv.noDvr' => 'Hiçbir sunucuda DVR yapılandırılmadı',
			'liveTv.serverUnavailable' => 'Canlı TV sunucusu kullanılabilir değil.',
			'liveTv.serverNotConnected' => 'Canlı TV sunucusu bağlı değil.',
			'liveTv.noPrograms' => 'Program verisi bulunmuyor',
			'liveTv.liveStreamFailed' => 'Canlı akış başarısız oldu',
			'liveTv.unknownProgram' => 'Bilinmeyen Program',
			'liveTv.channelNumber' => ({required Object number}) => 'Kanal ${number}',
			'liveTv.unknownChannel' => 'Bilinmeyen kanal',
			'liveTv.live' => 'CANLI',
			'liveTv.reloadGuide' => 'Rehberi Yeniden Yükle',
			'liveTv.searchGuide' => 'Rehberde Ara',
			'liveTv.searchHint' => 'Kanal ve program ara',
			'liveTv.searchNoResults' => ({required Object query}) => '"${query}" için eşleşme bulunamadı',
			'liveTv.channelsSection' => 'Kanallar',
			'liveTv.programsSection' => 'Programlar',
			'liveTv.now' => 'Şimdi',
			'liveTv.today' => 'Bugün',
			'liveTv.tomorrow' => 'Yarın',
			'liveTv.midnight' => 'Gece Yarısı',
			'liveTv.overnight' => 'Gece Boyunca',
			'liveTv.morning' => 'Sabah',
			'liveTv.daytime' => 'Gündüz',
			'liveTv.evening' => 'Akşam',
			'liveTv.lateNight' => 'Gece Geç Saatler',
			'liveTv.watchChannel' => 'Kanalı İzle',
			'liveTv.favorites' => 'Favoriler',
			'liveTv.watchlist' => 'İzleme Listesi',
			'liveTv.reorderFavorites' => 'Favorileri Yeniden Sırala',
			'liveTv.noFavoriteChannels' => 'Favori kanal yok',
			'liveTv.noFavoriteChannelsHint' => 'Tüm kanalları gösterin, ardından favorilerinize eklemek için bir kanalı basılı tutun.',
			'liveTv.showAllChannels' => 'Tüm kanalları göster',
			'liveTv.favoritesLoadFailed' => 'Favoriler yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.',
			'liveTv.favoritesUpdateFailed' => 'Favoriler güncellenemedi. Bağlantınızı kontrol edip tekrar deneyin.',
			'liveTv.joinSession' => 'Devam Eden Oturuma Katıl',
			'liveTv.watchFromStart' => ({required Object minutes}) => 'Baştan izle (${minutes} dk önce)',
			'liveTv.watchLive' => 'Canlı İzle',
			'liveTv.goToLive' => 'Canlıya Git',
			'liveTv.record' => 'Kaydet',
			'liveTv.recordEpisode' => 'Bölümü Kaydet',
			'liveTv.recordSeries' => 'Diziyi Kaydet',
			'liveTv.recordOptions' => 'Kayıt Seçenekleri',
			'liveTv.saveTo' => 'Şuraya kaydet',
			'liveTv.recordings' => 'Kayıtlar',
			'liveTv.scheduledRecordings' => 'Planlananlar',
			'liveTv.recordingRules' => 'Kayıt Kuralları',
			'liveTv.noScheduledRecordings' => 'Kaydedilecek planlanmış bir şey yok',
			'liveTv.manageRecording' => 'Kaydı yönet',
			'liveTv.cancelRecording' => 'Kaydı iptal et',
			'liveTv.cancelRecordingTitle' => 'Bu kayıt iptal edilsin mi?',
			'liveTv.cancelRecordingMessage' => ({required Object title}) => '${title} artık kaydedilmeyecek.',
			'liveTv.deleteRule' => 'Kuralı sil',
			'liveTv.deleteRuleTitle' => 'Kayıt kuralı silinsin mi?',
			'liveTv.deleteRuleMessage' => ({required Object title}) => '${title} dizisinin gelecek bölümleri kaydedilmeyecek.',
			'liveTv.recordingScheduled' => 'Kayıt planlandı',
			'liveTv.alreadyScheduled' => 'Bu program zaten planlanmış',
			'liveTv.dvrAdminRequired' => 'DVR ayarları bir yönetici hesabı gerektirir',
			'liveTv.recordingFailed' => 'Kayıt planlanamadı',
			'liveTv.recordingTargetMissing' => 'Kayıt kitaplığı belirlenemedi',
			'liveTv.recordNotAvailable' => 'Bu program için kayıt kullanılamıyor',
			'liveTv.recordingCancelled' => 'Kayıt iptal edildi',
			'liveTv.recordingRuleDeleted' => 'Kayıt kuralı silindi',
			'liveTv.processRecordingRules' => 'Kuralları yeniden değerlendir',
			'liveTv.recordingInProgress' => 'Şimdi kaydediliyor',
			'liveTv.recordingsCount' => ({required Object count}) => '${count} planlandı',
			'liveTv.editRule' => 'Kuralı düzenle',
			'liveTv.editRuleAction' => 'Düzenle',
			'liveTv.recordingRuleUpdated' => 'Kayıt kuralı güncellendi',
			'liveTv.guideReloadRequested' => 'Rehber yenilemesi istendi',
			'liveTv.guideReloadFailed' => 'Rehber yenilenemedi',
			'liveTv.rulesProcessRequested' => 'Kuralın yeniden değerlendirilmesi istendi',
			'liveTv.rulesProcessFailed' => 'Kayıt kuralları yeniden değerlendirilemedi',
			'liveTv.recordSettings.startEarly' => 'Erken başlat (saniye)',
			'liveTv.recordSettings.endLate' => 'Geç bitir (saniye)',
			'liveTv.recordSettings.newOnly' => 'Yalnızca yeni bölümler',
			'liveTv.recordSettings.anyChannel' => 'Herhangi bir kanalda kaydet',
			'liveTv.recordSettings.anyTime' => 'Herhangi bir saatte kaydet',
			'liveTv.recordSettings.skipInLibrary' => 'Kitaplıkta zaten bulunan bölümleri atla',
			'liveTv.recordSettings.keepUpTo' => 'Saklanacak bölüm sayısı',
			'liveTv.recordSettings.keepUpToHint' => '0 tüm bölümleri saklar',
			'liveTv.invalidPlaybackData' => ({required Object product}) => '${product} geçersiz Canlı TV oynatma verileri döndürdü',
			'liveTv.failedToStartChannel' => 'Canlı kanal başlatılamadı',
			'liveTv.failedToBuildStreamUrl' => 'Akış URL\'si oluşturulamadı',
			'liveTv.playbackStartFailed' => ({required Object reason}) => 'Kanal başlatılamadı: ${reason}',
			'liveTv.channelSwitchFailed' => ({required Object reason}) => 'Kanal değiştirilemedi: ${reason}',
			'collections.title' => 'Koleksiyonlar',
			'collections.collection' => 'Koleksiyon',
			'collections.empty' => 'Koleksiyon boş',
			'collections.deleteCollection' => 'Koleksiyonu Sil',
			'collections.deleteConfirm' => ({required Object title}) => '"${title}" silinsin mi? Bu işlem geri alınamaz.',
			'collections.deleted' => 'Koleksiyon silindi',
			'collections.deleteFailed' => 'Koleksiyon silinemedi',
			'collections.deleteFailedWithError' => ({required Object error}) => 'Koleksiyon silinemedi: ${error}',
			'playlists.title' => 'Oynatma Listeleri',
			'playlists.playlist' => 'Oynatma Listesi',
			'playlists.noPlaylists' => 'Oynatma listesi bulunamadı',
			'playlists.delete' => 'Oynatma Listesini Sil',
			'playlists.removeItem' => 'Oynatma Listesinden Kaldır',
			'playlists.itemCount' => ({required Object count}) => '${count} öge',
			'playlists.oneItem' => '1 öge',
			'playlists.emptyPlaylist' => 'Bu oynatma listesi boş',
			'playlists.deleteConfirm' => 'Oynatma Listesi Silinsin mi?',
			'playlists.deleteMessage' => ({required Object name}) => '"${name}" listesini silmek istediğinizden emin misiniz?',
			'playlists.deleted' => 'Oynatma listesi silindi',
			'playlists.itemRemoved' => 'Oynatma listesinden kaldırıldı',
			'playlists.errorDeleting' => 'Oynatma listesi silinemedi',
			'playlists.errorReordering' => 'Oynatma listesi ögesi yeniden sıralanamadı',
			'playlists.errorRemoving' => 'Oynatma listesinden kaldırılamadı',
			'watchTogether.title' => 'Birlikte İzle',
			'watchTogether.description' => 'Arkadaşlarınızla ve ailenizle eş zamanlı içerik izleyin',
			'watchTogether.createSession' => 'Oturum Oluştur',
			'watchTogether.creating' => 'Oluşturuluyor...',
			'watchTogether.joinSession' => 'Oturuma Katıl',
			'watchTogether.joining' => 'Katılınıyor...',
			'watchTogether.controlMode' => 'Kontrol Modu',
			'watchTogether.controlModeQuestion' => 'Oynatmayı kimler kontrol edebilir?',
			'watchTogether.hostOnly' => 'Yalnızca Kurucu',
			'watchTogether.anyone' => 'Herkes',
			'watchTogether.hostingSession' => 'Oturum Sunuluyor',
			'watchTogether.inSession' => 'Oturumda',
			'watchTogether.sessionCode' => 'Oturum Kodu',
			'watchTogether.openSessionControls' => 'Birlikte İzle oturum kontrollerini aç',
			'watchTogether.copySessionCode' => 'Oturum kodunu kopyala',
			'watchTogether.hostControlsPlayback' => 'Oynatmayı kurucu kontrol eder',
			'watchTogether.anyoneCanControl' => 'Oynatmayı herkes kontrol edebilir',
			'watchTogether.hostControls' => 'Kurucu kontrol eder',
			'watchTogether.anyoneControls' => 'Herkes kontrol eder',
			'watchTogether.participants' => 'Katılımcılar',
			'watchTogether.host' => 'Kurucu',
			'watchTogether.hostBadge' => 'KURUCU',
			'watchTogether.youAreHost' => 'Kurucu sizsiniz',
			'watchTogether.makeHost' => 'Kurucu Yap',
			'watchTogether.makeHostQuestion' => 'Kuruculuk Aktarılsın mı?',
			'watchTogether.makeHostConfirm' => ({required Object name}) => '${name} oynatmayı kontrol edecek ve oturumu herkes için yönetecek.',
			'watchTogether.transfer' => 'Aktar',
			'watchTogether.hostChangedTo' => ({required Object name}) => '${name} artık kurucu',
			'watchTogether.youAreNowHost' => 'Artık kurucu sizsiniz',
			'watchTogether.hostTransferFailed' => ({required Object name}) => '${name} kurucu yapılamadı',
			'watchTogether.watchingWithOthers' => 'Başkalarıyla birlikte izleniyor',
			'watchTogether.endSession' => 'Oturumu Bitir',
			'watchTogether.leaveSession' => 'Oturumdan Ayrıl',
			'watchTogether.endSessionQuestion' => 'Oturum Bitirilsin mi?',
			'watchTogether.leaveSessionQuestion' => 'Oturumdan Ayrılınsın mı?',
			'watchTogether.endSessionConfirm' => 'Bu işlem tüm katılımcılar için oturumu bitirecektir.',
			'watchTogether.leaveSessionConfirm' => 'Oturumdan çıkarılacaksınız.',
			'watchTogether.endSessionConfirmOverlay' => 'Bu işlem tüm katılımcılar için izleme oturumunu bitirecektir.',
			'watchTogether.leaveSessionConfirmOverlay' => 'İzleme oturumuyla bağlantınız kesilecek.',
			'watchTogether.end' => 'Bitir',
			'watchTogether.leave' => 'Ayrıl',
			'watchTogether.syncing' => 'Eşitleniyor...',
			'watchTogether.joinWatchSession' => 'İzleme Oturumuna Katıl',
			'watchTogether.enterCodeHint' => '5 karakterlik kodu girin',
			'watchTogether.pasteFromClipboard' => 'Panodan yapıştır',
			'watchTogether.pleaseEnterCode' => 'Lütfen bir oturum kodu girin',
			'watchTogether.codeMustBe5Chars' => 'Oturum kodu 5 karakter olmalıdır',
			'watchTogether.joinInstructions' => 'Katılmak için kurucunun oturum kodunu girin.',
			'watchTogether.failedToCreate' => 'Oturum oluşturulamadı',
			'watchTogether.failedToJoin' => 'Oturuma katılınamadı',
			'watchTogether.sessionCodeCopied' => 'Oturum kodu panoya kopyalandı',
			'watchTogether.relayUnreachable' => 'Aktarıcı sunucusuna ulaşılamıyor. İSS engellemesi Birlikte İzle\'yi önleyebilir.',
			'watchTogether.reconnectingToHost' => 'Kurucuya yeniden bağlanılıyor...',
			'watchTogether.currentPlayback' => 'Mevcut Oynatma',
			'watchTogether.joinCurrentPlayback' => 'Mevcut Oynatmaya Katıl',
			'watchTogether.joinCurrentPlaybackDescription' => 'Kurucunun şu anda izlediği şeye doğrudan atlayın',
			'watchTogether.failedToOpenCurrentPlayback' => 'Mevcut oynatma açılamadı',
			'watchTogether.participantJoined' => ({required Object name}) => '${name} katıldı',
			'watchTogether.participantLeft' => ({required Object name}) => '${name} ayrıldı',
			'watchTogether.participantPaused' => ({required Object name}) => '${name} duraklattı',
			'watchTogether.participantResumed' => ({required Object name}) => '${name} devam ettirdi',
			'watchTogether.participantSeeked' => ({required Object name}) => '${name} oynatma konumunu değiştirdi',
			'watchTogether.participantChangedSpeed' => ({required Object name, required Object speed}) => '${name} hızı ${speed} olarak ayarladı',
			'watchTogether.participantBuffering' => ({required Object name}) => '${name} arabelleğe alıyor',
			'watchTogether.participantNeedsUpdate' => ({required Object name}) => '${name} eski bir uygulama sürümünde — eşitleme kullanılamıyor',
			'watchTogether.resumingWithout' => ({required Object name}) => '${name} olmadan devam ediliyor',
			'watchTogether.waitingForParticipants' => 'Diğerlerinin yüklemesi bekleniyor...',
			'watchTogether.waitingForName' => ({required Object name}) => '${name} bekleniyor...',
			'watchTogether.recentRooms' => 'Son Odalar',
			'watchTogether.renameRoom' => 'Odayı Yeniden Adlandır',
			'watchTogether.removeRoom' => 'Kaldır',
			'watchTogether.guestSwitchUnavailable' => 'Geçiş yapılamadı — eşitleme için sunucu mevcut değil',
			'watchTogether.guestSwitchFailed' => 'Geçiş yapılamadı — içerik bu sunucuda bulunamadı',
			'watchTogether.defaultDisplayName' => 'Kullanıcı',
			'watchTogether.errors.timedOut' => 'Aktarıcı sunucusu zamanında yanıt vermedi',
			'watchTogether.errors.connectionLost' => 'Oturum hazır olmadan bağlantı kapandı',
			'watchTogether.errors.invalidRelayResponse' => 'Aktarıcı sunucusu beklenmeyen bir yanıt gönderdi',
			'watchTogether.errors.sessionEnded' => 'Kurucu oturumu sonlandırdı',
			'watchTogether.errors.sessionUnavailable' => 'Bu oturum sürdürülemiyor. Devam etmek için bir odaya katılın veya oda oluşturun.',
			'downloads.title' => 'İndirmeler',
			'downloads.manage' => 'Yönet',
			'downloads.tvShows' => 'TV Dizileri',
			'downloads.movies' => 'Filmler',
			'downloads.tracksQueued' => ({required Object count}) => 'İndirmek için ${count} parça kuyruğa alındı',
			'downloads.noDownloads' => 'Henüz indirme yok',
			'downloads.noDownloadsDescription' => 'İndirilen içerik çevrimdışı izlemek için burada görünecektir',
			'downloads.downloadNow' => 'İndir',
			'downloads.deleteDownload' => 'İndirmeyi sil',
			'downloads.retryDownload' => 'İndirmeyi tekrar dene',
			'downloads.downloadQueued' => 'İndirme kuyruğa alındı',
			'downloads.downloadResumed' => 'İndirme devam ettirildi',
			'downloads.serverErrorBitrate' => 'Sunucu hatası: dosya uzak bit hızı sınırını aşıyor olabilir',
			'downloads.storageFull' => 'Kullanılabilir depolama alanını korumak için indirmeler durduruldu. Alan boşaltın veya başka bir indirme konumu seçin, ardından tekrar deneyin.',
			'downloads.storageUnavailable' => 'Kullanılabilir depolama alanı kontrol edilemediği için indirmeler durduruldu. İndirme konumunu kontrol edip tekrar deneyin.',
			'downloads.episodesQueued' => ({required Object count}) => 'İndirmek için ${count} bölüm kuyruğa alındı',
			'downloads.downloadDeleted' => 'İndirme silindi',
			'downloads.deleteConfirm' => ({required Object title}) => '"${title}" bu cihazdan silinsin mi?',
			'downloads.cancelledDownloadTitle' => 'İptal Edilen İndirme',
			'downloads.cancelledDownloadMessage' => 'Bu indirme iptal edildi. Ne yapmak istersiniz?',
			'downloads.allEpisodesAlreadyDownloaded' => 'Tüm bölümler zaten indirildi',
			'downloads.resumeDownload' => 'İndirmeyi devam ettir',
			'downloads.cancelledDownload' => 'İptal edilen indirme',
			'downloads.syncingFile' => ({required Object file, required Object status}) => '${file} (${status} eşitleniyor)',
			'downloads.downloadedFileClickToComplete' => ({required Object file}) => 'İndirildi ${file} - Tamamlamak için tıklayın',
			'downloads.partialDownloadClickToComplete' => 'Kısmen indirildi - Tamamlamak için tıklayın',
			'downloads.deleting' => 'Siliniyor...',
			'downloads.deletingWithProgress' => ({required Object title, required Object current, required Object total}) => '${title} siliniyor... (${current} / ${total})',
			'downloads.queuedTooltip' => 'Kuyrukta',
			'downloads.queuedFilesTooltip' => ({required Object files}) => 'Kuyruğa alınan dosyalar: ${files}',
			'downloads.downloadingTooltip' => 'İndiriliyor...',
			'downloads.downloadingFilesTooltip' => ({required Object files}) => 'İndirilen dosyalar: ${files}',
			'downloads.noDownloadsTree' => 'İndirme yok',
			'downloads.pauseAll' => 'Tümünü duraklat',
			'downloads.resumeAll' => 'Tümünü devam ettir',
			'downloads.deleteAll' => 'Tümünü sil',
			'downloads.selectVersion' => 'Sürüm Seç',
			'downloads.allEpisodes' => 'Tüm bölümler',
			'downloads.unwatchedOnly' => 'Yalnızca izlenmeyenler',
			'downloads.nextNUnwatched' => ({required Object count}) => 'Sonraki ${count} izlenmeyen',
			'downloads.customAmount' => 'Özel miktar...',
			'downloads.includeSpecials' => 'Özel Bölümleri Dahil Et',
			'downloads.howManyEpisodes' => 'Kaç bölüm?',
			'downloads.invalidEpisodeCount' => 'Geçerli bir bölüm sayısı girin.',
			'downloads.keepSynced' => 'Eşitlenmiş tut',
			'downloads.downloadOnce' => 'Bir kez indir',
			'downloads.keepNUnwatched' => ({required Object count}) => '${count} izlenmeyen bölümü tut',
			'downloads.editSyncRule' => 'Eşitleme kuralını düzenle',
			'downloads.removeSyncRule' => 'Eşitleme kuralını kaldır',
			'downloads.removeSyncRuleConfirm' => ({required Object title}) => '"${title}" eşitlemesi durdurulsun mu? İndirilen bölümler saklanacaktır.',
			'downloads.removeListSyncRuleConfirm' => ({required Object title}) => '"${title}" eşitlemesi durdurulsun mu?',
			'downloads.deleteSyncRuleDownloads' => 'İlişkili indirmeleri de sil',
			'downloads.deleteSyncRuleDownloadsDescription' => 'Başka bir eşitleme kuralı veya profil tarafından kullanılan indirmeler saklanır.',
			'downloads.syncRuleCreated' => ({required Object count}) => 'Eşitleme kuralı oluşturuldu — ${count} izlenmeyen bölüm saklanıyor',
			'downloads.syncRuleUpdated' => 'Eşitleme kuralı güncellendi',
			'downloads.syncRuleRemoved' => 'Eşitleme kuralı kaldırıldı',
			'downloads.syncRuleAndDownloadsRemoved' => 'Eşitleme kuralı ve ilişkili indirmeler kaldırıldı',
			'downloads.syncRuleCleanupBusy' => 'Eşitleme kuralları şu anda güncelleniyor. Birazdan tekrar deneyin.',
			'downloads.syncRuleCleanupUnavailable' => 'İlişkili indirmeler güvenli biçimde belirlenemedi. Sunucuya yeniden bağlanıp tekrar deneyin veya kuralı indirmeleri silmeden kaldırın.',
			'downloads.syncedNewEpisodes' => ({required Object title, required Object count}) => '${title} için ${count} yeni bölüm eşitlendi',
			'downloads.activeSyncRules' => 'Eşitleme kuralları',
			'downloads.noSyncRules' => 'Eşitleme kuralı yok',
			'downloads.manageSyncRule' => 'Eşitlemeyi yönet',
			'downloads.editEpisodeCount' => 'Bölüm sayısı',
			'downloads.editSyncFilter' => 'Eşitleme filtresi',
			'downloads.syncAllItems' => 'Tüm ögeler eşitleniyor',
			'downloads.syncUnwatchedItems' => 'İzlenmeyen ögeler eşitleniyor',
			'downloads.syncRuleServerContext' => ({required Object server, required Object status}) => 'Sunucu: ${server} • ${status}',
			'downloads.syncRuleAvailable' => 'Kullanılabilir',
			'downloads.syncRuleOffline' => 'Çevrimdışı',
			'downloads.syncRuleSignInRequired' => 'Giriş gerekli',
			'downloads.syncRuleNotAvailableForProfile' => 'Mevcut profil için kullanılamaz',
			'downloads.syncRuleUnknownServer' => 'Bilinmeyen sunucu',
			'downloads.syncRuleListCreated' => 'Eşitleme kuralı oluşturuldu',
			'downloads.backgroundWarning.bannerBlocked' => 'Uygulamadan çıktığınızda indirmeler duracak',
			'downloads.backgroundWarning.bannerDegraded' => 'Arka plan indirmeleri sınırlı olabilir',
			'downloads.backgroundWarning.bannerAction' => 'Detaylar',
			'downloads.backgroundWarning.sheetTitle' => 'Arka plan indirmeleri engellendi',
			'downloads.backgroundWarning.sheetTitleDegraded' => 'Arka plan indirmeleri sınırlı olabilir',
			'downloads.backgroundWarning.sheetIntro' => 'Android, Plezy\'nin arka planda güvenilir şekilde indirme yapmasını engelliyor.',
			'downloads.backgroundWarning.sheetIntroDegraded' => 'Cihazınız, Plezy\'nin arka planda ne zaman indirme yapabileceğini sınırlıyor.',
			'downloads.backgroundWarning.reasonBackgroundRestricted' => 'Plezy\'nin arka plan kullanımı kısıtlanmış. Pil veya arka plan kullanımını "Kısıtlanmamış" olarak ayarlayın.',
			'downloads.backgroundWarning.reasonStandbyRestricted' => 'Android, Plezy\'yi kısıtlı bekleme durumuna aldı. Pil kullanımını "Kısıtlanmamış" olarak ayarlayın.',
			'downloads.backgroundWarning.reasonDownloadChannelBlocked' => 'İndirme bildirimleri kapalı; bu nedenle ilerleme ve kontroller kullanılamayabilir.',
			'downloads.backgroundWarning.reasonNotificationsDisabled' => 'Bildirimler kapalı. Android 13 ve sonraki sürümlerde uzun arka plan indirmeleri için gereklidir.',
			'downloads.backgroundWarning.reasonDataSaver' => 'Veri Tasarrufu açık; bu, mobil veride arka plan indirmelerini engeller. Wi-Fi üzerinde indirmeler yine de çalışır.',
			'downloads.backgroundWarning.reasonOemUnknown' => 'Plezy arka plandayken indirmeler tekrar tekrar durdu. Plezy\'nin pil veya arka plan kullanım ayarlarını kontrol edin.',
			'downloads.backgroundWarning.openSettings' => 'Ayarları aç',
			'downloads.backgroundWarning.stillNotWorking' => 'Cihaza özel yardım',
			'downloads.backgroundWarning.stillNotWorkingDescription' => 'Cihazınıza yönelik adımlara bakın veya sorun sürerse Ayarlar › Günlükleri Görüntüle bölümünden bir günlük gönderin.',
			'downloads.backgroundWarning.dialogTitle' => 'İndirmeler tamamlanmayabilir',
			'downloads.backgroundWarning.dialogDownloadAnyway' => 'Yine de indir',
			'downloads.backgroundWarning.dialogFixFirst' => 'Önce bunu düzelt',
			'downloads.backgroundWarning.statusTile' => 'Arka plan indirmeleri',
			'downloads.backgroundWarning.statusOk' => 'Arka planda çalışmasına izin veriliyor',
			'downloads.backgroundWarning.statusBlocked' => 'Sistem ayarları tarafından engellendi',
			'downloads.backgroundWarning.statusDegraded' => 'Sistem ayarları tarafından sınırlandırıldı',
			'downloads.backgroundWarning.statusUnknown' => 'Henüz kontrol edilmedi',
			'downloads.backgroundWarning.settingsUnavailable' => 'Bu cihazda sistem ayarları açılamadı',
			'downloads.backgroundWarning.linkUnavailable' => 'Bu cihazda dontkillmyapp.com açılamadı',
			'downloads.options' => 'İndirme seçenekleri',
			'downloads.groupings.library' => 'Kitaplık',
			'downloads.unknownLibrary' => 'Bilinmeyen kitaplık',
			_ => null,
		} ?? switch (path) {
			'downloads.unknownShow' => 'Bilinmeyen Dizi',
			'downloads.unknownSeason' => 'Bilinmeyen Sezon',
			'downloads.unknownAlbum' => 'Bilinmeyen Albüm',
			'downloads.completedOfTotal' => ({required Object completed, required Object total}) => '${completed}/${total} tamamlandı',
			'downloads.errorFileNotFound' => 'Dosya bulunamadı (404)',
			'downloads.errorDownloadFailed' => 'İndirme başarısız oldu',
			'downloads.errorPostProcessing' => ({required Object error}) => 'Son işleme başarısız oldu: ${error}',
			'downloads.notificationDownloading' => 'İndiriliyor...',
			'downloads.notificationComplete' => 'İndirme tamamlandı',
			'downloads.notificationPaused' => 'İndirme duraklatıldı',
			'shaders.title' => 'Gölgelendiriciler',
			'shaders.noShaderDescription' => 'Video iyileştirmesi yok',
			'shaders.nvscalerDescription' => 'Daha keskin video için NVIDIA görsel ölçekleme',
			'shaders.artcnnVariantNeutral' => 'Nötr',
			'shaders.artcnnVariantDenoise' => 'Parazit Giderme',
			'shaders.artcnnVariantDenoiseSharpen' => 'Parazit Giderme + Keskinleştirme',
			'shaders.qualityFast' => 'Hızlı',
			'shaders.qualityHQ' => 'Yüksek Kalite',
			'shaders.mode' => 'Mod',
			'shaders.importShader' => 'Gölgelendirici İçe Aktar',
			'shaders.customShaderDescription' => 'Özel GLSL gölgelendirici',
			'shaders.shaderImported' => 'Gölgelendirici içe aktarıldı',
			'shaders.shaderImportFailed' => 'Gölgelendirici içe aktarılamadı',
			'shaders.deleteShader' => 'Gölgelendiriciyi Sil',
			'shaders.deleteShaderConfirm' => ({required Object name}) => '"${name}" silinsin mi?',
			'companionRemote.title' => 'Yardımcı Kumanda',
			'companionRemote.connectedTo' => ({required Object name}) => '${name} cihazına bağlandı',
			'companionRemote.unknownDevice' => 'Bilinmeyen Cihaz',
			'companionRemote.session.startingServer' => 'Uzaktan kumanda sunucusu başlatılıyor...',
			'companionRemote.session.hostAddress' => 'Ana Bilgisayar Adresi',
			'companionRemote.session.connected' => 'Bağlandı',
			'companionRemote.session.serverRunning' => 'Uzaktan kumanda sunucusu aktif',
			'companionRemote.session.serverStopped' => 'Uzaktan kumanda sunucusu durduruldu',
			'companionRemote.session.serverRunningDescription' => 'Ağınızdaki mobil cihazlar bu uygulamaya bağlanabilir',
			'companionRemote.session.serverStoppedDescription' => 'Mobil cihazların bağlanmasına izin vermek için sunucuyu başlatın',
			'companionRemote.session.usePhoneToControl' => 'Bu uygulamayı kontrol etmek için mobil cihazınızı kullanın',
			'companionRemote.session.startServer' => 'Sunucuyu Başlat',
			'companionRemote.session.stopServer' => 'Sunucuyu Durdur',
			'companionRemote.session.minimize' => 'Küçült',
			'companionRemote.session.manualAddressHint' => 'Manuel bağlantı adresi:',
			'companionRemote.pairing.discoveryDescription' => 'Aynı PlezyFin hesabına sahip Plezy cihazları burada görünür',
			'companionRemote.pairing.hostAddressHint' => '192.168.1.100:48632',
			'companionRemote.pairing.connecting' => 'Bağlanılıyor...',
			'companionRemote.pairing.searchingForDevices' => 'Cihazlar aranıyor...',
			'companionRemote.pairing.noDevicesFound' => 'Ağınızda cihaz bulunamadı',
			'companionRemote.pairing.noDevicesHint' => 'Masaüstünde Plezy\'yi açın ve aynı Wi-Fi ağını kullanın',
			'companionRemote.pairing.availableDevices' => 'Kullanılabilir Cihazlar',
			'companionRemote.pairing.manualConnection' => 'Manuel Bağlantı',
			'companionRemote.pairing.cryptoInitFailed' => 'Güvenli bağlantı başlatılamadı. Önce PlezyFin\'e giriş yapın.',
			'companionRemote.pairing.validationHostRequired' => 'Lütfen ana bilgisayar adresini girin',
			'companionRemote.pairing.validationHostFormat' => 'Biçim IP:port şeklinde olmalıdır (ör. 192.168.1.100:48632)',
			'companionRemote.pairing.connectionTimedOut' => 'Bağlantı zaman aşımına uğradı. Her iki cihazda da aynı ağı kullanın.',
			'companionRemote.pairing.sessionNotFound' => 'Cihaz bulunamadı. Plezy\'nin ana bilgisayarda çalıştığından emin olun.',
			'companionRemote.pairing.authFailed' => 'Kimlik doğrulama başarısız oldu. Her iki cihazın da aynı PlezyFin hesabına ihtiyacı var.',
			'companionRemote.pairing.failedToConnect' => ({required Object error}) => 'Bağlantı başarısız: ${error}',
			'companionRemote.remote.disconnectConfirm' => 'Uzaktan kumanda oturumundan ayrılmak istiyor musunuz?',
			'companionRemote.remote.reconnecting' => 'Yeniden bağlanılıyor...',
			'companionRemote.remote.attemptOf' => ({required Object current}) => 'Deneme ${current} / 5',
			'companionRemote.remote.retryNow' => 'Şimdi Tekrar Dene',
			'companionRemote.remote.tabRemote' => 'Kumanda',
			'companionRemote.remote.tabPlay' => 'Oynat',
			'companionRemote.remote.tabMore' => 'Daha Fazla',
			'companionRemote.remote.menu' => 'Menü',
			'companionRemote.remote.tabNavigation' => 'Sekme Gezinmesi',
			'companionRemote.remote.tabDiscover' => 'Keşfet',
			'companionRemote.remote.tabLibraries' => 'Kitaplıklar',
			'companionRemote.remote.tabSearch' => 'Ara',
			'companionRemote.remote.tabDownloads' => 'İndirmeler',
			'companionRemote.remote.tabSettings' => 'Ayarlar',
			'companionRemote.remote.previous' => 'Önceki',
			'companionRemote.remote.playPause' => 'Oynat/Duraklat',
			'companionRemote.remote.next' => 'Sonraki',
			'companionRemote.remote.seekBack' => 'Geri Sar',
			'companionRemote.remote.stop' => 'Durdur',
			'companionRemote.remote.seekForward' => 'İleri Sar',
			'companionRemote.remote.volume' => 'Ses',
			'companionRemote.remote.volumeDown' => 'Kıs',
			'companionRemote.remote.volumeUp' => 'Aç',
			'companionRemote.remote.fullscreen' => 'Tam Ekran',
			'companionRemote.remote.subtitles' => 'Altyazılar',
			'companionRemote.remote.audio' => 'Ses',
			'companionRemote.remote.searchHint' => 'Masaüstünde ara...',
			'companionRemote.errors.noNetworkInterface' => 'Ağ arabirimi bulunamadı',
			'companionRemote.errors.authenticationFailed' => 'Kimlik doğrulama başarısız oldu',
			'companionRemote.errors.serverStartFailed' => ({required Object error}) => 'Uzaktan kumanda sunucusu başlatılamadı: ${error}',
			'companionRemote.errors.commandFailed' => ({required Object error}) => 'Uzaktan komut gönderilemedi: ${error}',
			'companionRemote.errors.joinTimedOut' => 'Oturuma katılma zaman aşımına uğradı',
			'companionRemote.errors.failedToConnectAnyAddress' => 'Hiçbir adrese bağlanılamadı',
			'companionRemote.errors.connectionLostAfterAttempts' => ({required Object attempts}) => '${attempts} denemeden sonra bağlantı kesildi',
			'companionRemote.errors.connectionLost' => 'Bağlantı kesildi',
			'companionRemote.closedBeforeAuth' => 'Bağlantı, kimlik doğrulamadan önce kapandı',
			'videoSettings.playbackSpeed' => 'Oynatma Hızı',
			'videoSettings.normalSpeed' => 'Normal',
			'videoSettings.sleepTimerActive' => ({required Object duration}) => 'Aktif (${duration})',
			'videoSettings.zoom' => 'Yakınlaştırma',
			'videoSettings.sleepTimer' => 'Uyku Zamanlayıcısı',
			'videoSettings.audioSync' => 'Ses Senkronizasyonu',
			'videoSettings.subtitleSync' => 'Altyazı Senkronizasyonu',
			'videoSettings.hdr' => 'HDR',
			'videoSettings.hdrUnsupported' => 'HDR burada kullanılamıyor — bu masaüstü birleştiricisi veya video çıkışı HDR\'yi taşıyamıyor.',
			'videoSettings.hdrToneMapping' => 'HDR ton eşleme',
			'videoSettings.hdrToneMappingCompositor' => 'Birleştirici',
			'videoSettings.hdrToneMappingCompositorDescription' => 'Kaynağın HDR meta verilerini olduğu gibi iletip eşlemeyi masaüstü birleştiricisine bırakın.',
			'videoSettings.hdrToneMappingPlayer' => 'Oynatıcı',
			'videoSettings.hdrToneMappingPlayerDescription' => 'Oynatıcıda ekranın en yüksek parlaklığına göre eşleyin, ardından sonucu birleştiriciye bildirin.',
			'videoSettings.hdrToneMappingFailed' => 'HDR ton eşleme değiştirilemedi — önceki mod hâlâ etkin.',
			'videoSettings.audioOutput' => 'Ses Çıkışı',
			'videoSettings.performanceOverlay' => 'Performans Katmanı',
			'videoSettings.audioOutputStereo' => 'Stereo',
			'videoSettings.audioNormalization' => 'Ses Yüksekliğini Normalleştir',
			'videoSettings.audioNormalizationDisablesPassthrough' => 'Sesi PCM\'e çözer; bu açıkken doğrudan geçiş kapalıdır',
			'videoSettings.audioNormalizationStereoMix' => 'Sesi stereo karışıma çözer; bu açıkken doğrudan geçiş kapalıdır',
			'videoSettings.audioDownmix' => 'Stereo\'ya Dönüştür',
			'performanceOverlay.color' => 'Renk',
			'performanceOverlay.performance' => 'Performans',
			'performanceOverlay.buffer' => 'Arabellek',
			'performanceOverlay.app' => 'Uygulama',
			'performanceOverlay.decoder' => 'Çözücü',
			'performanceOverlay.rawDecoder' => 'Ham Çözücü',
			'performanceOverlay.tunneling' => 'Tünelleme',
			'performanceOverlay.passthrough' => 'Doğrudan geçiş',
			'performanceOverlay.aspect' => 'Oran',
			'performanceOverlay.rotation' => 'Döndürme',
			'performanceOverlay.dvSource' => 'DV Kaynağı',
			'performanceOverlay.dvPath' => 'DV Yolu',
			'performanceOverlay.p7Conversion' => 'P7 Dönüştürme',
			'performanceOverlay.sampleRate' => 'Örnekleme Hızı',
			'performanceOverlay.pixelFormat' => 'Piksel Biçimi',
			'performanceOverlay.hwFormat' => 'HW Biçimi',
			'performanceOverlay.matrix' => 'Matris',
			'performanceOverlay.primaries' => 'Ana Renkler',
			'performanceOverlay.transfer' => 'Aktarım',
			'performanceOverlay.renderFps' => 'İşleme FPS',
			'performanceOverlay.displayFps' => 'Ekran FPS',
			'performanceOverlay.avSync' => 'A/V Eşitleme',
			'performanceOverlay.dropped' => 'Kare Kaybı',
			'performanceOverlay.dvRpus' => 'DV RPU\'ları',
			'performanceOverlay.dvRpuAverage' => 'DV RPU Ort.',
			'performanceOverlay.dvSampleAverage' => 'DV Örnek Ort.',
			'performanceOverlay.maxLuma' => 'Maks Luma',
			'performanceOverlay.minLuma' => 'Min Luma',
			'performanceOverlay.maxCll' => 'MaxCLL',
			'performanceOverlay.maxFall' => 'MaxFALL',
			'performanceOverlay.cacheUsed' => 'Kullanılan Önbellek',
			'performanceOverlay.cacheLimit' => 'Önbellek Sınırı',
			'performanceOverlay.speed' => 'Hız',
			'performanceOverlay.player' => 'Oynatıcı',
			'performanceOverlay.memory' => 'Bellek',
			'performanceOverlay.uiFps' => 'Arayüz (UI) FPS',
			'performanceOverlay.fps' => 'FPS',
			'performanceOverlay.decoderAndroidHw' => 'Android Donanım',
			'performanceOverlay.decoderNvidiaHw' => 'NVIDIA Donanım',
			'performanceOverlay.decoderQualcommHw' => 'Qualcomm Donanım',
			'performanceOverlay.decoderMediatekHw' => 'MediaTek Donanım',
			'performanceOverlay.decoderExynosHw' => 'Exynos Donanım',
			'performanceOverlay.decoderSoftware' => 'Yazılım',
			'performanceOverlay.decoderHardware' => 'Donanım',
			'performanceOverlay.tunnelingActive' => 'Etkin',
			'performanceOverlay.dvRpuFailed' => ({required Object converted, required Object failures}) => '${converted} (${failures} başarısız)',
			'externalPlayer.title' => 'Harici Oynatıcı',
			'externalPlayer.useExternalPlayer' => 'Harici Oynatıcı Kullan',
			'externalPlayer.useExternalPlayerDescription' => 'Videoları başka bir uygulamada açın',
			'externalPlayer.selectPlayer' => 'Oynatıcı Seç',
			'externalPlayer.customPlayers' => 'Özel Oynatıcılar',
			'externalPlayer.systemDefault' => 'Sistem Varsayılanı',
			'externalPlayer.addCustomPlayer' => 'Özel Oynatıcı Ekle',
			'externalPlayer.playerName' => 'Oynatıcı Adı',
			'externalPlayer.playerNameHint' => 'Oynatıcım',
			'externalPlayer.playerCommand' => 'Komut',
			'externalPlayer.playerPackage' => 'Paket Adı',
			'externalPlayer.playerUrlScheme' => 'URL Şeması',
			'externalPlayer.off' => 'Kapalı',
			'externalPlayer.launchFailed' => 'Harici oynatıcı açılamadı',
			'externalPlayer.appNotInstalled' => ({required Object name}) => '${name} yüklü değil',
			'externalPlayer.playInExternalPlayer' => 'Harici Oynatıcıda Oynat',
			'metadataEdit.editMetadata' => 'Düzenle...',
			'metadataEdit.screenTitle' => 'Meta Verileri Düzenle',
			'metadataEdit.basicInfo' => 'Temel Bilgiler',
			'metadataEdit.artwork' => 'Görseller',
			'metadataEdit.title' => 'Başlık',
			'metadataEdit.sortTitle' => 'Sıralama Başlığı',
			'metadataEdit.originalTitle' => 'Orijinal Başlık',
			'metadataEdit.releaseDate' => 'Yayınlanma Tarihi',
			'metadataEdit.contentRating' => 'İçerik Derecelendirmesi',
			'metadataEdit.studio' => 'Stüdyo',
			'metadataEdit.tagline' => 'Slogan',
			'metadataEdit.summary' => 'Özet',
			'metadataEdit.poster' => 'Afiş',
			'metadataEdit.background' => 'Arka Plan',
			'metadataEdit.logo' => 'Logo',
			'metadataEdit.squareArt' => 'Kare Görsel',
			'metadataEdit.selectPoster' => 'Afiş Seç',
			'metadataEdit.selectBackground' => 'Arka Plan Seç',
			'metadataEdit.selectLogo' => 'Logo Seç',
			'metadataEdit.selectSquareArt' => 'Kare Görsel Seç',
			'metadataEdit.fromUrl' => 'URL\'den',
			'metadataEdit.uploadFile' => 'Dosya Yükle',
			'metadataEdit.enterImageUrl' => 'Görsel URL\'si girin',
			'metadataEdit.imageUrl' => 'Görsel URL\'si',
			'metadataEdit.metadataUpdated' => 'Meta veriler güncellendi',
			'metadataEdit.metadataUpdateFailed' => 'Meta veriler güncellenemedi',
			'metadataEdit.artworkUpdated' => 'Görseller güncellendi',
			'metadataEdit.artworkUpdateFailed' => 'Görseller güncellenemedi',
			'metadataEdit.noArtworkAvailable' => 'Görsel bulunmuyor',
			'metadataEdit.artworkOption' => ({required Object index}) => 'Görsel seçeneği ${index}',
			'metadataEdit.selectedArtworkOption' => ({required Object index}) => 'Görsel seçeneği ${index}, seçildi',
			'metadataEdit.notSet' => 'Ayarlanmadı',
			'metadataEdit.tags' => 'Etiketler',
			'metadataEdit.addTag' => 'Etiket ekle',
			'metadataEdit.genre' => 'Tür',
			'metadataEdit.director' => 'Yönetmen',
			'metadataEdit.writer' => 'Yazar',
			'metadataEdit.producer' => 'Yapımcı',
			'metadataEdit.country' => 'Ülke',
			'metadataEdit.label' => 'Etiket',
			'metadataEdit.quickTag' => 'Hızlı etiket...',
			'seerr.title' => 'Seerr',
			'seerr.connectTitle' => 'Seerr Bağla',
			'seerr.serverUrl' => 'Sunucu URL\'si',
			'seerr.serverUrlHelper' => 'Seerr örneğinizin adresi',
			'seerr.checkServer' => 'Devam Et',
			'seerr.signInWithJellyfin' => 'Jellyfin ile Giriş Yap',
			'seerr.signInWithEmby' => 'Emby ile Giriş Yap',
			'seerr.signInWithLocal' => 'Yerel hesap kullan',
			'seerr.email' => 'E-posta',
			'seerr.noSignInMethods' => 'Bu Seerr örneği Plezy\'nin desteklediği bir giriş yöntemi sunmuyor.',
			'seerr.instance' => 'Örnek (Instance)',
			'seerr.disconnectConfirm' => 'Seerr bağlantısı kesilsin mi?',
			'seerr.disconnectConfirmBody' => 'Plezy bu Seerr örneğini unutacak. İstediğiniz zaman yeniden bağlanabilirsiniz.',
			'seerr.request' => 'İstek Gönder',
			'seerr.request4k' => '4K İstek Gönder',
			'seerr.seasons' => 'Sezonlar',
			'seerr.allSeasons' => 'Tüm sezonlar',
			'seerr.advancedOptions' => 'Gelişmiş',
			'seerr.destinationServer' => 'Hedef sunucu',
			'seerr.qualityProfile' => 'Kalite profili',
			'seerr.rootFolder' => 'Kök klasör',
			'seerr.languageProfile' => 'Dil profili',
			'seerr.tags' => 'Etiketler',
			'seerr.noTags' => 'Etiket yok',
			'seerr.defaultOption' => ({required Object name}) => '${name} (Varsayılan)',
			'seerr.animeNote' => 'Bu dizi bir anime.',
			'seerr.requestSubmitted' => 'İstek gönderildi',
			'seerr.requestFailed' => ({required Object error}) => 'İstek başarısız oldu: ${error}',
			'seerr.requestsLoadFailed' => 'İstek seçenekleri yüklenemedi',
			'seerr.nothingToRequest' => 'Her şey zaten mevcut veya istendi.',
			'seerr.statusAvailable' => 'Mevcut',
			'seerr.statusPartiallyAvailable' => 'Kısmen mevcut',
			'seerr.statusRequested' => 'İstendi',
			'seerr.statusProcessing' => 'İşleniyor',
			'seerr.statusBlocklisted' => 'Engelleme listesinde',
			'seerr.couldNotReach' => ({required Object url, required Object error}) => '${url} adresine ulaşılamadı: ${error}',
			'seerr.noInstanceAtUrl' => ({required Object url, required Object status}) => '${url} adresinde Seerr örneği bulunamadı (HTTP ${status})',
			'seerr.behindAuthProxy' => 'Seerr yerine kimlik doğrulayan bir ters proxy (SSO veya HTTP kimlik doğrulaması) yanıt verdi. Plezy bunun üzerinden giriş yapamaz: bu uygulama için Seerr\'in /api/v1 yolunun proxy\'yi atlamasına izin verin veya Seerr\'e doğrudan ulaşan bir adres kullanın.',
			'seerr.invalidUrl' => 'https://seerr.example.com gibi bir sunucu adresi girin',
			'seerr.quickConnectUnsupported' => 'Bu Seerr örneği Quick Connect\'i desteklemiyor. Seerr 3.4 veya daha yenisini gerektiriyor.',
			'seerr.notInitialized' => 'Bu Seerr örneği ilk çalıştırma kurulumunu tamamlamadı',
			'seerr.noStoredCredentials' => 'Yeniden giriş yapmak için kullanılabilir kayıtlı kimlik bilgisi yok',
			'seerr.signInRejected' => 'Giriş reddedildi',
			'seerr.noSessionCookie' => 'Seerr bir oturum çerezi oluşturmadı',
			'seerr.freshCookieRejected' => 'Seerr yeni oturum çerezini reddetti',
			'seerr.noUserInformation' => 'Seerr kullanıcı bilgilerini döndürmedi',
			'seerr.sessionRejectedAfterReauth' => 'Yeniden giriş yapıldıktan sonra oturum reddedildi',
			'seerr.permissionDenied' => 'Seerr bu eylemi reddetti: hesabınız artık gerekli izne sahip değil',
			'seerr.permissionRevoked' => 'Bunu isteme izniniz artık yok',
			'services.title' => 'Servisler',
			'services.hubSubtitle' => 'Yeni başlıklar iste ve entegrasyonları bağla.',
			'services.integrations' => 'Entegrasyonlar',
			'services.notConnected' => 'Bağlı değil',
			'services.connectedAs' => ({required Object username}) => '@${username} olarak bağlandı',
			'services.names.seerr' => 'Seerr',
			'addServer.addMediaBrowserTitle' => ({required Object product}) => '${product} sunucusu ekle',
			'addServer.serverUrls' => 'Sunucu URL\'leri',
			'addServer.serverUrlsHelper' => 'Virgülle ayrılmış birden fazla URL\'ye izin verilir.',
			'addServer.findServer' => 'Sunucu bul',
			'addServer.searchingLocalMediaBrowserServers' => ({required Object product}) => 'Yerel ${product} sunucuları aranıyor...',
			'addServer.localMediaBrowserServers' => ({required Object product}) => 'Yerel ${product} sunucuları',
			'addServer.username' => 'Kullanıcı adı',
			'addServer.password' => 'Şifre',
			'addServer.signIn' => 'Giriş Yap',
			'addServer.change' => 'Değiştir',
			'addServer.required' => 'Gerekli',
			'addServer.couldNotReachServer' => ({required Object error}) => 'Sunucuya ulaşılamadı: ${error}',
			'addServer.signInFailed' => ({required Object error}) => 'Giriş başarısız: ${error}',
			'addServer.quickConnectFailed' => ({required Object error}) => 'Hızlı Bağlantı başarısız: ${error}',
			'addServer.enterMediaBrowserUrlError' => ({required Object product}) => '${product} sunucu URL\'nizi girin',
			'addServer.addConnectionTitle' => 'Bağlantı ekle',
			'addServer.addConnectionTitleScoped' => ({required Object name}) => '${name} profiline ekle',
			'addServer.connectToMediaBrowserCard' => ({required Object product}) => '${product} ile Bağlan',
			'addServer.connectToMediaBrowserCardSubtitle' => 'Sunucu URL\'nizi, kullanıcı adınızı ve şifrenizi girin.',
			'addServer.connectToMediaBrowserCardSubtitleScoped' => ({required Object product, required Object name}) => '${product} sunucunuza giriş yapın. ${name} profiline bağlanır.',
			'addServer.borrowFromAnotherProfile' => 'Başka bir profilden ödünç al',
			'addServer.borrowFromAnotherProfileSubtitle' => 'Başka bir profilin bağlantısını yeniden kullanın. PIN korumalı profiller bir PIN gerektirir.',
			'addServer.invalidCredentials' => 'Geçersiz kullanıcı adı veya şifre',
			'addServer.authResponseNotJson' => 'Kimlik doğrulama yanıtı geçerli bir JSON değildi',
			'addServer.authResponseIncomplete' => 'Sunucudan gelen oturum açma yanıtı eksikti',
			'addServer.quickConnectRejected' => 'Quick Connect sunucu tarafından reddedildi',
			'addServer.quickConnectNotJson' => 'Quick Connect yanıtı geçerli bir JSON değildi',
			'addServer.quickConnectMissingFields' => 'Quick Connect yanıtında kod veya gizli anahtar eksik',
			'addServer.quickConnectPollRejected' => 'Quick Connect yoklaması sunucu tarafından reddedildi',
			'addServer.serverTimedOut' => 'Sunucu zamanında yanıt vermedi',
			'addServer.responseNotJson' => 'Sunucu yanıtı geçerli bir JSON değildi',
			'addServer.responseMissingIdentity' => ({required Object product}) => 'Yanıtta kimlik veya sunucu adı eksik — bu bir ${product} sunucusu mu?',
			'addServer.embyNotSupported' => ({required Object product}) => 'Bu bir Emby sunucusu. Plezy yalnızca ${product} sunucularına bağlanır.',
			'addServer.probeFailed' => ({required Object error}) => 'Sunucuya ulaşılamadı: ${error}',
			'addServer.enterAtLeastOneUrl' => ({required Object product}) => 'En az bir ${product} sunucu URL\'si girin',
			'addServer.noReachableServer' => ({required Object product}) => 'Ulaşılabilir ${product} sunucusu bulunamadı',
			'addServer.urlsPointToDifferentServers' => ({required Object product}) => 'Bu URL\'ler farklı ${product} sunucularını gösteriyor',
			'addServer.urlDoesNotMatchServer' => ({required Object product}) => 'Bu URL, ${product} sunucusuyla eşleşmiyor',
			'addServer.redirectUnsupported' => 'Sunucu desteklenmeyen bir URL\'ye yönlendirdi',
			'addServer.redirectDifferentHost' => ({required Object product}) => 'Sunucu farklı bir ana makineye yönlendirdi. Nihai ${product} URL\'sini doğrudan girin.',
			'addServer.redirectInsecure' => 'Sunucu HTTPS\'den güvenli olmayan bir URL\'ye yönlendirdi',
			'addServer.redirectUnsupportedEnterFinal' => ({required Object product}) => 'Sunucu desteklenmeyen bir URL\'ye yönlendirdi. Nihai ${product} URL\'sini doğrudan girin.',
			'remoteVoice.title' => 'Kumandayla sesli arama',
			'remoteVoice.description' => 'TV kumandasının mikrofon düğmesi için konuşma tanıma',
			'remoteVoice.engine' => 'Yerleşik konuşma tanıma',
			'remoteVoice.engineNotDownloaded' => ({required Object size}) => 'Henüz indirilmedi (${size} MB). Bir TV kumandası bağlandığında kendiliğinden iner',
			'remoteVoice.engineDownloading' => ({required Object percent}) => 'İndiriliyor… %${percent}',
			'remoteVoice.engineReady' => 'İndirildi. Kumandanın mikrofonu kullanıldığında başlar',
			'remoteVoice.engineStarting' => 'Başlatılıyor…',
			'remoteVoice.engineRunning' => 'Çalışıyor',
			'remoteVoice.engineFailed' => 'Çalışmıyor. Yeniden denemek için dokunun; ayrıntılar günlüklerde',
			'remoteVoice.engineCertificates' => 'İndirilemiyor: Windows sertifika listesi güncel değil. Windows Update\'i çalıştırıp yeniden deneyin',
			'remoteVoice.engineNeedsRuntime' => 'Başlatılamıyor: Microsoft Visual C++ çalışma zamanı gerekli',
			'remoteVoice.engineNotUsed' => 'Kullanılmıyor: aşağıda bir konuşma sunucusu adresi ayarlı',
			'remoteVoice.downloadFailed' => 'Konuşma tanıma indirilemedi',
			'remoteVoice.removeTitle' => 'Konuşma tanıma silinsin mi?',
			'remoteVoice.removeMessage' => 'Bir dahaki sefere bir TV kumandası bağlandığında yeniden iner.',
			'remoteVoice.model' => 'Konuşma modeli',
			'remoteVoice.modelStandard' => ({required Object size}) => 'Standart (${size} MB)',
			'remoteVoice.modelStandardHint' => 'Hızlı, çoğu başlık için yeterli',
			'remoteVoice.modelAccurate' => ({required Object size}) => 'Daha doğru (${size} MB)',
			'remoteVoice.modelAccurateHint' => 'Alışılmadık adlarda daha iyi, biraz daha yavaş',
			'remoteVoice.server' => 'Konuşma sunucusu adresi',
			'remoteVoice.serverAutomatic' => 'Otomatik: yerleşik tanıma ya da çalışıyorsa OpenWhispr',
			'remoteVoice.serverHint' => 'http://127.0.0.1:8178/inference',
			'remoteVoice.serverInvalid' => 'http:// veya https:// ile başlayan bir adres girin',
			'receiverVolume.title' => 'Alıcı ses düzeyi',
			'receiverVolume.description' => 'Kumandanın ses tuşlarını bir Onkyo veya Integra alıcıya gönder',
			'receiverVolume.keysTarget' => 'Ses tuşları şunu kontrol eder',
			'receiverVolume.targetWindows' => 'Windows ses düzeyi',
			'receiverVolume.targetWindowsHint' => 'Windows masaüstü yokken (ev sineması kiosku) Plezy Windows ses düzeyini kendisi değiştirir',
			'receiverVolume.keepWindowsFull' => 'Windows ses düzeyini %100\'de tut',
			'receiverVolume.keepWindowsFullHint' => 'Plezy başladığında bilgisayarın ses düzeyini %100 yapar ve düşerse geri getirir. Ev sineması bilgisayarında açın; diğer bilgisayarlarda kapalı bırakın.',
			'receiverVolume.targetReceiver' => 'Onkyo veya Integra alıcı',
			'receiverVolume.enableHint' => 'Ses +, Ses - ve Sessiz, Windows yerine alıcıyı kontrol eder',
			'receiverVolume.address' => 'Alıcı adresi',
			'receiverVolume.addressHint' => 'IP adresi veya ad, ör. 192.168.1.50',
			'receiverVolume.addressNotSet' => 'Ayarlanmadı',
			'receiverVolume.addressInvalid' => 'http:// olmadan bir IP adresi veya ad girin',
			'receiverVolume.port' => 'Bağlantı noktası',
			'receiverVolume.find' => 'Alıcıyı bul',
			'receiverVolume.findHint' => 'Bu ağda Onkyo ve Integra alıcıları ara',
			'receiverVolume.searching' => 'Aranıyor…',
			'receiverVolume.noneFound' => 'Hiçbir alıcı yanıt vermedi',
			'receiverVolume.pickTitle' => 'Bir alıcı seçin',
			'receiverVolume.test' => 'Test et',
			'receiverVolume.testHint' => 'Alıcıdan ses düzeyini iste',
			'receiverVolume.testOk' => ({required Object volume}) => 'Alıcıya ulaşıldı, ses ${volume}',
			'receiverVolume.testMuted' => 'Alıcıya ulaşıldı, sessiz',
			'receiverVolume.unreachable' => 'Alıcıya ulaşılamadı',
			'receiverVolume.muted' => 'Sessiz',
			'receiverVolume.badgeLabel' => ({required Object volume}) => 'Alıcı ses düzeyi ${volume}',
			'receiverVolume.windowsBadgeLabel' => ({required Object volume}) => 'Windows ses düzeyi ${volume}',
			'receiverVolume.maxVolume' => 'Maksimum ses',
			'receiverVolume.maxVolumeHint' => ({required Object volume}) => 'Plezy alıcının sesini asla ${volume} üzerine çıkarmaz',
			'receiverVolume.atMax' => ({required Object volume}) => '${volume} (maks.)',
			'receiverVolume.receiverControls' => 'Alıcıdan ayarlanır',
			'pictureTuning.settingTitle' => 'Gelişmiş görüntü',
			'pictureTuning.settingDescription' => 'Oynatıcıya görüntü ayarı ekler: gpu-next için ton eşleme ve çıkış ayarları',
			'pictureTuning.title' => 'Görüntü ayarı',
			'pictureTuning.preset' => 'Ön ayar',
			'pictureTuning.notSet' => 'Varsayılan',
			'pictureTuning.groups.output' => 'Çıkış',
			'pictureTuning.groups.toneCurve' => 'Ton eğrisi',
			'pictureTuning.groups.sceneMeasuring' => 'Sahne ölçümü',
			'pictureTuning.groups.contrast' => 'Kontrast',
			'pictureTuning.groups.colour' => 'Renk',
			'pictureTuning.groups.cleanUp' => 'Temizleme',
			'pictureTuning.groups.basic' => 'Temel',
			'pictureTuning.rows.targetPeak' => 'Hedef tepe',
			'pictureTuning.rows.targetContrast' => 'Hedef kontrast',
			'pictureTuning.rows.targetPrim' => 'Hedef renkler',
			'pictureTuning.rows.targetTrc' => 'Hedef gama',
			'pictureTuning.rows.toneMapping' => 'Eğri',
			'pictureTuning.rows.toneMappingParam' => 'Eğri gücü',
			'pictureTuning.rows.hdrComputePeak' => 'Her sahneyi ölç',
			'pictureTuning.rows.hdrPeakPercentile' => 'Tepe yüzdeliği',
			'pictureTuning.rows.hdrPeakDecayRate' => 'Tepe yumuşatma',
			'pictureTuning.rows.hdrSceneThresholdLow' => 'Sahne geçişi, alt',
			'pictureTuning.rows.hdrSceneThresholdHigh' => 'Sahne geçişi, üst',
			'pictureTuning.rows.hdrContrastRecovery' => 'Kontrast kurtarma',
			'pictureTuning.rows.hdrContrastSmoothness' => 'Kurtarma yumuşaklığı',
			'pictureTuning.rows.gamutMappingMode' => 'Gamut eşleme',
			'pictureTuning.rows.deband' => 'Debanding',
			'pictureTuning.rows.debandIterations' => 'Debanding geçişleri',
			'pictureTuning.rows.debandThreshold' => 'Debanding gücü',
			'pictureTuning.rows.brightness' => 'Parlaklık',
			'pictureTuning.rows.contrast' => 'Kontrast',
			'pictureTuning.rows.saturation' => 'Doygunluk',
			'pictureTuning.rows.gamma' => 'Gama',
			'pictureTuning.typeSdr' => 'SDR',
			'pictureTuning.typeHdr' => 'HDR10',
			'pictureTuning.typeHdr10Plus' => 'HDR10+',
			'pictureTuning.typeDolbyVision' => 'Dolby Vision',
			'pictureTuning.waiting' => 'Görüntü bekleniyor…',
			'pictureTuning.mastered' => ({required Object nits}) => '${nits} nit ile masterlandı',
			'pictureTuning.maxCll' => ({required Object value}) => 'MaxCLL ${value}',
			'pictureTuning.outputHdr' => 'Çıkış: HDR',
			'pictureTuning.outputSdr' => 'Çıkış: SDR',
			'pictureTuning.hdrHintNote' => 'Windows HDR açık, bu yüzden hedef renkler ve gama yalnızca ipucudur',
			'pictureTuning.gpuPerFrame' => 'Kare başına GPU',
			'pictureTuning.gpuTime' => ({required Object used, required Object budget}) => '${used} ms / ${budget} ms',
			'pictureTuning.tooHeavy' => 'Kareler düşüyor. Bu ayarlar bu bilgisayar için fazla ağır olabilir.',
			'pictureTuning.compare' => 'A/B karşılaştır',
			'pictureTuning.showingEdits' => 'Gösterilen: değişiklikleriniz (A)',
			'pictureTuning.showingSaved' => 'Gösterilen: kayıtlı görünüm (B)',
			'pictureTuning.showCurve' => 'Eğriyi göster',
			'pictureTuning.save' => 'Kaydet',
			'pictureTuning.saveAs' => 'Farklı kaydet…',
			'pictureTuning.saveForFilm' => 'Bu film için kaydet',
			'pictureTuning.forgetFilm' => 'Bu filmin ayarlarını unut',
			'pictureTuning.filmHasOwn' => 'Bu filmin kendi ayarları var',
			'pictureTuning.savedForFilm' => 'Bu film için kaydedildi',
			'pictureTuning.forgotFilm' => 'Bu filmin ayarları unutuldu',
			'pictureTuning.saveAsTitle' => 'Yeni ön ayar olarak kaydet',
			'pictureTuning.presetName' => 'Ön ayar adı',
			'pictureTuning.reset' => 'Sıfırla',
			'pictureTuning.saved' => ({required Object name}) => '${name} içine kaydedildi',
			'pictureTuning.okResetsHint' => 'Bir sayıda OK onu varsayılana döndürür',
			'pictureTuning.mostUseful' => 'En kullanışlı',
			'pictureTuning.advanced' => 'Gelişmiş',
			'pictureTuning.help.preset' => 'Kaydettiğin görünümler. Sol veya sağ değiştirir; gösterilen bu türdeki her filmde kullanılır.',
			'pictureTuning.help.targetPeak' => 'Ekranının beyazının ne kadar parlak olduğu, nit cinsinden. HDR parlak noktaları bunun altına sığdırılır. Kalibrasyon bunu ayarlar; yoksa auto ile başla.',
			'pictureTuning.help.targetContrast' => 'Ekranının kontrastı (beyaz bölü siyah). Karanlık sahnelerin gölge ayrıntısını korumasına yardım eder. Kalibrasyon ayarlar; yoksa auto bırak.',
			'pictureTuning.help.targetPrim' => 'Plezy\'nin gönderdiği renk aralığı. Projektörün Color Space ayarıyla eşle (BT.709 veya BT.2020); yalnızca farklıysa ayarla.',
			'pictureTuning.help.targetTrc' => 'Plezy\'nin gönderdiği gama eğrisi. Projektörün Gamma Correction ayarıyla eşle; karanlık oda için 2.4 veya BT.1886 uygundur.',
			'pictureTuning.help.toneMapping' => 'HDR parlaklığının ekranın gösterebileceğine nasıl sıkıştırıldığı. Spline (auto) iyi bir başlangıç; bt.2446a biraz daha parlak görünür.',
			'pictureTuning.help.toneMappingParam' => 'Seçilen eğriyi ince ayarlar; etkisi eğriye bağlıdır. Bir eğri neredeyse uymuyorsa default bırak.',
			'pictureTuning.help.hdrComputePeak' => 'Her sahnenin gerçekte ne kadar parlak olduğunu ölçer, böylece karanlık filmler boşuna sıkıştırılmaz. Yes genelde daha iyi görünür, biraz GPU harcar.',
			'pictureTuning.help.hdrPeakPercentile' => 'Ölçerken en parlak noktaları yok sayar, böylece tek bir lamba tüm görüntüyü karartmaz. 99.995 iyi bir başlangıç.',
			'pictureTuning.help.hdrPeakDecayRate' => 'Ölçülen parlaklığın filmi ne kadar hızlı izlediği. Yüksek daha yumuşak ama yavaş; 20 civarı iyi bir başlangıç.',
			'pictureTuning.help.hdrSceneThresholdLow' => 'Bundan küçük (dB) parlaklık değişimleri yavaşça izlenir. Düşük daha erken tepki verir; varsayılan 1.',
			'pictureTuning.help.hdrSceneThresholdHigh' => 'Bundan büyük (dB) değişimler sahne geçişi sayılır ve hemen izlenir. Varsayılan 3.',
			'pictureTuning.help.hdrContrastRecovery' => 'Ton eşlemenin parlak alanlarda düzleştirdiği ince ayrıntıyı geri getirir. 0 kapalı; 0.3 dene. Çok yüksek aşırı keskin görünür.',
			'pictureTuning.help.hdrContrastSmoothness' => 'Kontrast geri kazanımının ne kadar geniş alanda çalıştığı. Yüksek daha yumuşak; varsayılan 3.5.',
			'pictureTuning.help.gamutMappingMode' => 'Ekranın gösterebileceğinden zengin renklere ne olduğu. Perceptual (auto) doğal tutar; warn aralık dışı alanları işaretler.',
			'pictureTuning.help.deband' => 'Gökyüzü ve gölgelerdeki renk bantlarını yumuşatır. Bant görürsen aç; biraz GPU harcar.',
			'pictureTuning.help.debandIterations' => 'Debanding\'in kaç geçiş yaptığı. Fazlası daha güçlü ve yavaş; 1 ile 4 yeterli.',
			'pictureTuning.help.debandThreshold' => 'Debanding\'in gücü. Çok yüksek ayrıntıyı bulanıklaştırır; olağan başlangıç 48.',
			'pictureTuning.help.brightness' => 'Görüntünün karanlık kısımlarını açar veya koyulaştırır. Önce siyahı projektörde ayarla, bunu küçük rötuşlar için kullan; 0 nötr.',
			'pictureTuning.help.contrast' => 'Karanlık ile aydınlık arasındaki farkı açar veya daraltır. Yalnızca küçük değişiklikler; 0 nötr.',
			'pictureTuning.help.saturation' => 'Renklerin ne kadar güçlü göründüğü. 0 nötr; küçük adımlarla değiştir.',
			'pictureTuning.help.gamma' => 'Siyahı veya beyazı kaydırmadan ara tonları açar veya koyulaştırır. 0 nötr.',
			'pictureTuning.projector.pictureMode' => 'Görüntü modu',
			'pictureTuning.projector.filmPictureMode' => 'Bu film için görüntü modu',
			'pictureTuning.projector.calibrationApplied' => 'Kalibrasyon uygulandı',
			'pictureTuning.projector.notCalibrated' => 'Kalibre edilmedi – düzeltme yok',
			'pictureTuning.projector.needsHomeAssistant' => 'Home Assistant gerekli – görüntü modu değişmedi',
			'pictureTuning.projector.rowLabel' => 'Projektör görüntü modu',
			'pictureTuning.projector.help' => 'Projektörün görüntü modunu Home Assistant ile değiştirir; o modun kalibrasyonu da gelir. "Bu film için kaydet" modu bu film için saklar ve bitince geri döner.',
			'calibration.settingTitle' => 'Projektörü kalibre et',
			'calibration.settingDescription' => 'Ekranı USB ölçerle ölç ve görüntüyü düzelt',
			'calibration.calibrate' => 'Kalibre et',
			'calibration.title' => 'Görüntüyü kalibre et',
			'calibration.subtitle' => 'Plezy test alanlarını film yolundan gösterir ve ölçerinizi okur.',
			'calibration.meter' => 'Ölçer',
			'calibration.meterSearching' => 'Ölçerler aranıyor…',
			'calibration.meterNone' => 'Ölçer bulunamadı',
			'calibration.meterAfterDownload' => 'ArgyllCMS indirilince bulunur',
			'calibration.meterSimulated' => 'Benzetilmiş ölçer (geliştirici)',
			'calibration.correction' => 'Düzeltme',
			'calibration.correctionDefault' => 'Ölçer varsayılanı',
			'calibration.patchSet' => 'Test seti',
			'calibration.setQuick' => 'Hızlı',
			'calibration.setFull' => 'Tam',
			'calibration.setSummary' => ({required Object name, required Object count, required Object minutes}) => '${name} · ${count} alan · ~${minutes} dk',
			'calibration.start' => 'Başlat',
			'calibration.findMeters' => 'Ölçer bul',
			'calibration.cancel' => 'İptal',
			'calibration.beforeYouStart' => 'Başlamadan önce',
			'calibration.tipTripod' => 'Ölçer ana koltukta tripod üzerinde, ekranın ortasına bakıyor',
			'calibration.tipDark' => 'Oda karanlık',
			'calibration.tipWarm' => 'Projektör en az 30 dakikadır açık',
			'calibration.tipProjector' => 'Projektörde: görüntü iyileştirmeleri ve Dynamic Control (lazer karartma) kapalı',
			'calibration.toolReady' => 'ArgyllCMS hazır',
			'calibration.toolMissing' => ({required Object mb}) => 'ArgyllCMS argyllcms.com\'dan indirilecek (${mb} MB)',
			'calibration.toolDownloading' => ({required Object percent}) => 'ArgyllCMS indiriliyor… %${percent}',
			'calibration.certificates' => 'ArgyllCMS indirilemiyor: Windows sertifika listesi güncel değil. Windows Update\'i çalıştırıp yeniden deneyin',
			'calibration.lastCalibration' => 'Son kalibrasyon',
			'calibration.lastSummary' => ({required Object date, required Object deltaE, required Object nits}) => '${date} · ort. ΔE ${deltaE} · beyaz ${nits} nit',
			'calibration.noneYet' => 'Henüz yok',
			'calibration.aimChecking' => 'Nişan kontrolü: alan boyutu bulunuyor…',
			'calibration.aimPassed' => ({required Object percent}) => 'Nişan tamam · alan boyutu %${percent}',
			'calibration.aimUnsteady' => 'Ölçümler oynuyor: tripodu kontrol edin',
			'calibration.aimDim' => 'Çok az ışık: ölçer ekrana bakıyor mu?',
			'calibration.patchOf' => ({required Object index, required Object count}) => 'Alan ${index} / ${count}',
			'calibration.timeLeft' => ({required Object minutes}) => '~${minutes} dk kaldı',
			'calibration.backCancels' => 'Geri = iptal',
			'calibration.patchWhite' => 'Beyaz',
			'calibration.patchBlack' => 'Siyah',
			'calibration.patchGrey' => ({required Object percent}) => 'Gri %${percent}',
			'calibration.patchRed' => ({required Object percent}) => 'Kırmızı %${percent}',
			'calibration.patchGreen' => ({required Object percent}) => 'Yeşil %${percent}',
			'calibration.patchBlue' => ({required Object percent}) => 'Mavi %${percent}',
			'calibration.patchCyan' => 'Camgöbeği',
			'calibration.patchMagenta' => 'Eflatun',
			'calibration.patchYellow' => 'Sarı',
			'calibration.patchColour' => ({required Object index}) => 'Renk ${index}',
			'calibration.resultTitle' => 'Kalibrasyon bitti',
			'calibration.resultSub' => ({required Object meter, required Object target, required Object count, required Object minutes}) => '${meter} · ${target} · ${count} alan · ${minutes} dk',
			'calibration.greyError' => 'Gri ölçek hatası (ΔE)',
			_ => null,
		} ?? switch (path) {
			'calibration.gammaChart' => 'Gama',
			'calibration.measured' => 'Ölçülen',
			'calibration.before' => 'önce',
			'calibration.after' => 'sonra',
			'calibration.afterPending' => 'sonra: Doğrula\'ya basın',
			'calibration.white' => 'Beyaz',
			'calibration.black' => 'Siyah',
			'calibration.contrast' => 'Kontrast',
			'calibration.avgGreys' => 'Ort. ΔE gri',
			'calibration.avgColours' => 'Ort. ΔE renk',
			'calibration.maxError' => 'Maks. ΔE',
			'calibration.goesInto' => ({required Object name}) => '“${name}” ön ayarına gider',
			'calibration.lutFile' => 'Düzeltme LUT\'u',
			'calibration.nits' => ({required Object value}) => '${value} nit',
			'calibration.use' => 'Bu kalibrasyonu kullan',
			'calibration.verify' => 'Doğrula',
			'calibration.discard' => 'Vazgeç',
			'calibration.stopped' => ({required Object error}) => 'Kalibrasyon durdu: ${error}',
			'calibration.noModel' => 'Ölçümler ekranı tanımlayamıyor. Ölçerin nereye baktığını kontrol edip yeniden deneyin.',
			'calibration.checklist.subtitle' => 'Her maddeyi işaretlemek için OK\'a bas. Plezy hatırlar, bir dahaki sefere tek basış yeter.',
			'calibration.checklist.groupProjector' => 'Projektör',
			'calibration.checklist.groupRoom' => 'Oda ve Plezy',
			'calibration.checklist.meterTitle' => 'Ölçeri tak ve X-Rite veya Calibrite uygulamalarını kapat',
			'calibration.checklist.meterWhy' => 'Ölçeri aynı anda yalnızca bir program kullanabilir.',
			'calibration.checklist.meterFound' => ({required Object name}) => 'Bulundu: ${name}',
			'calibration.checklist.meterToolFirst' => ({required Object mb}) => 'Yeniden denetle önce ArgyllCMS\'i (${mb} MB) indirir',
			'calibration.checklist.checkAgain' => 'Yeniden denetle',
			'calibration.checklist.tripodWhy' => 'Ölçer ekranı senin gördüğün gibi görmeli. Gölge düşürmemesi için ışık hüzmesinin dışında tut.',
			'calibration.checklist.warmWhy' => 'Lazer ısınırken parlaklık ve renk kayar.',
			'calibration.checklist.presetTitle' => 'Film izlediğin görüntü modunu seç',
			'calibration.checklist.presetWhy' => 'Bir kalibrasyon yalnızca ölçüldüğü moda uyar. Reference iyi bir başlangıçtır. Ölçüm bitene kadar değiştirmeyin.',
			'calibration.checklist.dynamicTitle' => 'Lazer karartma kapalı',
			'calibration.checklist.dynamicWhy' => 'Dynamic Control parlaklığı kendisi değiştirir, ölçümler yanlış olur.',
			'calibration.checklist.dynamicHaWaiting' => 'Home Assistant\'tan kapatması isteniyor…',
			'calibration.checklist.dynamicHaOff' => 'Kapalı - Home Assistant ayarladı',
			'calibration.checklist.dynamicHaNotOff' => ({required Object value}) => 'Home Assistant ${value} diyor: projektör menüsünde Off yapın',
			'calibration.checklist.dynamicHaNoAnswer' => 'Home Assistant yanıt vermedi: projektör menüsünden ayarlayın',
			'calibration.checklist.enhancersTitle' => 'Görüntü iyileştiriciler kapalı',
			'calibration.checklist.enhancersWhy' => 'Test alanlarını değiştirirler, Plezy yanlış şeyi düzeltir.',
			'calibration.checklist.colourTempTitle' => 'Renk sıcaklığı D65',
			'calibration.checklist.colourTempWhy' => 'D65 filmlerin yapıldığı beyazdır.',
			'calibration.checklist.spaceTitle' => ({required Object space, required Object gamma}) => 'Renk alanı ${space}, gama ${gamma}',
			'calibration.checklist.spaceWhy' => 'Sonra seçeceğin hedefle eşleşmeli. Başka hedef seçersen bunları değiştir.',
			'calibration.checklist.darkWhy' => 'Ekrana düşen ışık siyahın fazla açık ölçülmesine yol açar.',
			'calibration.checklist.hdrTitle' => ({required Object state}) => 'Plezy HDR çıkışı: ${state}',
			'calibration.checklist.hdrWhy' => 'Filmlerin oynatıldığı ayarla ölç. Ayarlar › Video oynatma bölümünden değiştir.',
			'calibration.checklist.hdrOn' => 'açık',
			'calibration.checklist.hdrOff' => 'kapalı',
			'calibration.checklist.ticked' => ({required Object count, required Object done}) => '${count} maddeden ${done} tamam',
			'calibration.checklist.continueAction' => 'Devam',
			'calibration.checklist.sonyMenu' => ({required Object path}) => 'Sony menüsü: ${path}',
			'calibration.checklist.dynamicHaOnContinue' => 'Devam\'a bastığınızda Home Assistant bunu kapatır',
			'calibration.useAnyway' => 'Yine de kullan',
			'calibration.checks.title' => 'Kontroller',
			'calibration.checks.ok' => 'Sorun bulunamadı. Düzeltme kullanılabilir.',
			'calibration.checks.afterWorse' => ({required Object before, required Object after}) => 'Düzeltme grileri kötüleştirdi (${before} → ${after}). Kullanmayın.',
			'calibration.checks.afterHigh' => ({required Object value}) => 'Düzeltmeyle bile griler çok sapıyor (ortalama ${value}). Kurulumda bir sorun var.',
			'calibration.checks.blackHigh' => ({required Object black, required Object contrast}) => 'Siyah ${black} cd/m² ölçüldü (kontrast ${contrast} : 1). Oda karanlık mı, ölçer ekrana düz mü dayalı, ekran kartı tam aralıkta mı?',
			'calibration.checks.greysNotRising' => 'Bazı griler alttaki adımdan daha koyu ölçüldü: ölçümler kararsızdı.',
			'calibration.checks.primaryOutside' => 'Bir ana renk görünür renklerin dışında çıktı: ölçer yanlış okudu.',
			'calibration.checks.notVerified' => 'Düzeltme açıkken kontrol edilmedi. Kullanmadan önce Doğrula\'yı çalıştırın.',
			'calibration.checks.whiteOff' => ({required Object kelvin}) => 'Düzeltmeden önce beyaz D65\'ten uzaktı (${kelvin} K).',
			'calibration.report.gamutTitle' => 'Renk aralığı (CIE 1931)',
			'calibration.report.measuredGamut' => 'Yeşil üçgen: bu ekran',
			'calibration.report.coverage' => ({required Object name, required Object percent}) => '${name} kapsamı: %${percent}',
			'calibration.report.gamutTip' => 'Bu, ekranın o andaki modundaki aralıktır. Projektörün en geniş aralığı için bir ölçümde renk alanını BT.2020 yapın.',
			'calibration.report.whitePoint' => 'Beyaz noktası',
			'calibration.report.kelvin' => ({required Object value}) => '${value} K',
			'calibration.report.offD65' => 'D65\'ten sapma (Δu′v′)',
			'calibration.report.changeTitle' => 'Önce → sonra',
			'calibration.report.deltaLegend' => 'Renk hatası (ΔE): 1\'in altı görünmez, 3\'ün altı zor fark edilir, 5\'in üstü belirgindir.',
			'calibration.report.greySteps' => 'Gri adımları',
			'calibration.report.save' => 'Raporu kaydet',
			'calibration.report.saved' => ({required Object path}) => 'Rapor kaydedildi: ${path}',
			'calibration.report.readings' => 'Tüm ölçümler',
			'calibration.modes.label' => 'Görüntü modları',
			'calibration.modes.thisMode' => ({required Object mode}) => 'Bu mod (${mode})',
			'calibration.modes.thisModeUnknown' => 'Bu mod',
			'calibration.modes.all' => ({required Object count}) => 'Tüm modlar (${count})',
			'calibration.modes.picked' => ({required Object count}) => 'Seçilen modlar (${count})',
			'calibration.modes.pick' => 'Mod seç',
			'calibration.modes.pickTitle' => 'Kalibre edilecek modlar',
			'calibration.modes.done' => 'Bitti',
			'calibration.modes.dimming' => 'Lazer karartma',
			'calibration.modes.projectorSays' => ({required Object mode}) => 'Projektör diyor ki: ${mode}',
			'calibration.modes.runOf' => ({required Object index, required Object total, required Object mode}) => 'Mod ${index}/${total}: ${mode}',
			'calibration.modes.switching' => ({required Object mode}) => 'Projektör ${mode} moduna geçiyor…',
			'calibration.modes.settling' => 'Görüntünün oturması bekleniyor…',
			'calibration.modes.backTo' => ({required Object mode}) => 'Projektör ${mode} moduna geri alınıyor…',
			'calibration.modes.changedByHand' => ({required Object mode}) => 'Ölçüm sırasında görüntü modu değişti, bu yüzden ${mode} için hiçbir şey kaydedilmedi.',
			'calibration.modes.switchFailed' => ({required Object mode}) => 'Projektör ${mode} moduna geçmedi, bu yüzden atlandı.',
			'calibration.modes.summaryTitle' => 'Kalibrasyon sonuçları',
			'calibration.modes.summarySub' => ({required Object count}) => '${count} görüntü modu ölçüldü. Her biri için bir rapor kaydedildi.',
			'calibration.modes.useAllGood' => 'Geçenlerin hepsini kullan',
			'calibration.modes.used' => 'Kullanımda',
			'calibration.modes.usedAll' => 'Kalibrasyonlar görüntü modlarına kaydedildi',
			'calibration.modes.greys' => ({required Object before, required Object after}) => 'Griler ${before} → ${after}',
			'calibration.modes.colours' => ({required Object before, required Object after}) => 'Renkler ${before} → ${after}',
			'calibration.modes.lastFor' => ({required Object mode, required Object date, required Object deltaE, required Object nits}) => '${mode}: ${date} · ort. ΔE ${deltaE} · beyaz ${nits} nit',
			'calibration.modes.unnamed' => 'Home Assistant olmadan',
			'calibration.modes.savedFor' => ({required Object mode}) => 'Kalibrasyon ${mode} için kaydedildi',
			'calibration.modes.settled' => ({required Object seconds}) => 'Geçişten ${seconds} sn sonra oturdu',
			'calibration.modes.notSettled' => ({required Object seconds}) => '${seconds} sn sonra hâlâ değişiyor; yine de ölçüldü',
			'calibration.modes.settleFixed' => ({required Object seconds}) => 'Ölçer bunu anlayamadı, bu yüzden ${seconds} sn beklendi',
			'calibration.modes.projectorOff' => 'Projektör kapalı: Home Assistant ona ulaşamıyor',
			'plezyfinPeople.title' => ({required Object server}) => '${server} üzerindeki kişiler',
			'plezyfinPeople.lockedUntil' => ({required Object time}) => '${time} saatine kadar kilitli',
			'plezyfinPeople.lockedNoTime' => 'Şimdilik kilitli. Daha sonra tekrar deneyin.',
			'plezyfinPeople.adminNeedsPin' => 'Birinin bu kişiye geçebilmesi için önce bir PIN gerekli.',
			'plezyfinPeople.pinMustBe4' => 'PIN 4 haneli olmalıdır.',
			'plezyfinPeople.personGone' => 'Bu kişi artık sunucuda değil.',
			'plezyfinPeople.requestFailed' => 'PlezyFin\'e ulaşılamadı. Tekrar deneyin.',
			'plezyfinPeople.pinSectionTitle' => 'PlezyFin PIN\'i',
			'plezyfinPeople.pinSectionHint' => 'Biri sizi ortak bir ekranda seçtiğinde sorulur.',
			'plezyfinPeople.currentPinTitle' => 'Mevcut PIN',
			'plezyfinPeople.pinSaved' => 'PIN kaydedildi',
			'plezyfinPeople.pinRemoved' => 'PIN kaldırıldı',
			'plezyfinPeople.confirmSwitchTitle' => ({required Object name}) => '${name} hesabına geçilsin mi?',
			'plezyfinPeople.confirmSwitchMessage' => ({required Object name}) => 'Bu Plezy profili PlezyFin\'e ${name} olarak giriş yapacak. Buradan geri geçebilirsiniz.',
			'plezyfinPeople.confirmSwitchAction' => 'Geç',
			'plezyfinPeople.setPinFirstTitle' => 'Önce PIN belirleyin',
			'plezyfinPeople.setPinFirstMessage' => ({required Object name}) => 'PlezyFin PIN\'i olmayan bir yöneticisiniz. Daha sonra ${name} hesabına geri dönebilmek için önce bir PIN belirleyin.',
			'plezyfinPeople.setPinAction' => 'PIN belirle',
			_ => null,
		};
	}
}
