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
class TranslationsIt extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsIt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.it,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <it>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsIt _root = this; // ignore: unused_field

	@override 
	TranslationsIt $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsIt(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$app$it app = _Translations$app$it._(_root);
	@override late final _Translations$serverRetry$it serverRetry = _Translations$serverRetry$it._(_root);
	@override late final _Translations$screensaver$it screensaver = _Translations$screensaver$it._(_root);
	@override late final _Translations$auth$it auth = _Translations$auth$it._(_root);
	@override late final _Translations$common$it common = _Translations$common$it._(_root);
	@override late final _Translations$screens$it screens = _Translations$screens$it._(_root);
	@override late final _Translations$update$it update = _Translations$update$it._(_root);
	@override late final _Translations$settings$it settings = _Translations$settings$it._(_root);
	@override late final _Translations$search$it search = _Translations$search$it._(_root);
	@override late final _Translations$hotkeys$it hotkeys = _Translations$hotkeys$it._(_root);
	@override late final _Translations$fileInfo$it fileInfo = _Translations$fileInfo$it._(_root);
	@override late final _Translations$mediaMenu$it mediaMenu = _Translations$mediaMenu$it._(_root);
	@override late final _Translations$rateSheet$it rateSheet = _Translations$rateSheet$it._(_root);
	@override late final _Translations$accessibility$it accessibility = _Translations$accessibility$it._(_root);
	@override late final _Translations$tooltips$it tooltips = _Translations$tooltips$it._(_root);
	@override late final _Translations$audioTracks$it audioTracks = _Translations$audioTracks$it._(_root);
	@override late final _Translations$videoControls$it videoControls = _Translations$videoControls$it._(_root);
	@override late final _Translations$messages$it messages = _Translations$messages$it._(_root);
	@override late final _Translations$subtitlingStyling$it subtitlingStyling = _Translations$subtitlingStyling$it._(_root);
	@override late final _Translations$mpvConfig$it mpvConfig = _Translations$mpvConfig$it._(_root);
	@override late final _Translations$dialog$it dialog = _Translations$dialog$it._(_root);
	@override late final _Translations$profiles$it profiles = _Translations$profiles$it._(_root);
	@override late final _Translations$connections$it connections = _Translations$connections$it._(_root);
	@override late final _Translations$accountPreferences$it accountPreferences = _Translations$accountPreferences$it._(_root);
	@override late final _Translations$discover$it discover = _Translations$discover$it._(_root);
	@override late final _Translations$errors$it errors = _Translations$errors$it._(_root);
	@override late final _Translations$libraries$it libraries = _Translations$libraries$it._(_root);
	@override late final _Translations$about$it about = _Translations$about$it._(_root);
	@override late final _Translations$hubDetail$it hubDetail = _Translations$hubDetail$it._(_root);
	@override late final _Translations$logs$it logs = _Translations$logs$it._(_root);
	@override late final _Translations$startup$it startup = _Translations$startup$it._(_root);
	@override late final _Translations$licenses$it licenses = _Translations$licenses$it._(_root);
	@override late final _Translations$navigation$it navigation = _Translations$navigation$it._(_root);
	@override late final _Translations$explore$it explore = _Translations$explore$it._(_root);
	@override late final _Translations$liveTv$it liveTv = _Translations$liveTv$it._(_root);
	@override late final _Translations$collections$it collections = _Translations$collections$it._(_root);
	@override late final _Translations$playlists$it playlists = _Translations$playlists$it._(_root);
	@override late final _Translations$watchTogether$it watchTogether = _Translations$watchTogether$it._(_root);
	@override late final _Translations$downloads$it downloads = _Translations$downloads$it._(_root);
	@override late final _Translations$shaders$it shaders = _Translations$shaders$it._(_root);
	@override late final _Translations$companionRemote$it companionRemote = _Translations$companionRemote$it._(_root);
	@override late final _Translations$videoSettings$it videoSettings = _Translations$videoSettings$it._(_root);
	@override late final _Translations$performanceOverlay$it performanceOverlay = _Translations$performanceOverlay$it._(_root);
	@override late final _Translations$externalPlayer$it externalPlayer = _Translations$externalPlayer$it._(_root);
	@override late final _Translations$metadataEdit$it metadataEdit = _Translations$metadataEdit$it._(_root);
	@override late final _Translations$seerr$it seerr = _Translations$seerr$it._(_root);
	@override late final _Translations$services$it services = _Translations$services$it._(_root);
	@override late final _Translations$addServer$it addServer = _Translations$addServer$it._(_root);
	@override late final _Translations$remoteVoice$it remoteVoice = _Translations$remoteVoice$it._(_root);
	@override late final _Translations$receiverVolume$it receiverVolume = _Translations$receiverVolume$it._(_root);
	@override late final _Translations$pictureTuning$it pictureTuning = _Translations$pictureTuning$it._(_root);
	@override late final _Translations$calibration$it calibration = _Translations$calibration$it._(_root);
	@override late final _Translations$plezyfinPeople$it plezyfinPeople = _Translations$plezyfinPeople$it._(_root);
}

// Path: app
class _Translations$app$it extends Translations$app$en {
	_Translations$app$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Plezy';
}

// Path: serverRetry
class _Translations$serverRetry$it extends Translations$serverRetry$en {
	_Translations$serverRetry$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String waitingFor({required Object name}) => 'In attesa di ${name}…';
	@override String cantReach({required Object name}) => 'Impossibile raggiungere ${name}';
	@override String get yourServer => 'il tuo server';
	@override String get tryingAgainIn => 'Nuovo tentativo tra';
	@override String get secondsUnit => 's';
	@override String get tryingNow => 'Tentativo in corso…';
	@override String get reasonNoNetwork => 'Questo dispositivo non ha una connessione di rete.';
	@override String get reasonNoServer => 'Il server non risponde. Potrebbe essere in riavvio o spento.';
	@override String get reasonSignIn => 'Il server ha rifiutato l\'accesso. Controlla il tuo account in Impostazioni.';
	@override String get tryNow => 'Riprova ora';
}

// Path: screensaver
class _Translations$screensaver$it extends Translations$screensaver$en {
	_Translations$screensaver$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get paused => 'In pausa';
	@override String get played => 'Visto';
	@override String get left => 'Rimanente';
	@override String get endsAt => 'Finisce alle';
	@override String delayDefault({required Object value}) => 'Predefinito (${value})';
	@override String get delayOff => 'Disattivato';
	@override String delayMinutes({required Object minutes}) => '${minutes} min';
	@override String get settingTitle => 'Salvaschermo in pausa';
	@override String get settingDescription => 'Quando il video è in pausa da un po\', mostra titolo, locandina e tempi sopra una presentazione di ciò che hai visto';
	@override String minutesLeft({required Object minutes}) => 'Mancano ${minutes} min';
	@override String get openHint => 'OK: apri questo film';
	@override String get idleSettingTitle => 'Salvaschermo';
	@override String get idleSettingDescription => 'Dopo un po\' senza premere tasti, mostra i film delle tue librerie con i loro dettagli';
	@override String get blackAfterTitle => 'Schermo nero dopo';
	@override String get blackAfterDescription => 'Porta il salvaschermo al nero così lo schermo non resta acceso tutta la notte';
	@override String delayHours({required Object hours}) => '${hours} h';
	@override String get never => 'Mai';
}

// Path: auth
class _Translations$auth$it extends Translations$auth$en {
	_Translations$auth$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String connectToMediaBrowser({required Object product}) => 'Connettiti a ${product}';
	@override String get quickConnect => 'Quick Connect';
	@override String get useQuickConnect => 'Usa Quick Connect';
	@override String get quickConnectInstructions => 'Apri Quick Connect in Jellyfin e inserisci questo codice.';
	@override String get quickConnectWaiting => 'In attesa di approvazione…';
	@override String get quickConnectCancel => 'Annulla';
	@override String get quickConnectExpired => 'Quick Connect scaduto. Riprova.';
}

// Path: common
class _Translations$common$it extends Translations$common$en {
	_Translations$common$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Annulla';
	@override String get save => 'Salva';
	@override String get close => 'Chiudi';
	@override String get clear => 'Cancella';
	@override String get reset => 'Ripristina';
	@override String get later => 'Più tardi';
	@override String get submit => 'Invia';
	@override String get confirm => 'Conferma';
	@override String get retry => 'Riprova';
	@override String get logout => 'Esci';
	@override String get unknown => 'Sconosciuto';
	@override String get refresh => 'Aggiorna';
	@override String get yes => 'Sì';
	@override String get no => 'No';
	@override String get delete => 'Elimina';
	@override String get edit => 'Modifica';
	@override String get shuffle => 'Riproduzione casuale';
	@override String get connect => 'Connetti';
	@override String get disconnect => 'Disconnetti';
	@override String get play => 'Riproduci';
	@override String get pause => 'Pausa';
	@override String get resume => 'Riprendi';
	@override String get error => 'Errore';
	@override String get search => 'Cerca';
	@override String get home => 'Home';
	@override String get back => 'Indietro';
	@override String get settings => 'Impostazioni';
	@override String get mute => 'Disattiva audio';
	@override String get ok => 'OK';
	@override String get off => 'Disattivato';
	@override String get options => 'Opzioni';
	@override String seasonNumber({required Object number}) => 'Stagione ${number}';
	@override String episodeNumberTitle({required Object number, required Object title}) => 'Episodio ${number} - ${title}';
	@override String chapterNumber({required Object number}) => 'Capitolo ${number}';
	@override String get reconnect => 'Riconnetti';
	@override String get viewAll => 'Mostra tutto';
	@override String get checkingNetwork => 'Controllo della rete...';
	@override String get loadingServers => 'Caricamento server...';
	@override String get connectingToServers => 'Connessione ai server...';
	@override String get startingOfflineMode => 'Avvio modalità offline...';
	@override String get loading => 'Caricamento...';
	@override String get fullscreen => 'Schermo intero';
	@override String get exitFullscreen => 'Esci dalla modalità a schermo intero';
	@override String get pressBackAgainToExit => 'Premi di nuovo Indietro per uscire';
	@override late final _Translations$common$ratingSource$it ratingSource = _Translations$common$ratingSource$it._(_root);
	@override String get notAvailable => 'N/D';
	@override String get url => 'URL';
	@override String get letterKeys => 'ABC';
	@override late final _Translations$common$mediaKind$it mediaKind = _Translations$common$mediaKind$it._(_root);
}

// Path: screens
class _Translations$screens$it extends Translations$screens$en {
	_Translations$screens$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get licenses => 'Licenze';
	@override String get switchProfile => 'Cambia profilo';
	@override String get subtitleStyling => 'Stile sottotitoli';
	@override String get mpvConfig => 'mpv.conf';
	@override String get logs => 'Log';
}

// Path: update
class _Translations$update$it extends Translations$update$en {
	_Translations$update$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get available => 'Aggiornamento disponibile';
	@override String versionAvailable({required Object version}) => 'Versione ${version} disponibile';
	@override String currentVersion({required Object version}) => 'Attuale: ${version}';
	@override String get skipVersion => 'Salta questa versione';
	@override String get viewRelease => 'Visualizza note di rilascio';
	@override String get latestVersion => 'La versione installata è l\'ultima disponibile';
	@override String get checkFailed => 'Impossibile controllare gli aggiornamenti';
}

// Path: settings
class _Translations$settings$it extends Translations$settings$en {
	_Translations$settings$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Impostazioni';
	@override String get supportDeveloper => 'Supporta Plezy';
	@override String get supportDeveloperDescription => 'Dona tramite Liberapay per finanziare lo sviluppo';
	@override String get language => 'Lingua';
	@override String get theme => 'Tema';
	@override String get appearance => 'Aspetto';
	@override String get videoPlayback => 'Riproduzione video';
	@override String get videoPlaybackDescription => 'Configura il comportamento di riproduzione';
	@override String get advanced => 'Avanzate';
	@override String get episodePosterMode => 'Stile poster episodio';
	@override String get seriesPoster => 'Poster della serie';
	@override String get seasonPoster => 'Poster della stagione';
	@override String get episodeThumbnail => 'Miniatura';
	@override String get showHeroSectionDescription => 'Visualizza il carosello dei contenuti in primo piano sulla schermata iniziale';
	@override String get secondsLabel => 'Secondi';
	@override String get minutesLabel => 'Minuti';
	@override String get secondsShort => 's';
	@override String get minutesShort => 'm';
	@override String durationHint({required Object min, required Object max}) => 'Inserisci una durata (${min}-${max})';
	@override String get systemTheme => 'Sistema';
	@override String get lightTheme => 'Chiaro';
	@override String get darkTheme => 'Scuro';
	@override String get oledTheme => 'OLED';
	@override String get libraryDensity => 'Densità della libreria';
	@override String get displayScale => 'Scala di visualizzazione';
	@override String get compact => 'Compatta';
	@override String get comfortable => 'Comoda';
	@override String get gridSpacing => 'Spaziatura della griglia';
	@override String get gridSpacingTight => 'Ristretta';
	@override String get gridSpacingNormal => 'Normale';
	@override String get gridSpacingSpacious => 'Ampia';
	@override String get tvCornerSpotlightBackdrop => 'Sfondo in evidenza nell\'angolo';
	@override String get tvCornerSpotlightBackdropDescription => 'Mostra l\'immagine in evidenza nell\'angolo in alto a destra anziché a schermo intero';
	@override String get viewMode => 'Modalità di visualizzazione';
	@override String get gridView => 'Griglia';
	@override String get listView => 'Elenco';
	@override String get showHeroSection => 'Mostra sezione in evidenza';
	@override String get continueWatchingAction => 'Azione per Continua a guardare';
	@override String get continueWatchingPlay => 'Riproduci';
	@override String get continueWatchingDetails => 'Apri dettagli';
	@override String get episodeAction => 'Azione episodio';
	@override String get episodePlay => 'Riproduci';
	@override String get episodeDetails => 'Apri dettagli';
	@override String get groupLibrariesByServer => 'Raggruppa le librerie per server';
	@override String get groupLibrariesByServerDescription => 'Raggruppa le librerie della barra laterale sotto ciascun server multimediale.';
	@override String get alwaysKeepSidebarOpen => 'Mantieni sempre aperta la barra laterale';
	@override String get alwaysKeepSidebarOpenDescription => 'La barra laterale rimane espansa e l\'area del contenuto si adatta';
	@override String get showUnwatchedCount => 'Mostra il numero di episodi non visti';
	@override String get showUnwatchedCountDescription => 'Mostra il numero di episodi non visti per serie e stagioni';
	@override String get showWatchedIndicators => 'Mostra indicatori di visione';
	@override String get showWatchedIndicatorsDescription => 'Mostra un segno di spunta su film, serie TV ed episodi già visti';
	@override String get showEpisodeNumberOnCards => 'Mostra il numero dell\'episodio sulle schede';
	@override String get showEpisodeNumberOnCardsDescription => 'Mostra il numero della stagione e dell\'episodio sulle schede degli episodi';
	@override String get showSeasonPostersOnTabs => 'Mostra i poster delle stagioni nelle schede';
	@override String get showSeasonPostersOnTabsDescription => 'Mostra il poster di ogni stagione sopra la sua scheda';
	@override String get tvFullCardLayout => 'Schede TV a tutta immagine';
	@override String get tvFullCardLayoutDescription => 'Usa schede TV con la sola immagine e i nomi degli attori sovrapposti';
	@override String get focusGlow => 'Bagliore di selezione';
	@override String get focusGlowDescription => 'Mostra un leggero bagliore attorno alla scheda selezionata';
	@override String get visualEffects => 'Effetti visivi';
	@override String get visualEffectsAuto => 'Automatico';
	@override String get visualEffectsAutoDescription => 'Riduci automaticamente gli effetti sui dispositivi a basso consumo';
	@override String get visualEffectsFull => 'Completi';
	@override String get visualEffectsReduced => 'Ridotti';
	@override String get visualEffectsReducedDescription => 'Meno animazioni e immagini a risoluzione inferiore';
	@override String get hideSpoilers => 'Nascondi spoiler per episodi non visti';
	@override String get hideSpoilersDescription => 'Sfoca miniature e descrizioni degli episodi non visti';
	@override String get playerBackend => 'Motore di riproduzione';
	@override String get exoPlayer => 'ExoPlayer';
	@override String get mpv => 'mpv';
	@override String get hardwareDecoding => 'Decodifica hardware';
	@override String get hardwareDecodingDescription => 'Utilizza l\'accelerazione hardware quando disponibile';
	@override String get playbackBuffer => 'Buffer di riproduzione';
	@override String get playbackBufferAuto => 'Auto (consigliato)';
	@override String get playbackBufferLarge => 'Grande';
	@override String get playbackBufferExtraLarge => 'Extra grande';
	@override String get playbackBufferDescription => 'Bufferizza di più contro connessioni instabili. Limitato anche dalla dimensione del buffer.';
	@override String get defaultQualityTitle => 'Qualità predefinita';
	@override String get cellularQualityTitle => 'Qualità predefinita sulla rete mobile';
	@override String get cellularQualitySameAsDefault => 'Come la qualità predefinita';
	@override String get subtitleStyling => 'Stile sottotitoli';
	@override String get subtitleStylingDescription => 'Personalizza l\'aspetto dei sottotitoli';
	@override String get smallSkipDuration => 'Salto breve';
	@override String get largeSkipDuration => 'Salto lungo';
	@override String get rewindOnResume => 'Riavvolgimento alla ripresa';
	@override String secondsUnit({required Object seconds}) => '${seconds} secondi';
	@override String get defaultSleepTimer => 'Timer spegnimento predefinito';
	@override String minutesUnit({required Object minutes}) => '${minutes} minuti';
	@override String get rememberTrackSelections => 'Ricorda la selezione delle tracce per ogni serie o film';
	@override String get rememberTrackSelectionsDescription => 'Ricorda le scelte di audio e sottotitoli per ogni titolo';
	@override String get rememberTrackSelectionsBackendRule => 'PlezyFin salva ogni scelta sul server e attiva anche l\'opzione Ricorda selezioni dell\'account';
	@override String get followServerTrackSelections => 'Usa le tracce selezionate sul server per ogni episodio';
	@override String get followServerTrackSelectionsDescription => 'Al cambio di episodio applica l\'audio e i sottotitoli selezionati sul server invece di mantenere la scelta corrente';
	@override String get showChapterMarkersOnTimeline => 'Mostra i marcatori dei capitoli sulla barra di avanzamento';
	@override String get showChapterMarkersOnTimelineDescription => 'Segmenta la barra di avanzamento ai confini dei capitoli';
	@override String get specialsOrdering => 'Speciali nell\'ordine degli episodi';
	@override String get specialsOrderingDescription => 'Dove vengono riprodotti gli speciali nell\'ordine di visione di una serie';
	@override String get specialsOrderingServer => 'Segui l\'ordine del server';
	@override String get specialsOrderingAirDate => 'Intercalati per data di trasmissione';
	@override String get specialsOrderingLast => 'Dopo le stagioni normali';
	@override String get clickVideoTogglesPlayback => 'Fai clic sul video per alternare riproduzione e pausa';
	@override String get clickVideoTogglesPlaybackDescription => 'Fai clic sul video per riprodurre o mettere in pausa anziché mostrare i controlli.';
	@override String get videoPlayerControls => 'Controlli del lettore video';
	@override String get keyboardShortcuts => 'Scorciatoie da tastiera';
	@override String get keyboardShortcutsDescription => 'Personalizza le scorciatoie da tastiera';
	@override String get videoPlayerNavigation => 'Navigazione del lettore video';
	@override String get videoPlayerNavigationDescription => 'Usa i tasti freccia per navigare nei controlli del lettore video';
	@override String get watchTogetherRelay => 'Relay di Guarda insieme';
	@override String get watchTogetherRelayDescription => 'Imposta un relay personalizzato. Tutti devono usare lo stesso server.';
	@override String get watchTogetherRelayHint => 'https://mio-relay.esempio.it';
	@override String get watchTogetherRelayInvalid => 'Inserisci un URL di base HTTP o HTTPS valido per il relay.';
	@override String get crashReporting => 'Segnalazione degli arresti anomali';
	@override String get crashReportingDescription => 'Invia segnalazioni sugli arresti anomali per contribuire a migliorare l\'app';
	@override String get debugLogging => 'Registrazione di debug';
	@override String get debugLoggingDescription => 'Abilita una registrazione dettagliata per la risoluzione dei problemi';
	@override String get viewLogs => 'Visualizza i log';
	@override String get viewLogsDescription => 'Visualizza i log dell\'applicazione';
	@override String get clearImageCache => 'Svuota cache immagini';
	@override String get clearImageCacheDescription => 'Svuota le immagini e le miniature memorizzate nella cache. Le immagini potrebbero caricarsi più lentamente finché non vengono scaricate di nuovo.';
	@override String get clearImageCacheSuccess => 'Cache immagini svuotata correttamente';
	@override String get resetSettings => 'Ripristina impostazioni';
	@override String get resetSettingsDescription => 'Ripristina le impostazioni predefinite. Questa operazione non può essere annullata.';
	@override String get resetSettingsSuccess => 'Impostazioni ripristinate correttamente';
	@override String get backup => 'Backup';
	@override String get exportSettings => 'Esporta impostazioni';
	@override String get exportSettingsDescription => 'Salva le tue preferenze in un file';
	@override String get exportSettingsSuccess => 'Impostazioni esportate';
	@override String get importSettings => 'Importa impostazioni';
	@override String get importSettingsDescription => 'Ripristina le preferenze da un file';
	@override String get importSettingsConfirm => 'Questa azione sostituirà le impostazioni attuali. Continuare?';
	@override String get importSettingsSuccess => 'Impostazioni importate';
	@override String get importSettingsInvalidFile => 'Questo file non è un\'esportazione Plezy valida';
	@override String get importSettingsNoUser => 'Accedi prima di importare le impostazioni';
	@override String get shortcutsReset => 'Scorciatoie ripristinate alle impostazioni predefinite';
	@override String get about => 'Informazioni';
	@override String get aboutDescription => 'Informazioni sull\'app e le licenze';
	@override String get updates => 'Aggiornamenti';
	@override String get updateAvailable => 'Aggiornamento disponibile';
	@override String get checkForUpdates => 'Controlla aggiornamenti';
	@override String get autoCheckUpdatesOnStartup => 'Controlla automaticamente gli aggiornamenti all\'avvio';
	@override String get autoCheckUpdatesOnStartupDescription => 'Avvisa all\'avvio quando è disponibile un aggiornamento';
	@override String get validationErrorEnterNumber => 'Inserisci un numero valido';
	@override String validationErrorDuration({required Object min, required Object max, required Object unit}) => 'La durata deve essere compresa tra ${min} e ${max} ${unit}';
	@override String shortcutAlreadyAssigned({required Object action}) => 'Scorciatoia già assegnata a ${action}';
	@override String shortcutUpdated({required Object action}) => 'Scorciatoia aggiornata per ${action}';
	@override String get saveFailed => 'Impossibile salvare le modifiche. Riprova.';
	@override String get autoPlayAndSkip => 'Riproduzione automatica e salti';
	@override String get autoPlayNextEpisode => 'Riproduci automaticamente l\'episodio successivo';
	@override String get autoPlayNextEpisodeDescription => 'Avvia automaticamente l\'episodio successivo quando termina quello in riproduzione';
	@override String get shuffleStartsFromBeginning => 'La riproduzione casuale inizia dall\'inizio';
	@override String get shuffleStartsFromBeginningDescription => 'Avvia ogni episodio dall\'inizio durante la riproduzione casuale invece di riprenderlo';
	@override String get playNextCountdown => 'Conto alla rovescia del successivo';
	@override String get playNextCountdownImmediate => 'Riproduci subito';
	@override String get skipIntroMode => 'Salta intro';
	@override String get skipIntroModeOffDescription => 'Riproduci le intro normalmente senza pulsante di salto';
	@override String get skipIntroModeButtonDescription => 'Mostra un pulsante di salto quando inizia un\'intro';
	@override String get skipIntroModeAutoDescription => 'Salta automaticamente le intro dopo il ritardo indicato sotto';
	@override String get skipCreditsMode => 'Salta titoli di coda';
	@override String get skipCreditsModeOffDescription => 'Riproduci i titoli di coda normalmente senza pulsante di salto';
	@override String get skipCreditsModeButtonDescription => 'Mostra un pulsante di salto quando iniziano i titoli di coda';
	@override String get skipCreditsModeAutoDescription => 'Salta automaticamente i titoli di coda e riproduci l\'episodio successivo';
	@override String get skipMarkerModeOff => 'Disattivato';
	@override String get skipMarkerModeButton => 'Mostra pulsante';
	@override String get skipMarkerModeAuto => 'Automatico';
	@override String get forceSkipMarkerFallback => 'Forza i marcatori di ripiego';
	@override String get forceSkipMarkerFallbackDescription => 'Usa i modelli dei titoli dei capitoli anche quando PlezyFin dispone di marcatori';
	@override String get autoSkipDelay => 'Ritardo del salto automatico';
	@override String autoSkipDelayDescription({required Object seconds}) => 'Attendi ${seconds} secondi prima del salto automatico';
	@override String get introPattern => 'Modello del marcatore della sigla iniziale';
	@override String get introPatternDescription => 'Espressione regolare per individuare i marcatori della sigla iniziale nei titoli dei capitoli';
	@override String get creditsPattern => 'Modello del marcatore dei titoli di coda';
	@override String get creditsPatternDescription => 'Espressione regolare per individuare i marcatori dei titoli di coda nei titoli dei capitoli';
	@override String get invalidRegex => 'Espressione regolare non valida';
	@override String get regex => 'Espressione regolare';
	@override String get downloads => 'Download';
	@override String get downloadLocationDescription => 'Scegli dove archiviare i contenuti scaricati';
	@override String get downloadLocationDefault => 'Predefinita (archivio dell\'app)';
	@override String get downloadLocationCustom => 'Posizione personalizzata';
	@override String get selectFolder => 'Seleziona cartella';
	@override String get resetToDefault => 'Ripristina posizione predefinita';
	@override String currentPath({required Object path}) => 'Attuale: ${path}';
	@override String get downloadLocationChanged => 'Posizione di download modificata';
	@override String get downloadLocationReset => 'Posizione di download ripristinata a predefinita';
	@override String get downloadLocationInvalid => 'La cartella selezionata non è scrivibile';
	@override String get downloadLocationPickerUnavailable => 'La selezione della cartella non è disponibile su questo dispositivo';
	@override String get downloadOnWifiOnly => 'Scarica solo tramite Wi-Fi';
	@override String get downloadOnWifiOnlyDescription => 'Impedisci i download quando si utilizza la rete dati cellulare';
	@override String get autoRemoveWatchedDownloads => 'Rimuovi automaticamente i download visti';
	@override String get autoRemoveWatchedDownloadsDescription => 'Elimina automaticamente i download già visti';
	@override String get cellularDownloadBlocked => 'I download sono bloccati sulla rete mobile. Usa il Wi-Fi o modifica l\'impostazione.';
	@override String get maxVolume => 'Volume massimo consentito';
	@override String get maxVolumeDescription => 'Consenti di aumentare il volume oltre il 100% per i contenuti con audio basso';
	@override String maxVolumePercent({required Object percent}) => '${percent}%';
	@override String get discordRichPresence => 'Discord Rich Presence';
	@override String get discordRichPresenceDescription => 'Mostra su Discord cosa stai guardando';
	@override String get services => 'Servizi';
	@override String get servicesDescription => 'Collega Seerr e altri servizi';
	@override String get manageLibrariesDescription => 'Riordina e nascondi le librerie';
	@override String get companionRemoteServer => 'Server del telecomando';
	@override String get companionRemoteServerDescription => 'Consenti ai dispositivi mobili della tua rete di controllare questa app';
	@override String get companionRemoteServerStartFailed => 'Impossibile avviare il server del telecomando';
	@override String get companionRemoteServerStopFailed => 'Impossibile arrestare il server del telecomando';
	@override String get autoPip => 'Picture-in-Picture automatica';
	@override String get autoPipDescription => 'Attiva automaticamente la modalità Picture-in-Picture quando esci dall\'app durante la riproduzione';
	@override String get matchContentFrameRate => 'Adatta la frequenza dei fotogrammi';
	@override String get matchContentFrameRateDescription => 'Adatta la frequenza di aggiornamento dello schermo al contenuto video';
	@override String get matchContentResolution => 'Adatta alla risoluzione del contenuto';
	@override String get matchContentResolutionDescription => 'Passa lo schermo alla risoluzione nativa del video, così è la TV a occuparsi dell\'upscaling. Durante la riproduzione vengono ridimensionati anche menu e sottotitoli';
	@override String get matchRefreshRate => 'Adatta la frequenza di aggiornamento';
	@override String get matchRefreshRateDescription => 'Adatta la frequenza di aggiornamento dello schermo in modalità a schermo intero';
	@override String get matchDynamicRange => 'Adatta la gamma dinamica';
	@override String get matchDynamicRangeDescription => 'Attiva l\'HDR per i contenuti HDR, quindi torna all\'SDR';
	@override String get displaySwitchDelay => 'Ritardo del cambio di modalità dello schermo';
	@override String get tunneledPlayback => 'Riproduzione con tunneling';
	@override String get tunneledPlaybackDescription => 'Usa il tunneling video. Disattivalo se durante la riproduzione HDR lo schermo rimane nero o il movimento scatta.';
	@override String get audioPassthrough => 'Passthrough audio';
	@override String get audioPassthroughDescription => 'Invia l\'audio Dolby/DTS al ricevitore o al televisore senza ricodificarlo, preservando l\'audio surround. Disattiva questa opzione se non senti alcun suono.';
	@override String get audioPassthroughOverriddenByNormalization => 'Disattivato mentre la normalizzazione del volume è attiva';
	@override String get audioDownmix => 'Downmix in stereo';
	@override String get audioDownmixDescription => 'Riduce l\'audio surround a due canali per altoparlanti stereo o cuffie';
	@override String get downmixCenterBoost => 'Amplificazione canale centrale';
	@override String downmixCenterBoostValue({required Object db}) => '${db} dB';
	@override String get downmixCenterBoostLabel => 'Amplificazione (dB)';
	@override String get downmixCenterBoostShort => 'dB';
	@override String get audioDownmixNormalize => 'Normalizza il volume durante il downmix';
	@override String get audioDownmixNormalizeDescription => 'Riduce il volume del mix per evitare il clipping. Disattiva questa opzione per mantenere il volume originale (le scene più rumorose potrebbero risultare distorte).';
	@override String get dvConversionMode => 'Conversione Dolby Vision';
	@override String get dvConversionModeDescription => 'Scegli come gestire i file Dolby Vision con profilo 7.';
	@override String get dvConversionAuto => 'Auto';
	@override String get dvConversionNative => 'Nativa / disattivata';
	@override String get dvConversionDv81 => 'P7 → P8.1';
	@override String get dvConversionHevcStrip => 'P7 → HEVC';
	@override String get dvConversionAutoDescription => 'Rileva le capacità del dispositivo e usa il normale meccanismo di ripiego';
	@override String get dvConversionNativeDescription => 'Forza il DV7 nativo e impedisce nuovi tentativi di conversione DV';
	@override String get dvConversionDv81Description => 'Forza la conversione RPU diretta al profilo Dolby Vision 8.1';
	@override String get dvConversionHevcStripDescription => 'Rimuove i livelli RPU/EL di Dolby Vision e riproduce il video come semplice HEVC';
	@override String get deinterlace => 'Deinterlacciamento';
	@override String get deinterlaceDescription => 'Rimuove gli artefatti a pettine dai video interlacciati (solo lettore mpv)';
	@override String get requireProfileSelectionOnOpen => 'Chiedi di scegliere il profilo all\'apertura';
	@override String get requireProfileSelectionOnOpenDescription => 'Mostra la selezione del profilo ogni volta che l\'app viene aperta';
	@override String get forceTvMode => 'Forza modalità TV';
	@override String get forceTvModeDescription => 'Forza il layout TV sui dispositivi che non vengono rilevati automaticamente. Richiede il riavvio.';
	@override String get startInFullscreen => 'Avvia a schermo intero';
	@override String get startInFullscreenDescription => 'Apri Plezy a schermo intero all\'avvio';
	@override String get exitFullscreenOnPlayerClose => 'Esci dalla modalità a schermo intero alla chiusura del lettore';
	@override String get exitFullscreenOnPlayerCloseDescription => 'Esce automaticamente dalla modalità a schermo intero quando chiudi il lettore video';
	@override String get autoHidePerformanceOverlay => 'Nascondi automaticamente il riquadro delle prestazioni';
	@override String get autoHidePerformanceOverlayDescription => 'Dissolvi il riquadro delle prestazioni insieme ai controlli di riproduzione';
	@override String get showNavBarLabels => 'Mostra le etichette della barra di navigazione';
	@override String get showNavBarLabelsDescription => 'Mostra le etichette di testo sotto le icone della barra di navigazione';
	@override String get startupSection => 'Sezione di avvio';
	@override String get showExploreTab => 'Mostra la scheda Esplora';
	@override String get showExploreTabDescription => 'Mostra la scheda Esplora con contenuti da Seerr';
	@override String get liveTvDefaultFavorites => 'Apri sui canali preferiti';
	@override String get liveTvDefaultFavoritesDescription => 'Mostra solo i canali preferiti quando apri la TV in diretta';
	@override String get general => 'Generali';
	@override String get generalDescription => 'Lingua, avvio e comportamento della finestra';
	@override String get languageAndRegion => 'Lingua e regione';
	@override String get startup => 'Avvio';
	@override String get display => 'Schermo';
	@override String get libraryAndCards => 'Libreria e schede';
	@override String get homeScreen => 'Schermata iniziale';
	@override String get navigation => 'Navigazione';
	@override String get window => 'Finestra';
	@override String get liveTv => 'TV in diretta';
	@override String get player => 'Lettore';
	@override String get videoAndDisplay => 'Video e schermo';
	@override String get audio => 'Audio';
	@override String get quality => 'Qualità';
	@override String get subtitles => 'Sottotitoli';
	@override String get seekAndTiming => 'Avanzamento e tempi';
	@override String get behavior => 'Comportamento';
	@override String get gestures => 'Gesti';
	@override String get gestureBrightnessSwipe => 'Scorrimento per la luminosità';
	@override String get gestureBrightnessSwipeDescription => 'Scorri verso l\'alto o il basso sul bordo sinistro per regolare la luminosità';
	@override String get gestureVolumeSwipe => 'Scorrimento per il volume';
	@override String get gestureVolumeSwipeDescription => 'Scorri verso l\'alto o il basso sul bordo destro per regolare il volume';
	@override String get gesturePinchToZoom => 'Pizzica per lo zoom';
	@override String get gesturePinchToZoomDescription => 'Pizzica il video per ingrandire o ridurre';
	@override String get rememberBrightnessLevel => 'Ricorda il livello di luminosità';
	@override String get rememberBrightnessLevelDescription => 'Avvia la riproduzione con la luminosità impostata dall\'ultimo scorrimento';
	@override String get controls => 'Controlli';
	@override String get rememberPlayerChanges => 'Ricorda le modifiche del lettore';
	@override String get rememberPlayerChangesDescription => 'Dove viene salvata e riapplicata una modifica effettuata durante la riproduzione';
	@override String get scopePlaybackSpeed => 'Velocità di riproduzione';
	@override String get scopeShaderPreset => 'Preimpostazione shader';
	@override String get scopeAspectRatio => 'Proporzioni';
	@override String get scopeSyncOffsets => 'Sincronizzazione audio e sottotitoli';
	@override String get playerScopeOff => 'Non salvare';
	@override String get playerScopeGlobal => 'Ovunque';
	@override String get playerScopeLibrary => 'Per libreria';
	@override String get playerScopeTitle => 'Per serie o film';
	@override String get exportDialogTitle => 'Esporta le impostazioni di Plezy';
}

// Path: search
class _Translations$search$it extends Translations$search$en {
	_Translations$search$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tryDifferentTerm => 'Prova altri termini di ricerca';
	@override String get searchYourMedia => 'Cerca nei tuoi media';
}

// Path: hotkeys
class _Translations$hotkeys$it extends Translations$hotkeys$en {
	_Translations$hotkeys$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String setShortcutFor({required Object actionName}) => 'Imposta una scorciatoia per ${actionName}';
	@override String get clearShortcut => 'Elimina scorciatoia';
	@override String get noShortcutSet => 'Nessuna scorciatoia impostata';
	@override String get currentShortcut => 'Scorciatoia attuale:';
	@override String get pressToRecord => 'Seleziona per registrare una scorciatoia';
	@override String get recordingShortcut => 'Premi ora la scorciatoia';
	@override late final _Translations$hotkeys$actions$it actions = _Translations$hotkeys$actions$it._(_root);
}

// Path: fileInfo
class _Translations$fileInfo$it extends Translations$fileInfo$en {
	_Translations$fileInfo$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Info sul file';
	@override String get overview => 'Panoramica';
	@override String get video => 'Video';
	@override String get audio => 'Audio';
	@override String get subtitles => 'Sottotitoli';
	@override String get images => 'Immagini incorporate';
	@override String get dataStreams => 'Flussi di dati';
	@override String get lyrics => 'Testi';
	@override String get file => 'File';
	@override String get attachments => 'Allegati';
	@override String get delivery => 'Distribuzione';
	@override String versionCounter({required Object index, required Object count}) => 'Versione ${index} di ${count}';
	@override String fileCounter({required Object index, required Object count}) => 'File ${index} di ${count}';
	@override String get noStreams => 'Il server non ha segnalato flussi per questo file.';
	@override String get copyPath => 'Copia percorso';
	@override String get pathCopied => 'Percorso del file copiato';
	@override String get codec => 'Codec';
	@override String get codecTag => 'Tag codec';
	@override String get resolution => 'Risoluzione';
	@override String get codedResolution => 'Risoluzione codificata';
	@override String get bitrate => 'Bitrate';
	@override String get frameRate => 'Frequenza fotogrammi';
	@override String get rotation => 'Rotazione';
	@override String get comment => 'Commento';
	@override String get audioDescription => 'Descrizione audio';
	@override String get headerCompression => 'Compressione header';
	@override String get sidecarFile => 'File sidecar';
	@override String get transportTimestamp => 'Timestamp di trasporto';
	@override String get displayOffset => 'Offset di visualizzazione';
	@override String get previewFailureCode => 'Codice errore anteprima';
	@override String get previewRetries => 'Riprova anteprima';
	@override String get aspectRatio => 'Proporzioni';
	@override String get pixelAspectRatio => 'Aspect ratio pixel';
	@override String get profile => 'Profilo';
	@override String get level => 'Livello';
	@override String get bitDepth => 'Profondità in bit';
	@override String get pixelFormat => 'Formato pixel';
	@override String get colorSpace => 'Spazio colore';
	@override String get colorRange => 'Gamma colori';
	@override String get colorPrimaries => 'Colori primari';
	@override String get colorTransfer => 'Trasferimento colore';
	@override String get chromaSubsampling => 'Sottocampionamento cromatico';
	@override String get chromaLocation => 'Posizione crominanza';
	@override String get scanType => 'Tipo di scansione';
	@override String get interlaced => 'Interlacciato';
	@override String get anamorphic => 'Anamorfico';
	@override String get referenceFrames => 'Frame di riferimento';
	@override String get dynamicRange => 'Gamma dinamica';
	@override String get dolbyVision => 'Dolby Vision';
	@override String get dolbyVisionLevel => 'Dolby Vision Level';
	@override String get dolbyVisionVersion => 'Dolby Vision Version';
	@override String get dolbyVisionLayers => 'Dolby Vision Layers';
	@override String get baseLayerCompatibility => 'Compatibilità layer di base';
	@override String get avcBitstream => 'Bitstream AVC';
	@override String get nalLengthSize => 'Dimensione lunghezza NAL';
	@override String get scalingMatrix => 'Matrice di scaling personalizzata';
	@override String get streamIdentifier => 'Identificatore flusso';
	@override String get streamIndex => 'Indice flusso';
	@override String get streamId => 'ID flusso';
	@override String get language => 'Lingua';
	@override String get languageCode => 'Codice lingua';
	@override String get streamTitle => 'Titolo traccia';
	@override String get channels => 'Canali';
	@override String get sampleRate => 'Frequenza di campionamento';
	@override String get spatialAudio => 'Audio spaziale';
	@override String get textBased => 'Testuale';
	@override String get subtitleFormat => 'Formato sidecar';
	@override String get provider => 'Provider';
	@override String get matchScore => 'Punteggio corrispondenza';
	@override String get externalDelivery => 'Può essere servito separatamente';
	@override String get sidecarPath => 'Percorso sidecar';
	@override String get sourceStream => 'Copiato da';
	@override String get temporary => 'Temporaneo';
	@override String get timeBase => 'Base temporale';
	@override String get overallBitrate => 'Bitrate complessivo';
	@override String get path => 'Percorso';
	@override String get fileName => 'Nome file';
	@override String get size => 'Dimensione';
	@override String get totalSize => 'Dimensione totale';
	@override String get container => 'Contenitore';
	@override String get duration => 'Durata';
	@override String get previewThumbnails => 'Miniature anteprima';
	@override String get previewIndex => 'Indice anteprima';
	@override String get packetLength => 'Lunghezza pacchetto';
	@override String get filePresent => 'File presente';
	@override String get fileReadable => 'Leggibile dal server';
	@override String get streamPath => 'Percorso flusso';
	@override String get optimizedForStreaming => 'Ottimizzato per lo streaming';
	@override String get has64bitOffsets => 'Offset a 64 bit';
	@override String get protocol => 'Protocollo';
	@override String get mediaType => 'Tipo di supporto';
	@override String get sourceKind => 'Tipo di origine';
	@override String get optimizedVersion => 'Versione ottimizzata';
	@override String get optimizationTarget => 'Obiettivo ottimizzazione';
	@override String get deletedAt => 'Eliminato';
	@override String get remoteSource => 'Origine remota';
	@override String get infiniteStream => 'Flusso infinito';
	@override String get directPlay => 'Riproduzione diretta';
	@override String get directStream => 'Streaming diretto';
	@override String get transcoding => 'Transcodifica';
	@override String get etag => 'ETag';
	@override String get versionId => 'ID versione';
	@override String get fileId => 'ID file';
	@override String get defaultAudioTrack => 'Traccia audio predefinita';
	@override String get defaultSubtitleTrack => 'Traccia sottotitoli predefinita';
	@override String get subtitlesOff => 'Disattivati';
	@override String get flagDefault => 'Predefinito';
	@override String get flagForced => 'Forzato';
	@override String get flagSelected => 'Selezionato';
	@override String get flagExternal => 'Esterno';
	@override String get flagHearingImpaired => 'Non udenti';
	@override String get flagDub => 'Doppiato';
	@override String get flagOriginal => 'Originale';
	@override String get channelsMono => 'Mono';
	@override String dolbyVisionProfile({required Object profile}) => 'Profilo ${profile}';
}

// Path: mediaMenu
class _Translations$mediaMenu$it extends Translations$mediaMenu$en {
	_Translations$mediaMenu$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get markAsWatched => 'Segna come visto';
	@override String get markAsUnwatched => 'Segna come non visto';
	@override String get removeFromContinueWatching => 'Rimuovi da Continua a guardare';
	@override String get viewDetails => 'Visualizza dettagli';
	@override String get goToSeries => 'Vai alla serie';
	@override String get shufflePlay => 'Riproduzione casuale';
	@override String get shuffleNotAvailableOffline => 'Riproduzione casuale non disponibile offline';
	@override String get fileInfo => 'Info sul file';
	@override String get deleteEpisodeFromServer => 'Elimina episodio dal server';
	@override String get deleteSeasonFromServer => 'Elimina stagione dal server';
	@override String get deleteShowFromServer => 'Elimina serie dal server';
	@override String get deleteMovieFromServer => 'Elimina film dal server';
	@override String get deleteEpisodeTitle => 'Eliminare questo episodio?';
	@override String get deleteSeasonTitle => 'Eliminare questa stagione?';
	@override String get deleteShowTitle => 'Eliminare questa serie?';
	@override String get deleteMovieTitle => 'Eliminare questo film?';
	@override String get deleteEpisodeConfirm => 'Elimina episodio';
	@override String get deleteSeasonConfirm => 'Elimina stagione';
	@override String get deleteShowConfirm => 'Elimina serie';
	@override String get deleteMovieConfirm => 'Elimina film';
	@override String get deleteAnyway => 'Elimina comunque';
	@override String confirmDeleteTarget({required Object title}) => 'Eliminare definitivamente ${title} dal tuo server?';
	@override String get deleteMultipleWarning => 'Sono inclusi tutti gli episodi e i relativi file.';
	@override String deleteEpisodeCountWarning({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'Questo elimina tutti i ${n} episodio in essa contenuto e il relativo file.',
		other: 'Questo elimina tutti i ${n} episodi in essa contenuti e i relativi file.',
	);
	@override String deleteMultiPartWarning({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'Questo elemento è archiviato in ${n} file, che verrà eliminato.',
		other: 'Questo elemento è archiviato in ${n} file, e tutti verranno eliminati.',
	);
	@override String deleteSharedFileHeading({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: '${n} altro episodio è archiviato nello stesso file e verrà eliminato anche lui:',
		other: '${n} altri episodi sono archiviati nello stesso file e verranno eliminati anche loro:',
	);
	@override String get deleteScopeUnverifiedProbeFailed => 'Plezy non ha potuto verificare quali file rimuoverà, quindi potrebbe eliminare più di quanto indicato sopra. Annulla e riprova, oppure elimina comunque.';
	@override String get deleteScopeUnverifiedNoFileInfo => 'Il tuo server non ha fornito i dettagli del file per questo elemento, quindi Plezy non può verificare quali file rimuoverà. Potrebbe eliminare più di quanto indicato sopra.';
	@override String get mediaDeletedSuccessfully => 'Elemento multimediale eliminato correttamente';
	@override String get mediaFailedToDelete => 'Impossibile eliminare l\'elemento multimediale';
	@override String get rate => 'Valuta';
	@override String get playFromBeginning => 'Riproduci dall\'inizio';
	@override String get playVersion => 'Riproduci versione...';
}

// Path: rateSheet
class _Translations$rateSheet$it extends Translations$rateSheet$en {
	_Translations$rateSheet$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Valuta';
	@override String get server => 'Server';
	@override String get favorite => 'Preferito';
	@override String get favorited => 'Aggiunto ai preferiti';
	@override String get saved => 'Salvato';
	@override String get noConnectedServices => 'Collega un servizio nelle Impostazioni per assegnare valutazioni anche su quel servizio.';
}

// Path: accessibility
class _Translations$accessibility$it extends Translations$accessibility$en {
	_Translations$accessibility$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String mediaCardMovie({required Object title}) => '${title}, film';
	@override String mediaCardShow({required Object title}) => '${title}, serie TV';
	@override String mediaCardEpisode({required Object title, required Object episodeInfo}) => '${title}, ${episodeInfo}';
	@override String mediaCardSeason({required Object title, required Object seasonInfo}) => '${title}, ${seasonInfo}';
	@override String get mediaCardWatched => 'visto';
	@override String mediaCardPartiallyWatched({required Object percent}) => 'visto al ${percent}%';
	@override String get mediaCardUnwatched => 'non visto';
	@override String get tapToPlay => 'Tocca per riprodurre';
	@override String get decrease => 'Diminuisci';
	@override String get increase => 'Aumenta';
	@override String decreaseValue({required Object label}) => 'Diminuisci ${label}';
	@override String increaseValue({required Object label}) => 'Aumenta ${label}';
	@override String get hue => 'Tonalità';
	@override String get saturation => 'Saturazione';
	@override String get brightness => 'Luminosità';
	@override String get hexColor => 'Colore esadecimale';
	@override String get expandText => 'Espandi il testo';
	@override String get collapseText => 'Comprimi il testo';
	@override String get alphabetNavigation => 'Navigazione alfabetica';
	@override String rowColumnPosition({required Object row, required Object rowCount, required Object column, required Object columnCount}) => 'Riga ${row} di ${rowCount}, colonna ${column} di ${columnCount}';
	@override String rowPosition({required Object row, required Object rowCount}) => 'Riga ${row} di ${rowCount}';
	@override String get autoScrollPlay => 'Avvia scorrimento automatico';
	@override String get autoScrollPause => 'Sospendi scorrimento automatico';
	@override String get hueShort => 'T';
	@override String get saturationShort => 'S';
	@override String get valueShort => 'V';
}

// Path: tooltips
class _Translations$tooltips$it extends Translations$tooltips$en {
	_Translations$tooltips$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get shufflePlay => 'Riproduzione casuale';
	@override String get playTrailer => 'Riproduci trailer';
	@override String get markAsWatched => 'Segna come visto';
	@override String get markAsUnwatched => 'Segna come non visto';
}

// Path: audioTracks
class _Translations$audioTracks$it extends Translations$audioTracks$en {
	_Translations$audioTracks$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String track({required Object n}) => 'Traccia audio ${n}';
}

// Path: videoControls
class _Translations$videoControls$it extends Translations$videoControls$en {
	_Translations$videoControls$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get audioLabel => 'Audio';
	@override String get subtitlesLabel => 'Sottotitoli';
	@override String addTime({required Object amount, required Object unit}) => '+${amount}${unit}';
	@override String get letterbox => 'Letterbox';
	@override String get fillScreen => 'Riempi lo schermo';
	@override String get stretch => 'Allunga';
	@override String get lockRotation => 'Blocca rotazione';
	@override String get unlockRotation => 'Sblocca rotazione';
	@override String get timerActive => 'Timer attivo';
	@override String playbackWillPauseIn({required Object duration}) => 'La riproduzione verrà messa in pausa tra ${duration}';
	@override String get sleepTimerEndOfVideo => 'Fine del video corrente';
	@override String get sleepTimerStopAtHeader => 'Interrompi alle';
	@override String get sleepTimerDurationHeader => 'Timer';
	@override String get playbackWillPauseAtEnd => 'La riproduzione verrà messa in pausa alla fine di questo video';
	@override String get stillWatching => 'Stai ancora guardando?';
	@override String pausingIn({required Object seconds}) => 'Pausa tra ${seconds}s';
	@override String get continueWatching => 'Continua';
	@override String get autoPlayNext => 'Riproduci automaticamente il successivo';
	@override String get playNext => 'Riproduci il successivo';
	@override String get playButton => 'Riproduci';
	@override String get pauseButton => 'Pausa';
	@override String get playbackPaused => 'In pausa';
	@override String get playbackResumed => 'Riproduzione';
	@override String get loadingVideo => 'Caricamento video';
	@override String get showPlaybackControls => 'Mostra i controlli di riproduzione';
	@override String get hidePlaybackControls => 'Nascondi i controlli di riproduzione';
	@override String seekBackwardButton({required Object seconds}) => 'Riavvolgi di ${seconds} secondi';
	@override String seekForwardButton({required Object seconds}) => 'Avanza di ${seconds} secondi';
	@override String get previousButton => 'Episodio precedente';
	@override String get nextButton => 'Episodio successivo';
	@override String get previousChapterButton => 'Capitolo precedente';
	@override String get nextChapterButton => 'Capitolo successivo';
	@override String get muteButton => 'Silenzia';
	@override String get unmuteButton => 'Riattiva audio';
	@override String get settingsButton => 'Impostazioni di riproduzione';
	@override String get tracksButton => 'Audio e sottotitoli';
	@override String get chaptersButton => 'Capitoli';
	@override String get versionQualityButton => 'Versione e qualità';
	@override String get versionColumnHeader => 'Versione';
	@override String get qualityColumnHeader => 'Qualità';
	@override String get qualityOriginal => 'Originale';
	@override String qualityPresetLabel({required Object resolution, required Object bitrate}) => '${resolution}p ${bitrate} Mbps';
	@override String get transcodeUnavailableFallback => 'Transcodifica non disponibile — riproduzione in qualità originale';
	@override String get playingOriginalAboveSource => 'Questo file è già a questa qualità o inferiore — riproduzione dell\'originale';
	@override String get serverConverted => 'Convertito dal server';
	@override String get conversionReasonBitrateLimit => 'limite fuori casa';
	@override String get conversionReasonSound => 'audio convertito';
	@override String get conversionReasonPicture => 'formato video non supportato';
	@override String get conversionReasonSubtitles => 'sottotitoli impressi';
	@override String get conversionReasonDiscImage => 'immagine disco';
	@override String get subtitleUnavailableFallback => 'Impossibile caricare i sottotitoli selezionati — la riproduzione continua senza sottotitoli';
	@override String get pipButton => 'Modalità Picture-in-Picture';
	@override String get aspectRatioButton => 'Proporzioni';
	@override String get ambientLighting => 'Illuminazione ambientale';
	@override String get fullscreenButton => 'Attiva schermo intero';
	@override String get exitFullscreenButton => 'Esci da schermo intero';
	@override String get alwaysOnTopButton => 'Sempre in primo piano';
	@override String get rotationLockButton => 'Blocco rotazione';
	@override String get lockScreen => 'Blocca schermo';
	@override String get screenLockButton => 'Blocco schermo';
	@override String get longPressToUnlock => 'Premi a lungo per sbloccare';
	@override String get timelineSlider => 'Timeline video';
	@override String get volumeSlider => 'Livello volume';
	@override String endsAt({required Object time}) => 'Termina alle ${time}';
	@override String get pipActive => 'Riproduzione in Picture-in-Picture';
	@override String get pipFailed => 'Impossibile avviare la modalità Picture-in-Picture';
	@override String get screenshotSaved => 'Schermata salvata';
	@override String zoomPercent({required Object percent}) => 'Zoom ${percent}%';
	@override String volumePercent({required Object percent}) => 'Volume ${percent}%';
	@override late final _Translations$videoControls$pipErrors$it pipErrors = _Translations$videoControls$pipErrors$it._(_root);
	@override String get chapters => 'Capitoli';
	@override String get noChaptersAvailable => 'Nessun capitolo disponibile';
	@override String get queue => 'Coda';
	@override String get noQueueItems => 'Nessun elemento in coda';
	@override String get noAudioDevicesAvailable => 'Nessun dispositivo audio disponibile';
	@override String get searchSubtitles => 'Cerca sottotitoli';
	@override String get language => 'Lingua';
	@override String get noSubtitlesFound => 'Nessun sottotitolo trovato';
	@override String get subtitleDownloaded => 'Sottotitolo scaricato';
	@override String get subtitleDownloadedNotApplied => 'Il sottotitolo è stato scaricato, ma non è stato possibile selezionarlo';
	@override String get subtitleDownloadFailed => 'Impossibile scaricare il sottotitolo';
	@override String get searchLanguages => 'Cerca lingue...';
	@override String get skipIntro => 'Salta intro';
	@override String get skipCredits => 'Salta titoli';
	@override String get nextEpisode => 'Episodio successivo';
	@override String subtitleTrack({required Object n}) => 'Traccia ${n}';
	@override String subtitleFile({required Object name}) => 'Sottotitolo ${name}';
	@override String forcedTrack({required Object label}) => '${label} (Forzato)';
	@override String get osdSubtitlesOff => 'Sottotitoli: Disattivati';
	@override String osdSubtitles({required Object track}) => 'Sottotitoli: ${track}';
	@override String osdAudio({required Object track}) => 'Audio: ${track}';
}

// Path: messages
class _Translations$messages$it extends Translations$messages$en {
	_Translations$messages$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get markedAsWatched => 'Segnato come visto';
	@override String get markedAsUnwatched => 'Segnato come non visto';
	@override String get markedAsWatchedOffline => 'Segnato come visto (verrà sincronizzato quando torni online)';
	@override String get markedAsUnwatchedOffline => 'Segnato come non visto (verrà sincronizzato quando torni online)';
	@override String autoRemovedWatchedDownload({required Object title}) => 'Rimosso automaticamente: ${title}';
	@override String autoRemovedWatchedDownloads({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'Rimosso automaticamente ${n} download già visto',
		other: 'Rimossi automaticamente ${n} download già visti',
	);
	@override String get removedFromContinueWatching => 'Rimosso da Continua a guardare';
	@override String errorLoading({required Object error}) => 'Errore: ${error}';
	@override String get searchPartialResults => 'Non è stato possibile cercare in alcuni server multimediali. Vengono mostrati i risultati disponibili.';
	@override String get streamInterrupted => 'La riproduzione si è interrotta. Premi Riproduci o vai a un altro punto per riprovare.';
	@override String get liveStreamInterrupted => 'La diretta si è interrotta. Premi Riproduci per riprovare.';
	@override String get fileInfoNotAvailable => 'Informazioni sul file non disponibili';
	@override String get playbackAuthenticationRequired => 'Accedi di nuovo al server multimediale per riprodurre questo elemento.';
	@override String get playbackServerUnavailable => 'Il server multimediale non è disponibile. Riprova più tardi.';
	@override String get playbackDataInvalid => 'Il server ha restituito informazioni di riproduzione non valide.';
	@override String get playbackCancelled => 'Riproduzione annullata.';
	@override String get playbackFailed => 'Impossibile avviare la riproduzione.';
	@override String playbackFailedDetail({required Object error}) => 'Impossibile avviare la riproduzione: ${error}';
	@override String get audioOutputFailed => 'L\'uscita audio ha smesso di rispondere. Controlla la connessione audio del televisore o del ricevitore; se anche le altre app non hanno audio, riavvia il dispositivo.';
	@override String get mediaUnavailable => 'Questo contenuto non è più disponibile.';
	@override String errorLoadingFileInfo({required Object error}) => 'Errore durante il caricamento delle informazioni sul file: ${error}';
	@override String get errorLoadingSeries => 'Errore durante il caricamento della serie';
	@override String get musicNotSupported => 'La riproduzione musicale non è ancora supportata';
	@override String get noDescriptionAvailable => 'Nessuna descrizione disponibile';
	@override String get noProfilesAvailable => 'Nessun profilo disponibile';
	@override String get contactAdminForProfiles => 'Contatta l\'amministratore del server per aggiungere profili';
	@override String get logsCleared => 'Log eliminati';
	@override String get logsCopied => 'Log copiati negli appunti';
	@override String get noLogsAvailable => 'Nessun log disponibile';
	@override String metadataRefreshing({required Object title}) => 'Aggiornamento dei metadati di "${title}"...';
	@override String metadataRefreshStarted({required Object title}) => 'Aggiornamento dei metadati avviato per "${title}"';
	@override String metadataRefreshFailed({required Object error}) => 'Impossibile aggiornare i metadati: ${error}';
	@override String get logoutConfirm => 'Vuoi uscire dall\'account?';
	@override String get noSeasonsFound => 'Nessuna stagione trovata';
	@override String get seasonsLoadFailed => 'Impossibile caricare le stagioni';
	@override String get noEpisodesFound => 'Nessun episodio trovato nella prima stagione';
	@override String get noEpisodesFoundGeneral => 'Nessun episodio trovato';
	@override String get episodesLoadFailed => 'Impossibile caricare gli episodi';
	@override String get noResultsFound => 'Nessun risultato';
	@override String sleepTimerSet({required Object label}) => 'Timer di spegnimento impostato su ${label}';
	@override String get noItemsAvailable => 'Nessun elemento disponibile';
	@override String get failedToCreatePlayQueueNoItems => 'Impossibile creare una coda di riproduzione: nessun elemento';
	@override String failedPlayback({required Object action, required Object error}) => 'Impossibile eseguire l\'azione «${action}»: ${error}';
	@override String get switchingToCompatiblePlayer => 'Passaggio al lettore compatibile...';
	@override String get serverLimitTitle => 'Riproduzione non riuscita';
	@override String get serverLimitBody => 'Errore del server (HTTP 500). È probabile che un limite di banda o transcodifica abbia impedito questa sessione. Chiedi al proprietario di modificare il limite.';
	@override String get mediaUnreadableTitle => 'File non disponibile';
	@override String get mediaUnreadableBody => 'Il server ha trovato questo elemento ma non ha potuto leggere il suo file (HTTP 404). Il file è stato probabilmente spostato o eliminato, oppure il suo storage è offline. Chiedi al proprietario del server di controllare il file e di riscansionare la libreria.';
	@override String get serverBusyTitle => 'Streaming non disponibile';
	@override String get serverBusyBody => 'Il server ha continuato a rifiutare la riproduzione in streaming di questo file (HTTP 503). Potrebbe essere in fase di riavvio, occupato oppure l\'unità in cui si trova il file potrebbe essere offline. Riprova tra qualche istante. Se il problema persiste, chiedi al proprietario del server di controllare il server e l\'unità di archiviazione del file.';
	@override String get logsUploaded => 'Log caricati';
	@override String get logsUploadFailed => 'Impossibile caricare i log';
	@override String get logId => 'ID log';
	@override String get burnedSubtitlesUseMenu => 'I sottotitoli sono incorporati in questo stream. Cambiali dal menu dei sottotitoli.';
	@override String get noVideoUrl => 'Nessun URL video disponibile';
	@override String get playbackNoMediaSources => 'Il server non ha restituito sorgenti multimediali riproducibili';
	@override String get playbackDataNotPrepared => 'La riproduzione è stata avviata prima che i relativi dati fossero pronti';
	@override String get trackSelectionNotRemembered => 'Questa scelta di traccia vale solo per la riproduzione corrente.';
	@override String get serverUnavailableForProfile => 'Nessun server disponibile per il profilo attivo';
}

// Path: subtitlingStyling
class _Translations$subtitlingStyling$it extends Translations$subtitlingStyling$en {
	_Translations$subtitlingStyling$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get text => 'Testo';
	@override String get border => 'Bordo';
	@override String get background => 'Sfondo';
	@override String get fontSize => 'Dimensione carattere';
	@override String get textColor => 'Colore del testo';
	@override String get borderSize => 'Dimensione del bordo';
	@override String get borderColor => 'Colore del bordo';
	@override String get backgroundOpacity => 'Opacità dello sfondo';
	@override String get backgroundColor => 'Colore dello sfondo';
	@override String get position => 'Posizione';
	@override String get assOverride => 'Sovrascrittura ASS';
	@override String get overrideScale => 'Ridimensiona';
	@override String get overrideForce => 'Forza';
	@override String get overrideStrip => 'Rimuovi stile';
	@override String get positionTop => 'In alto';
	@override String get positionBottom => 'In basso';
	@override String get useMargins => 'Usa i margini';
	@override String get useMarginsDescription => 'Consenti i sottotitoli testuali nello spazio esterno al video. I sottotitoli con stile possono mantenere la loro posizione originale.';
	@override String get anchorToScreen => 'Fissa allo schermo';
	@override String get anchorToScreenDescription => 'Mostra i sottotitoli testuali nelle bande nere sotto i video in formato panoramico';
	@override String get bold => 'Grassetto';
	@override String get italic => 'Corsivo';
	@override String get renderResolution => 'Risoluzione di rendering';
	@override String get renderResolutionScreen => 'Risoluzione dello schermo';
	@override String get renderResolutionVideo => 'Risoluzione del video';
}

// Path: mpvConfig
class _Translations$mpvConfig$it extends Translations$mpvConfig$en {
	_Translations$mpvConfig$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'mpv.conf';
	@override String get description => 'Impostazioni avanzate del lettore video';
	@override String get presets => 'Preset';
	@override String get noPresets => 'Nessun preset salvato';
	@override String get saveAsPreset => 'Salva come preset...';
	@override String get presetName => 'Nome preset';
	@override String get presetNameHint => 'Inserisci un nome per questo preset';
	@override String get loadPreset => 'Carica';
	@override String get deletePreset => 'Elimina';
	@override String get presetSaved => 'Preset salvato';
	@override String get presetLoaded => 'Preset caricato';
	@override String get presetDeleted => 'Preset eliminato';
	@override String get confirmDeletePreset => 'Sei sicuro di voler eliminare questo preset?';
	@override String get configPlaceholder => 'gpu-api=vulkan\nhwdec=auto\n# comment';
	@override String get lineHint => 'option=value';
	@override String get addLine => 'Aggiungi riga';
	@override String get removeLine => 'Rimuovi riga';
	@override String get embeddedVoHint => 'vo, gpu-context e gpu-api vengono ignorati su Linux: il video incorporato viene sempre renderizzato tramite vo=libmpv sul piano video e gpu-next (che gli shader di calcolo come ArtCNN richiedono) non può essere eseguito in modalità incorporata.';
}

// Path: dialog
class _Translations$dialog$it extends Translations$dialog$en {
	_Translations$dialog$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get confirmAction => 'Conferma azione';
}

// Path: profiles
class _Translations$profiles$it extends Translations$profiles$en {
	_Translations$profiles$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get addPlezyProfile => 'Aggiungi profilo Plezy';
	@override String get switchingProfile => 'Cambio profilo…';
	@override String get deleteThisProfileTitle => 'Eliminare questo profilo?';
	@override String deleteThisProfileMessage({required Object displayName}) => 'Rimuovi ${displayName}. Le connessioni resteranno invariate.';
	@override String get active => 'Attivo';
	@override String get manage => 'Gestisci';
	@override String get delete => 'Elimina';
	@override String get sectionTitle => 'Profili';
	@override String get summarySingle => 'Aggiungi profili per combinare utenti gestiti e identità locali';
	@override String summaryMultipleWithActive({required Object count, required Object activeName}) => '${count} profili · attivo: ${activeName}';
	@override String summaryMultiple({required Object count}) => '${count} profili';
	@override String get removeConnectionTitle => 'Rimuovere la connessione?';
	@override String removeConnectionMessage({required Object displayName, required Object connectionLabel}) => 'Rimuovi da ${displayName} l\'accesso a ${connectionLabel}. Gli altri profili continueranno ad avervi accesso.';
	@override String get deleteProfileTitle => 'Eliminare il profilo?';
	@override String deleteProfileMessage({required Object displayName}) => 'Rimuovi ${displayName} e le relative connessioni. I server resteranno disponibili.';
	@override String get profileNameLabel => 'Nome profilo';
	@override String get pinProtectionLabel => 'Protezione PIN';
	@override String get setPin => 'Imposta PIN';
	@override String get setPinTitle => 'Imposta PIN';
	@override String get confirmPinTitle => 'Conferma PIN';
	@override String get pinSet => 'PIN impostato';
	@override String get changePin => 'Cambia';
	@override String get removePin => 'Rimuovi';
	@override String get connectionsLabel => 'Connessioni';
	@override String get add => 'Aggiungi';
	@override String get deleteProfileButton => 'Elimina profilo';
	@override String get noConnectionsHint => 'Nessuna connessione — aggiungine una per usare questo profilo.';
	@override String get noConnections => 'Nessuna connessione';
	@override String get connectionDefault => 'Predefinita';
	@override String get makeDefault => 'Imposta come predefinita';
	@override String get removeConnection => 'Rimuovi';
	@override String get profileRenamed => 'Profilo rinominato.';
	@override String borrowAddTo({required Object displayName}) => 'Aggiungi a ${displayName}';
	@override String get borrowExplain => 'Prendi in prestito la connessione di un altro profilo. I profili protetti da PIN richiedono un PIN.';
	@override String get borrowEmpty => 'Nulla da prendere in prestito al momento.';
	@override String get borrowEmptySubtitle => 'Collega prima PlezyFin a un altro profilo.';
	@override String get borrowLoadFailed => 'Impossibile caricare le connessioni disponibili. Riprova.';
	@override String borrowFromProfile({required Object displayName}) => 'Da ${displayName}';
	@override String get borrowConnectionBorrowed => 'Connessione presa in prestito.';
	@override String get borrowFailed => 'Impossibile prendere in prestito la connessione.';
	@override String get incorrectPin => 'PIN errato.';
	@override String get incorrectPinTryAgain => 'PIN errato. Riprova.';
	@override String get newProfile => 'Nuovo profilo';
	@override String get profileNameHint => 'es. Ospiti, Bambini, Soggiorno';
	@override String get pinProtectionOptional => 'Protezione PIN (opzionale)';
	@override String get pinExplain => 'PIN a 4 cifre richiesto per cambiare profilo.';
	@override String get continueButton => 'Continua';
	@override String get pinsDontMatch => 'I PIN non corrispondono';
}

// Path: connections
class _Translations$connections$it extends Translations$connections$en {
	_Translations$connections$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get sectionTitle => 'Connessioni';
	@override String get addConnection => 'Aggiungi connessione';
	@override String get addConnectionSubtitleNoProfile => 'Collega un server PlezyFin';
	@override String addConnectionSubtitleScoped({required Object displayName}) => 'Aggiungi a ${displayName}: PlezyFin o la connessione di un altro profilo';
	@override String sessionExpiredOne({required Object name}) => 'Sessione scaduta per ${name}';
	@override String sessionExpiredMany({required Object count}) => 'Sessione scaduta per ${count} server';
	@override String get signInAgain => 'Accedi di nuovo';
	@override String editMediaBrowserTitle({required Object product}) => 'Modifica connessione ${product}';
	@override String editMediaBrowserIntro({required Object serverName}) => 'Aggiungi o rimuovi gli URL per ${serverName}. Plezy userà l\'URL raggiungibile con la latenza più bassa.';
}

// Path: accountPreferences
class _Translations$accountPreferences$it extends Translations$accountPreferences$en {
	_Translations$accountPreferences$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get sectionTitle => 'Preferenze dell\'account';
	@override String hubSubtitleSingle({required Object account}) => 'Opzioni di audio, sottotitoli e libreria salvate su ${account}';
	@override String hubSubtitleMultiple({required Object count}) => 'Opzioni di audio, sottotitoli e libreria salvate su ${count} account';
	@override String get pickAccount => 'Ogni account conserva le proprie preferenze. Scegli quale modificare.';
	@override String get storedOnAccount => 'Queste opzioni vengono salvate sull\'account stesso, quindi ogni app che vi accede le usa — inclusa Plezy sugli altri tuoi dispositivi.';
	@override String get noAccounts => 'Nessun account da configurare';
	@override String get noAccountsHint => 'Connetti un server PlezyFin: le preferenze salvate su quell\'account appariranno qui.';
	@override String get unavailable => 'Impossibile raggiungere questo account';
	@override String get loadFailed => 'Impossibile caricare queste preferenze';
	@override String get noPreference => 'Nessuna preferenza';
	@override String get notSet => 'Non impostato';
	@override late final _Translations$accountPreferences$groups$it groups = _Translations$accountPreferences$groups$it._(_root);
	@override String get preferredAudioLanguage => 'Lingua audio preferita';
	@override String get autoSelectAudio => 'Scegli l\'audio in base alla lingua';
	@override String get autoSelectAudioDescription => 'Se disattivata, viene mantenuta la traccia audio che il file indica come predefinita.';
	@override String get preferredSubtitleLanguage => 'Lingua dei sottotitoli preferita';
	@override String get subtitleMode => 'Attiva i sottotitoli';
	@override late final _Translations$accountPreferences$subtitleModes$it subtitleModes = _Translations$accountPreferences$subtitleModes$it._(_root);
	@override String get subtitleAccessibility => 'Sottotitoli SDH';
	@override late final _Translations$accountPreferences$subtitleAccessibilityOptions$it subtitleAccessibilityOptions = _Translations$accountPreferences$subtitleAccessibilityOptions$it._(_root);
	@override String get forcedSubtitles => 'Sottotitoli forzati';
	@override late final _Translations$accountPreferences$forcedSubtitleOptions$it forcedSubtitleOptions = _Translations$accountPreferences$forcedSubtitleOptions$it._(_root);
	@override String get displayMissingEpisodes => 'Mostra gli episodi mancanti';
	@override String get displayMissingEpisodesDescription => 'Elenca gli episodi noti al server ma senza un file associato.';
	@override String get hidePlayedInLatest => 'Nascondi gli elementi visti da Aggiunti di recente';
	@override String get hidePlayedInLatestDescription => 'Esclude dagli Aggiunti di recente del server gli elementi che hai già visto.';
	@override String get displayCollectionsView => 'Mostra la vista Raccolte';
	@override String get displayCollectionsViewDescription => 'Mostra la vista Raccolte del server insieme alle tue librerie.';
	@override String get rewatchingInNextUp => 'Mantieni le serie riviste in Prossimi episodi';
	@override String get rewatchingInNextUpDescription => 'Quando finisci una serie e la ricominci, Prossimi episodi segue la nuova visione invece di rimuovere la serie.';
	@override String get watchedIndicator => 'Indicatori di visione';
	@override late final _Translations$accountPreferences$watchedIndicatorOptions$it watchedIndicatorOptions = _Translations$accountPreferences$watchedIndicatorOptions$it._(_root);
	@override String get mediaReviewsVisibility => 'Valutazioni e recensioni';
	@override late final _Translations$accountPreferences$mediaReviewsOptions$it mediaReviewsOptions = _Translations$accountPreferences$mediaReviewsOptions$it._(_root);
}

// Path: discover
class _Translations$discover$it extends Translations$discover$en {
	_Translations$discover$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Esplora';
	@override String get noContentAvailable => 'Nessun contenuto disponibile';
	@override String get addMediaToLibraries => 'Aggiungi contenuti multimediali alle tue librerie';
	@override String get continueWatching => 'Continua a guardare';
	@override String continueWatchingIn({required Object library}) => 'Continua a guardare in ${library}';
	@override String get nextUp => 'Prossimi episodi';
	@override String nextUpIn({required Object library}) => 'Prossimi episodi in ${library}';
	@override String get recentlyAdded => 'Aggiunti di recente';
	@override String recentlyAddedIn({required Object library}) => 'Aggiunti di recente in ${library}';
	@override String latestAlbumsIn({required Object library}) => 'Ultimi album in ${library}';
	@override String recentlyPlayedIn({required Object library}) => 'Riprodotti di recente in ${library}';
	@override String mostPlayedIn({required Object library}) => 'Più riprodotti in ${library}';
	@override String playEpisode({required Object season, required Object episode}) => 'S${season}E${episode}';
	@override String get overview => 'Panoramica';
	@override String get cast => 'Attori';
	@override String get extras => 'Trailer ed extra';
	@override String get studio => 'Studio';
	@override String get rating => 'Valutazione';
	@override String get director => 'Regista';
	@override String get directors => 'Registi';
	@override String get movie => 'Film';
	@override String get tvShow => 'Serie TV';
	@override String minutesLeft({required Object minutes}) => '${minutes} minuti rimanenti';
	@override String get moreLikeThis => 'Altri contenuti simili';
	@override String titleCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: '${n} titolo',
		other: '${n} titoli',
	);
}

// Path: errors
class _Translations$errors$it extends Translations$errors$en {
	_Translations$errors$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String searchFailed({required Object error}) => 'Ricerca non riuscita: ${error}';
	@override String get searchUnavailable => 'La ricerca non ha potuto raggiungere alcun server multimediale.';
	@override String connectionTimeout({required Object context}) => 'Tempo scaduto per la connessione durante il caricamento di ${context}';
	@override String get connectionFailed => 'Impossibile connettersi al server multimediale';
	@override String unableToLoad({required Object context}) => 'Impossibile caricare ${context}. Riprova.';
	@override String get noClientAvailable => 'Nessun client disponibile';
	@override String failedToSwitchProfile({required Object displayName}) => 'Impossibile passare a ${displayName}';
	@override String failedToDeleteProfile({required Object displayName}) => 'Impossibile eliminare ${displayName}';
	@override String get failedToRate => 'Impossibile aggiornare la valutazione';
	@override String get reasonTimedOut => 'il tempo di connessione è scaduto';
	@override String get reasonUnreachable => 'non è stato possibile raggiungere il server';
	@override String get reasonRefused => 'il server ha rifiutato la richiesta';
	@override String get reasonNotFound => 'l\'elemento non è più presente sul server';
	@override String get reasonServerError => 'il server ha segnalato un errore';
	@override String get reasonCancelled => 'la richiesta è stata annullata';
	@override String get reasonUnexpected => 'si è verificato un errore imprevisto';
}

// Path: libraries
class _Translations$libraries$it extends Translations$libraries$en {
	_Translations$libraries$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Librerie';
	@override String get fallbackTitle => 'Libreria';
	@override String get refreshMetadata => 'Aggiorna metadati';
	@override String get noLibrariesFound => 'Nessuna libreria trovata';
	@override String get allLibrariesHidden => 'Tutte le librerie sono nascoste';
	@override String hiddenLibrariesCount({required Object count}) => 'Librerie nascoste (${count})';
	@override String get thisLibraryIsEmpty => 'Questa libreria è vuota';
	@override String get noItemsMatchFilters => 'Nessun elemento corrisponde ai filtri attivi';
	@override String get resetFilters => 'Reimposta filtri';
	@override String get all => 'Tutto';
	@override String get clearAll => 'Azzera tutto';
	@override String refreshMetadataConfirm({required Object title}) => 'Vuoi aggiornare i metadati di "${title}"?';
	@override String get manageLibraries => 'Gestisci librerie';
	@override String get sort => 'Ordina';
	@override String get sortBy => 'Ordina per';
	@override String get filters => 'Filtri';
	@override String get confirmActionMessage => 'Sei sicuro di voler eseguire questa azione?';
	@override String get libraryOptions => 'Opzioni libreria';
	@override String get content => 'contenuto della libreria';
	@override String get selectLibrary => 'Seleziona libreria';
	@override String filtersWithCount({required Object count}) => 'Filtri (${count})';
	@override String get noRecommendations => 'Nessun consiglio disponibile';
	@override String get noCollections => 'Nessuna raccolta in questa libreria';
	@override String get noFoldersFound => 'Nessuna cartella trovata';
	@override String get folders => 'cartelle';
	@override late final _Translations$libraries$tabs$it tabs = _Translations$libraries$tabs$it._(_root);
	@override late final _Translations$libraries$groupings$it groupings = _Translations$libraries$groupings$it._(_root);
	@override late final _Translations$libraries$filterCategories$it filterCategories = _Translations$libraries$filterCategories$it._(_root);
	@override late final _Translations$libraries$sortLabels$it sortLabels = _Translations$libraries$sortLabels$it._(_root);
}

// Path: about
class _Translations$about$it extends Translations$about$en {
	_Translations$about$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Informazioni';
	@override String get openSourceLicenses => 'Licenze open source';
	@override String versionLabel({required Object version}) => 'Versione ${version}';
	@override String get appDescription => 'Un elegante client PlezyFin per Flutter';
	@override String get viewLicensesDescription => 'Visualizza le licenze delle librerie di terze parti';
}

// Path: hubDetail
class _Translations$hubDetail$it extends Translations$hubDetail$en {
	_Translations$hubDetail$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Titolo';
	@override String get releaseYear => 'Anno di uscita';
	@override String get dateAdded => 'Data di aggiunta';
	@override String get rating => 'Valutazione';
	@override String get noItemsFound => 'Nessun elemento trovato';
}

// Path: logs
class _Translations$logs$it extends Translations$logs$en {
	_Translations$logs$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get clearLogs => 'Cancella log';
	@override String get copyLogs => 'Copia log';
	@override String get uploadLogs => 'Carica log';
}

// Path: startup
class _Translations$startup$it extends Translations$startup$en {
	_Translations$startup$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get failedTitle => 'Plezy non ha potuto avviarsi';
	@override String get failedBody => 'Si è verificato un errore durante l\'avvio. I dettagli seguenti indicano cosa non ha funzionato.';
	@override String get failedBodyRepairable => 'Il file delle impostazioni salvate di Plezy è danneggiato e deve essere ricostruito prima che Plezy possa avviarsi. Riprovare non servirà: scegli Ripara storage.';
	@override String get phaseLabel => 'Passaggio';
	@override String get showDetails => 'Mostra dettagli';
	@override String get hideDetails => 'Nascondi dettagli';
	@override String get copyDetails => 'Copia dettagli';
	@override String get detailsCopied => 'Dettagli copiati negli appunti';
	@override String get uploadDetails => 'Carica dettagli';
	@override String get repairStorage => 'Ripara storage';
	@override String get repairTitle => 'Riparare i dati archiviati?';
	@override String get repairBodyCommon => 'Il file delle impostazioni di Plezy è danneggiato e non può essere letto. La riparazione ripristina ogni impostazione al suo valore predefinito.';
	@override String get repairBodyOneCredential => 'Un accesso salvato è danneggiato e non può essere letto. La riparazione rimuove solo quello; le altre impostazioni restano intatte.';
	@override String get repairBodySignInsKept => 'I tuoi server e profili dovrebbero rimanere con accesso effettuato.';
	@override String get repairBodySignInsLost => 'La chiave che protegge i tuoi accessi salvati non può essere recuperata da questo file, quindi dovrai effettuare di nuovo l\'accesso a ogni server e profilo. Nulla sul tuo server multimediale è interessato.';
	@override String get repairBodySessionsUncertain => 'Seerr è salvato separatamente e potrebbe non essere conservato. Plezy ti dirà esattamente cosa ha mantenuto.';
	@override String get repairConfirm => 'Ripara';
	@override String get repairSucceeded => 'Storage riparato';
	@override String get repairNeedsRestart => 'Storage riparato — riavvio richiesto';
	@override String get restartRequiredBody => 'I tuoi dati sono stati riparati, ma Plezy deve ripartire da zero prima di poterli usare. Chiudi Plezy e riaprilo.';
	@override String get quitPlezy => 'Esci da Plezy';
	@override String get repairFailed => 'Riparazione non riuscita';
	@override String get repairKeptSignIns => 'I tuoi server e profili hanno ancora l\'accesso effettuato.';
	@override String get repairLostSignIns => 'La chiave che protegge i tuoi accessi salvati non ha potuto essere recuperata. Dovrai effettuare di nuovo l\'accesso a ogni server e profilo.';
	@override String get repairLostSessions => 'La connessione a Seerr è andata persa e deve essere ricollegata.';
	@override String get backupTitle => 'È stata conservata una copia del file danneggiato';
	@override String get backupWarning => 'Contiene le tue credenziali di accesso. Non caricarla né condividerla.';
	@override String get deleteBackup => 'Elimina copia';
	@override String get backupDeleted => 'Copia eliminata.';
	@override String get previousFailureTitle => 'Plezy non è riuscito ad avviarsi l\'ultima volta';
}

// Path: licenses
class _Translations$licenses$it extends Translations$licenses$en {
	_Translations$licenses$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get relatedPackages => 'Pacchetti correlati';
	@override String get license => 'Licenza';
	@override String licenseNumber({required Object number}) => 'Licenza ${number}';
	@override String licensesCount({required Object count}) => '${count} licenze';
}

// Path: navigation
class _Translations$navigation$it extends Translations$navigation$en {
	_Translations$navigation$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get libraries => 'Librerie';
	@override String get downloads => 'Download';
	@override String get liveTv => 'Diretta';
	@override String get explore => 'Esplora';
}

// Path: explore
class _Translations$explore$it extends Translations$explore$en {
	_Translations$explore$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Esplora';
	@override String get selectSource => 'Seleziona fonte';
	@override late final _Translations$explore$rows$it rows = _Translations$explore$rows$it._(_root);
	@override late final _Translations$explore$status$it status = _Translations$explore$status$it._(_root);
	@override String episodeCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: '${n} episodio',
		other: '${n} episodi',
	);
	@override String get cast => 'Attori';
	@override String get characters => 'Personaggi';
	@override String get addToWatchlist => 'Aggiungi alla lista da guardare';
	@override String get removeFromWatchlist => 'Rimuovi dalla lista da guardare';
	@override String get addedToWatchlist => 'Aggiunto alla lista titoli';
	@override String get removedFromWatchlist => 'Rimosso dalla lista titoli';
	@override String get watchlistUpdateFailed => 'Impossibile aggiornare la lista da guardare';
	@override String get watchlistNoMatch => 'Impossibile associare questo elemento a una lista titoli';
	@override String get notInLibrary => 'Non è nella tua libreria';
	@override String get inTheseLibraries => 'In queste librerie';
	@override String get checkingLibrary => 'Ricerca nella tua libreria...';
	@override String libraryCheckFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'Impossibile controllare ${n} server',
		other: 'Impossibile controllare ${n} server',
	);
	@override String get emptyTitle => 'Ancora niente qui';
	@override String emptyMessage({required Object source}) => 'Le sezioni di ${source} appariranno qui quando saranno disponibili dei contenuti.';
	@override String searchHint({required Object source}) => 'Cerca su ${source}';
	@override String searchEmpty({required Object query}) => 'Nessun risultato per "${query}"';
	@override String searchPrompt({required Object source}) => 'Cerca film e serie TV su ${source}.';
	@override String get searchFailed => 'Ricerca fallita. Controlla la connessione e riprova.';
	@override late final _Translations$explore$badge$it badge = _Translations$explore$badge$it._(_root);
	@override late final _Translations$explore$stats$it stats = _Translations$explore$stats$it._(_root);
	@override late final _Translations$explore$season$it season = _Translations$explore$season$it._(_root);
	@override late final _Translations$explore$format$it format = _Translations$explore$format$it._(_root);
	@override late final _Translations$explore$sourceMaterial$it sourceMaterial = _Translations$explore$sourceMaterial$it._(_root);
	@override late final _Translations$explore$creditRole$it creditRole = _Translations$explore$creditRole$it._(_root);
	@override late final _Translations$explore$relation$it relation = _Translations$explore$relation$it._(_root);
	@override String broadcast({required Object day, required Object time}) => 'Va in onda ${day} alle ${time}';
	@override String broadcastWithZone({required Object day, required Object time, required Object timezone}) => 'Va in onda ${day} alle ${time} ${timezone}';
	@override late final _Translations$explore$detail$it detail = _Translations$explore$detail$it._(_root);
	@override String totalResults({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: '${n} risultato',
		other: '${n} risultati',
	);
}

// Path: liveTv
class _Translations$liveTv$it extends Translations$liveTv$en {
	_Translations$liveTv$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'TV in diretta';
	@override String get guide => 'Guida';
	@override String get noChannels => 'Nessun canale disponibile';
	@override String get noDvr => 'Nessun DVR configurato su alcun server';
	@override String get serverUnavailable => 'Il server TV in diretta non è disponibile.';
	@override String get serverNotConnected => 'Il server TV in diretta non è connesso.';
	@override String get noPrograms => 'Nessun dato di programma disponibile';
	@override String get liveStreamFailed => 'Streaming in diretta non riuscito';
	@override String get unknownProgram => 'Programma sconosciuto';
	@override String channelNumber({required Object number}) => 'Canale ${number}';
	@override String get unknownChannel => 'Canale sconosciuto';
	@override String get live => 'IN DIRETTA';
	@override String get reloadGuide => 'Ricarica la guida';
	@override String get searchGuide => 'Cerca nella guida';
	@override String get searchHint => 'Cerca canali e programmi';
	@override String searchNoResults({required Object query}) => 'Nessuna corrispondenza per "${query}"';
	@override String get channelsSection => 'Canali';
	@override String get programsSection => 'Programmi';
	@override String get now => 'Ora';
	@override String get today => 'Oggi';
	@override String get tomorrow => 'Domani';
	@override String get midnight => 'Mezzanotte';
	@override String get overnight => 'Durante la notte';
	@override String get morning => 'Mattina';
	@override String get daytime => 'Giornata';
	@override String get evening => 'Sera';
	@override String get lateNight => 'Tarda notte';
	@override String get watchChannel => 'Guarda il canale';
	@override String get favorites => 'Preferiti';
	@override String get watchlist => 'Lista da guardare';
	@override String get reorderFavorites => 'Riordina i preferiti';
	@override String get noFavoriteChannels => 'Nessun canale preferito';
	@override String get noFavoriteChannelsHint => 'Mostra tutti i canali, quindi tieni premuto un canale per aggiungerlo ai preferiti.';
	@override String get showAllChannels => 'Mostra tutti i canali';
	@override String get favoritesLoadFailed => 'Impossibile caricare i preferiti. Controlla la connessione e riprova.';
	@override String get favoritesUpdateFailed => 'Impossibile aggiornare i preferiti. Controlla la connessione e riprova.';
	@override String get joinSession => 'Partecipa alla sessione in corso';
	@override String watchFromStart({required Object minutes}) => 'Guarda dall\'inizio (${minutes} min fa)';
	@override String get watchLive => 'Guarda in diretta';
	@override String get goToLive => 'Vai alla diretta';
	@override String get record => 'Registra';
	@override String get recordEpisode => 'Registra episodio';
	@override String get recordSeries => 'Registra serie';
	@override String get recordOptions => 'Opzioni di registrazione';
	@override String get saveTo => 'Salva in';
	@override String get recordings => 'Registrazioni';
	@override String get scheduledRecordings => 'Programmate';
	@override String get recordingRules => 'Regole di registrazione';
	@override String get noScheduledRecordings => 'Nessuna registrazione in programma';
	@override String get manageRecording => 'Gestisci registrazione';
	@override String get cancelRecording => 'Annulla registrazione';
	@override String get cancelRecordingTitle => 'Annullare questa registrazione?';
	@override String cancelRecordingMessage({required Object title}) => '${title} non sarà più registrato.';
	@override String get deleteRule => 'Elimina regola';
	@override String get deleteRuleTitle => 'Eliminare la regola di registrazione?';
	@override String deleteRuleMessage({required Object title}) => 'I prossimi episodi di ${title} non saranno registrati.';
	@override String get recordingScheduled => 'Registrazione programmata';
	@override String get alreadyScheduled => 'La registrazione di questo programma è già pianificata';
	@override String get dvrAdminRequired => 'Le impostazioni DVR richiedono un account amministratore';
	@override String get recordingFailed => 'Impossibile programmare la registrazione';
	@override String get recordingTargetMissing => 'Impossibile determinare la libreria di registrazione';
	@override String get recordNotAvailable => 'Registrazione non disponibile per questo programma';
	@override String get recordingCancelled => 'Registrazione annullata';
	@override String get recordingRuleDeleted => 'Regola di registrazione eliminata';
	@override String get processRecordingRules => 'Rielabora le regole';
	@override String get recordingInProgress => 'Registrazione in corso';
	@override String recordingsCount({required Object count}) => '${count} programmate';
	@override String get editRule => 'Modifica regola';
	@override String get editRuleAction => 'Modifica';
	@override String get recordingRuleUpdated => 'Regola di registrazione aggiornata';
	@override String get guideReloadRequested => 'Aggiornamento della guida richiesto';
	@override String get guideReloadFailed => 'Impossibile aggiornare la guida';
	@override String get rulesProcessRequested => 'Rielaborazione delle regole richiesta';
	@override String get rulesProcessFailed => 'Impossibile rielaborare le regole di registrazione';
	@override late final _Translations$liveTv$recordSettings$it recordSettings = _Translations$liveTv$recordSettings$it._(_root);
	@override String invalidPlaybackData({required Object product}) => '${product} ha restituito dati di riproduzione della TV in diretta non validi';
	@override String get failedToStartChannel => 'Impossibile avviare il canale in diretta';
	@override String get failedToBuildStreamUrl => 'Impossibile creare l\'URL dello stream';
	@override String playbackStartFailed({required Object reason}) => 'Impossibile avviare il canale: ${reason}';
	@override String channelSwitchFailed({required Object reason}) => 'Impossibile cambiare canale: ${reason}';
}

// Path: collections
class _Translations$collections$it extends Translations$collections$en {
	_Translations$collections$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Raccolte';
	@override String get collection => 'Raccolta';
	@override String get empty => 'La raccolta è vuota';
	@override String get deleteCollection => 'Elimina raccolta';
	@override String deleteConfirm({required Object title}) => 'Eliminare "${title}"? Non si può annullare.';
	@override String get deleted => 'Raccolta eliminata';
	@override String get deleteFailed => 'Impossibile eliminare la raccolta';
	@override String deleteFailedWithError({required Object error}) => 'Impossibile eliminare la raccolta: ${error}';
}

// Path: playlists
class _Translations$playlists$it extends Translations$playlists$en {
	_Translations$playlists$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Playlist';
	@override String get playlist => 'Playlist';
	@override String get noPlaylists => 'Nessuna playlist trovata';
	@override String get delete => 'Elimina playlist';
	@override String get removeItem => 'Rimuovi dalla playlist';
	@override String itemCount({required Object count}) => '${count} elementi';
	@override String get oneItem => '1 elemento';
	@override String get emptyPlaylist => 'Questa playlist è vuota';
	@override String get deleteConfirm => 'Eliminare playlist?';
	@override String deleteMessage({required Object name}) => 'Sei sicuro di voler eliminare "${name}"?';
	@override String get deleted => 'Playlist eliminata';
	@override String get itemRemoved => 'Rimosso dalla playlist';
	@override String get errorDeleting => 'Impossibile eliminare la playlist';
	@override String get errorReordering => 'Impossibile riordinare l\'elemento della playlist';
	@override String get errorRemoving => 'Impossibile rimuovere l\'elemento dalla playlist';
}

// Path: watchTogether
class _Translations$watchTogether$it extends Translations$watchTogether$en {
	_Translations$watchTogether$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Guarda insieme';
	@override String get description => 'Guarda contenuti in sincronia con amici e familiari';
	@override String get createSession => 'Crea sessione';
	@override String get creating => 'Creazione...';
	@override String get joinSession => 'Partecipa a una sessione';
	@override String get joining => 'Connessione...';
	@override String get controlMode => 'Modalità di controllo';
	@override String get controlModeQuestion => 'Chi può controllare la riproduzione?';
	@override String get hostOnly => 'Solo l\'host';
	@override String get anyone => 'Tutti';
	@override String get hostingSession => 'Stai ospitando la sessione';
	@override String get inSession => 'Sessione in corso';
	@override String get sessionCode => 'Codice della sessione';
	@override String get openSessionControls => 'Apri i controlli della sessione di Guarda insieme';
	@override String get copySessionCode => 'Copia il codice della sessione';
	@override String get hostControlsPlayback => 'L\'host controlla la riproduzione';
	@override String get anyoneCanControl => 'Tutti possono controllare la riproduzione';
	@override String get hostControls => 'L\'host controlla';
	@override String get anyoneControls => 'Tutti possono controllare';
	@override String get participants => 'Partecipanti';
	@override String get host => 'Host';
	@override String get hostBadge => 'HOST';
	@override String get youAreHost => 'Sei l\'host';
	@override String get makeHost => 'Rendi host';
	@override String get makeHostQuestion => 'Trasferire il ruolo di host?';
	@override String makeHostConfirm({required Object name}) => '${name} controllerà la riproduzione e guiderà la sessione per tutti.';
	@override String get transfer => 'Trasferisci';
	@override String hostChangedTo({required Object name}) => '${name} è ora l\'host';
	@override String get youAreNowHost => 'Ora sei l\'host';
	@override String hostTransferFailed({required Object name}) => 'Impossibile rendere ${name} l\'host';
	@override String get watchingWithOthers => 'In visione con altri partecipanti';
	@override String get endSession => 'Termina la sessione';
	@override String get leaveSession => 'Abbandona la sessione';
	@override String get endSessionQuestion => 'Terminare la sessione?';
	@override String get leaveSessionQuestion => 'Abbandonare la sessione?';
	@override String get endSessionConfirm => 'Questo terminerà la sessione per tutti i partecipanti.';
	@override String get leaveSessionConfirm => 'Sarai rimosso dalla sessione.';
	@override String get endSessionConfirmOverlay => 'Questo terminerà la sessione di visione per tutti i partecipanti.';
	@override String get leaveSessionConfirmOverlay => 'Sarai disconnesso dalla sessione di visione.';
	@override String get end => 'Termina';
	@override String get leave => 'Abbandona';
	@override String get syncing => 'Sincronizzazione...';
	@override String get joinWatchSession => 'Partecipa alla sessione di visione';
	@override String get enterCodeHint => 'Inserisci codice di 5 caratteri';
	@override String get pasteFromClipboard => 'Incolla dagli appunti';
	@override String get pleaseEnterCode => 'Inserisci un codice della sessione';
	@override String get codeMustBe5Chars => 'Il codice della sessione deve contenere 5 caratteri';
	@override String get joinInstructions => 'Inserisci il codice della sessione dell\'host per partecipare.';
	@override String get failedToCreate => 'Impossibile creare la sessione';
	@override String get failedToJoin => 'Impossibile unirsi alla sessione';
	@override String get sessionCodeCopied => 'Codice della sessione copiato negli appunti';
	@override String get relayUnreachable => 'Il server relay non è raggiungibile. Eventuali blocchi dell\'ISP potrebbero impedire l\'uso di Guarda insieme.';
	@override String get reconnectingToHost => 'Riconnessione all\'host...';
	@override String get currentPlayback => 'Riproduzione corrente';
	@override String get joinCurrentPlayback => 'Unisciti alla riproduzione corrente';
	@override String get joinCurrentPlaybackDescription => 'Torna a ciò che l\'host sta guardando in questo momento';
	@override String get failedToOpenCurrentPlayback => 'Impossibile aprire la riproduzione corrente';
	@override String participantJoined({required Object name}) => '${name} si è unito';
	@override String participantLeft({required Object name}) => '${name} se ne è andato';
	@override String participantPaused({required Object name}) => '${name} ha messo in pausa';
	@override String participantResumed({required Object name}) => '${name} ha ripreso';
	@override String participantSeeked({required Object name}) => '${name} ha cambiato la posizione di riproduzione';
	@override String participantChangedSpeed({required Object name, required Object speed}) => '${name} ha impostato la velocità a ${speed}';
	@override String participantBuffering({required Object name}) => '${name} è in buffering';
	@override String participantNeedsUpdate({required Object name}) => '${name} usa una versione precedente dell\'app — sincronizzazione non disponibile';
	@override String resumingWithout({required Object name}) => 'Ripresa senza ${name}';
	@override String get waitingForParticipants => 'In attesa che gli altri carichino...';
	@override String waitingForName({required Object name}) => 'In attesa di ${name}...';
	@override String get recentRooms => 'Stanze usate di recente';
	@override String get renameRoom => 'Rinomina stanza';
	@override String get removeRoom => 'Rimuovi';
	@override String get guestSwitchUnavailable => 'Impossibile cambiare — server non disponibile per la sincronizzazione';
	@override String get guestSwitchFailed => 'Impossibile cambiare — contenuto non trovato su questo server';
	@override String get defaultDisplayName => 'Utente';
	@override late final _Translations$watchTogether$errors$it errors = _Translations$watchTogether$errors$it._(_root);
}

// Path: downloads
class _Translations$downloads$it extends Translations$downloads$en {
	_Translations$downloads$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Download';
	@override String get manage => 'Gestisci';
	@override String get tvShows => 'Serie TV';
	@override String get movies => 'Film';
	@override String tracksQueued({required Object count}) => '${count} brani in coda per il download';
	@override String get noDownloads => 'Ancora nessun download';
	@override String get noDownloadsDescription => 'I contenuti scaricati appariranno qui per la visualizzazione offline';
	@override String get downloadNow => 'Scarica';
	@override String get deleteDownload => 'Elimina il download';
	@override String get retryDownload => 'Riprova il download';
	@override String get downloadQueued => 'Download in coda';
	@override String get downloadResumed => 'Download ripreso';
	@override String get serverErrorBitrate => 'Errore server: il file può superare il limite di bitrate remoto';
	@override String get storageFull => 'I download sono stati interrotti per preservare lo spazio disponibile. Libera spazio o scegli un’altra posizione di download, quindi riprova.';
	@override String get storageUnavailable => 'I download sono stati interrotti perché non è stato possibile verificare lo spazio di archiviazione disponibile. Controlla la posizione di download e riprova.';
	@override String episodesQueued({required Object count}) => '${count} episodi in coda per il download';
	@override String get downloadDeleted => 'Download eliminato';
	@override String deleteConfirm({required Object title}) => 'Eliminare "${title}" da questo dispositivo?';
	@override String get cancelledDownloadTitle => 'Download annullato';
	@override String get cancelledDownloadMessage => 'Questo download è stato annullato. Cosa vuoi fare?';
	@override String get allEpisodesAlreadyDownloaded => 'Tutti gli episodi sono già stati scaricati';
	@override String get resumeDownload => 'Riprendi il download';
	@override String get cancelledDownload => 'Download annullato';
	@override String syncingFile({required Object file, required Object status}) => '${file} (sincronizzazione ${status})';
	@override String downloadedFileClickToComplete({required Object file}) => '${file} scaricato — fai clic per completare';
	@override String get partialDownloadClickToComplete => 'Scaricato parzialmente — fai clic per completare';
	@override String get deleting => 'Eliminazione...';
	@override String deletingWithProgress({required Object title, required Object current, required Object total}) => 'Eliminazione di ${title}... (${current} di ${total})';
	@override String get queuedTooltip => 'In coda';
	@override String queuedFilesTooltip({required Object files}) => 'In coda: ${files}';
	@override String get downloadingTooltip => 'Download in corso...';
	@override String downloadingFilesTooltip({required Object files}) => 'Download di ${files}';
	@override String get noDownloadsTree => 'Nessun download';
	@override String get pauseAll => 'Metti tutto in pausa';
	@override String get resumeAll => 'Riprendi tutto';
	@override String get deleteAll => 'Elimina tutto';
	@override String get selectVersion => 'Seleziona la versione';
	@override String get allEpisodes => 'Tutti gli episodi';
	@override String get unwatchedOnly => 'Solo non visti';
	@override String nextNUnwatched({required Object count}) => 'Prossimi ${count} episodi non visti';
	@override String get customAmount => 'Quantità personalizzata...';
	@override String get includeSpecials => 'Includi gli speciali';
	@override String get howManyEpisodes => 'Quanti episodi?';
	@override String get invalidEpisodeCount => 'Inserisci un numero di episodi valido.';
	@override String get keepSynced => 'Mantieni sincronizzato';
	@override String get downloadOnce => 'Scarica una volta';
	@override String keepNUnwatched({required Object count}) => 'Mantieni ${count} episodi non visti';
	@override String get editSyncRule => 'Modifica regola di sincronizzazione';
	@override String get removeSyncRule => 'Rimuovi regola di sincronizzazione';
	@override String removeSyncRuleConfirm({required Object title}) => 'Interrompere la sincronizzazione di "${title}"? Gli episodi scaricati verranno mantenuti.';
	@override String removeListSyncRuleConfirm({required Object title}) => 'Interrompere la sincronizzazione di "${title}"?';
	@override String get deleteSyncRuleDownloads => 'Elimina anche i download associati';
	@override String get deleteSyncRuleDownloadsDescription => 'I download usati da un\'altra regola di sincronizzazione o da un altro profilo verranno conservati.';
	@override String syncRuleCreated({required Object count}) => 'Regola di sincronizzazione creata — ${count} episodi non visti mantenuti';
	@override String get syncRuleUpdated => 'Regola di sincronizzazione aggiornata';
	@override String get syncRuleRemoved => 'Regola di sincronizzazione rimossa';
	@override String get syncRuleAndDownloadsRemoved => 'Regola di sincronizzazione e download associati rimossi';
	@override String get syncRuleCleanupBusy => 'Le regole di sincronizzazione sono in fase di aggiornamento. Riprova tra un momento.';
	@override String get syncRuleCleanupUnavailable => 'Non è stato possibile identificare in sicurezza i download associati. Riconnetti il server e riprova, oppure rimuovi la regola senza eliminare i download.';
	@override String syncedNewEpisodes({required Object count, required Object title}) => '${count} nuovi episodi sincronizzati per ${title}';
	@override String get activeSyncRules => 'Regole di sincronizzazione';
	@override String get noSyncRules => 'Nessuna regola di sincronizzazione';
	@override String get manageSyncRule => 'Gestisci sincronizzazione';
	@override String get editEpisodeCount => 'Numero di episodi';
	@override String get editSyncFilter => 'Filtro di sincronizzazione';
	@override String get syncAllItems => 'Sincronizzazione di tutti gli elementi';
	@override String get syncUnwatchedItems => 'Sincronizzazione degli elementi non visti';
	@override String syncRuleServerContext({required Object server, required Object status}) => 'Server: ${server} • ${status}';
	@override String get syncRuleAvailable => 'Disponibile';
	@override String get syncRuleOffline => 'Offline';
	@override String get syncRuleSignInRequired => 'Accesso richiesto';
	@override String get syncRuleNotAvailableForProfile => 'Non disponibile per il profilo attuale';
	@override String get syncRuleUnknownServer => 'Server sconosciuto';
	@override String get syncRuleListCreated => 'Regola di sincronizzazione creata';
	@override late final _Translations$downloads$backgroundWarning$it backgroundWarning = _Translations$downloads$backgroundWarning$it._(_root);
	@override String get options => 'Opzioni download';
	@override late final _Translations$downloads$groupings$it groupings = _Translations$downloads$groupings$it._(_root);
	@override String get unknownLibrary => 'Libreria sconosciuta';
	@override String get unknownShow => 'Serie sconosciuta';
	@override String get unknownSeason => 'Stagione sconosciuta';
	@override String get unknownAlbum => 'Album sconosciuto';
	@override String completedOfTotal({required Object completed, required Object total}) => '${completed}/${total} completati';
	@override String get errorFileNotFound => 'File non trovato (404)';
	@override String get errorDownloadFailed => 'Download non riuscito';
	@override String errorPostProcessing({required Object error}) => 'Post-elaborazione non riuscita: ${error}';
	@override String get notificationDownloading => 'Download in corso...';
	@override String get notificationComplete => 'Download completato';
	@override String get notificationPaused => 'Download in pausa';
}

// Path: shaders
class _Translations$shaders$it extends Translations$shaders$en {
	_Translations$shaders$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Shader';
	@override String get noShaderDescription => 'Nessun miglioramento video';
	@override String get nvscalerDescription => 'Ridimensionamento NVIDIA per video più nitido';
	@override String get artcnnVariantNeutral => 'Neutro';
	@override String get artcnnVariantDenoise => 'Riduzione rumore';
	@override String get artcnnVariantDenoiseSharpen => 'Riduzione rumore + nitidezza';
	@override String get qualityFast => 'Veloce';
	@override String get qualityHQ => 'Alta qualità';
	@override String get mode => 'Modalità';
	@override String get importShader => 'Importa shader';
	@override String get customShaderDescription => 'Shader GLSL personalizzato';
	@override String get shaderImported => 'Shader importato';
	@override String get shaderImportFailed => 'Impossibile importare lo shader';
	@override String get deleteShader => 'Elimina shader';
	@override String deleteShaderConfirm({required Object name}) => 'Eliminare "${name}"?';
}

// Path: companionRemote
class _Translations$companionRemote$it extends Translations$companionRemote$en {
	_Translations$companionRemote$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Telecomando';
	@override String connectedTo({required Object name}) => 'Connesso a ${name}';
	@override String get unknownDevice => 'Dispositivo sconosciuto';
	@override late final _Translations$companionRemote$session$it session = _Translations$companionRemote$session$it._(_root);
	@override late final _Translations$companionRemote$pairing$it pairing = _Translations$companionRemote$pairing$it._(_root);
	@override late final _Translations$companionRemote$remote$it remote = _Translations$companionRemote$remote$it._(_root);
	@override late final _Translations$companionRemote$errors$it errors = _Translations$companionRemote$errors$it._(_root);
	@override String get closedBeforeAuth => 'La connessione si è chiusa prima dell\'autenticazione';
}

// Path: videoSettings
class _Translations$videoSettings$it extends Translations$videoSettings$en {
	_Translations$videoSettings$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get playbackSpeed => 'Velocità di riproduzione';
	@override String get normalSpeed => 'Normale';
	@override String sleepTimerActive({required Object duration}) => 'Attivo (${duration})';
	@override String get zoom => 'Zoom';
	@override String get sleepTimer => 'Timer di spegnimento';
	@override String get audioSync => 'Sincronizzazione audio';
	@override String get subtitleSync => 'Sincronizzazione sottotitoli';
	@override String get hdr => 'HDR';
	@override String get hdrUnsupported => 'HDR non è disponibile qui: questo compositore desktop o questa uscita video non possono gestirlo.';
	@override String get hdrToneMapping => 'Mappatura dei toni HDR';
	@override String get hdrToneMappingCompositor => 'Compositore';
	@override String get hdrToneMappingCompositorDescription => 'Trasmette i metadati HDR della sorgente e lascia che il compositore desktop esegua la mappatura.';
	@override String get hdrToneMappingPlayer => 'Lettore';
	@override String get hdrToneMappingPlayerDescription => 'Esegue nel lettore la mappatura in base alla luminosità di picco dello schermo, quindi comunica il risultato al compositore.';
	@override String get hdrToneMappingFailed => 'Impossibile modificare la mappatura dei toni HDR: la modalità precedente è ancora attiva.';
	@override String get audioOutput => 'Uscita audio';
	@override String get performanceOverlay => 'Overlay prestazioni';
	@override String get audioOutputStereo => 'Stereo';
	@override String get audioNormalization => 'Normalizza il volume';
	@override String get audioNormalizationDisablesPassthrough => 'Decodifica l\'audio in PCM; il passthrough è disattivato mentre questa opzione è attiva';
	@override String get audioNormalizationStereoMix => 'Decodifica l\'audio in un mix stereo; il passthrough è disattivato mentre questa opzione è attiva';
	@override String get audioDownmix => 'Downmix in stereo';
}

// Path: performanceOverlay
class _Translations$performanceOverlay$it extends Translations$performanceOverlay$en {
	_Translations$performanceOverlay$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get color => 'Colore';
	@override String get performance => 'Prestazioni';
	@override String get buffer => 'Buffer';
	@override String get app => 'App';
	@override String get decoder => 'Decoder';
	@override String get rawDecoder => 'Decoder raw';
	@override String get tunneling => 'Tunneling';
	@override String get passthrough => 'Passthrough';
	@override String get aspect => 'Proporzioni';
	@override String get rotation => 'Rotazione';
	@override String get dvSource => 'Sorgente DV';
	@override String get dvPath => 'Percorso DV';
	@override String get p7Conversion => 'Conv. P7';
	@override String get sampleRate => 'Frequenza camp.';
	@override String get pixelFormat => 'Formato pixel';
	@override String get hwFormat => 'Formato HW';
	@override String get matrix => 'Matrice';
	@override String get primaries => 'Colori primari';
	@override String get transfer => 'Trasferimento';
	@override String get renderFps => 'FPS rendering';
	@override String get displayFps => 'FPS display';
	@override String get avSync => 'Sync A/V';
	@override String get dropped => 'Scartati';
	@override String get dvRpus => 'DV RPU';
	@override String get dvRpuAverage => 'Media DV RPU';
	@override String get dvSampleAverage => 'Media camp. DV';
	@override String get maxLuma => 'Luma max';
	@override String get minLuma => 'Luma min';
	@override String get maxCll => 'MaxCLL';
	@override String get maxFall => 'MaxFALL';
	@override String get cacheUsed => 'Cache usata';
	@override String get cacheLimit => 'Limite cache';
	@override String get speed => 'Velocità';
	@override String get player => 'Lettore';
	@override String get memory => 'Memoria';
	@override String get uiFps => 'FPS UI';
	@override String get fps => 'FPS';
	@override String get decoderAndroidHw => 'Android HW';
	@override String get decoderNvidiaHw => 'NVIDIA HW';
	@override String get decoderQualcommHw => 'Qualcomm HW';
	@override String get decoderMediatekHw => 'MediaTek HW';
	@override String get decoderExynosHw => 'Exynos HW';
	@override String get decoderSoftware => 'Software';
	@override String get decoderHardware => 'Hardware';
	@override String get tunnelingActive => 'Attivo';
	@override String dvRpuFailed({required Object converted, required Object failures}) => '${converted} (${failures} errori)';
}

// Path: externalPlayer
class _Translations$externalPlayer$it extends Translations$externalPlayer$en {
	_Translations$externalPlayer$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Lettore esterno';
	@override String get useExternalPlayer => 'Usa un lettore esterno';
	@override String get useExternalPlayerDescription => 'Apri i video in un\'altra app';
	@override String get selectPlayer => 'Seleziona il lettore';
	@override String get customPlayers => 'Lettori personalizzati';
	@override String get systemDefault => 'Predefinito di sistema';
	@override String get addCustomPlayer => 'Aggiungi lettore personalizzato';
	@override String get playerName => 'Nome del lettore';
	@override String get playerNameHint => 'Il mio lettore';
	@override String get playerCommand => 'Comando';
	@override String get playerPackage => 'Nome pacchetto';
	@override String get playerUrlScheme => 'Schema URL';
	@override String get off => 'Disattivato';
	@override String get launchFailed => 'Impossibile aprire il lettore esterno';
	@override String appNotInstalled({required Object name}) => '${name} non è installato';
	@override String get playInExternalPlayer => 'Riproduci nel lettore esterno';
}

// Path: metadataEdit
class _Translations$metadataEdit$it extends Translations$metadataEdit$en {
	_Translations$metadataEdit$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get editMetadata => 'Modifica...';
	@override String get screenTitle => 'Modifica metadati';
	@override String get basicInfo => 'Informazioni di base';
	@override String get artwork => 'Immagini';
	@override String get title => 'Titolo';
	@override String get sortTitle => 'Titolo di ordinamento';
	@override String get originalTitle => 'Titolo originale';
	@override String get releaseDate => 'Data di uscita';
	@override String get contentRating => 'Classificazione per età';
	@override String get studio => 'Studio';
	@override String get tagline => 'Slogan';
	@override String get summary => 'Trama';
	@override String get poster => 'Poster';
	@override String get background => 'Sfondo';
	@override String get logo => 'Logo';
	@override String get squareArt => 'Immagine quadrata';
	@override String get selectPoster => 'Seleziona poster';
	@override String get selectBackground => 'Seleziona sfondo';
	@override String get selectLogo => 'Seleziona logo';
	@override String get selectSquareArt => 'Seleziona immagine quadrata';
	@override String get fromUrl => 'Da URL';
	@override String get uploadFile => 'Carica file';
	@override String get enterImageUrl => 'Inserisci URL immagine';
	@override String get imageUrl => 'URL immagine';
	@override String get metadataUpdated => 'Metadati aggiornati correttamente';
	@override String get metadataUpdateFailed => 'Impossibile aggiornare i metadati';
	@override String get artworkUpdated => 'Immagini aggiornate';
	@override String get artworkUpdateFailed => 'Impossibile aggiornare le immagini';
	@override String get noArtworkAvailable => 'Nessuna immagine disponibile';
	@override String artworkOption({required Object index}) => 'Opzione immagine ${index}';
	@override String selectedArtworkOption({required Object index}) => 'Opzione immagine ${index}, selezionata';
	@override String get notSet => 'Non impostato';
	@override String get tags => 'Tag';
	@override String get addTag => 'Aggiungi tag';
	@override String get genre => 'Genere';
	@override String get director => 'Regista';
	@override String get writer => 'Sceneggiatore';
	@override String get producer => 'Produttore';
	@override String get country => 'Paese';
	@override String get label => 'Etichetta';
	@override String get quickTag => 'Tag rapido...';
}

// Path: seerr
class _Translations$seerr$it extends Translations$seerr$en {
	_Translations$seerr$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Seerr';
	@override String get connectTitle => 'Connetti Seerr';
	@override String get serverUrl => 'URL del server';
	@override String get serverUrlHelper => 'L\'indirizzo della tua istanza Seerr';
	@override String get checkServer => 'Continua';
	@override String get signInWithJellyfin => 'Accedi con Jellyfin';
	@override String get signInWithEmby => 'Accedi con Emby';
	@override String get signInWithLocal => 'Usa un account locale';
	@override String get email => 'Email';
	@override String get noSignInMethods => 'Questa istanza Seerr non offre alcun metodo di accesso supportato da Plezy.';
	@override String get instance => 'Istanza';
	@override String get disconnectConfirm => 'Disconnettere Seerr?';
	@override String get disconnectConfirmBody => 'Plezy rimuoverà questa istanza Seerr. Potrai riconnetterla in qualsiasi momento.';
	@override String get request => 'Richiedi';
	@override String get request4k => 'Richiedi in 4K';
	@override String get seasons => 'Stagioni';
	@override String get allSeasons => 'Tutte le stagioni';
	@override String get advancedOptions => 'Avanzate';
	@override String get destinationServer => 'Server di destinazione';
	@override String get qualityProfile => 'Profilo di qualità';
	@override String get rootFolder => 'Cartella radice';
	@override String get languageProfile => 'Profilo della lingua';
	@override String get tags => 'Tag';
	@override String get noTags => 'Nessun tag';
	@override String defaultOption({required Object name}) => '${name} (predefinito)';
	@override String get animeNote => 'Questa serie è un anime.';
	@override String get requestSubmitted => 'Richiesta inviata';
	@override String requestFailed({required Object error}) => 'Richiesta non riuscita: ${error}';
	@override String get requestsLoadFailed => 'Impossibile caricare le opzioni di richiesta';
	@override String get nothingToRequest => 'Tutto è già disponibile o richiesto.';
	@override String get statusAvailable => 'Disponibile';
	@override String get statusPartiallyAvailable => 'Disponibile in parte';
	@override String get statusRequested => 'Richiesto';
	@override String get statusProcessing => 'In elaborazione';
	@override String get statusBlocklisted => 'Nella lista di blocco';
	@override String couldNotReach({required Object url, required Object error}) => 'Impossibile raggiungere ${url}: ${error}';
	@override String noInstanceAtUrl({required Object url, required Object status}) => 'Nessuna istanza Seerr all\'indirizzo ${url} (HTTP ${status})';
	@override String get behindAuthProxy => 'Un reverse proxy con autenticazione (SSO o autenticazione HTTP) ha risposto al posto di Seerr. Plezy non può accedere attraverso di esso: consenti al percorso /api/v1 di Seerr di bypassare il proxy per questa app, oppure usa un indirizzo che raggiunga Seerr direttamente.';
	@override String get invalidUrl => 'Inserisci un indirizzo del server come https://seerr.example.com';
	@override String get quickConnectUnsupported => 'Questa istanza Seerr non supporta Quick Connect. È necessaria la versione 3.4 o successiva di Seerr.';
	@override String get notInitialized => 'Questa istanza Seerr non ha completato la configurazione iniziale';
	@override String get noStoredCredentials => 'Nessuna credenziale salvata disponibile per effettuare nuovamente l\'accesso';
	@override String get signInRejected => 'L\'accesso è stato rifiutato';
	@override String get noSessionCookie => 'Seerr non ha generato un cookie di sessione';
	@override String get freshCookieRejected => 'Seerr ha rifiutato il nuovo cookie di sessione';
	@override String get noUserInformation => 'Seerr non ha restituito le informazioni sull\'utente';
	@override String get sessionRejectedAfterReauth => 'La sessione è stata rifiutata dopo aver effettuato nuovamente l\'accesso';
	@override String get permissionDenied => 'Seerr ha negato questa azione: il tuo account non dispone più dell\'autorizzazione richiesta';
	@override String get permissionRevoked => 'Non hai più l\'autorizzazione per richiederlo';
}

// Path: services
class _Translations$services$it extends Translations$services$en {
	_Translations$services$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Servizi';
	@override String get hubSubtitle => 'Richiedi nuovi titoli e collega integrazioni.';
	@override String get integrations => 'Integrazioni';
	@override String get notConnected => 'Non connesso';
	@override String connectedAs({required Object username}) => 'Connesso come @${username}';
	@override late final _Translations$services$names$it names = _Translations$services$names$it._(_root);
}

// Path: addServer
class _Translations$addServer$it extends Translations$addServer$en {
	_Translations$addServer$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String addMediaBrowserTitle({required Object product}) => 'Aggiungi server ${product}';
	@override String get serverUrls => 'URL del server';
	@override String get serverUrlsHelper => 'Sono consentiti più URL, separati da virgole.';
	@override String get findServer => 'Trova il server';
	@override String searchingLocalMediaBrowserServers({required Object product}) => 'Ricerca di server ${product} locali...';
	@override String localMediaBrowserServers({required Object product}) => 'Server ${product} locali';
	@override String get username => 'Nome utente';
	@override String get password => 'Password';
	@override String get signIn => 'Accedi';
	@override String get change => 'Modifica';
	@override String get required => 'Obbligatorio';
	@override String couldNotReachServer({required Object error}) => 'Impossibile raggiungere il server: ${error}';
	@override String signInFailed({required Object error}) => 'Accesso non riuscito: ${error}';
	@override String quickConnectFailed({required Object error}) => 'Quick Connect non riuscito: ${error}';
	@override String enterMediaBrowserUrlError({required Object product}) => 'Inserisci l\'URL del server ${product}';
	@override String get addConnectionTitle => 'Aggiungi connessione';
	@override String addConnectionTitleScoped({required Object name}) => 'Aggiungi a ${name}';
	@override String connectToMediaBrowserCard({required Object product}) => 'Connettiti a ${product}';
	@override String get connectToMediaBrowserCardSubtitle => 'Inserisci l\'URL del server, il nome utente e la password.';
	@override String connectToMediaBrowserCardSubtitleScoped({required Object product, required Object name}) => 'Accedi al tuo server ${product}. Associato a ${name}.';
	@override String get borrowFromAnotherProfile => 'Prendi in prestito da un altro profilo';
	@override String get borrowFromAnotherProfileSubtitle => 'Riutilizza la connessione di un altro profilo. I profili protetti da PIN richiedono un PIN.';
	@override String get invalidCredentials => 'Nome utente o password non validi';
	@override String get authResponseNotJson => 'La risposta di autenticazione non era un JSON valido';
	@override String get authResponseIncomplete => 'La risposta di accesso del server era incompleta';
	@override String get quickConnectRejected => 'Quick Connect è stato rifiutato dal server';
	@override String get quickConnectNotJson => 'La risposta di Quick Connect non era un JSON valido';
	@override String get quickConnectMissingFields => 'Nella risposta di Quick Connect manca un codice o un segreto';
	@override String get quickConnectPollRejected => 'Il polling di Quick Connect è stato rifiutato dal server';
	@override String get serverTimedOut => 'Il server non ha risposto in tempo';
	@override String get responseNotJson => 'La risposta del server non era un JSON valido';
	@override String responseMissingIdentity({required Object product}) => 'Nella risposta manca un ID o il nome del server: è un server ${product}?';
	@override String embyNotSupported({required Object product}) => 'Questo è un server Emby. Plezy si connette solo a server ${product}.';
	@override String probeFailed({required Object error}) => 'Impossibile raggiungere il server: ${error}';
	@override String enterAtLeastOneUrl({required Object product}) => 'Inserisci almeno un URL di un server ${product}';
	@override String noReachableServer({required Object product}) => 'Non è stato trovato alcun server ${product} raggiungibile';
	@override String urlsPointToDifferentServers({required Object product}) => 'Questi URL rimandano a server ${product} diversi';
	@override String urlDoesNotMatchServer({required Object product}) => 'Questo URL non corrisponde al server ${product}';
	@override String get redirectUnsupported => 'Il server ha reindirizzato a un URL non supportato';
	@override String redirectDifferentHost({required Object product}) => 'Il server ha reindirizzato a un host diverso. Inserisci direttamente l\'URL finale del server ${product}.';
	@override String get redirectInsecure => 'Il server ha reindirizzato da HTTPS a un URL non sicuro';
	@override String redirectUnsupportedEnterFinal({required Object product}) => 'Il server ha reindirizzato a un URL non supportato. Inserisci direttamente l\'URL finale del server ${product}.';
}

// Path: remoteVoice
class _Translations$remoteVoice$it extends Translations$remoteVoice$en {
	_Translations$remoteVoice$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ricerca vocale dal telecomando';
	@override String get description => 'Riconoscimento vocale per il tasto microfono del telecomando TV';
	@override String get engine => 'Motore vocale integrato';
	@override String engineNotDownloaded({required Object size}) => 'Non ancora scaricato (${size} MB). Si scarica da solo quando si collega un telecomando TV';
	@override String engineDownloading({required Object percent}) => 'Download in corso… ${percent}%';
	@override String get engineReady => 'Scaricato. Si avvia quando si usa il microfono del telecomando';
	@override String get engineStarting => 'Avvio…';
	@override String get engineRunning => 'In esecuzione';
	@override String get engineFailed => 'Non funziona. Tocca per riprovare; i log dicono di più';
	@override String get engineCertificates => 'Impossibile scaricare: l\'elenco dei certificati di Windows non è aggiornato. Esegui Windows Update e riprova';
	@override String get engineNeedsRuntime => 'Impossibile avviare: serve il runtime Microsoft Visual C++';
	@override String get engineNotUsed => 'Non usato: sotto è impostato un indirizzo del server vocale';
	@override String get downloadFailed => 'Download del motore vocale non riuscito';
	@override String get removeTitle => 'Eliminare il motore vocale?';
	@override String get removeMessage => 'Verrà riscaricato la prossima volta che si collega un telecomando TV.';
	@override String get model => 'Modello vocale';
	@override String modelStandard({required Object size}) => 'Standard (${size} MB)';
	@override String get modelStandardHint => 'Veloce, va bene per la maggior parte dei titoli';
	@override String modelAccurate({required Object size}) => 'Più preciso (${size} MB)';
	@override String get modelAccurateHint => 'Migliore con nomi insoliti, un po\' più lento';
	@override String get server => 'Indirizzo del server vocale';
	@override String get serverAutomatic => 'Automatico: il motore integrato, oppure OpenWhispr se è in esecuzione';
	@override String get serverHint => 'http://127.0.0.1:8178/inference';
	@override String get serverInvalid => 'Inserisci un indirizzo che inizia con http:// o https://';
}

// Path: receiverVolume
class _Translations$receiverVolume$it extends Translations$receiverVolume$en {
	_Translations$receiverVolume$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Volume del sintoamplificatore';
	@override String get description => 'Invia i tasti volume del telecomando a un sintoamplificatore Onkyo o Integra';
	@override String get keysTarget => 'I tasti del volume controllano';
	@override String get targetWindows => 'Volume di Windows';
	@override String get targetWindowsHint => 'Senza il desktop di Windows (il chiosco home theater), Plezy cambia da sé il volume di Windows';
	@override String get keepWindowsFull => 'Mantieni il volume di Windows al 100%';
	@override String get keepWindowsFullHint => 'Imposta il volume del PC al 100% all\'avvio di Plezy e lo ripristina se scende. Attivalo sul PC del cinema; lascialo disattivato sugli altri PC.';
	@override String get targetReceiver => 'Sintoamplificatore Onkyo o Integra';
	@override String get enableHint => 'Volume +, Volume - e Muto regolano il sintoamplificatore invece di Windows';
	@override String get address => 'Indirizzo del sintoamplificatore';
	@override String get addressHint => 'Indirizzo IP o nome, ad es. 192.168.1.50';
	@override String get addressNotSet => 'Non impostato';
	@override String get addressInvalid => 'Inserisci un indirizzo IP o un nome, senza http://';
	@override String get port => 'Porta';
	@override String get find => 'Trova sintoamplificatore';
	@override String get findHint => 'Cerca sintoamplificatori Onkyo e Integra in questa rete';
	@override String get searching => 'Ricerca in corso…';
	@override String get noneFound => 'Nessun sintoamplificatore ha risposto';
	@override String get pickTitle => 'Scegli un sintoamplificatore';
	@override String get test => 'Prova';
	@override String get testHint => 'Chiedi il volume al sintoamplificatore';
	@override String testOk({required Object volume}) => 'Sintoamplificatore raggiunto, volume ${volume}';
	@override String get testMuted => 'Sintoamplificatore raggiunto, muto';
	@override String get unreachable => 'Impossibile raggiungere il sintoamplificatore';
	@override String get muted => 'Muto';
	@override String badgeLabel({required Object volume}) => 'Volume del sintoamplificatore ${volume}';
	@override String windowsBadgeLabel({required Object volume}) => 'Volume di Windows ${volume}';
	@override String get maxVolume => 'Volume massimo';
	@override String maxVolumeHint({required Object volume}) => 'Plezy non alza mai il ricevitore oltre ${volume}';
	@override String atMax({required Object volume}) => '${volume} (max)';
	@override String get receiverControls => 'Si regola sul ricevitore';
}

// Path: pictureTuning
class _Translations$pictureTuning$it extends Translations$pictureTuning$en {
	_Translations$pictureTuning$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get settingTitle => 'Immagine avanzata';
	@override String get settingDescription => 'Aggiunge la regolazione dell\'immagine al lettore: tone mapping e uscita per gpu-next';
	@override String get title => 'Regolazione immagine';
	@override String get preset => 'Preset';
	@override String get notSet => 'Predefinito';
	@override late final _Translations$pictureTuning$groups$it groups = _Translations$pictureTuning$groups$it._(_root);
	@override late final _Translations$pictureTuning$rows$it rows = _Translations$pictureTuning$rows$it._(_root);
	@override String get typeSdr => 'SDR';
	@override String get typeHdr => 'HDR10';
	@override String get typeHdr10Plus => 'HDR10+';
	@override String get typeDolbyVision => 'Dolby Vision';
	@override String get waiting => 'In attesa dell\'immagine…';
	@override String mastered({required Object nits}) => 'Masterizzato a ${nits} nit';
	@override String maxCll({required Object value}) => 'MaxCLL ${value}';
	@override String get outputHdr => 'Uscita: HDR';
	@override String get outputSdr => 'Uscita: SDR';
	@override String get hdrHintNote => 'L\'HDR di Windows è attivo, quindi colori e gamma di destinazione sono solo indicazioni';
	@override String get gpuPerFrame => 'GPU per fotogramma';
	@override String gpuTime({required Object used, required Object budget}) => '${used} ms su ${budget} ms';
	@override String get tooHeavy => 'Alcuni fotogrammi vengono persi. Queste impostazioni potrebbero essere troppo pesanti per questo PC.';
	@override String get compare => 'Confronta A/B';
	@override String get showingEdits => 'Mostrato: le tue modifiche (A)';
	@override String get showingSaved => 'Mostrato: aspetto salvato (B)';
	@override String get showCurve => 'Mostra curva';
	@override String get save => 'Salva';
	@override String get saveAs => 'Salva come…';
	@override String get saveForFilm => 'Salva per questo film';
	@override String get forgetFilm => 'Dimentica le impostazioni di questo film';
	@override String get filmHasOwn => 'Questo film ha impostazioni proprie';
	@override String get savedForFilm => 'Salvato per questo film';
	@override String get forgotFilm => 'Impostazioni di questo film dimenticate';
	@override String get saveAsTitle => 'Salva come nuovo preset';
	@override String get presetName => 'Nome del preset';
	@override String get reset => 'Ripristina';
	@override String saved({required Object name}) => 'Salvato in ${name}';
	@override String get okResetsHint => 'OK su un numero lo riporta al valore predefinito';
	@override String get mostUseful => 'Più utili';
	@override String get advanced => 'Avanzate';
	@override late final _Translations$pictureTuning$help$it help = _Translations$pictureTuning$help$it._(_root);
	@override late final _Translations$pictureTuning$projector$it projector = _Translations$pictureTuning$projector$it._(_root);
}

// Path: calibration
class _Translations$calibration$it extends Translations$calibration$en {
	_Translations$calibration$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get settingTitle => 'Calibra proiettore';
	@override String get settingDescription => 'Misura lo schermo con una sonda USB e correggi l\'immagine';
	@override String get calibrate => 'Calibra';
	@override String get title => 'Calibra l\'immagine';
	@override String get subtitle => 'Plezy mostra patch di prova sul percorso dei film e legge la tua sonda.';
	@override String get meter => 'Sonda';
	@override String get meterSearching => 'Ricerca sonde…';
	@override String get meterNone => 'Nessuna sonda trovata';
	@override String get meterAfterDownload => 'Rilevata dopo il download di ArgyllCMS';
	@override String get meterSimulated => 'Sonda simulata (sviluppatore)';
	@override String get correction => 'Correzione';
	@override String get correctionDefault => 'Predefinita della sonda';
	@override String get patchSet => 'Set di patch';
	@override String get setQuick => 'Rapido';
	@override String get setFull => 'Completo';
	@override String setSummary({required Object name, required Object count, required Object minutes}) => '${name} · ${count} patch · ~${minutes} min';
	@override String get start => 'Avvia';
	@override String get findMeters => 'Cerca sonde';
	@override String get cancel => 'Annulla';
	@override String get beforeYouStart => 'Prima di iniziare';
	@override String get tipTripod => 'Sonda su treppiede al posto principale, puntata al centro dello schermo';
	@override String get tipDark => 'Stanza buia';
	@override String get tipWarm => 'Proiettore acceso da almeno 30 minuti';
	@override String get tipProjector => 'Sul proiettore: miglioramenti immagine e Dynamic Control (dimming laser) disattivati';
	@override String get toolReady => 'ArgyllCMS pronto';
	@override String toolMissing({required Object mb}) => 'ArgyllCMS verrà scaricato da argyllcms.com (${mb} MB)';
	@override String toolDownloading({required Object percent}) => 'Download di ArgyllCMS… ${percent}%';
	@override String get certificates => 'Impossibile scaricare ArgyllCMS: l\'elenco dei certificati di Windows non è aggiornato. Esegui Windows Update e riprova';
	@override String get lastCalibration => 'Ultima calibrazione';
	@override String lastSummary({required Object date, required Object deltaE, required Object nits}) => '${date} · ΔE medio ${deltaE} · bianco ${nits} nit';
	@override String get noneYet => 'Nessuna';
	@override String get aimChecking => 'Controllo puntamento: ricerca della dimensione patch…';
	@override String aimPassed({required Object percent}) => 'Puntamento ok · dimensione patch ${percent}%';
	@override String get aimUnsteady => 'Le letture variano: controlla il treppiede';
	@override String get aimDim => 'Pochissima luce: la sonda punta allo schermo?';
	@override String patchOf({required Object index, required Object count}) => 'Patch ${index} di ${count}';
	@override String timeLeft({required Object minutes}) => '~${minutes} min rimanenti';
	@override String get backCancels => 'Indietro = annulla';
	@override String get patchWhite => 'Bianco';
	@override String get patchBlack => 'Nero';
	@override String patchGrey({required Object percent}) => 'Grigio ${percent}%';
	@override String patchRed({required Object percent}) => 'Rosso ${percent}%';
	@override String patchGreen({required Object percent}) => 'Verde ${percent}%';
	@override String patchBlue({required Object percent}) => 'Blu ${percent}%';
	@override String get patchCyan => 'Ciano';
	@override String get patchMagenta => 'Magenta';
	@override String get patchYellow => 'Giallo';
	@override String patchColour({required Object index}) => 'Colore ${index}';
	@override String get resultTitle => 'Calibrazione completata';
	@override String resultSub({required Object meter, required Object target, required Object count, required Object minutes}) => '${meter} · ${target} · ${count} patch · ${minutes} min';
	@override String get greyError => 'Errore dei grigi (ΔE)';
	@override String get gammaChart => 'Gamma';
	@override String get measured => 'Misurato';
	@override String get before => 'prima';
	@override String get after => 'dopo';
	@override String get afterPending => 'dopo: premi Verifica';
	@override String get white => 'Bianco';
	@override String get black => 'Nero';
	@override String get contrast => 'Contrasto';
	@override String get avgGreys => 'ΔE medio grigi';
	@override String get avgColours => 'ΔE medio colori';
	@override String get maxError => 'ΔE max';
	@override String goesInto({required Object name}) => 'Va nel preset «${name}»';
	@override String get lutFile => 'LUT di correzione';
	@override String nits({required Object value}) => '${value} nit';
	@override String get use => 'Usa questa calibrazione';
	@override String get verify => 'Verifica';
	@override String get discard => 'Scarta';
	@override String stopped({required Object error}) => 'Calibrazione interrotta: ${error}';
	@override String get noModel => 'Le letture non descrivono lo schermo. Controlla dove punta la sonda e riprova.';
	@override late final _Translations$calibration$checklist$it checklist = _Translations$calibration$checklist$it._(_root);
	@override String get useAnyway => 'Usa comunque';
	@override late final _Translations$calibration$checks$it checks = _Translations$calibration$checks$it._(_root);
	@override late final _Translations$calibration$report$it report = _Translations$calibration$report$it._(_root);
	@override late final _Translations$calibration$modes$it modes = _Translations$calibration$modes$it._(_root);
}

// Path: plezyfinPeople
class _Translations$plezyfinPeople$it extends Translations$plezyfinPeople$en {
	_Translations$plezyfinPeople$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String title({required Object server}) => 'Persone su ${server}';
	@override String lockedUntil({required Object time}) => 'Bloccato fino alle ${time}';
	@override String get lockedNoTime => 'Bloccato per ora. Riprova più tardi.';
	@override String get adminNeedsPin => 'Questa persona deve avere un PIN prima che qualcuno possa passare a lei.';
	@override String get pinMustBe4 => 'Il PIN deve avere 4 cifre.';
	@override String get personGone => 'Questa persona non è più sul server.';
	@override String get requestFailed => 'Impossibile raggiungere PlezyFin. Riprova.';
	@override String get pinSectionTitle => 'PIN PlezyFin';
	@override String get pinSectionHint => 'Richiesto quando qualcuno ti sceglie su uno schermo condiviso.';
	@override String get currentPinTitle => 'PIN attuale';
	@override String get pinSaved => 'PIN salvato';
	@override String get pinRemoved => 'PIN rimosso';
	@override String confirmSwitchTitle({required Object name}) => 'Passare a ${name}?';
	@override String confirmSwitchMessage({required Object name}) => 'Questo profilo Plezy accederà a PlezyFin come ${name}. Puoi tornare indietro da qui.';
	@override String get confirmSwitchAction => 'Cambia';
	@override String get setPinFirstTitle => 'Imposta prima il tuo PIN';
	@override String setPinFirstMessage({required Object name}) => 'Sei un amministratore senza PIN di PlezyFin. Impostane uno prima, così potrai tornare a ${name} in seguito.';
	@override String get setPinAction => 'Imposta PIN';
}

// Path: common.ratingSource
class _Translations$common$ratingSource$it extends Translations$common$ratingSource$en {
	_Translations$common$ratingSource$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get critic => 'Critici';
	@override String get audience => 'Pubblico';
	@override String get imdb => 'IMDb';
	@override String get tmdb => 'TMDB';
	@override String get rottenTomatoes => 'Rotten Tomatoes';
	@override String get simkl => 'Simkl';
	@override String get mal => 'MyAnimeList';
	@override String get anilist => 'AniList';
	@override String get trakt => 'Trakt';
	@override String get rottenTomatoesCritic => 'Critici di Rotten Tomatoes';
	@override String get rottenTomatoesAudience => 'Pubblico di Rotten Tomatoes';
}

// Path: common.mediaKind
class _Translations$common$mediaKind$it extends Translations$common$mediaKind$en {
	_Translations$common$mediaKind$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get movie => 'Film';
	@override String get show => 'Serie';
	@override String get season => 'Stagione';
	@override String get episode => 'Episodio';
	@override String get artist => 'Artista';
	@override String get album => 'Album';
	@override String get track => 'Traccia';
	@override String get collection => 'Raccolta';
	@override String get playlist => 'Playlist';
	@override String get clip => 'Clip';
	@override String get photo => 'Foto';
	@override String get folder => 'Cartella';
}

// Path: hotkeys.actions
class _Translations$hotkeys$actions$it extends Translations$hotkeys$actions$en {
	_Translations$hotkeys$actions$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get playPause => 'Riproduci/Pausa';
	@override String get volumeUp => 'Alza volume';
	@override String get volumeDown => 'Abbassa volume';
	@override String seekForward({required Object seconds}) => 'Avanti (${seconds}s)';
	@override String seekBackward({required Object seconds}) => 'Indietro (${seconds}s)';
	@override String get fullscreenToggle => 'Attiva/disattiva schermo intero';
	@override String get muteToggle => 'Attiva/disattiva audio';
	@override String get subtitleToggle => 'Attiva/disattiva sottotitoli';
	@override String get audioTrackNext => 'Traccia audio successiva';
	@override String get subtitleTrackNext => 'Sottotitoli successivi';
	@override String get chapterNext => 'Capitolo successivo';
	@override String get chapterPrevious => 'Capitolo precedente';
	@override String get episodeNext => 'Episodio successivo';
	@override String get episodePrevious => 'Episodio precedente';
	@override String get speedIncrease => 'Aumenta velocità';
	@override String get speedDecrease => 'Diminuisci velocità';
	@override String get speedReset => 'Ripristina velocità';
	@override String get zoomIn => 'Aumenta zoom';
	@override String get zoomOut => 'Riduci zoom';
	@override String get zoomReset => 'Ripristina zoom';
	@override String get subSeekNext => 'Vai al sottotitolo successivo';
	@override String get subSeekPrev => 'Vai al sottotitolo precedente';
	@override String get shaderToggle => 'Attiva/disattiva shader';
	@override String get skipMarker => 'Salta intro/titoli di coda';
	@override String get screenshot => 'Cattura schermata';
}

// Path: videoControls.pipErrors
class _Translations$videoControls$pipErrors$it extends Translations$videoControls$pipErrors$en {
	_Translations$videoControls$pipErrors$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get androidVersion => 'Richiede Android 8.0 o versioni successive';
	@override String get iosVersion => 'Richiede iOS 15.0 o versioni successive';
	@override String get permissionDisabled => 'La modalità Picture-in-Picture è disattivata. Attivala nelle impostazioni di sistema.';
	@override String get notSupported => 'Questo dispositivo non supporta la modalità Picture-in-Picture';
	@override String get voSwitchFailed => 'Impossibile cambiare l\'uscita video per Picture-in-Picture';
	@override String get failed => 'Impossibile avviare la modalità Picture-in-Picture';
	@override String get prepareFailed => 'Impossibile preparare la modalità Picture-in-Picture';
	@override String unknown({required Object error}) => 'Si è verificato un errore: ${error}';
}

// Path: accountPreferences.groups
class _Translations$accountPreferences$groups$it extends Translations$accountPreferences$groups$en {
	_Translations$accountPreferences$groups$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get audioAndSubtitles => 'Audio e sottotitoli';
	@override String get libraryDisplay => 'Libreria';
	@override String get personalMedia => 'Media personali';
}

// Path: accountPreferences.subtitleModes
class _Translations$accountPreferences$subtitleModes$it extends Translations$accountPreferences$subtitleModes$en {
	_Translations$accountPreferences$subtitleModes$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get none => 'Selezionati manualmente';
	@override String get noneDescription => 'Non attivare mai i sottotitoli automaticamente.';
	@override String get defaultMode => 'Segui le flag della traccia';
	@override String get defaultModeDescription => 'Usa le flag predefinite e forzate salvate su ogni traccia di sottotitoli.';
	@override String get always => 'Sempre attivi';
	@override String get alwaysDescription => 'Attiva una traccia di sottotitoli nella lingua preferita quando disponibile.';
	@override String get onlyForced => 'Solo sottotitoli forzati';
	@override String get onlyForcedDescription => 'Carica solo le tracce contrassegnate come forzate.';
	@override String get smart => 'Mostrati con audio straniero';
	@override String get smartDescription => 'Attiva i sottotitoli solo quando l\'audio è in un\'altra lingua.';
}

// Path: accountPreferences.subtitleAccessibilityOptions
class _Translations$accountPreferences$subtitleAccessibilityOptions$it extends Translations$accountPreferences$subtitleAccessibilityOptions$en {
	_Translations$accountPreferences$subtitleAccessibilityOptions$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get preferNonSdh => 'Preferisci i sottotitoli non SDH';
	@override String get preferSdh => 'Preferisci i sottotitoli SDH';
	@override String get onlySdh => 'Solo sottotitoli SDH';
	@override String get onlyNonSdh => 'Solo sottotitoli non SDH';
}

// Path: accountPreferences.forcedSubtitleOptions
class _Translations$accountPreferences$forcedSubtitleOptions$it extends Translations$accountPreferences$forcedSubtitleOptions$en {
	_Translations$accountPreferences$forcedSubtitleOptions$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get preferNonForced => 'Preferisci i sottotitoli non forzati';
	@override String get preferForced => 'Preferisci i sottotitoli forzati';
	@override String get onlyForced => 'Solo sottotitoli forzati';
	@override String get onlyNonForced => 'Solo sottotitoli non forzati';
}

// Path: accountPreferences.watchedIndicatorOptions
class _Translations$accountPreferences$watchedIndicatorOptions$it extends Translations$accountPreferences$watchedIndicatorOptions$en {
	_Translations$accountPreferences$watchedIndicatorOptions$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get none => 'Mai';
	@override String get moviesAndShows => 'Film e serie TV';
	@override String get movies => 'Solo film';
	@override String get shows => 'Solo serie TV';
}

// Path: accountPreferences.mediaReviewsOptions
class _Translations$accountPreferences$mediaReviewsOptions$it extends Translations$accountPreferences$mediaReviewsOptions$en {
	_Translations$accountPreferences$mediaReviewsOptions$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get usersAndCritics => 'Utenti e critici';
	@override String get usersOnly => 'Solo utenti';
	@override String get criticsOnly => 'Solo critici';
	@override String get nobody => 'Nascoste';
}

// Path: libraries.tabs
class _Translations$libraries$tabs$it extends Translations$libraries$tabs$en {
	_Translations$libraries$tabs$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get recommended => 'Consigliati';
	@override String get browse => 'Esplora';
	@override String get collections => 'Raccolte';
	@override String get playlists => 'Playlist';
}

// Path: libraries.groupings
class _Translations$libraries$groupings$it extends Translations$libraries$groupings$en {
	_Translations$libraries$groupings$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Raggruppa per';
	@override String get all => 'Tutti';
	@override String get movies => 'Film';
	@override String get shows => 'Serie TV';
	@override String get seasons => 'Stagioni';
	@override String get episodes => 'Episodi';
	@override String get artists => 'Artisti';
	@override String get albums => 'Album';
	@override String get tracks => 'Brani';
	@override String get folders => 'Cartelle';
}

// Path: libraries.filterCategories
class _Translations$libraries$filterCategories$it extends Translations$libraries$filterCategories$en {
	_Translations$libraries$filterCategories$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get genre => 'Genere';
	@override String get year => 'Anno';
	@override String get contentRating => 'Classificazione per età';
	@override String get tag => 'Tag';
	@override String get unwatched => 'Non visti';
	@override String get unplayed => 'Non riprodotti';
	@override String get favorites => 'Preferiti';
}

// Path: libraries.sortLabels
class _Translations$libraries$sortLabels$it extends Translations$libraries$sortLabels$en {
	_Translations$libraries$sortLabels$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Titolo';
	@override String get dateAdded => 'Data di aggiunta';
	@override String get releaseDate => 'Data di uscita';
	@override String get rating => 'Valutazione';
	@override String get communityRating => 'Valutazione della comunità';
	@override String get criticRating => 'Valutazione critica';
	@override String get datePlayed => 'Data di riproduzione';
	@override String get playCount => 'Riproduzioni';
	@override String get productionYear => 'Anno di produzione';
	@override String get runtime => 'Durata';
	@override String get officialRating => 'Classificazione ufficiale';
	@override String get premiereDate => 'Data di première';
	@override String get startDate => 'Data di inizio';
	@override String get airTime => 'Orario di messa in onda';
	@override String get studio => 'Studio';
	@override String get random => 'Casuale';
	@override String get lastEpisodeDateAdded => 'Data di aggiunta dell\'ultimo episodio';
	@override String get dateDownloaded => 'Data di download';
	@override String get size => 'Dimensione';
	@override String get library => 'Libreria';
}

// Path: explore.rows
class _Translations$explore$rows$it extends Translations$explore$rows$en {
	_Translations$explore$rows$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get watchlist => 'Lista da guardare';
	@override String get recommendedMovies => 'Film consigliati';
	@override String get recommendedShows => 'Serie TV consigliate';
	@override String get trendingMovies => 'Film di tendenza';
	@override String get trendingShows => 'Serie TV di tendenza';
	@override String get popularMovies => 'Film popolari';
	@override String get popularShows => 'Serie TV popolari';
	@override String get trendingAnime => 'Anime di tendenza';
	@override String get suggestedAnime => 'Anime suggeriti';
	@override String get airingAnime => 'Migliori anime in onda';
	@override String get popularAnime => 'Anime più popolari';
	@override String get trending => 'Di tendenza';
	@override String get upcomingMovies => 'Film in arrivo';
	@override String get upcomingShows => 'Serie TV in arrivo';
}

// Path: explore.status
class _Translations$explore$status$it extends Translations$explore$status$en {
	_Translations$explore$status$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get airing => 'In onda';
	@override String get ended => 'Conclusa';
	@override String get canceled => 'Cancellata';
	@override String get upcoming => 'In arrivo';
}

// Path: explore.badge
class _Translations$explore$badge$it extends Translations$explore$badge$en {
	_Translations$explore$badge$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String rankPopular({required Object n}) => '#${n} popolari';
	@override String rankAiring({required Object n}) => '#${n} in onda';
	@override String rankRated({required Object n}) => '#${n} valutati';
	@override String rankTrending({required Object n}) => '#${n} di tendenza';
	@override String rankSeasonal({required Object n, required Object season}) => '#${n} in ${season}';
	@override String watchingNow({required Object n}) => '${n} in visione';
	@override String get available => 'Disponibile';
	@override String get partiallyAvailable => 'Parzialmente disponibile';
	@override String get availableIn4k => 'Disponibile in 4K';
	@override String get requested => 'Richiesto';
	@override String get pendingApproval => 'In attesa di approvazione';
	@override String get processing => 'In elaborazione';
	@override String get declined => 'Rifiutato';
	@override String get requestFailed => 'Richiesta non riuscita';
	@override String get requested4k => 'Richiesto in 4K';
	@override String seasonsAvailable({required Object available, required Object total}) => '${available}/${total} stagioni';
	@override String nextEpisodeIn({required Object episode, required Object duration}) => 'Ep ${episode} tra ${duration}';
	@override String nextAiringIn({required Object duration}) => 'Prossimo tra ${duration}';
	@override String episodesShort({required Object n}) => '${n} ep';
	@override String minutesPerEpisode({required Object n}) => '${n} min/ep';
	@override String get adult => '18+';
}

// Path: explore.stats
class _Translations$explore$stats$it extends Translations$explore$stats$en {
	_Translations$explore$stats$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String listed({required Object n}) => '${n} in elenco';
	@override String viewersDay({required Object n}) => '${n} guardati oggi';
	@override String viewersWeek({required Object n}) => '${n} guardati questa settimana';
	@override String viewersMonth({required Object n}) => '${n} guardati questo mese';
	@override String viewersYear({required Object n}) => '${n} guardati quest\'anno';
	@override String viewersAllTime({required Object n}) => '${n} spettatori';
	@override String planning({required Object n}) => '${n} hanno in programma di guardarlo';
	@override String favorited({required Object n}) => '${n} preferiti';
	@override String dropRate({required Object percent}) => '${percent} lo ha abbandonato';
	@override String comments({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: '${n} commento',
		other: '${n} commenti',
	);
	@override String votes({required Object n}) => '${n} voti';
	@override String watching({required Object n}) => '${n} lo stanno guardando';
	@override String completed({required Object n}) => '${n} completati';
	@override String onHold({required Object n}) => '${n} in pausa';
	@override String dropped({required Object n}) => '${n} abbandonati';
}

// Path: explore.season
class _Translations$explore$season$it extends Translations$explore$season$en {
	_Translations$explore$season$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get winter => 'Inverno';
	@override String get spring => 'Primavera';
	@override String get summer => 'Estate';
	@override String get fall => 'Autunno';
	@override String withYear({required Object season, required Object year}) => '${season} ${year}';
}

// Path: explore.format
class _Translations$explore$format$it extends Translations$explore$format$en {
	_Translations$explore$format$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tv => 'TV';
	@override String get tvShort => 'TV Short';
	@override String get movie => 'Film';
	@override String get special => 'Speciale';
	@override String get ova => 'OVA';
	@override String get ona => 'ONA';
	@override String get music => 'Musica';
	@override String get other => 'Altro';
}

// Path: explore.sourceMaterial
class _Translations$explore$sourceMaterial$it extends Translations$explore$sourceMaterial$en {
	_Translations$explore$sourceMaterial$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get original => 'Originale';
	@override String get manga => 'Manga';
	@override String get lightNovel => 'Light novel';
	@override String get novel => 'Romanzo';
	@override String get visualNovel => 'Visual novel';
	@override String get game => 'Videogioco';
	@override String get webComic => 'Web comic';
	@override String get musicRelease => 'Musica';
	@override String get otherMedia => 'Altro';
}

// Path: explore.creditRole
class _Translations$explore$creditRole$it extends Translations$explore$creditRole$en {
	_Translations$explore$creditRole$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get director => 'Regista';
	@override String get writer => 'Sceneggiatore';
	@override String get producer => 'Produttore';
	@override String get creator => 'Creatore';
	@override String get composer => 'Compositore';
}

// Path: explore.relation
class _Translations$explore$relation$it extends Translations$explore$relation$en {
	_Translations$explore$relation$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get prequel => 'Prequel';
	@override String get sequel => 'Sequel';
	@override String get sideStory => 'Storia secondaria';
	@override String get spinOff => 'Spin-off';
	@override String get alternativeVersion => 'Versione alternativa';
	@override String get summary => 'Riepilogo';
	@override String get parentStory => 'Storia originale';
	@override String get adaptation => 'Adattamento';
	@override String get other => 'Correlati';
}

// Path: explore.detail
class _Translations$explore$detail$it extends Translations$explore$detail$en {
	_Translations$explore$detail$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get originalTitle => 'Titolo originale';
	@override String get alsoKnownAs => 'Conosciuto anche come';
	@override String get studios => 'Studi';
	@override String get country => 'Paese';
	@override String get language => 'Lingua';
	@override String get released => 'Uscito';
	@override String get physicalRelease => 'Su disco';
	@override String get ended => 'Concluso';
	@override String addedOn({required Object date}) => 'Aggiunto ${date}';
	@override String get yourRating => 'La tua valutazione';
	@override String get budget => 'Budget';
	@override String get revenue => 'Incassi';
	@override String get contentAdvisory => 'Guida all\'età';
	@override String get tags => 'Tag';
	@override String get revealSpoilerTags => 'Mostra tag spoiler';
	@override String get links => 'Link';
	@override String get watchOn => 'Guarda su';
	@override String get watchTrailer => 'Guarda trailer';
	@override String openOn({required Object site}) => 'Apri su ${site}';
	@override String get crew => 'Cast tecnico';
	@override String get ratings => 'Valutazioni';
	@override String get schedule => 'Programmazione';
	@override String recommendedByUsers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'Consigliato da ${n} utente',
		other: 'Consigliato da ${n} utenti',
	);
	@override String recommendedBy({required Object who}) => 'Consigliato da ${who}';
	@override String favoritedBy({required Object who}) => 'Preferito da ${who}';
	@override String unairedEpisodes({required Object n}) => '${n} non ancora in onda';
	@override String recommendedByPercent({required Object percent}) => 'Consigliato dal ${percent} degli spettatori';
	@override String get relatedTitles => 'Titoli correlati';
	@override String get background => 'Contesto';
}

// Path: liveTv.recordSettings
class _Translations$liveTv$recordSettings$it extends Translations$liveTv$recordSettings$en {
	_Translations$liveTv$recordSettings$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get startEarly => 'Inizia in anticipo (secondi)';
	@override String get endLate => 'Termina in ritardo (secondi)';
	@override String get newOnly => 'Solo nuovi episodi';
	@override String get anyChannel => 'Registra su qualsiasi canale';
	@override String get anyTime => 'Registra a qualsiasi ora';
	@override String get skipInLibrary => 'Salta gli episodi già presenti nella libreria';
	@override String get keepUpTo => 'Episodi da conservare';
	@override String get keepUpToHint => '0 conserva tutti gli episodi';
}

// Path: watchTogether.errors
class _Translations$watchTogether$errors$it extends Translations$watchTogether$errors$en {
	_Translations$watchTogether$errors$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get timedOut => 'Il server relay non ha risposto in tempo';
	@override String get connectionLost => 'La connessione si è chiusa prima che la sessione fosse pronta';
	@override String get invalidRelayResponse => 'Il server relay ha inviato una risposta imprevista';
	@override String get sessionEnded => 'L’host ha terminato la sessione';
	@override String get sessionUnavailable => 'Impossibile riprendere questa sessione. Partecipa a una stanza o creane una per continuare.';
}

// Path: downloads.backgroundWarning
class _Translations$downloads$backgroundWarning$it extends Translations$downloads$backgroundWarning$en {
	_Translations$downloads$backgroundWarning$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get bannerBlocked => 'I download si interromperanno quando esci dall’app';
	@override String get bannerDegraded => 'I download in background potrebbero essere limitati';
	@override String get bannerAction => 'Dettagli';
	@override String get sheetTitle => 'I download in background sono bloccati';
	@override String get sheetTitleDegraded => 'I download in background potrebbero essere limitati';
	@override String get sheetIntro => 'Android impedisce a Plezy di scaricare in modo affidabile in background.';
	@override String get sheetIntroDegraded => 'Il dispositivo limita i momenti in cui Plezy può scaricare in background.';
	@override String get reasonBackgroundRestricted => 'L’uso in background di Plezy è limitato. Nelle impostazioni della batteria o dell’uso in background, seleziona «Senza restrizioni».';
	@override String get reasonStandbyRestricted => 'Android ha messo Plezy in uno stato di standby con restrizioni. Imposta l’uso della batteria su «Senza restrizioni».';
	@override String get reasonDownloadChannelBlocked => 'Le notifiche dei download sono disattivate, quindi l’avanzamento e i controlli potrebbero non essere disponibili.';
	@override String get reasonNotificationsDisabled => 'Le notifiche sono disattivate. Su Android 13 o versioni successive sono necessarie per i download prolungati in background.';
	@override String get reasonDataSaver => 'Il Risparmio dati è attivo e blocca i download in background tramite dati mobili. I download dovrebbero comunque funzionare su Wi-Fi.';
	@override String get reasonOemUnknown => 'I download si sono interrotti più volte mentre Plezy era in background. Controlla le impostazioni della batteria o dell’uso in background di Plezy.';
	@override String get openSettings => 'Apri le impostazioni';
	@override String get stillNotWorking => 'Guida specifica per il dispositivo';
	@override String get stillNotWorkingDescription => 'Consulta la procedura per il tuo dispositivo oppure invia un log da Impostazioni › Visualizza i log se il problema persiste.';
	@override String get dialogTitle => 'I download potrebbero non terminare';
	@override String get dialogDownloadAnyway => 'Scarica comunque';
	@override String get dialogFixFirst => 'Risolvi prima';
	@override String get statusTile => 'Download in background';
	@override String get statusOk => 'Esecuzione in background consentita';
	@override String get statusBlocked => 'Bloccati dalle impostazioni di sistema';
	@override String get statusDegraded => 'Limitati dalle impostazioni di sistema';
	@override String get statusUnknown => 'Non ancora verificato';
	@override String get settingsUnavailable => 'Impossibile aprire le impostazioni di sistema su questo dispositivo';
	@override String get linkUnavailable => 'Impossibile aprire dontkillmyapp.com su questo dispositivo';
}

// Path: downloads.groupings
class _Translations$downloads$groupings$it extends Translations$downloads$groupings$en {
	_Translations$downloads$groupings$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get library => 'Libreria';
}

// Path: companionRemote.session
class _Translations$companionRemote$session$it extends Translations$companionRemote$session$en {
	_Translations$companionRemote$session$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get startingServer => 'Avvio del server remoto...';
	@override String get hostAddress => 'Indirizzo host';
	@override String get connected => 'Connesso';
	@override String get serverRunning => 'Server remoto attivo';
	@override String get serverStopped => 'Server remoto arrestato';
	@override String get serverRunningDescription => 'I dispositivi mobili della tua rete possono connettersi a questa app';
	@override String get serverStoppedDescription => 'Avvia il server per consentire ai dispositivi mobili di connettersi';
	@override String get usePhoneToControl => 'Usa il tuo dispositivo mobile per controllare questa app';
	@override String get startServer => 'Avvia server';
	@override String get stopServer => 'Arresta server';
	@override String get minimize => 'Riduci';
	@override String get manualAddressHint => 'Indirizzo di connessione manuale:';
}

// Path: companionRemote.pairing
class _Translations$companionRemote$pairing$it extends Translations$companionRemote$pairing$en {
	_Translations$companionRemote$pairing$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get discoveryDescription => 'I dispositivi Plezy con lo stesso account PlezyFin appaiono qui';
	@override String get hostAddressHint => '192.168.1.100:48632';
	@override String get connecting => 'Connessione...';
	@override String get searchingForDevices => 'Ricerca dispositivi...';
	@override String get noDevicesFound => 'Nessun dispositivo trovato nella tua rete';
	@override String get noDevicesHint => 'Apri Plezy sul computer e usa la stessa rete Wi-Fi';
	@override String get availableDevices => 'Dispositivi disponibili';
	@override String get manualConnection => 'Connessione manuale';
	@override String get cryptoInitFailed => 'Impossibile avviare la connessione sicura. Accedi prima a PlezyFin.';
	@override String get validationHostRequired => 'Inserisci l\'indirizzo host';
	@override String get validationHostFormat => 'Il formato deve essere IP:porta (es. 192.168.1.100:48632)';
	@override String get connectionTimedOut => 'Tempo scaduto per la connessione. Usa la stessa rete su entrambi i dispositivi.';
	@override String get sessionNotFound => 'Dispositivo non trovato. Assicurati che Plezy sia in esecuzione sull\'host.';
	@override String get authFailed => 'Autenticazione non riuscita. Entrambi i dispositivi devono usare lo stesso account PlezyFin.';
	@override String failedToConnect({required Object error}) => 'Connessione non riuscita: ${error}';
}

// Path: companionRemote.remote
class _Translations$companionRemote$remote$it extends Translations$companionRemote$remote$en {
	_Translations$companionRemote$remote$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get disconnectConfirm => 'Vuoi disconnetterti dalla sessione remota?';
	@override String get reconnecting => 'Riconnessione...';
	@override String attemptOf({required Object current}) => 'Tentativo ${current} di 5';
	@override String get retryNow => 'Riprova ora';
	@override String get tabRemote => 'Telecomando';
	@override String get tabPlay => 'Riproduci';
	@override String get tabMore => 'Altro';
	@override String get menu => 'Menu';
	@override String get tabNavigation => 'Navigazione';
	@override String get tabDiscover => 'Esplora';
	@override String get tabLibraries => 'Librerie';
	@override String get tabSearch => 'Cerca';
	@override String get tabDownloads => 'Download';
	@override String get tabSettings => 'Impostazioni';
	@override String get previous => 'Precedente';
	@override String get playPause => 'Riproduci/Pausa';
	@override String get next => 'Successivo';
	@override String get seekBack => 'Indietro';
	@override String get stop => 'Interrompi';
	@override String get seekForward => 'Avanti';
	@override String get volume => 'Volume';
	@override String get volumeDown => 'Abbassa';
	@override String get volumeUp => 'Alza';
	@override String get fullscreen => 'Schermo intero';
	@override String get subtitles => 'Sottotitoli';
	@override String get audio => 'Audio';
	@override String get searchHint => 'Cerca sul computer...';
}

// Path: companionRemote.errors
class _Translations$companionRemote$errors$it extends Translations$companionRemote$errors$en {
	_Translations$companionRemote$errors$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get noNetworkInterface => 'Nessuna interfaccia di rete trovata';
	@override String get authenticationFailed => 'Autenticazione non riuscita';
	@override String serverStartFailed({required Object error}) => 'Impossibile avviare il server remoto: ${error}';
	@override String commandFailed({required Object error}) => 'Impossibile inviare il comando remoto: ${error}';
	@override String get joinTimedOut => 'Tempo scaduto durante la partecipazione alla sessione';
	@override String get failedToConnectAnyAddress => 'Impossibile connettersi a qualsiasi indirizzo';
	@override String connectionLostAfterAttempts({required Object attempts}) => 'Connessione persa dopo ${attempts} tentativi';
	@override String get connectionLost => 'Connessione persa';
}

// Path: services.names
class _Translations$services$names$it extends Translations$services$names$en {
	_Translations$services$names$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get seerr => 'Seerr';
}

// Path: pictureTuning.groups
class _Translations$pictureTuning$groups$it extends Translations$pictureTuning$groups$en {
	_Translations$pictureTuning$groups$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get output => 'Uscita';
	@override String get toneCurve => 'Curva dei toni';
	@override String get sceneMeasuring => 'Misura delle scene';
	@override String get contrast => 'Contrasto';
	@override String get colour => 'Colore';
	@override String get cleanUp => 'Pulizia';
	@override String get basic => 'Base';
}

// Path: pictureTuning.rows
class _Translations$pictureTuning$rows$it extends Translations$pictureTuning$rows$en {
	_Translations$pictureTuning$rows$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get targetPeak => 'Picco di destinazione';
	@override String get targetContrast => 'Contrasto di destinazione';
	@override String get targetPrim => 'Colori di destinazione';
	@override String get targetTrc => 'Gamma di destinazione';
	@override String get toneMapping => 'Curva';
	@override String get toneMappingParam => 'Intensità della curva';
	@override String get hdrComputePeak => 'Misura ogni scena';
	@override String get hdrPeakPercentile => 'Percentile del picco';
	@override String get hdrPeakDecayRate => 'Smorzamento del picco';
	@override String get hdrSceneThresholdLow => 'Cambio scena, basso';
	@override String get hdrSceneThresholdHigh => 'Cambio scena, alto';
	@override String get hdrContrastRecovery => 'Recupero del contrasto';
	@override String get hdrContrastSmoothness => 'Morbidezza del recupero';
	@override String get gamutMappingMode => 'Mappatura del gamut';
	@override String get deband => 'Debanding';
	@override String get debandIterations => 'Passaggi di debanding';
	@override String get debandThreshold => 'Intensità del debanding';
	@override String get brightness => 'Luminosità';
	@override String get contrast => 'Contrasto';
	@override String get saturation => 'Saturazione';
	@override String get gamma => 'Gamma';
}

// Path: pictureTuning.help
class _Translations$pictureTuning$help$it extends Translations$pictureTuning$help$en {
	_Translations$pictureTuning$help$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get preset => 'I tuoi aspetti salvati. Sinistra o destra per cambiare; quello mostrato vale per ogni film di questo tipo.';
	@override String get targetPeak => 'Quanto è luminoso il bianco del tuo schermo, in nit. Le luci HDR vengono adattate sotto. La calibrazione lo imposta; altrimenti parti da auto.';
	@override String get targetContrast => 'Il contrasto del tuo schermo (bianco diviso nero). Aiuta le scene scure a conservare i dettagli. La calibrazione lo imposta; altrimenti lascia auto.';
	@override String get targetPrim => 'La gamma di colori che Plezy invia. Abbinala al Color Space del proiettore (BT.709 o BT.2020); impostala solo se differiscono.';
	@override String get targetTrc => 'La curva gamma che Plezy invia. Abbinala al Gamma Correction del proiettore; 2.4 o BT.1886 va bene in una stanza buia.';
	@override String get toneMapping => 'Come la luminosità HDR viene compressa in ciò che lo schermo può mostrare. Spline (auto) è un buon inizio; bt.2446a appare un po\' più luminoso.';
	@override String get toneMappingParam => 'Regola finemente la curva scelta; l\'effetto dipende dalla curva. Lascia default a meno che una curva sia quasi giusta.';
	@override String get hdrComputePeak => 'Misura quanto è luminosa ogni scena, così i film scuri non vengono compressi inutilmente. Yes di solito è meglio e usa un po\' di GPU.';
	@override String get hdrPeakPercentile => 'Ignora i punti più luminosi durante la misura, così una lampada non scurisce tutta l\'immagine. 99.995 è un buon inizio.';
	@override String get hdrPeakDecayRate => 'Quanto velocemente la luminosità misurata segue il film. Più alto è più morbido ma più lento; circa 20 è un buon inizio.';
	@override String get hdrSceneThresholdLow => 'Le variazioni di luminosità più piccole di questo valore (in dB) vengono seguite lentamente. Più basso reagisce prima; predefinito 1.';
	@override String get hdrSceneThresholdHigh => 'Le variazioni più grandi di questo valore (in dB) contano come cambio di scena e vengono seguite subito. Predefinito 3.';
	@override String get hdrContrastRecovery => 'Recupera i dettagli fini che il tone mapping appiattisce nelle zone chiare. 0 è spento; prova 0.3. Troppo alto sembra troppo nitido.';
	@override String get hdrContrastSmoothness => 'Quanto è ampia l\'area su cui agisce il recupero del contrasto. Più alto è più morbido; predefinito 3.5.';
	@override String get gamutMappingMode => 'Cosa succede ai colori più ricchi di quanto lo schermo possa mostrare. Perceptual (auto) li mantiene naturali; warn segna le zone fuori gamma.';
	@override String get deband => 'Attenua le bande di colore, le strisce in cieli e ombre. Attivalo se vedi bande; usa un po\' di GPU.';
	@override String get debandIterations => 'Quanti passaggi fa il debanding. Di più è più forte e lento; da 1 a 4 basta.';
	@override String get debandThreshold => 'Quanto è forte il debanding. Troppo alto sfoca i dettagli; 48 è il punto di partenza abituale.';
	@override String get brightness => 'Alza o abbassa le parti scure dell\'immagine. Regola prima il nero sul proiettore e usa questo per piccoli ritocchi; 0 è neutro.';
	@override String get contrast => 'Allarga o restringe la distanza tra scuro e chiaro. Solo piccoli cambi; 0 è neutro.';
	@override String get saturation => 'Quanto appaiono intensi i colori. 0 è neutro; cambia a piccoli passi.';
	@override String get gamma => 'Schiarisce o scurisce i mezzitoni senza spostare nero o bianco. 0 è neutro.';
}

// Path: pictureTuning.projector
class _Translations$pictureTuning$projector$it extends Translations$pictureTuning$projector$en {
	_Translations$pictureTuning$projector$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get pictureMode => 'Modalità immagine';
	@override String get filmPictureMode => 'Modalità immagine per questo film';
	@override String get calibrationApplied => 'Calibrazione applicata';
	@override String get notCalibrated => 'Non calibrata – nessuna correzione';
	@override String get needsHomeAssistant => 'Serve Home Assistant – modalità immagine non cambiata';
	@override String get rowLabel => 'Modalità immagine del proiettore';
	@override String get help => 'Cambia la modalità immagine del proiettore tramite Home Assistant; la calibrazione di quella modalità la segue. «Salva per questo film» mantiene la modalità per questo film e torna indietro alla fine.';
}

// Path: calibration.checklist
class _Translations$calibration$checklist$it extends Translations$calibration$checklist$en {
	_Translations$calibration$checklist$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get subtitle => 'Premi OK per spuntare ogni voce. Plezy lo ricorda: la prossima volta basta una pressione.';
	@override String get groupProjector => 'Proiettore';
	@override String get groupRoom => 'Stanza e Plezy';
	@override String get meterTitle => 'Collega il sensore e chiudi ogni app X-Rite o Calibrite';
	@override String get meterWhy => 'Un solo programma alla volta può usare il sensore.';
	@override String meterFound({required Object name}) => 'Trovato: ${name}';
	@override String meterToolFirst({required Object mb}) => 'Controlla di nuovo scarica prima ArgyllCMS (${mb} MB)';
	@override String get checkAgain => 'Controlla di nuovo';
	@override String get tripodWhy => 'Il sensore deve vedere lo schermo come lo vedi tu. Tienilo fuori dal fascio di luce perché non faccia ombra.';
	@override String get warmWhy => 'Luminosità e colore cambiano mentre il laser si scalda.';
	@override String get presetTitle => 'Scegli la modalità immagine in cui guardi i film';
	@override String get presetWhy => 'Una calibrazione vale solo per la modalità in cui è stata misurata. Reference è un buon inizio. Non cambiarla fino alla fine della misura.';
	@override String get dynamicTitle => 'Regolazione del laser spenta';
	@override String get dynamicWhy => 'Dynamic Control cambia la luminosità da solo, quindi le misure sarebbero sbagliate.';
	@override String get dynamicHaWaiting => 'Chiedo a Home Assistant di disattivarlo…';
	@override String get dynamicHaOff => 'Disattivato - da Home Assistant';
	@override String dynamicHaNotOff({required Object value}) => 'Home Assistant indica ${value}: impostalo su Off nel menu del proiettore';
	@override String get dynamicHaNoAnswer => 'Nessuna risposta da Home Assistant: impostalo nel menu del proiettore';
	@override String get enhancersTitle => 'Miglioramenti immagine spenti';
	@override String get enhancersWhy => 'Modificano i campioni di prova, quindi Plezy correggerebbe la cosa sbagliata.';
	@override String get colourTempTitle => 'Temperatura colore D65';
	@override String get colourTempWhy => 'D65 è il bianco per cui sono fatti i film.';
	@override String spaceTitle({required Object space, required Object gamma}) => 'Spazio colore ${space}, gamma ${gamma}';
	@override String get spaceWhy => 'Devono corrispondere all\'obiettivo che scegli dopo. Cambiali se scegli un altro obiettivo.';
	@override String get darkWhy => 'La luce sullo schermo fa misurare il nero troppo chiaro.';
	@override String hdrTitle({required Object state}) => 'Uscita HDR di Plezy: ${state}';
	@override String get hdrWhy => 'Misura con la stessa impostazione con cui girano i film. Si cambia in Impostazioni › Riproduzione video.';
	@override String get hdrOn => 'attiva';
	@override String get hdrOff => 'disattiva';
	@override String ticked({required Object done, required Object count}) => '${done} di ${count} fatti';
	@override String get continueAction => 'Continua';
	@override String sonyMenu({required Object path}) => 'Menu Sony: ${path}';
	@override String get dynamicHaOnContinue => 'Home Assistant lo disattiva quando premi Continua';
}

// Path: calibration.checks
class _Translations$calibration$checks$it extends Translations$calibration$checks$en {
	_Translations$calibration$checks$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Controlli';
	@override String get ok => 'Nessun problema. La correzione si può usare.';
	@override String afterWorse({required Object before, required Object after}) => 'La correzione ha peggiorato i grigi (${before} → ${after}). Non usarla.';
	@override String afterHigh({required Object value}) => 'Anche con la correzione i grigi sono molto sbagliati (media ${value}). Qualcosa non va nell\'impianto.';
	@override String blackHigh({required Object black, required Object contrast}) => 'Il nero misura ${black} cd/m² (contrasto ${contrast} : 1). La stanza è buia, la sonda è appoggiata bene e la scheda video è a gamma completa?';
	@override String get greysNotRising => 'Alcuni grigi risultano più scuri del passo precedente: le letture erano instabili.';
	@override String get primaryOutside => 'Un colore primario è fuori dai colori visibili: la sonda ha letto male.';
	@override String get notVerified => 'Non verificata con la correzione attiva. Esegui Verifica prima di usarla.';
	@override String whiteOff({required Object kelvin}) => 'Prima della correzione il bianco era lontano da D65 (${kelvin} K).';
}

// Path: calibration.report
class _Translations$calibration$report$it extends Translations$calibration$report$en {
	_Translations$calibration$report$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get gamutTitle => 'Gamut (CIE 1931)';
	@override String get measuredGamut => 'Triangolo verde: questo schermo';
	@override String coverage({required Object name, required Object percent}) => 'Copre ${name}: ${percent}%';
	@override String get gamutTip => 'È il gamut della modalità in uso. Per il gamut più ampio del proiettore, imposta lo spazio colore su BT.2020 per una misura.';
	@override String get whitePoint => 'Punto di bianco';
	@override String kelvin({required Object value}) => '${value} K';
	@override String get offD65 => 'Distanza da D65 (Δu′v′)';
	@override String get changeTitle => 'Prima → dopo';
	@override String get deltaLegend => 'Errore di colore (ΔE): sotto 1 invisibile, sotto 3 difficile da notare, sopra 5 evidente.';
	@override String get greySteps => 'Scala di grigi';
	@override String get save => 'Salva rapporto';
	@override String saved({required Object path}) => 'Rapporto salvato: ${path}';
	@override String get readings => 'Tutte le letture';
}

// Path: calibration.modes
class _Translations$calibration$modes$it extends Translations$calibration$modes$en {
	_Translations$calibration$modes$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get label => 'Modalità immagine';
	@override String thisMode({required Object mode}) => 'Questa modalità (${mode})';
	@override String get thisModeUnknown => 'Questa modalità';
	@override String all({required Object count}) => 'Tutte le modalità (${count})';
	@override String picked({required Object count}) => 'Modalità scelte (${count})';
	@override String get pick => 'Scegli modalità';
	@override String get pickTitle => 'Modalità da calibrare';
	@override String get done => 'Fatto';
	@override String get dimming => 'Attenuazione laser';
	@override String projectorSays({required Object mode}) => 'Il proiettore indica: ${mode}';
	@override String runOf({required Object index, required Object total, required Object mode}) => 'Modalità ${index} di ${total}: ${mode}';
	@override String switching({required Object mode}) => 'Passaggio del proiettore a ${mode}…';
	@override String get settling => 'In attesa che l\'immagine si stabilizzi…';
	@override String backTo({required Object mode}) => 'Ritorno del proiettore a ${mode}…';
	@override String changedByHand({required Object mode}) => 'La modalità immagine è cambiata durante la misura, quindi non è stato salvato nulla per ${mode}.';
	@override String switchFailed({required Object mode}) => 'Il proiettore non è passato a ${mode}, quindi è stata saltata.';
	@override String get summaryTitle => 'Risultati della calibrazione';
	@override String summarySub({required Object count}) => '${count} modalità immagine misurate. È stato salvato un rapporto per ciascuna.';
	@override String get useAllGood => 'Usa tutte quelle superate';
	@override String get used => 'In uso';
	@override String get usedAll => 'Calibrazioni salvate per le loro modalità immagine';
	@override String greys({required Object before, required Object after}) => 'Grigi ${before} → ${after}';
	@override String colours({required Object before, required Object after}) => 'Colori ${before} → ${after}';
	@override String lastFor({required Object mode, required Object date, required Object deltaE, required Object nits}) => '${mode}: ${date} · ΔE medio ${deltaE} · bianco ${nits} nit';
	@override String get unnamed => 'Senza Home Assistant';
	@override String savedFor({required Object mode}) => 'Calibrazione salvata per ${mode}';
	@override String settled({required Object seconds}) => 'Stabile ${seconds} s dopo il cambio';
	@override String notSettled({required Object seconds}) => 'Ancora instabile dopo ${seconds} s; misurato comunque';
	@override String settleFixed({required Object seconds}) => 'Il misuratore non ha potuto rilevarlo, quindi ha atteso ${seconds} s';
	@override String get projectorOff => 'Il proiettore è spento: Home Assistant non lo raggiunge';
}

/// The flat map containing all translations for locale <it>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsIt {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'Plezy',
			'serverRetry.waitingFor' => ({required Object name}) => 'In attesa di ${name}…',
			'serverRetry.cantReach' => ({required Object name}) => 'Impossibile raggiungere ${name}',
			'serverRetry.yourServer' => 'il tuo server',
			'serverRetry.tryingAgainIn' => 'Nuovo tentativo tra',
			'serverRetry.secondsUnit' => 's',
			'serverRetry.tryingNow' => 'Tentativo in corso…',
			'serverRetry.reasonNoNetwork' => 'Questo dispositivo non ha una connessione di rete.',
			'serverRetry.reasonNoServer' => 'Il server non risponde. Potrebbe essere in riavvio o spento.',
			'serverRetry.reasonSignIn' => 'Il server ha rifiutato l\'accesso. Controlla il tuo account in Impostazioni.',
			'serverRetry.tryNow' => 'Riprova ora',
			'screensaver.paused' => 'In pausa',
			'screensaver.played' => 'Visto',
			'screensaver.left' => 'Rimanente',
			'screensaver.endsAt' => 'Finisce alle',
			'screensaver.delayDefault' => ({required Object value}) => 'Predefinito (${value})',
			'screensaver.delayOff' => 'Disattivato',
			'screensaver.delayMinutes' => ({required Object minutes}) => '${minutes} min',
			'screensaver.settingTitle' => 'Salvaschermo in pausa',
			'screensaver.settingDescription' => 'Quando il video è in pausa da un po\', mostra titolo, locandina e tempi sopra una presentazione di ciò che hai visto',
			'screensaver.minutesLeft' => ({required Object minutes}) => 'Mancano ${minutes} min',
			'screensaver.openHint' => 'OK: apri questo film',
			'screensaver.idleSettingTitle' => 'Salvaschermo',
			'screensaver.idleSettingDescription' => 'Dopo un po\' senza premere tasti, mostra i film delle tue librerie con i loro dettagli',
			'screensaver.blackAfterTitle' => 'Schermo nero dopo',
			'screensaver.blackAfterDescription' => 'Porta il salvaschermo al nero così lo schermo non resta acceso tutta la notte',
			'screensaver.delayHours' => ({required Object hours}) => '${hours} h',
			'screensaver.never' => 'Mai',
			'auth.connectToMediaBrowser' => ({required Object product}) => 'Connettiti a ${product}',
			'auth.quickConnect' => 'Quick Connect',
			'auth.useQuickConnect' => 'Usa Quick Connect',
			'auth.quickConnectInstructions' => 'Apri Quick Connect in Jellyfin e inserisci questo codice.',
			'auth.quickConnectWaiting' => 'In attesa di approvazione…',
			'auth.quickConnectCancel' => 'Annulla',
			'auth.quickConnectExpired' => 'Quick Connect scaduto. Riprova.',
			'common.cancel' => 'Annulla',
			'common.save' => 'Salva',
			'common.close' => 'Chiudi',
			'common.clear' => 'Cancella',
			'common.reset' => 'Ripristina',
			'common.later' => 'Più tardi',
			'common.submit' => 'Invia',
			'common.confirm' => 'Conferma',
			'common.retry' => 'Riprova',
			'common.logout' => 'Esci',
			'common.unknown' => 'Sconosciuto',
			'common.refresh' => 'Aggiorna',
			'common.yes' => 'Sì',
			'common.no' => 'No',
			'common.delete' => 'Elimina',
			'common.edit' => 'Modifica',
			'common.shuffle' => 'Riproduzione casuale',
			'common.connect' => 'Connetti',
			'common.disconnect' => 'Disconnetti',
			'common.play' => 'Riproduci',
			'common.pause' => 'Pausa',
			'common.resume' => 'Riprendi',
			'common.error' => 'Errore',
			'common.search' => 'Cerca',
			'common.home' => 'Home',
			'common.back' => 'Indietro',
			'common.settings' => 'Impostazioni',
			'common.mute' => 'Disattiva audio',
			'common.ok' => 'OK',
			'common.off' => 'Disattivato',
			'common.options' => 'Opzioni',
			'common.seasonNumber' => ({required Object number}) => 'Stagione ${number}',
			'common.episodeNumberTitle' => ({required Object number, required Object title}) => 'Episodio ${number} - ${title}',
			'common.chapterNumber' => ({required Object number}) => 'Capitolo ${number}',
			'common.reconnect' => 'Riconnetti',
			'common.viewAll' => 'Mostra tutto',
			'common.checkingNetwork' => 'Controllo della rete...',
			'common.loadingServers' => 'Caricamento server...',
			'common.connectingToServers' => 'Connessione ai server...',
			'common.startingOfflineMode' => 'Avvio modalità offline...',
			'common.loading' => 'Caricamento...',
			'common.fullscreen' => 'Schermo intero',
			'common.exitFullscreen' => 'Esci dalla modalità a schermo intero',
			'common.pressBackAgainToExit' => 'Premi di nuovo Indietro per uscire',
			'common.ratingSource.critic' => 'Critici',
			'common.ratingSource.audience' => 'Pubblico',
			'common.ratingSource.imdb' => 'IMDb',
			'common.ratingSource.tmdb' => 'TMDB',
			'common.ratingSource.rottenTomatoes' => 'Rotten Tomatoes',
			'common.ratingSource.simkl' => 'Simkl',
			'common.ratingSource.mal' => 'MyAnimeList',
			'common.ratingSource.anilist' => 'AniList',
			'common.ratingSource.trakt' => 'Trakt',
			'common.ratingSource.rottenTomatoesCritic' => 'Critici di Rotten Tomatoes',
			'common.ratingSource.rottenTomatoesAudience' => 'Pubblico di Rotten Tomatoes',
			'common.notAvailable' => 'N/D',
			'common.url' => 'URL',
			'common.letterKeys' => 'ABC',
			'common.mediaKind.movie' => 'Film',
			'common.mediaKind.show' => 'Serie',
			'common.mediaKind.season' => 'Stagione',
			'common.mediaKind.episode' => 'Episodio',
			'common.mediaKind.artist' => 'Artista',
			'common.mediaKind.album' => 'Album',
			'common.mediaKind.track' => 'Traccia',
			'common.mediaKind.collection' => 'Raccolta',
			'common.mediaKind.playlist' => 'Playlist',
			'common.mediaKind.clip' => 'Clip',
			'common.mediaKind.photo' => 'Foto',
			'common.mediaKind.folder' => 'Cartella',
			'screens.licenses' => 'Licenze',
			'screens.switchProfile' => 'Cambia profilo',
			'screens.subtitleStyling' => 'Stile sottotitoli',
			'screens.mpvConfig' => 'mpv.conf',
			'screens.logs' => 'Log',
			'update.available' => 'Aggiornamento disponibile',
			'update.versionAvailable' => ({required Object version}) => 'Versione ${version} disponibile',
			'update.currentVersion' => ({required Object version}) => 'Attuale: ${version}',
			'update.skipVersion' => 'Salta questa versione',
			'update.viewRelease' => 'Visualizza note di rilascio',
			'update.latestVersion' => 'La versione installata è l\'ultima disponibile',
			'update.checkFailed' => 'Impossibile controllare gli aggiornamenti',
			'settings.title' => 'Impostazioni',
			'settings.supportDeveloper' => 'Supporta Plezy',
			'settings.supportDeveloperDescription' => 'Dona tramite Liberapay per finanziare lo sviluppo',
			'settings.language' => 'Lingua',
			'settings.theme' => 'Tema',
			'settings.appearance' => 'Aspetto',
			'settings.videoPlayback' => 'Riproduzione video',
			'settings.videoPlaybackDescription' => 'Configura il comportamento di riproduzione',
			'settings.advanced' => 'Avanzate',
			'settings.episodePosterMode' => 'Stile poster episodio',
			'settings.seriesPoster' => 'Poster della serie',
			'settings.seasonPoster' => 'Poster della stagione',
			'settings.episodeThumbnail' => 'Miniatura',
			'settings.showHeroSectionDescription' => 'Visualizza il carosello dei contenuti in primo piano sulla schermata iniziale',
			'settings.secondsLabel' => 'Secondi',
			'settings.minutesLabel' => 'Minuti',
			'settings.secondsShort' => 's',
			'settings.minutesShort' => 'm',
			'settings.durationHint' => ({required Object min, required Object max}) => 'Inserisci una durata (${min}-${max})',
			'settings.systemTheme' => 'Sistema',
			'settings.lightTheme' => 'Chiaro',
			'settings.darkTheme' => 'Scuro',
			'settings.oledTheme' => 'OLED',
			'settings.libraryDensity' => 'Densità della libreria',
			'settings.displayScale' => 'Scala di visualizzazione',
			'settings.compact' => 'Compatta',
			'settings.comfortable' => 'Comoda',
			'settings.gridSpacing' => 'Spaziatura della griglia',
			'settings.gridSpacingTight' => 'Ristretta',
			'settings.gridSpacingNormal' => 'Normale',
			'settings.gridSpacingSpacious' => 'Ampia',
			'settings.tvCornerSpotlightBackdrop' => 'Sfondo in evidenza nell\'angolo',
			'settings.tvCornerSpotlightBackdropDescription' => 'Mostra l\'immagine in evidenza nell\'angolo in alto a destra anziché a schermo intero',
			'settings.viewMode' => 'Modalità di visualizzazione',
			'settings.gridView' => 'Griglia',
			'settings.listView' => 'Elenco',
			'settings.showHeroSection' => 'Mostra sezione in evidenza',
			'settings.continueWatchingAction' => 'Azione per Continua a guardare',
			'settings.continueWatchingPlay' => 'Riproduci',
			'settings.continueWatchingDetails' => 'Apri dettagli',
			'settings.episodeAction' => 'Azione episodio',
			'settings.episodePlay' => 'Riproduci',
			'settings.episodeDetails' => 'Apri dettagli',
			'settings.groupLibrariesByServer' => 'Raggruppa le librerie per server',
			'settings.groupLibrariesByServerDescription' => 'Raggruppa le librerie della barra laterale sotto ciascun server multimediale.',
			'settings.alwaysKeepSidebarOpen' => 'Mantieni sempre aperta la barra laterale',
			'settings.alwaysKeepSidebarOpenDescription' => 'La barra laterale rimane espansa e l\'area del contenuto si adatta',
			'settings.showUnwatchedCount' => 'Mostra il numero di episodi non visti',
			'settings.showUnwatchedCountDescription' => 'Mostra il numero di episodi non visti per serie e stagioni',
			'settings.showWatchedIndicators' => 'Mostra indicatori di visione',
			'settings.showWatchedIndicatorsDescription' => 'Mostra un segno di spunta su film, serie TV ed episodi già visti',
			'settings.showEpisodeNumberOnCards' => 'Mostra il numero dell\'episodio sulle schede',
			'settings.showEpisodeNumberOnCardsDescription' => 'Mostra il numero della stagione e dell\'episodio sulle schede degli episodi',
			'settings.showSeasonPostersOnTabs' => 'Mostra i poster delle stagioni nelle schede',
			'settings.showSeasonPostersOnTabsDescription' => 'Mostra il poster di ogni stagione sopra la sua scheda',
			'settings.tvFullCardLayout' => 'Schede TV a tutta immagine',
			'settings.tvFullCardLayoutDescription' => 'Usa schede TV con la sola immagine e i nomi degli attori sovrapposti',
			'settings.focusGlow' => 'Bagliore di selezione',
			'settings.focusGlowDescription' => 'Mostra un leggero bagliore attorno alla scheda selezionata',
			'settings.visualEffects' => 'Effetti visivi',
			'settings.visualEffectsAuto' => 'Automatico',
			'settings.visualEffectsAutoDescription' => 'Riduci automaticamente gli effetti sui dispositivi a basso consumo',
			'settings.visualEffectsFull' => 'Completi',
			'settings.visualEffectsReduced' => 'Ridotti',
			'settings.visualEffectsReducedDescription' => 'Meno animazioni e immagini a risoluzione inferiore',
			'settings.hideSpoilers' => 'Nascondi spoiler per episodi non visti',
			'settings.hideSpoilersDescription' => 'Sfoca miniature e descrizioni degli episodi non visti',
			'settings.playerBackend' => 'Motore di riproduzione',
			'settings.exoPlayer' => 'ExoPlayer',
			'settings.mpv' => 'mpv',
			'settings.hardwareDecoding' => 'Decodifica hardware',
			'settings.hardwareDecodingDescription' => 'Utilizza l\'accelerazione hardware quando disponibile',
			'settings.playbackBuffer' => 'Buffer di riproduzione',
			'settings.playbackBufferAuto' => 'Auto (consigliato)',
			'settings.playbackBufferLarge' => 'Grande',
			'settings.playbackBufferExtraLarge' => 'Extra grande',
			'settings.playbackBufferDescription' => 'Bufferizza di più contro connessioni instabili. Limitato anche dalla dimensione del buffer.',
			'settings.defaultQualityTitle' => 'Qualità predefinita',
			'settings.cellularQualityTitle' => 'Qualità predefinita sulla rete mobile',
			'settings.cellularQualitySameAsDefault' => 'Come la qualità predefinita',
			'settings.subtitleStyling' => 'Stile sottotitoli',
			'settings.subtitleStylingDescription' => 'Personalizza l\'aspetto dei sottotitoli',
			'settings.smallSkipDuration' => 'Salto breve',
			'settings.largeSkipDuration' => 'Salto lungo',
			'settings.rewindOnResume' => 'Riavvolgimento alla ripresa',
			'settings.secondsUnit' => ({required Object seconds}) => '${seconds} secondi',
			'settings.defaultSleepTimer' => 'Timer spegnimento predefinito',
			'settings.minutesUnit' => ({required Object minutes}) => '${minutes} minuti',
			'settings.rememberTrackSelections' => 'Ricorda la selezione delle tracce per ogni serie o film',
			'settings.rememberTrackSelectionsDescription' => 'Ricorda le scelte di audio e sottotitoli per ogni titolo',
			'settings.rememberTrackSelectionsBackendRule' => 'PlezyFin salva ogni scelta sul server e attiva anche l\'opzione Ricorda selezioni dell\'account',
			'settings.followServerTrackSelections' => 'Usa le tracce selezionate sul server per ogni episodio',
			'settings.followServerTrackSelectionsDescription' => 'Al cambio di episodio applica l\'audio e i sottotitoli selezionati sul server invece di mantenere la scelta corrente',
			'settings.showChapterMarkersOnTimeline' => 'Mostra i marcatori dei capitoli sulla barra di avanzamento',
			'settings.showChapterMarkersOnTimelineDescription' => 'Segmenta la barra di avanzamento ai confini dei capitoli',
			'settings.specialsOrdering' => 'Speciali nell\'ordine degli episodi',
			'settings.specialsOrderingDescription' => 'Dove vengono riprodotti gli speciali nell\'ordine di visione di una serie',
			'settings.specialsOrderingServer' => 'Segui l\'ordine del server',
			'settings.specialsOrderingAirDate' => 'Intercalati per data di trasmissione',
			'settings.specialsOrderingLast' => 'Dopo le stagioni normali',
			'settings.clickVideoTogglesPlayback' => 'Fai clic sul video per alternare riproduzione e pausa',
			'settings.clickVideoTogglesPlaybackDescription' => 'Fai clic sul video per riprodurre o mettere in pausa anziché mostrare i controlli.',
			'settings.videoPlayerControls' => 'Controlli del lettore video',
			'settings.keyboardShortcuts' => 'Scorciatoie da tastiera',
			'settings.keyboardShortcutsDescription' => 'Personalizza le scorciatoie da tastiera',
			'settings.videoPlayerNavigation' => 'Navigazione del lettore video',
			'settings.videoPlayerNavigationDescription' => 'Usa i tasti freccia per navigare nei controlli del lettore video',
			'settings.watchTogetherRelay' => 'Relay di Guarda insieme',
			'settings.watchTogetherRelayDescription' => 'Imposta un relay personalizzato. Tutti devono usare lo stesso server.',
			'settings.watchTogetherRelayHint' => 'https://mio-relay.esempio.it',
			'settings.watchTogetherRelayInvalid' => 'Inserisci un URL di base HTTP o HTTPS valido per il relay.',
			'settings.crashReporting' => 'Segnalazione degli arresti anomali',
			'settings.crashReportingDescription' => 'Invia segnalazioni sugli arresti anomali per contribuire a migliorare l\'app',
			'settings.debugLogging' => 'Registrazione di debug',
			'settings.debugLoggingDescription' => 'Abilita una registrazione dettagliata per la risoluzione dei problemi',
			'settings.viewLogs' => 'Visualizza i log',
			'settings.viewLogsDescription' => 'Visualizza i log dell\'applicazione',
			'settings.clearImageCache' => 'Svuota cache immagini',
			'settings.clearImageCacheDescription' => 'Svuota le immagini e le miniature memorizzate nella cache. Le immagini potrebbero caricarsi più lentamente finché non vengono scaricate di nuovo.',
			'settings.clearImageCacheSuccess' => 'Cache immagini svuotata correttamente',
			'settings.resetSettings' => 'Ripristina impostazioni',
			'settings.resetSettingsDescription' => 'Ripristina le impostazioni predefinite. Questa operazione non può essere annullata.',
			'settings.resetSettingsSuccess' => 'Impostazioni ripristinate correttamente',
			'settings.backup' => 'Backup',
			'settings.exportSettings' => 'Esporta impostazioni',
			'settings.exportSettingsDescription' => 'Salva le tue preferenze in un file',
			'settings.exportSettingsSuccess' => 'Impostazioni esportate',
			'settings.importSettings' => 'Importa impostazioni',
			'settings.importSettingsDescription' => 'Ripristina le preferenze da un file',
			'settings.importSettingsConfirm' => 'Questa azione sostituirà le impostazioni attuali. Continuare?',
			'settings.importSettingsSuccess' => 'Impostazioni importate',
			'settings.importSettingsInvalidFile' => 'Questo file non è un\'esportazione Plezy valida',
			'settings.importSettingsNoUser' => 'Accedi prima di importare le impostazioni',
			'settings.shortcutsReset' => 'Scorciatoie ripristinate alle impostazioni predefinite',
			'settings.about' => 'Informazioni',
			'settings.aboutDescription' => 'Informazioni sull\'app e le licenze',
			'settings.updates' => 'Aggiornamenti',
			'settings.updateAvailable' => 'Aggiornamento disponibile',
			'settings.checkForUpdates' => 'Controlla aggiornamenti',
			'settings.autoCheckUpdatesOnStartup' => 'Controlla automaticamente gli aggiornamenti all\'avvio',
			'settings.autoCheckUpdatesOnStartupDescription' => 'Avvisa all\'avvio quando è disponibile un aggiornamento',
			'settings.validationErrorEnterNumber' => 'Inserisci un numero valido',
			'settings.validationErrorDuration' => ({required Object min, required Object max, required Object unit}) => 'La durata deve essere compresa tra ${min} e ${max} ${unit}',
			'settings.shortcutAlreadyAssigned' => ({required Object action}) => 'Scorciatoia già assegnata a ${action}',
			'settings.shortcutUpdated' => ({required Object action}) => 'Scorciatoia aggiornata per ${action}',
			'settings.saveFailed' => 'Impossibile salvare le modifiche. Riprova.',
			'settings.autoPlayAndSkip' => 'Riproduzione automatica e salti',
			'settings.autoPlayNextEpisode' => 'Riproduci automaticamente l\'episodio successivo',
			'settings.autoPlayNextEpisodeDescription' => 'Avvia automaticamente l\'episodio successivo quando termina quello in riproduzione',
			'settings.shuffleStartsFromBeginning' => 'La riproduzione casuale inizia dall\'inizio',
			'settings.shuffleStartsFromBeginningDescription' => 'Avvia ogni episodio dall\'inizio durante la riproduzione casuale invece di riprenderlo',
			'settings.playNextCountdown' => 'Conto alla rovescia del successivo',
			'settings.playNextCountdownImmediate' => 'Riproduci subito',
			'settings.skipIntroMode' => 'Salta intro',
			'settings.skipIntroModeOffDescription' => 'Riproduci le intro normalmente senza pulsante di salto',
			'settings.skipIntroModeButtonDescription' => 'Mostra un pulsante di salto quando inizia un\'intro',
			'settings.skipIntroModeAutoDescription' => 'Salta automaticamente le intro dopo il ritardo indicato sotto',
			'settings.skipCreditsMode' => 'Salta titoli di coda',
			'settings.skipCreditsModeOffDescription' => 'Riproduci i titoli di coda normalmente senza pulsante di salto',
			'settings.skipCreditsModeButtonDescription' => 'Mostra un pulsante di salto quando iniziano i titoli di coda',
			'settings.skipCreditsModeAutoDescription' => 'Salta automaticamente i titoli di coda e riproduci l\'episodio successivo',
			'settings.skipMarkerModeOff' => 'Disattivato',
			'settings.skipMarkerModeButton' => 'Mostra pulsante',
			'settings.skipMarkerModeAuto' => 'Automatico',
			'settings.forceSkipMarkerFallback' => 'Forza i marcatori di ripiego',
			'settings.forceSkipMarkerFallbackDescription' => 'Usa i modelli dei titoli dei capitoli anche quando PlezyFin dispone di marcatori',
			'settings.autoSkipDelay' => 'Ritardo del salto automatico',
			'settings.autoSkipDelayDescription' => ({required Object seconds}) => 'Attendi ${seconds} secondi prima del salto automatico',
			'settings.introPattern' => 'Modello del marcatore della sigla iniziale',
			'settings.introPatternDescription' => 'Espressione regolare per individuare i marcatori della sigla iniziale nei titoli dei capitoli',
			'settings.creditsPattern' => 'Modello del marcatore dei titoli di coda',
			'settings.creditsPatternDescription' => 'Espressione regolare per individuare i marcatori dei titoli di coda nei titoli dei capitoli',
			'settings.invalidRegex' => 'Espressione regolare non valida',
			'settings.regex' => 'Espressione regolare',
			'settings.downloads' => 'Download',
			'settings.downloadLocationDescription' => 'Scegli dove archiviare i contenuti scaricati',
			'settings.downloadLocationDefault' => 'Predefinita (archivio dell\'app)',
			'settings.downloadLocationCustom' => 'Posizione personalizzata',
			'settings.selectFolder' => 'Seleziona cartella',
			'settings.resetToDefault' => 'Ripristina posizione predefinita',
			'settings.currentPath' => ({required Object path}) => 'Attuale: ${path}',
			'settings.downloadLocationChanged' => 'Posizione di download modificata',
			'settings.downloadLocationReset' => 'Posizione di download ripristinata a predefinita',
			'settings.downloadLocationInvalid' => 'La cartella selezionata non è scrivibile',
			'settings.downloadLocationPickerUnavailable' => 'La selezione della cartella non è disponibile su questo dispositivo',
			'settings.downloadOnWifiOnly' => 'Scarica solo tramite Wi-Fi',
			'settings.downloadOnWifiOnlyDescription' => 'Impedisci i download quando si utilizza la rete dati cellulare',
			'settings.autoRemoveWatchedDownloads' => 'Rimuovi automaticamente i download visti',
			'settings.autoRemoveWatchedDownloadsDescription' => 'Elimina automaticamente i download già visti',
			'settings.cellularDownloadBlocked' => 'I download sono bloccati sulla rete mobile. Usa il Wi-Fi o modifica l\'impostazione.',
			'settings.maxVolume' => 'Volume massimo consentito',
			'settings.maxVolumeDescription' => 'Consenti di aumentare il volume oltre il 100% per i contenuti con audio basso',
			'settings.maxVolumePercent' => ({required Object percent}) => '${percent}%',
			'settings.discordRichPresence' => 'Discord Rich Presence',
			'settings.discordRichPresenceDescription' => 'Mostra su Discord cosa stai guardando',
			'settings.services' => 'Servizi',
			'settings.servicesDescription' => 'Collega Seerr e altri servizi',
			'settings.manageLibrariesDescription' => 'Riordina e nascondi le librerie',
			'settings.companionRemoteServer' => 'Server del telecomando',
			'settings.companionRemoteServerDescription' => 'Consenti ai dispositivi mobili della tua rete di controllare questa app',
			'settings.companionRemoteServerStartFailed' => 'Impossibile avviare il server del telecomando',
			'settings.companionRemoteServerStopFailed' => 'Impossibile arrestare il server del telecomando',
			'settings.autoPip' => 'Picture-in-Picture automatica',
			'settings.autoPipDescription' => 'Attiva automaticamente la modalità Picture-in-Picture quando esci dall\'app durante la riproduzione',
			'settings.matchContentFrameRate' => 'Adatta la frequenza dei fotogrammi',
			'settings.matchContentFrameRateDescription' => 'Adatta la frequenza di aggiornamento dello schermo al contenuto video',
			'settings.matchContentResolution' => 'Adatta alla risoluzione del contenuto',
			'settings.matchContentResolutionDescription' => 'Passa lo schermo alla risoluzione nativa del video, così è la TV a occuparsi dell\'upscaling. Durante la riproduzione vengono ridimensionati anche menu e sottotitoli',
			'settings.matchRefreshRate' => 'Adatta la frequenza di aggiornamento',
			'settings.matchRefreshRateDescription' => 'Adatta la frequenza di aggiornamento dello schermo in modalità a schermo intero',
			'settings.matchDynamicRange' => 'Adatta la gamma dinamica',
			'settings.matchDynamicRangeDescription' => 'Attiva l\'HDR per i contenuti HDR, quindi torna all\'SDR',
			'settings.displaySwitchDelay' => 'Ritardo del cambio di modalità dello schermo',
			'settings.tunneledPlayback' => 'Riproduzione con tunneling',
			'settings.tunneledPlaybackDescription' => 'Usa il tunneling video. Disattivalo se durante la riproduzione HDR lo schermo rimane nero o il movimento scatta.',
			'settings.audioPassthrough' => 'Passthrough audio',
			'settings.audioPassthroughDescription' => 'Invia l\'audio Dolby/DTS al ricevitore o al televisore senza ricodificarlo, preservando l\'audio surround. Disattiva questa opzione se non senti alcun suono.',
			'settings.audioPassthroughOverriddenByNormalization' => 'Disattivato mentre la normalizzazione del volume è attiva',
			'settings.audioDownmix' => 'Downmix in stereo',
			'settings.audioDownmixDescription' => 'Riduce l\'audio surround a due canali per altoparlanti stereo o cuffie',
			'settings.downmixCenterBoost' => 'Amplificazione canale centrale',
			'settings.downmixCenterBoostValue' => ({required Object db}) => '${db} dB',
			'settings.downmixCenterBoostLabel' => 'Amplificazione (dB)',
			'settings.downmixCenterBoostShort' => 'dB',
			'settings.audioDownmixNormalize' => 'Normalizza il volume durante il downmix',
			'settings.audioDownmixNormalizeDescription' => 'Riduce il volume del mix per evitare il clipping. Disattiva questa opzione per mantenere il volume originale (le scene più rumorose potrebbero risultare distorte).',
			'settings.dvConversionMode' => 'Conversione Dolby Vision',
			'settings.dvConversionModeDescription' => 'Scegli come gestire i file Dolby Vision con profilo 7.',
			'settings.dvConversionAuto' => 'Auto',
			'settings.dvConversionNative' => 'Nativa / disattivata',
			'settings.dvConversionDv81' => 'P7 → P8.1',
			'settings.dvConversionHevcStrip' => 'P7 → HEVC',
			'settings.dvConversionAutoDescription' => 'Rileva le capacità del dispositivo e usa il normale meccanismo di ripiego',
			'settings.dvConversionNativeDescription' => 'Forza il DV7 nativo e impedisce nuovi tentativi di conversione DV',
			'settings.dvConversionDv81Description' => 'Forza la conversione RPU diretta al profilo Dolby Vision 8.1',
			'settings.dvConversionHevcStripDescription' => 'Rimuove i livelli RPU/EL di Dolby Vision e riproduce il video come semplice HEVC',
			'settings.deinterlace' => 'Deinterlacciamento',
			'settings.deinterlaceDescription' => 'Rimuove gli artefatti a pettine dai video interlacciati (solo lettore mpv)',
			'settings.requireProfileSelectionOnOpen' => 'Chiedi di scegliere il profilo all\'apertura',
			'settings.requireProfileSelectionOnOpenDescription' => 'Mostra la selezione del profilo ogni volta che l\'app viene aperta',
			'settings.forceTvMode' => 'Forza modalità TV',
			'settings.forceTvModeDescription' => 'Forza il layout TV sui dispositivi che non vengono rilevati automaticamente. Richiede il riavvio.',
			'settings.startInFullscreen' => 'Avvia a schermo intero',
			'settings.startInFullscreenDescription' => 'Apri Plezy a schermo intero all\'avvio',
			'settings.exitFullscreenOnPlayerClose' => 'Esci dalla modalità a schermo intero alla chiusura del lettore',
			'settings.exitFullscreenOnPlayerCloseDescription' => 'Esce automaticamente dalla modalità a schermo intero quando chiudi il lettore video',
			'settings.autoHidePerformanceOverlay' => 'Nascondi automaticamente il riquadro delle prestazioni',
			'settings.autoHidePerformanceOverlayDescription' => 'Dissolvi il riquadro delle prestazioni insieme ai controlli di riproduzione',
			'settings.showNavBarLabels' => 'Mostra le etichette della barra di navigazione',
			'settings.showNavBarLabelsDescription' => 'Mostra le etichette di testo sotto le icone della barra di navigazione',
			'settings.startupSection' => 'Sezione di avvio',
			'settings.showExploreTab' => 'Mostra la scheda Esplora',
			'settings.showExploreTabDescription' => 'Mostra la scheda Esplora con contenuti da Seerr',
			'settings.liveTvDefaultFavorites' => 'Apri sui canali preferiti',
			'settings.liveTvDefaultFavoritesDescription' => 'Mostra solo i canali preferiti quando apri la TV in diretta',
			'settings.general' => 'Generali',
			'settings.generalDescription' => 'Lingua, avvio e comportamento della finestra',
			'settings.languageAndRegion' => 'Lingua e regione',
			'settings.startup' => 'Avvio',
			'settings.display' => 'Schermo',
			'settings.libraryAndCards' => 'Libreria e schede',
			'settings.homeScreen' => 'Schermata iniziale',
			'settings.navigation' => 'Navigazione',
			'settings.window' => 'Finestra',
			'settings.liveTv' => 'TV in diretta',
			'settings.player' => 'Lettore',
			'settings.videoAndDisplay' => 'Video e schermo',
			'settings.audio' => 'Audio',
			'settings.quality' => 'Qualità',
			'settings.subtitles' => 'Sottotitoli',
			'settings.seekAndTiming' => 'Avanzamento e tempi',
			'settings.behavior' => 'Comportamento',
			'settings.gestures' => 'Gesti',
			'settings.gestureBrightnessSwipe' => 'Scorrimento per la luminosità',
			'settings.gestureBrightnessSwipeDescription' => 'Scorri verso l\'alto o il basso sul bordo sinistro per regolare la luminosità',
			'settings.gestureVolumeSwipe' => 'Scorrimento per il volume',
			'settings.gestureVolumeSwipeDescription' => 'Scorri verso l\'alto o il basso sul bordo destro per regolare il volume',
			'settings.gesturePinchToZoom' => 'Pizzica per lo zoom',
			'settings.gesturePinchToZoomDescription' => 'Pizzica il video per ingrandire o ridurre',
			'settings.rememberBrightnessLevel' => 'Ricorda il livello di luminosità',
			'settings.rememberBrightnessLevelDescription' => 'Avvia la riproduzione con la luminosità impostata dall\'ultimo scorrimento',
			'settings.controls' => 'Controlli',
			'settings.rememberPlayerChanges' => 'Ricorda le modifiche del lettore',
			'settings.rememberPlayerChangesDescription' => 'Dove viene salvata e riapplicata una modifica effettuata durante la riproduzione',
			'settings.scopePlaybackSpeed' => 'Velocità di riproduzione',
			'settings.scopeShaderPreset' => 'Preimpostazione shader',
			'settings.scopeAspectRatio' => 'Proporzioni',
			'settings.scopeSyncOffsets' => 'Sincronizzazione audio e sottotitoli',
			'settings.playerScopeOff' => 'Non salvare',
			'settings.playerScopeGlobal' => 'Ovunque',
			'settings.playerScopeLibrary' => 'Per libreria',
			'settings.playerScopeTitle' => 'Per serie o film',
			'settings.exportDialogTitle' => 'Esporta le impostazioni di Plezy',
			'search.tryDifferentTerm' => 'Prova altri termini di ricerca',
			'search.searchYourMedia' => 'Cerca nei tuoi media',
			'hotkeys.setShortcutFor' => ({required Object actionName}) => 'Imposta una scorciatoia per ${actionName}',
			'hotkeys.clearShortcut' => 'Elimina scorciatoia',
			'hotkeys.noShortcutSet' => 'Nessuna scorciatoia impostata',
			'hotkeys.currentShortcut' => 'Scorciatoia attuale:',
			'hotkeys.pressToRecord' => 'Seleziona per registrare una scorciatoia',
			'hotkeys.recordingShortcut' => 'Premi ora la scorciatoia',
			'hotkeys.actions.playPause' => 'Riproduci/Pausa',
			'hotkeys.actions.volumeUp' => 'Alza volume',
			'hotkeys.actions.volumeDown' => 'Abbassa volume',
			'hotkeys.actions.seekForward' => ({required Object seconds}) => 'Avanti (${seconds}s)',
			'hotkeys.actions.seekBackward' => ({required Object seconds}) => 'Indietro (${seconds}s)',
			'hotkeys.actions.fullscreenToggle' => 'Attiva/disattiva schermo intero',
			'hotkeys.actions.muteToggle' => 'Attiva/disattiva audio',
			'hotkeys.actions.subtitleToggle' => 'Attiva/disattiva sottotitoli',
			'hotkeys.actions.audioTrackNext' => 'Traccia audio successiva',
			'hotkeys.actions.subtitleTrackNext' => 'Sottotitoli successivi',
			'hotkeys.actions.chapterNext' => 'Capitolo successivo',
			'hotkeys.actions.chapterPrevious' => 'Capitolo precedente',
			'hotkeys.actions.episodeNext' => 'Episodio successivo',
			'hotkeys.actions.episodePrevious' => 'Episodio precedente',
			'hotkeys.actions.speedIncrease' => 'Aumenta velocità',
			'hotkeys.actions.speedDecrease' => 'Diminuisci velocità',
			'hotkeys.actions.speedReset' => 'Ripristina velocità',
			'hotkeys.actions.zoomIn' => 'Aumenta zoom',
			'hotkeys.actions.zoomOut' => 'Riduci zoom',
			'hotkeys.actions.zoomReset' => 'Ripristina zoom',
			'hotkeys.actions.subSeekNext' => 'Vai al sottotitolo successivo',
			'hotkeys.actions.subSeekPrev' => 'Vai al sottotitolo precedente',
			'hotkeys.actions.shaderToggle' => 'Attiva/disattiva shader',
			'hotkeys.actions.skipMarker' => 'Salta intro/titoli di coda',
			'hotkeys.actions.screenshot' => 'Cattura schermata',
			'fileInfo.title' => 'Info sul file',
			'fileInfo.overview' => 'Panoramica',
			'fileInfo.video' => 'Video',
			'fileInfo.audio' => 'Audio',
			'fileInfo.subtitles' => 'Sottotitoli',
			'fileInfo.images' => 'Immagini incorporate',
			'fileInfo.dataStreams' => 'Flussi di dati',
			'fileInfo.lyrics' => 'Testi',
			'fileInfo.file' => 'File',
			'fileInfo.attachments' => 'Allegati',
			'fileInfo.delivery' => 'Distribuzione',
			'fileInfo.versionCounter' => ({required Object index, required Object count}) => 'Versione ${index} di ${count}',
			'fileInfo.fileCounter' => ({required Object index, required Object count}) => 'File ${index} di ${count}',
			'fileInfo.noStreams' => 'Il server non ha segnalato flussi per questo file.',
			'fileInfo.copyPath' => 'Copia percorso',
			'fileInfo.pathCopied' => 'Percorso del file copiato',
			'fileInfo.codec' => 'Codec',
			'fileInfo.codecTag' => 'Tag codec',
			'fileInfo.resolution' => 'Risoluzione',
			'fileInfo.codedResolution' => 'Risoluzione codificata',
			'fileInfo.bitrate' => 'Bitrate',
			'fileInfo.frameRate' => 'Frequenza fotogrammi',
			'fileInfo.rotation' => 'Rotazione',
			'fileInfo.comment' => 'Commento',
			'fileInfo.audioDescription' => 'Descrizione audio',
			'fileInfo.headerCompression' => 'Compressione header',
			'fileInfo.sidecarFile' => 'File sidecar',
			'fileInfo.transportTimestamp' => 'Timestamp di trasporto',
			'fileInfo.displayOffset' => 'Offset di visualizzazione',
			'fileInfo.previewFailureCode' => 'Codice errore anteprima',
			'fileInfo.previewRetries' => 'Riprova anteprima',
			'fileInfo.aspectRatio' => 'Proporzioni',
			'fileInfo.pixelAspectRatio' => 'Aspect ratio pixel',
			'fileInfo.profile' => 'Profilo',
			'fileInfo.level' => 'Livello',
			'fileInfo.bitDepth' => 'Profondità in bit',
			'fileInfo.pixelFormat' => 'Formato pixel',
			'fileInfo.colorSpace' => 'Spazio colore',
			'fileInfo.colorRange' => 'Gamma colori',
			'fileInfo.colorPrimaries' => 'Colori primari',
			'fileInfo.colorTransfer' => 'Trasferimento colore',
			'fileInfo.chromaSubsampling' => 'Sottocampionamento cromatico',
			'fileInfo.chromaLocation' => 'Posizione crominanza',
			'fileInfo.scanType' => 'Tipo di scansione',
			'fileInfo.interlaced' => 'Interlacciato',
			'fileInfo.anamorphic' => 'Anamorfico',
			'fileInfo.referenceFrames' => 'Frame di riferimento',
			'fileInfo.dynamicRange' => 'Gamma dinamica',
			'fileInfo.dolbyVision' => 'Dolby Vision',
			'fileInfo.dolbyVisionLevel' => 'Dolby Vision Level',
			'fileInfo.dolbyVisionVersion' => 'Dolby Vision Version',
			'fileInfo.dolbyVisionLayers' => 'Dolby Vision Layers',
			'fileInfo.baseLayerCompatibility' => 'Compatibilità layer di base',
			'fileInfo.avcBitstream' => 'Bitstream AVC',
			'fileInfo.nalLengthSize' => 'Dimensione lunghezza NAL',
			'fileInfo.scalingMatrix' => 'Matrice di scaling personalizzata',
			'fileInfo.streamIdentifier' => 'Identificatore flusso',
			'fileInfo.streamIndex' => 'Indice flusso',
			'fileInfo.streamId' => 'ID flusso',
			'fileInfo.language' => 'Lingua',
			'fileInfo.languageCode' => 'Codice lingua',
			'fileInfo.streamTitle' => 'Titolo traccia',
			'fileInfo.channels' => 'Canali',
			'fileInfo.sampleRate' => 'Frequenza di campionamento',
			'fileInfo.spatialAudio' => 'Audio spaziale',
			'fileInfo.textBased' => 'Testuale',
			'fileInfo.subtitleFormat' => 'Formato sidecar',
			'fileInfo.provider' => 'Provider',
			'fileInfo.matchScore' => 'Punteggio corrispondenza',
			_ => null,
		} ?? switch (path) {
			'fileInfo.externalDelivery' => 'Può essere servito separatamente',
			'fileInfo.sidecarPath' => 'Percorso sidecar',
			'fileInfo.sourceStream' => 'Copiato da',
			'fileInfo.temporary' => 'Temporaneo',
			'fileInfo.timeBase' => 'Base temporale',
			'fileInfo.overallBitrate' => 'Bitrate complessivo',
			'fileInfo.path' => 'Percorso',
			'fileInfo.fileName' => 'Nome file',
			'fileInfo.size' => 'Dimensione',
			'fileInfo.totalSize' => 'Dimensione totale',
			'fileInfo.container' => 'Contenitore',
			'fileInfo.duration' => 'Durata',
			'fileInfo.previewThumbnails' => 'Miniature anteprima',
			'fileInfo.previewIndex' => 'Indice anteprima',
			'fileInfo.packetLength' => 'Lunghezza pacchetto',
			'fileInfo.filePresent' => 'File presente',
			'fileInfo.fileReadable' => 'Leggibile dal server',
			'fileInfo.streamPath' => 'Percorso flusso',
			'fileInfo.optimizedForStreaming' => 'Ottimizzato per lo streaming',
			'fileInfo.has64bitOffsets' => 'Offset a 64 bit',
			'fileInfo.protocol' => 'Protocollo',
			'fileInfo.mediaType' => 'Tipo di supporto',
			'fileInfo.sourceKind' => 'Tipo di origine',
			'fileInfo.optimizedVersion' => 'Versione ottimizzata',
			'fileInfo.optimizationTarget' => 'Obiettivo ottimizzazione',
			'fileInfo.deletedAt' => 'Eliminato',
			'fileInfo.remoteSource' => 'Origine remota',
			'fileInfo.infiniteStream' => 'Flusso infinito',
			'fileInfo.directPlay' => 'Riproduzione diretta',
			'fileInfo.directStream' => 'Streaming diretto',
			'fileInfo.transcoding' => 'Transcodifica',
			'fileInfo.etag' => 'ETag',
			'fileInfo.versionId' => 'ID versione',
			'fileInfo.fileId' => 'ID file',
			'fileInfo.defaultAudioTrack' => 'Traccia audio predefinita',
			'fileInfo.defaultSubtitleTrack' => 'Traccia sottotitoli predefinita',
			'fileInfo.subtitlesOff' => 'Disattivati',
			'fileInfo.flagDefault' => 'Predefinito',
			'fileInfo.flagForced' => 'Forzato',
			'fileInfo.flagSelected' => 'Selezionato',
			'fileInfo.flagExternal' => 'Esterno',
			'fileInfo.flagHearingImpaired' => 'Non udenti',
			'fileInfo.flagDub' => 'Doppiato',
			'fileInfo.flagOriginal' => 'Originale',
			'fileInfo.channelsMono' => 'Mono',
			'fileInfo.dolbyVisionProfile' => ({required Object profile}) => 'Profilo ${profile}',
			'mediaMenu.markAsWatched' => 'Segna come visto',
			'mediaMenu.markAsUnwatched' => 'Segna come non visto',
			'mediaMenu.removeFromContinueWatching' => 'Rimuovi da Continua a guardare',
			'mediaMenu.viewDetails' => 'Visualizza dettagli',
			'mediaMenu.goToSeries' => 'Vai alla serie',
			'mediaMenu.shufflePlay' => 'Riproduzione casuale',
			'mediaMenu.shuffleNotAvailableOffline' => 'Riproduzione casuale non disponibile offline',
			'mediaMenu.fileInfo' => 'Info sul file',
			'mediaMenu.deleteEpisodeFromServer' => 'Elimina episodio dal server',
			'mediaMenu.deleteSeasonFromServer' => 'Elimina stagione dal server',
			'mediaMenu.deleteShowFromServer' => 'Elimina serie dal server',
			'mediaMenu.deleteMovieFromServer' => 'Elimina film dal server',
			'mediaMenu.deleteEpisodeTitle' => 'Eliminare questo episodio?',
			'mediaMenu.deleteSeasonTitle' => 'Eliminare questa stagione?',
			'mediaMenu.deleteShowTitle' => 'Eliminare questa serie?',
			'mediaMenu.deleteMovieTitle' => 'Eliminare questo film?',
			'mediaMenu.deleteEpisodeConfirm' => 'Elimina episodio',
			'mediaMenu.deleteSeasonConfirm' => 'Elimina stagione',
			'mediaMenu.deleteShowConfirm' => 'Elimina serie',
			'mediaMenu.deleteMovieConfirm' => 'Elimina film',
			'mediaMenu.deleteAnyway' => 'Elimina comunque',
			'mediaMenu.confirmDeleteTarget' => ({required Object title}) => 'Eliminare definitivamente ${title} dal tuo server?',
			'mediaMenu.deleteMultipleWarning' => 'Sono inclusi tutti gli episodi e i relativi file.',
			'mediaMenu.deleteEpisodeCountWarning' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'Questo elimina tutti i ${n} episodio in essa contenuto e il relativo file.', other: 'Questo elimina tutti i ${n} episodi in essa contenuti e i relativi file.', ), 
			'mediaMenu.deleteMultiPartWarning' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'Questo elemento è archiviato in ${n} file, che verrà eliminato.', other: 'Questo elemento è archiviato in ${n} file, e tutti verranno eliminati.', ), 
			'mediaMenu.deleteSharedFileHeading' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: '${n} altro episodio è archiviato nello stesso file e verrà eliminato anche lui:', other: '${n} altri episodi sono archiviati nello stesso file e verranno eliminati anche loro:', ), 
			'mediaMenu.deleteScopeUnverifiedProbeFailed' => 'Plezy non ha potuto verificare quali file rimuoverà, quindi potrebbe eliminare più di quanto indicato sopra. Annulla e riprova, oppure elimina comunque.',
			'mediaMenu.deleteScopeUnverifiedNoFileInfo' => 'Il tuo server non ha fornito i dettagli del file per questo elemento, quindi Plezy non può verificare quali file rimuoverà. Potrebbe eliminare più di quanto indicato sopra.',
			'mediaMenu.mediaDeletedSuccessfully' => 'Elemento multimediale eliminato correttamente',
			'mediaMenu.mediaFailedToDelete' => 'Impossibile eliminare l\'elemento multimediale',
			'mediaMenu.rate' => 'Valuta',
			'mediaMenu.playFromBeginning' => 'Riproduci dall\'inizio',
			'mediaMenu.playVersion' => 'Riproduci versione...',
			'rateSheet.title' => 'Valuta',
			'rateSheet.server' => 'Server',
			'rateSheet.favorite' => 'Preferito',
			'rateSheet.favorited' => 'Aggiunto ai preferiti',
			'rateSheet.saved' => 'Salvato',
			'rateSheet.noConnectedServices' => 'Collega un servizio nelle Impostazioni per assegnare valutazioni anche su quel servizio.',
			'accessibility.mediaCardMovie' => ({required Object title}) => '${title}, film',
			'accessibility.mediaCardShow' => ({required Object title}) => '${title}, serie TV',
			'accessibility.mediaCardEpisode' => ({required Object title, required Object episodeInfo}) => '${title}, ${episodeInfo}',
			'accessibility.mediaCardSeason' => ({required Object title, required Object seasonInfo}) => '${title}, ${seasonInfo}',
			'accessibility.mediaCardWatched' => 'visto',
			'accessibility.mediaCardPartiallyWatched' => ({required Object percent}) => 'visto al ${percent}%',
			'accessibility.mediaCardUnwatched' => 'non visto',
			'accessibility.tapToPlay' => 'Tocca per riprodurre',
			'accessibility.decrease' => 'Diminuisci',
			'accessibility.increase' => 'Aumenta',
			'accessibility.decreaseValue' => ({required Object label}) => 'Diminuisci ${label}',
			'accessibility.increaseValue' => ({required Object label}) => 'Aumenta ${label}',
			'accessibility.hue' => 'Tonalità',
			'accessibility.saturation' => 'Saturazione',
			'accessibility.brightness' => 'Luminosità',
			'accessibility.hexColor' => 'Colore esadecimale',
			'accessibility.expandText' => 'Espandi il testo',
			'accessibility.collapseText' => 'Comprimi il testo',
			'accessibility.alphabetNavigation' => 'Navigazione alfabetica',
			'accessibility.rowColumnPosition' => ({required Object row, required Object rowCount, required Object column, required Object columnCount}) => 'Riga ${row} di ${rowCount}, colonna ${column} di ${columnCount}',
			'accessibility.rowPosition' => ({required Object row, required Object rowCount}) => 'Riga ${row} di ${rowCount}',
			'accessibility.autoScrollPlay' => 'Avvia scorrimento automatico',
			'accessibility.autoScrollPause' => 'Sospendi scorrimento automatico',
			'accessibility.hueShort' => 'T',
			'accessibility.saturationShort' => 'S',
			'accessibility.valueShort' => 'V',
			'tooltips.shufflePlay' => 'Riproduzione casuale',
			'tooltips.playTrailer' => 'Riproduci trailer',
			'tooltips.markAsWatched' => 'Segna come visto',
			'tooltips.markAsUnwatched' => 'Segna come non visto',
			'audioTracks.track' => ({required Object n}) => 'Traccia audio ${n}',
			'videoControls.audioLabel' => 'Audio',
			'videoControls.subtitlesLabel' => 'Sottotitoli',
			'videoControls.addTime' => ({required Object amount, required Object unit}) => '+${amount}${unit}',
			'videoControls.letterbox' => 'Letterbox',
			'videoControls.fillScreen' => 'Riempi lo schermo',
			'videoControls.stretch' => 'Allunga',
			'videoControls.lockRotation' => 'Blocca rotazione',
			'videoControls.unlockRotation' => 'Sblocca rotazione',
			'videoControls.timerActive' => 'Timer attivo',
			'videoControls.playbackWillPauseIn' => ({required Object duration}) => 'La riproduzione verrà messa in pausa tra ${duration}',
			'videoControls.sleepTimerEndOfVideo' => 'Fine del video corrente',
			'videoControls.sleepTimerStopAtHeader' => 'Interrompi alle',
			'videoControls.sleepTimerDurationHeader' => 'Timer',
			'videoControls.playbackWillPauseAtEnd' => 'La riproduzione verrà messa in pausa alla fine di questo video',
			'videoControls.stillWatching' => 'Stai ancora guardando?',
			'videoControls.pausingIn' => ({required Object seconds}) => 'Pausa tra ${seconds}s',
			'videoControls.continueWatching' => 'Continua',
			'videoControls.autoPlayNext' => 'Riproduci automaticamente il successivo',
			'videoControls.playNext' => 'Riproduci il successivo',
			'videoControls.playButton' => 'Riproduci',
			'videoControls.pauseButton' => 'Pausa',
			'videoControls.playbackPaused' => 'In pausa',
			'videoControls.playbackResumed' => 'Riproduzione',
			'videoControls.loadingVideo' => 'Caricamento video',
			'videoControls.showPlaybackControls' => 'Mostra i controlli di riproduzione',
			'videoControls.hidePlaybackControls' => 'Nascondi i controlli di riproduzione',
			'videoControls.seekBackwardButton' => ({required Object seconds}) => 'Riavvolgi di ${seconds} secondi',
			'videoControls.seekForwardButton' => ({required Object seconds}) => 'Avanza di ${seconds} secondi',
			'videoControls.previousButton' => 'Episodio precedente',
			'videoControls.nextButton' => 'Episodio successivo',
			'videoControls.previousChapterButton' => 'Capitolo precedente',
			'videoControls.nextChapterButton' => 'Capitolo successivo',
			'videoControls.muteButton' => 'Silenzia',
			'videoControls.unmuteButton' => 'Riattiva audio',
			'videoControls.settingsButton' => 'Impostazioni di riproduzione',
			'videoControls.tracksButton' => 'Audio e sottotitoli',
			'videoControls.chaptersButton' => 'Capitoli',
			'videoControls.versionQualityButton' => 'Versione e qualità',
			'videoControls.versionColumnHeader' => 'Versione',
			'videoControls.qualityColumnHeader' => 'Qualità',
			'videoControls.qualityOriginal' => 'Originale',
			'videoControls.qualityPresetLabel' => ({required Object resolution, required Object bitrate}) => '${resolution}p ${bitrate} Mbps',
			'videoControls.transcodeUnavailableFallback' => 'Transcodifica non disponibile — riproduzione in qualità originale',
			'videoControls.playingOriginalAboveSource' => 'Questo file è già a questa qualità o inferiore — riproduzione dell\'originale',
			'videoControls.serverConverted' => 'Convertito dal server',
			'videoControls.conversionReasonBitrateLimit' => 'limite fuori casa',
			'videoControls.conversionReasonSound' => 'audio convertito',
			'videoControls.conversionReasonPicture' => 'formato video non supportato',
			'videoControls.conversionReasonSubtitles' => 'sottotitoli impressi',
			'videoControls.conversionReasonDiscImage' => 'immagine disco',
			'videoControls.subtitleUnavailableFallback' => 'Impossibile caricare i sottotitoli selezionati — la riproduzione continua senza sottotitoli',
			'videoControls.pipButton' => 'Modalità Picture-in-Picture',
			'videoControls.aspectRatioButton' => 'Proporzioni',
			'videoControls.ambientLighting' => 'Illuminazione ambientale',
			'videoControls.fullscreenButton' => 'Attiva schermo intero',
			'videoControls.exitFullscreenButton' => 'Esci da schermo intero',
			'videoControls.alwaysOnTopButton' => 'Sempre in primo piano',
			'videoControls.rotationLockButton' => 'Blocco rotazione',
			'videoControls.lockScreen' => 'Blocca schermo',
			'videoControls.screenLockButton' => 'Blocco schermo',
			'videoControls.longPressToUnlock' => 'Premi a lungo per sbloccare',
			'videoControls.timelineSlider' => 'Timeline video',
			'videoControls.volumeSlider' => 'Livello volume',
			'videoControls.endsAt' => ({required Object time}) => 'Termina alle ${time}',
			'videoControls.pipActive' => 'Riproduzione in Picture-in-Picture',
			'videoControls.pipFailed' => 'Impossibile avviare la modalità Picture-in-Picture',
			'videoControls.screenshotSaved' => 'Schermata salvata',
			'videoControls.zoomPercent' => ({required Object percent}) => 'Zoom ${percent}%',
			'videoControls.volumePercent' => ({required Object percent}) => 'Volume ${percent}%',
			'videoControls.pipErrors.androidVersion' => 'Richiede Android 8.0 o versioni successive',
			'videoControls.pipErrors.iosVersion' => 'Richiede iOS 15.0 o versioni successive',
			'videoControls.pipErrors.permissionDisabled' => 'La modalità Picture-in-Picture è disattivata. Attivala nelle impostazioni di sistema.',
			'videoControls.pipErrors.notSupported' => 'Questo dispositivo non supporta la modalità Picture-in-Picture',
			'videoControls.pipErrors.voSwitchFailed' => 'Impossibile cambiare l\'uscita video per Picture-in-Picture',
			'videoControls.pipErrors.failed' => 'Impossibile avviare la modalità Picture-in-Picture',
			'videoControls.pipErrors.prepareFailed' => 'Impossibile preparare la modalità Picture-in-Picture',
			'videoControls.pipErrors.unknown' => ({required Object error}) => 'Si è verificato un errore: ${error}',
			'videoControls.chapters' => 'Capitoli',
			'videoControls.noChaptersAvailable' => 'Nessun capitolo disponibile',
			'videoControls.queue' => 'Coda',
			'videoControls.noQueueItems' => 'Nessun elemento in coda',
			'videoControls.noAudioDevicesAvailable' => 'Nessun dispositivo audio disponibile',
			'videoControls.searchSubtitles' => 'Cerca sottotitoli',
			'videoControls.language' => 'Lingua',
			'videoControls.noSubtitlesFound' => 'Nessun sottotitolo trovato',
			'videoControls.subtitleDownloaded' => 'Sottotitolo scaricato',
			'videoControls.subtitleDownloadedNotApplied' => 'Il sottotitolo è stato scaricato, ma non è stato possibile selezionarlo',
			'videoControls.subtitleDownloadFailed' => 'Impossibile scaricare il sottotitolo',
			'videoControls.searchLanguages' => 'Cerca lingue...',
			'videoControls.skipIntro' => 'Salta intro',
			'videoControls.skipCredits' => 'Salta titoli',
			'videoControls.nextEpisode' => 'Episodio successivo',
			'videoControls.subtitleTrack' => ({required Object n}) => 'Traccia ${n}',
			'videoControls.subtitleFile' => ({required Object name}) => 'Sottotitolo ${name}',
			'videoControls.forcedTrack' => ({required Object label}) => '${label} (Forzato)',
			'videoControls.osdSubtitlesOff' => 'Sottotitoli: Disattivati',
			'videoControls.osdSubtitles' => ({required Object track}) => 'Sottotitoli: ${track}',
			'videoControls.osdAudio' => ({required Object track}) => 'Audio: ${track}',
			'messages.markedAsWatched' => 'Segnato come visto',
			'messages.markedAsUnwatched' => 'Segnato come non visto',
			'messages.markedAsWatchedOffline' => 'Segnato come visto (verrà sincronizzato quando torni online)',
			'messages.markedAsUnwatchedOffline' => 'Segnato come non visto (verrà sincronizzato quando torni online)',
			'messages.autoRemovedWatchedDownload' => ({required Object title}) => 'Rimosso automaticamente: ${title}',
			'messages.autoRemovedWatchedDownloads' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'Rimosso automaticamente ${n} download già visto', other: 'Rimossi automaticamente ${n} download già visti', ), 
			'messages.removedFromContinueWatching' => 'Rimosso da Continua a guardare',
			'messages.errorLoading' => ({required Object error}) => 'Errore: ${error}',
			'messages.searchPartialResults' => 'Non è stato possibile cercare in alcuni server multimediali. Vengono mostrati i risultati disponibili.',
			'messages.streamInterrupted' => 'La riproduzione si è interrotta. Premi Riproduci o vai a un altro punto per riprovare.',
			'messages.liveStreamInterrupted' => 'La diretta si è interrotta. Premi Riproduci per riprovare.',
			'messages.fileInfoNotAvailable' => 'Informazioni sul file non disponibili',
			'messages.playbackAuthenticationRequired' => 'Accedi di nuovo al server multimediale per riprodurre questo elemento.',
			'messages.playbackServerUnavailable' => 'Il server multimediale non è disponibile. Riprova più tardi.',
			'messages.playbackDataInvalid' => 'Il server ha restituito informazioni di riproduzione non valide.',
			'messages.playbackCancelled' => 'Riproduzione annullata.',
			'messages.playbackFailed' => 'Impossibile avviare la riproduzione.',
			'messages.playbackFailedDetail' => ({required Object error}) => 'Impossibile avviare la riproduzione: ${error}',
			'messages.audioOutputFailed' => 'L\'uscita audio ha smesso di rispondere. Controlla la connessione audio del televisore o del ricevitore; se anche le altre app non hanno audio, riavvia il dispositivo.',
			'messages.mediaUnavailable' => 'Questo contenuto non è più disponibile.',
			'messages.errorLoadingFileInfo' => ({required Object error}) => 'Errore durante il caricamento delle informazioni sul file: ${error}',
			'messages.errorLoadingSeries' => 'Errore durante il caricamento della serie',
			'messages.musicNotSupported' => 'La riproduzione musicale non è ancora supportata',
			'messages.noDescriptionAvailable' => 'Nessuna descrizione disponibile',
			'messages.noProfilesAvailable' => 'Nessun profilo disponibile',
			'messages.contactAdminForProfiles' => 'Contatta l\'amministratore del server per aggiungere profili',
			'messages.logsCleared' => 'Log eliminati',
			'messages.logsCopied' => 'Log copiati negli appunti',
			'messages.noLogsAvailable' => 'Nessun log disponibile',
			'messages.metadataRefreshing' => ({required Object title}) => 'Aggiornamento dei metadati di "${title}"...',
			'messages.metadataRefreshStarted' => ({required Object title}) => 'Aggiornamento dei metadati avviato per "${title}"',
			'messages.metadataRefreshFailed' => ({required Object error}) => 'Impossibile aggiornare i metadati: ${error}',
			'messages.logoutConfirm' => 'Vuoi uscire dall\'account?',
			'messages.noSeasonsFound' => 'Nessuna stagione trovata',
			'messages.seasonsLoadFailed' => 'Impossibile caricare le stagioni',
			'messages.noEpisodesFound' => 'Nessun episodio trovato nella prima stagione',
			'messages.noEpisodesFoundGeneral' => 'Nessun episodio trovato',
			'messages.episodesLoadFailed' => 'Impossibile caricare gli episodi',
			'messages.noResultsFound' => 'Nessun risultato',
			'messages.sleepTimerSet' => ({required Object label}) => 'Timer di spegnimento impostato su ${label}',
			'messages.noItemsAvailable' => 'Nessun elemento disponibile',
			'messages.failedToCreatePlayQueueNoItems' => 'Impossibile creare una coda di riproduzione: nessun elemento',
			'messages.failedPlayback' => ({required Object action, required Object error}) => 'Impossibile eseguire l\'azione «${action}»: ${error}',
			'messages.switchingToCompatiblePlayer' => 'Passaggio al lettore compatibile...',
			'messages.serverLimitTitle' => 'Riproduzione non riuscita',
			'messages.serverLimitBody' => 'Errore del server (HTTP 500). È probabile che un limite di banda o transcodifica abbia impedito questa sessione. Chiedi al proprietario di modificare il limite.',
			'messages.mediaUnreadableTitle' => 'File non disponibile',
			'messages.mediaUnreadableBody' => 'Il server ha trovato questo elemento ma non ha potuto leggere il suo file (HTTP 404). Il file è stato probabilmente spostato o eliminato, oppure il suo storage è offline. Chiedi al proprietario del server di controllare il file e di riscansionare la libreria.',
			'messages.serverBusyTitle' => 'Streaming non disponibile',
			'messages.serverBusyBody' => 'Il server ha continuato a rifiutare la riproduzione in streaming di questo file (HTTP 503). Potrebbe essere in fase di riavvio, occupato oppure l\'unità in cui si trova il file potrebbe essere offline. Riprova tra qualche istante. Se il problema persiste, chiedi al proprietario del server di controllare il server e l\'unità di archiviazione del file.',
			'messages.logsUploaded' => 'Log caricati',
			'messages.logsUploadFailed' => 'Impossibile caricare i log',
			'messages.logId' => 'ID log',
			'messages.burnedSubtitlesUseMenu' => 'I sottotitoli sono incorporati in questo stream. Cambiali dal menu dei sottotitoli.',
			'messages.noVideoUrl' => 'Nessun URL video disponibile',
			'messages.playbackNoMediaSources' => 'Il server non ha restituito sorgenti multimediali riproducibili',
			'messages.playbackDataNotPrepared' => 'La riproduzione è stata avviata prima che i relativi dati fossero pronti',
			'messages.trackSelectionNotRemembered' => 'Questa scelta di traccia vale solo per la riproduzione corrente.',
			'messages.serverUnavailableForProfile' => 'Nessun server disponibile per il profilo attivo',
			'subtitlingStyling.text' => 'Testo',
			'subtitlingStyling.border' => 'Bordo',
			'subtitlingStyling.background' => 'Sfondo',
			'subtitlingStyling.fontSize' => 'Dimensione carattere',
			'subtitlingStyling.textColor' => 'Colore del testo',
			'subtitlingStyling.borderSize' => 'Dimensione del bordo',
			'subtitlingStyling.borderColor' => 'Colore del bordo',
			'subtitlingStyling.backgroundOpacity' => 'Opacità dello sfondo',
			'subtitlingStyling.backgroundColor' => 'Colore dello sfondo',
			'subtitlingStyling.position' => 'Posizione',
			'subtitlingStyling.assOverride' => 'Sovrascrittura ASS',
			'subtitlingStyling.overrideScale' => 'Ridimensiona',
			'subtitlingStyling.overrideForce' => 'Forza',
			'subtitlingStyling.overrideStrip' => 'Rimuovi stile',
			'subtitlingStyling.positionTop' => 'In alto',
			'subtitlingStyling.positionBottom' => 'In basso',
			'subtitlingStyling.useMargins' => 'Usa i margini',
			'subtitlingStyling.useMarginsDescription' => 'Consenti i sottotitoli testuali nello spazio esterno al video. I sottotitoli con stile possono mantenere la loro posizione originale.',
			'subtitlingStyling.anchorToScreen' => 'Fissa allo schermo',
			'subtitlingStyling.anchorToScreenDescription' => 'Mostra i sottotitoli testuali nelle bande nere sotto i video in formato panoramico',
			'subtitlingStyling.bold' => 'Grassetto',
			'subtitlingStyling.italic' => 'Corsivo',
			'subtitlingStyling.renderResolution' => 'Risoluzione di rendering',
			'subtitlingStyling.renderResolutionScreen' => 'Risoluzione dello schermo',
			'subtitlingStyling.renderResolutionVideo' => 'Risoluzione del video',
			'mpvConfig.title' => 'mpv.conf',
			'mpvConfig.description' => 'Impostazioni avanzate del lettore video',
			'mpvConfig.presets' => 'Preset',
			'mpvConfig.noPresets' => 'Nessun preset salvato',
			'mpvConfig.saveAsPreset' => 'Salva come preset...',
			'mpvConfig.presetName' => 'Nome preset',
			'mpvConfig.presetNameHint' => 'Inserisci un nome per questo preset',
			'mpvConfig.loadPreset' => 'Carica',
			'mpvConfig.deletePreset' => 'Elimina',
			'mpvConfig.presetSaved' => 'Preset salvato',
			'mpvConfig.presetLoaded' => 'Preset caricato',
			'mpvConfig.presetDeleted' => 'Preset eliminato',
			'mpvConfig.confirmDeletePreset' => 'Sei sicuro di voler eliminare questo preset?',
			'mpvConfig.configPlaceholder' => 'gpu-api=vulkan\nhwdec=auto\n# comment',
			'mpvConfig.lineHint' => 'option=value',
			'mpvConfig.addLine' => 'Aggiungi riga',
			'mpvConfig.removeLine' => 'Rimuovi riga',
			'mpvConfig.embeddedVoHint' => 'vo, gpu-context e gpu-api vengono ignorati su Linux: il video incorporato viene sempre renderizzato tramite vo=libmpv sul piano video e gpu-next (che gli shader di calcolo come ArtCNN richiedono) non può essere eseguito in modalità incorporata.',
			'dialog.confirmAction' => 'Conferma azione',
			'profiles.addPlezyProfile' => 'Aggiungi profilo Plezy',
			'profiles.switchingProfile' => 'Cambio profilo…',
			'profiles.deleteThisProfileTitle' => 'Eliminare questo profilo?',
			'profiles.deleteThisProfileMessage' => ({required Object displayName}) => 'Rimuovi ${displayName}. Le connessioni resteranno invariate.',
			'profiles.active' => 'Attivo',
			'profiles.manage' => 'Gestisci',
			'profiles.delete' => 'Elimina',
			'profiles.sectionTitle' => 'Profili',
			'profiles.summarySingle' => 'Aggiungi profili per combinare utenti gestiti e identità locali',
			'profiles.summaryMultipleWithActive' => ({required Object count, required Object activeName}) => '${count} profili · attivo: ${activeName}',
			'profiles.summaryMultiple' => ({required Object count}) => '${count} profili',
			'profiles.removeConnectionTitle' => 'Rimuovere la connessione?',
			'profiles.removeConnectionMessage' => ({required Object displayName, required Object connectionLabel}) => 'Rimuovi da ${displayName} l\'accesso a ${connectionLabel}. Gli altri profili continueranno ad avervi accesso.',
			'profiles.deleteProfileTitle' => 'Eliminare il profilo?',
			'profiles.deleteProfileMessage' => ({required Object displayName}) => 'Rimuovi ${displayName} e le relative connessioni. I server resteranno disponibili.',
			'profiles.profileNameLabel' => 'Nome profilo',
			'profiles.pinProtectionLabel' => 'Protezione PIN',
			'profiles.setPin' => 'Imposta PIN',
			'profiles.setPinTitle' => 'Imposta PIN',
			'profiles.confirmPinTitle' => 'Conferma PIN',
			'profiles.pinSet' => 'PIN impostato',
			'profiles.changePin' => 'Cambia',
			'profiles.removePin' => 'Rimuovi',
			'profiles.connectionsLabel' => 'Connessioni',
			'profiles.add' => 'Aggiungi',
			'profiles.deleteProfileButton' => 'Elimina profilo',
			'profiles.noConnectionsHint' => 'Nessuna connessione — aggiungine una per usare questo profilo.',
			'profiles.noConnections' => 'Nessuna connessione',
			'profiles.connectionDefault' => 'Predefinita',
			'profiles.makeDefault' => 'Imposta come predefinita',
			'profiles.removeConnection' => 'Rimuovi',
			'profiles.profileRenamed' => 'Profilo rinominato.',
			'profiles.borrowAddTo' => ({required Object displayName}) => 'Aggiungi a ${displayName}',
			'profiles.borrowExplain' => 'Prendi in prestito la connessione di un altro profilo. I profili protetti da PIN richiedono un PIN.',
			'profiles.borrowEmpty' => 'Nulla da prendere in prestito al momento.',
			'profiles.borrowEmptySubtitle' => 'Collega prima PlezyFin a un altro profilo.',
			'profiles.borrowLoadFailed' => 'Impossibile caricare le connessioni disponibili. Riprova.',
			'profiles.borrowFromProfile' => ({required Object displayName}) => 'Da ${displayName}',
			'profiles.borrowConnectionBorrowed' => 'Connessione presa in prestito.',
			'profiles.borrowFailed' => 'Impossibile prendere in prestito la connessione.',
			'profiles.incorrectPin' => 'PIN errato.',
			'profiles.incorrectPinTryAgain' => 'PIN errato. Riprova.',
			'profiles.newProfile' => 'Nuovo profilo',
			'profiles.profileNameHint' => 'es. Ospiti, Bambini, Soggiorno',
			'profiles.pinProtectionOptional' => 'Protezione PIN (opzionale)',
			'profiles.pinExplain' => 'PIN a 4 cifre richiesto per cambiare profilo.',
			'profiles.continueButton' => 'Continua',
			'profiles.pinsDontMatch' => 'I PIN non corrispondono',
			'connections.sectionTitle' => 'Connessioni',
			'connections.addConnection' => 'Aggiungi connessione',
			'connections.addConnectionSubtitleNoProfile' => 'Collega un server PlezyFin',
			'connections.addConnectionSubtitleScoped' => ({required Object displayName}) => 'Aggiungi a ${displayName}: PlezyFin o la connessione di un altro profilo',
			'connections.sessionExpiredOne' => ({required Object name}) => 'Sessione scaduta per ${name}',
			'connections.sessionExpiredMany' => ({required Object count}) => 'Sessione scaduta per ${count} server',
			'connections.signInAgain' => 'Accedi di nuovo',
			'connections.editMediaBrowserTitle' => ({required Object product}) => 'Modifica connessione ${product}',
			'connections.editMediaBrowserIntro' => ({required Object serverName}) => 'Aggiungi o rimuovi gli URL per ${serverName}. Plezy userà l\'URL raggiungibile con la latenza più bassa.',
			'accountPreferences.sectionTitle' => 'Preferenze dell\'account',
			'accountPreferences.hubSubtitleSingle' => ({required Object account}) => 'Opzioni di audio, sottotitoli e libreria salvate su ${account}',
			'accountPreferences.hubSubtitleMultiple' => ({required Object count}) => 'Opzioni di audio, sottotitoli e libreria salvate su ${count} account',
			'accountPreferences.pickAccount' => 'Ogni account conserva le proprie preferenze. Scegli quale modificare.',
			'accountPreferences.storedOnAccount' => 'Queste opzioni vengono salvate sull\'account stesso, quindi ogni app che vi accede le usa — inclusa Plezy sugli altri tuoi dispositivi.',
			'accountPreferences.noAccounts' => 'Nessun account da configurare',
			'accountPreferences.noAccountsHint' => 'Connetti un server PlezyFin: le preferenze salvate su quell\'account appariranno qui.',
			'accountPreferences.unavailable' => 'Impossibile raggiungere questo account',
			'accountPreferences.loadFailed' => 'Impossibile caricare queste preferenze',
			'accountPreferences.noPreference' => 'Nessuna preferenza',
			'accountPreferences.notSet' => 'Non impostato',
			'accountPreferences.groups.audioAndSubtitles' => 'Audio e sottotitoli',
			'accountPreferences.groups.libraryDisplay' => 'Libreria',
			'accountPreferences.groups.personalMedia' => 'Media personali',
			'accountPreferences.preferredAudioLanguage' => 'Lingua audio preferita',
			'accountPreferences.autoSelectAudio' => 'Scegli l\'audio in base alla lingua',
			'accountPreferences.autoSelectAudioDescription' => 'Se disattivata, viene mantenuta la traccia audio che il file indica come predefinita.',
			'accountPreferences.preferredSubtitleLanguage' => 'Lingua dei sottotitoli preferita',
			'accountPreferences.subtitleMode' => 'Attiva i sottotitoli',
			'accountPreferences.subtitleModes.none' => 'Selezionati manualmente',
			'accountPreferences.subtitleModes.noneDescription' => 'Non attivare mai i sottotitoli automaticamente.',
			'accountPreferences.subtitleModes.defaultMode' => 'Segui le flag della traccia',
			'accountPreferences.subtitleModes.defaultModeDescription' => 'Usa le flag predefinite e forzate salvate su ogni traccia di sottotitoli.',
			'accountPreferences.subtitleModes.always' => 'Sempre attivi',
			'accountPreferences.subtitleModes.alwaysDescription' => 'Attiva una traccia di sottotitoli nella lingua preferita quando disponibile.',
			'accountPreferences.subtitleModes.onlyForced' => 'Solo sottotitoli forzati',
			'accountPreferences.subtitleModes.onlyForcedDescription' => 'Carica solo le tracce contrassegnate come forzate.',
			'accountPreferences.subtitleModes.smart' => 'Mostrati con audio straniero',
			'accountPreferences.subtitleModes.smartDescription' => 'Attiva i sottotitoli solo quando l\'audio è in un\'altra lingua.',
			'accountPreferences.subtitleAccessibility' => 'Sottotitoli SDH',
			'accountPreferences.subtitleAccessibilityOptions.preferNonSdh' => 'Preferisci i sottotitoli non SDH',
			'accountPreferences.subtitleAccessibilityOptions.preferSdh' => 'Preferisci i sottotitoli SDH',
			'accountPreferences.subtitleAccessibilityOptions.onlySdh' => 'Solo sottotitoli SDH',
			'accountPreferences.subtitleAccessibilityOptions.onlyNonSdh' => 'Solo sottotitoli non SDH',
			'accountPreferences.forcedSubtitles' => 'Sottotitoli forzati',
			'accountPreferences.forcedSubtitleOptions.preferNonForced' => 'Preferisci i sottotitoli non forzati',
			'accountPreferences.forcedSubtitleOptions.preferForced' => 'Preferisci i sottotitoli forzati',
			'accountPreferences.forcedSubtitleOptions.onlyForced' => 'Solo sottotitoli forzati',
			'accountPreferences.forcedSubtitleOptions.onlyNonForced' => 'Solo sottotitoli non forzati',
			'accountPreferences.displayMissingEpisodes' => 'Mostra gli episodi mancanti',
			'accountPreferences.displayMissingEpisodesDescription' => 'Elenca gli episodi noti al server ma senza un file associato.',
			'accountPreferences.hidePlayedInLatest' => 'Nascondi gli elementi visti da Aggiunti di recente',
			'accountPreferences.hidePlayedInLatestDescription' => 'Esclude dagli Aggiunti di recente del server gli elementi che hai già visto.',
			'accountPreferences.displayCollectionsView' => 'Mostra la vista Raccolte',
			'accountPreferences.displayCollectionsViewDescription' => 'Mostra la vista Raccolte del server insieme alle tue librerie.',
			'accountPreferences.rewatchingInNextUp' => 'Mantieni le serie riviste in Prossimi episodi',
			'accountPreferences.rewatchingInNextUpDescription' => 'Quando finisci una serie e la ricominci, Prossimi episodi segue la nuova visione invece di rimuovere la serie.',
			'accountPreferences.watchedIndicator' => 'Indicatori di visione',
			'accountPreferences.watchedIndicatorOptions.none' => 'Mai',
			'accountPreferences.watchedIndicatorOptions.moviesAndShows' => 'Film e serie TV',
			'accountPreferences.watchedIndicatorOptions.movies' => 'Solo film',
			'accountPreferences.watchedIndicatorOptions.shows' => 'Solo serie TV',
			'accountPreferences.mediaReviewsVisibility' => 'Valutazioni e recensioni',
			'accountPreferences.mediaReviewsOptions.usersAndCritics' => 'Utenti e critici',
			'accountPreferences.mediaReviewsOptions.usersOnly' => 'Solo utenti',
			'accountPreferences.mediaReviewsOptions.criticsOnly' => 'Solo critici',
			'accountPreferences.mediaReviewsOptions.nobody' => 'Nascoste',
			'discover.title' => 'Esplora',
			'discover.noContentAvailable' => 'Nessun contenuto disponibile',
			'discover.addMediaToLibraries' => 'Aggiungi contenuti multimediali alle tue librerie',
			'discover.continueWatching' => 'Continua a guardare',
			'discover.continueWatchingIn' => ({required Object library}) => 'Continua a guardare in ${library}',
			'discover.nextUp' => 'Prossimi episodi',
			'discover.nextUpIn' => ({required Object library}) => 'Prossimi episodi in ${library}',
			'discover.recentlyAdded' => 'Aggiunti di recente',
			'discover.recentlyAddedIn' => ({required Object library}) => 'Aggiunti di recente in ${library}',
			'discover.latestAlbumsIn' => ({required Object library}) => 'Ultimi album in ${library}',
			'discover.recentlyPlayedIn' => ({required Object library}) => 'Riprodotti di recente in ${library}',
			'discover.mostPlayedIn' => ({required Object library}) => 'Più riprodotti in ${library}',
			'discover.playEpisode' => ({required Object season, required Object episode}) => 'S${season}E${episode}',
			'discover.overview' => 'Panoramica',
			'discover.cast' => 'Attori',
			'discover.extras' => 'Trailer ed extra',
			'discover.studio' => 'Studio',
			'discover.rating' => 'Valutazione',
			'discover.director' => 'Regista',
			'discover.directors' => 'Registi',
			'discover.movie' => 'Film',
			'discover.tvShow' => 'Serie TV',
			'discover.minutesLeft' => ({required Object minutes}) => '${minutes} minuti rimanenti',
			'discover.moreLikeThis' => 'Altri contenuti simili',
			'discover.titleCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: '${n} titolo', other: '${n} titoli', ), 
			'errors.searchFailed' => ({required Object error}) => 'Ricerca non riuscita: ${error}',
			'errors.searchUnavailable' => 'La ricerca non ha potuto raggiungere alcun server multimediale.',
			'errors.connectionTimeout' => ({required Object context}) => 'Tempo scaduto per la connessione durante il caricamento di ${context}',
			'errors.connectionFailed' => 'Impossibile connettersi al server multimediale',
			'errors.unableToLoad' => ({required Object context}) => 'Impossibile caricare ${context}. Riprova.',
			'errors.noClientAvailable' => 'Nessun client disponibile',
			'errors.failedToSwitchProfile' => ({required Object displayName}) => 'Impossibile passare a ${displayName}',
			'errors.failedToDeleteProfile' => ({required Object displayName}) => 'Impossibile eliminare ${displayName}',
			'errors.failedToRate' => 'Impossibile aggiornare la valutazione',
			'errors.reasonTimedOut' => 'il tempo di connessione è scaduto',
			'errors.reasonUnreachable' => 'non è stato possibile raggiungere il server',
			'errors.reasonRefused' => 'il server ha rifiutato la richiesta',
			'errors.reasonNotFound' => 'l\'elemento non è più presente sul server',
			'errors.reasonServerError' => 'il server ha segnalato un errore',
			'errors.reasonCancelled' => 'la richiesta è stata annullata',
			'errors.reasonUnexpected' => 'si è verificato un errore imprevisto',
			'libraries.title' => 'Librerie',
			'libraries.fallbackTitle' => 'Libreria',
			'libraries.refreshMetadata' => 'Aggiorna metadati',
			'libraries.noLibrariesFound' => 'Nessuna libreria trovata',
			'libraries.allLibrariesHidden' => 'Tutte le librerie sono nascoste',
			'libraries.hiddenLibrariesCount' => ({required Object count}) => 'Librerie nascoste (${count})',
			'libraries.thisLibraryIsEmpty' => 'Questa libreria è vuota',
			'libraries.noItemsMatchFilters' => 'Nessun elemento corrisponde ai filtri attivi',
			'libraries.resetFilters' => 'Reimposta filtri',
			'libraries.all' => 'Tutto',
			'libraries.clearAll' => 'Azzera tutto',
			'libraries.refreshMetadataConfirm' => ({required Object title}) => 'Vuoi aggiornare i metadati di "${title}"?',
			'libraries.manageLibraries' => 'Gestisci librerie',
			'libraries.sort' => 'Ordina',
			'libraries.sortBy' => 'Ordina per',
			'libraries.filters' => 'Filtri',
			'libraries.confirmActionMessage' => 'Sei sicuro di voler eseguire questa azione?',
			'libraries.libraryOptions' => 'Opzioni libreria',
			'libraries.content' => 'contenuto della libreria',
			'libraries.selectLibrary' => 'Seleziona libreria',
			'libraries.filtersWithCount' => ({required Object count}) => 'Filtri (${count})',
			'libraries.noRecommendations' => 'Nessun consiglio disponibile',
			'libraries.noCollections' => 'Nessuna raccolta in questa libreria',
			'libraries.noFoldersFound' => 'Nessuna cartella trovata',
			'libraries.folders' => 'cartelle',
			'libraries.tabs.recommended' => 'Consigliati',
			'libraries.tabs.browse' => 'Esplora',
			'libraries.tabs.collections' => 'Raccolte',
			'libraries.tabs.playlists' => 'Playlist',
			'libraries.groupings.title' => 'Raggruppa per',
			'libraries.groupings.all' => 'Tutti',
			'libraries.groupings.movies' => 'Film',
			'libraries.groupings.shows' => 'Serie TV',
			'libraries.groupings.seasons' => 'Stagioni',
			'libraries.groupings.episodes' => 'Episodi',
			'libraries.groupings.artists' => 'Artisti',
			'libraries.groupings.albums' => 'Album',
			'libraries.groupings.tracks' => 'Brani',
			'libraries.groupings.folders' => 'Cartelle',
			'libraries.filterCategories.genre' => 'Genere',
			_ => null,
		} ?? switch (path) {
			'libraries.filterCategories.year' => 'Anno',
			'libraries.filterCategories.contentRating' => 'Classificazione per età',
			'libraries.filterCategories.tag' => 'Tag',
			'libraries.filterCategories.unwatched' => 'Non visti',
			'libraries.filterCategories.unplayed' => 'Non riprodotti',
			'libraries.filterCategories.favorites' => 'Preferiti',
			'libraries.sortLabels.title' => 'Titolo',
			'libraries.sortLabels.dateAdded' => 'Data di aggiunta',
			'libraries.sortLabels.releaseDate' => 'Data di uscita',
			'libraries.sortLabels.rating' => 'Valutazione',
			'libraries.sortLabels.communityRating' => 'Valutazione della comunità',
			'libraries.sortLabels.criticRating' => 'Valutazione critica',
			'libraries.sortLabels.datePlayed' => 'Data di riproduzione',
			'libraries.sortLabels.playCount' => 'Riproduzioni',
			'libraries.sortLabels.productionYear' => 'Anno di produzione',
			'libraries.sortLabels.runtime' => 'Durata',
			'libraries.sortLabels.officialRating' => 'Classificazione ufficiale',
			'libraries.sortLabels.premiereDate' => 'Data di première',
			'libraries.sortLabels.startDate' => 'Data di inizio',
			'libraries.sortLabels.airTime' => 'Orario di messa in onda',
			'libraries.sortLabels.studio' => 'Studio',
			'libraries.sortLabels.random' => 'Casuale',
			'libraries.sortLabels.lastEpisodeDateAdded' => 'Data di aggiunta dell\'ultimo episodio',
			'libraries.sortLabels.dateDownloaded' => 'Data di download',
			'libraries.sortLabels.size' => 'Dimensione',
			'libraries.sortLabels.library' => 'Libreria',
			'about.title' => 'Informazioni',
			'about.openSourceLicenses' => 'Licenze open source',
			'about.versionLabel' => ({required Object version}) => 'Versione ${version}',
			'about.appDescription' => 'Un elegante client PlezyFin per Flutter',
			'about.viewLicensesDescription' => 'Visualizza le licenze delle librerie di terze parti',
			'hubDetail.title' => 'Titolo',
			'hubDetail.releaseYear' => 'Anno di uscita',
			'hubDetail.dateAdded' => 'Data di aggiunta',
			'hubDetail.rating' => 'Valutazione',
			'hubDetail.noItemsFound' => 'Nessun elemento trovato',
			'logs.clearLogs' => 'Cancella log',
			'logs.copyLogs' => 'Copia log',
			'logs.uploadLogs' => 'Carica log',
			'startup.failedTitle' => 'Plezy non ha potuto avviarsi',
			'startup.failedBody' => 'Si è verificato un errore durante l\'avvio. I dettagli seguenti indicano cosa non ha funzionato.',
			'startup.failedBodyRepairable' => 'Il file delle impostazioni salvate di Plezy è danneggiato e deve essere ricostruito prima che Plezy possa avviarsi. Riprovare non servirà: scegli Ripara storage.',
			'startup.phaseLabel' => 'Passaggio',
			'startup.showDetails' => 'Mostra dettagli',
			'startup.hideDetails' => 'Nascondi dettagli',
			'startup.copyDetails' => 'Copia dettagli',
			'startup.detailsCopied' => 'Dettagli copiati negli appunti',
			'startup.uploadDetails' => 'Carica dettagli',
			'startup.repairStorage' => 'Ripara storage',
			'startup.repairTitle' => 'Riparare i dati archiviati?',
			'startup.repairBodyCommon' => 'Il file delle impostazioni di Plezy è danneggiato e non può essere letto. La riparazione ripristina ogni impostazione al suo valore predefinito.',
			'startup.repairBodyOneCredential' => 'Un accesso salvato è danneggiato e non può essere letto. La riparazione rimuove solo quello; le altre impostazioni restano intatte.',
			'startup.repairBodySignInsKept' => 'I tuoi server e profili dovrebbero rimanere con accesso effettuato.',
			'startup.repairBodySignInsLost' => 'La chiave che protegge i tuoi accessi salvati non può essere recuperata da questo file, quindi dovrai effettuare di nuovo l\'accesso a ogni server e profilo. Nulla sul tuo server multimediale è interessato.',
			'startup.repairBodySessionsUncertain' => 'Seerr è salvato separatamente e potrebbe non essere conservato. Plezy ti dirà esattamente cosa ha mantenuto.',
			'startup.repairConfirm' => 'Ripara',
			'startup.repairSucceeded' => 'Storage riparato',
			'startup.repairNeedsRestart' => 'Storage riparato — riavvio richiesto',
			'startup.restartRequiredBody' => 'I tuoi dati sono stati riparati, ma Plezy deve ripartire da zero prima di poterli usare. Chiudi Plezy e riaprilo.',
			'startup.quitPlezy' => 'Esci da Plezy',
			'startup.repairFailed' => 'Riparazione non riuscita',
			'startup.repairKeptSignIns' => 'I tuoi server e profili hanno ancora l\'accesso effettuato.',
			'startup.repairLostSignIns' => 'La chiave che protegge i tuoi accessi salvati non ha potuto essere recuperata. Dovrai effettuare di nuovo l\'accesso a ogni server e profilo.',
			'startup.repairLostSessions' => 'La connessione a Seerr è andata persa e deve essere ricollegata.',
			'startup.backupTitle' => 'È stata conservata una copia del file danneggiato',
			'startup.backupWarning' => 'Contiene le tue credenziali di accesso. Non caricarla né condividerla.',
			'startup.deleteBackup' => 'Elimina copia',
			'startup.backupDeleted' => 'Copia eliminata.',
			'startup.previousFailureTitle' => 'Plezy non è riuscito ad avviarsi l\'ultima volta',
			'licenses.relatedPackages' => 'Pacchetti correlati',
			'licenses.license' => 'Licenza',
			'licenses.licenseNumber' => ({required Object number}) => 'Licenza ${number}',
			'licenses.licensesCount' => ({required Object count}) => '${count} licenze',
			'navigation.libraries' => 'Librerie',
			'navigation.downloads' => 'Download',
			'navigation.liveTv' => 'Diretta',
			'navigation.explore' => 'Esplora',
			'explore.title' => 'Esplora',
			'explore.selectSource' => 'Seleziona fonte',
			'explore.rows.watchlist' => 'Lista da guardare',
			'explore.rows.recommendedMovies' => 'Film consigliati',
			'explore.rows.recommendedShows' => 'Serie TV consigliate',
			'explore.rows.trendingMovies' => 'Film di tendenza',
			'explore.rows.trendingShows' => 'Serie TV di tendenza',
			'explore.rows.popularMovies' => 'Film popolari',
			'explore.rows.popularShows' => 'Serie TV popolari',
			'explore.rows.trendingAnime' => 'Anime di tendenza',
			'explore.rows.suggestedAnime' => 'Anime suggeriti',
			'explore.rows.airingAnime' => 'Migliori anime in onda',
			'explore.rows.popularAnime' => 'Anime più popolari',
			'explore.rows.trending' => 'Di tendenza',
			'explore.rows.upcomingMovies' => 'Film in arrivo',
			'explore.rows.upcomingShows' => 'Serie TV in arrivo',
			'explore.status.airing' => 'In onda',
			'explore.status.ended' => 'Conclusa',
			'explore.status.canceled' => 'Cancellata',
			'explore.status.upcoming' => 'In arrivo',
			'explore.episodeCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: '${n} episodio', other: '${n} episodi', ), 
			'explore.cast' => 'Attori',
			'explore.characters' => 'Personaggi',
			'explore.addToWatchlist' => 'Aggiungi alla lista da guardare',
			'explore.removeFromWatchlist' => 'Rimuovi dalla lista da guardare',
			'explore.addedToWatchlist' => 'Aggiunto alla lista titoli',
			'explore.removedFromWatchlist' => 'Rimosso dalla lista titoli',
			'explore.watchlistUpdateFailed' => 'Impossibile aggiornare la lista da guardare',
			'explore.watchlistNoMatch' => 'Impossibile associare questo elemento a una lista titoli',
			'explore.notInLibrary' => 'Non è nella tua libreria',
			'explore.inTheseLibraries' => 'In queste librerie',
			'explore.checkingLibrary' => 'Ricerca nella tua libreria...',
			'explore.libraryCheckFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'Impossibile controllare ${n} server', other: 'Impossibile controllare ${n} server', ), 
			'explore.emptyTitle' => 'Ancora niente qui',
			'explore.emptyMessage' => ({required Object source}) => 'Le sezioni di ${source} appariranno qui quando saranno disponibili dei contenuti.',
			'explore.searchHint' => ({required Object source}) => 'Cerca su ${source}',
			'explore.searchEmpty' => ({required Object query}) => 'Nessun risultato per "${query}"',
			'explore.searchPrompt' => ({required Object source}) => 'Cerca film e serie TV su ${source}.',
			'explore.searchFailed' => 'Ricerca fallita. Controlla la connessione e riprova.',
			'explore.badge.rankPopular' => ({required Object n}) => '#${n} popolari',
			'explore.badge.rankAiring' => ({required Object n}) => '#${n} in onda',
			'explore.badge.rankRated' => ({required Object n}) => '#${n} valutati',
			'explore.badge.rankTrending' => ({required Object n}) => '#${n} di tendenza',
			'explore.badge.rankSeasonal' => ({required Object n, required Object season}) => '#${n} in ${season}',
			'explore.badge.watchingNow' => ({required Object n}) => '${n} in visione',
			'explore.badge.available' => 'Disponibile',
			'explore.badge.partiallyAvailable' => 'Parzialmente disponibile',
			'explore.badge.availableIn4k' => 'Disponibile in 4K',
			'explore.badge.requested' => 'Richiesto',
			'explore.badge.pendingApproval' => 'In attesa di approvazione',
			'explore.badge.processing' => 'In elaborazione',
			'explore.badge.declined' => 'Rifiutato',
			'explore.badge.requestFailed' => 'Richiesta non riuscita',
			'explore.badge.requested4k' => 'Richiesto in 4K',
			'explore.badge.seasonsAvailable' => ({required Object available, required Object total}) => '${available}/${total} stagioni',
			'explore.badge.nextEpisodeIn' => ({required Object episode, required Object duration}) => 'Ep ${episode} tra ${duration}',
			'explore.badge.nextAiringIn' => ({required Object duration}) => 'Prossimo tra ${duration}',
			'explore.badge.episodesShort' => ({required Object n}) => '${n} ep',
			'explore.badge.minutesPerEpisode' => ({required Object n}) => '${n} min/ep',
			'explore.badge.adult' => '18+',
			'explore.stats.listed' => ({required Object n}) => '${n} in elenco',
			'explore.stats.viewersDay' => ({required Object n}) => '${n} guardati oggi',
			'explore.stats.viewersWeek' => ({required Object n}) => '${n} guardati questa settimana',
			'explore.stats.viewersMonth' => ({required Object n}) => '${n} guardati questo mese',
			'explore.stats.viewersYear' => ({required Object n}) => '${n} guardati quest\'anno',
			'explore.stats.viewersAllTime' => ({required Object n}) => '${n} spettatori',
			'explore.stats.planning' => ({required Object n}) => '${n} hanno in programma di guardarlo',
			'explore.stats.favorited' => ({required Object n}) => '${n} preferiti',
			'explore.stats.dropRate' => ({required Object percent}) => '${percent} lo ha abbandonato',
			'explore.stats.comments' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: '${n} commento', other: '${n} commenti', ), 
			'explore.stats.votes' => ({required Object n}) => '${n} voti',
			'explore.stats.watching' => ({required Object n}) => '${n} lo stanno guardando',
			'explore.stats.completed' => ({required Object n}) => '${n} completati',
			'explore.stats.onHold' => ({required Object n}) => '${n} in pausa',
			'explore.stats.dropped' => ({required Object n}) => '${n} abbandonati',
			'explore.season.winter' => 'Inverno',
			'explore.season.spring' => 'Primavera',
			'explore.season.summer' => 'Estate',
			'explore.season.fall' => 'Autunno',
			'explore.season.withYear' => ({required Object season, required Object year}) => '${season} ${year}',
			'explore.format.tv' => 'TV',
			'explore.format.tvShort' => 'TV Short',
			'explore.format.movie' => 'Film',
			'explore.format.special' => 'Speciale',
			'explore.format.ova' => 'OVA',
			'explore.format.ona' => 'ONA',
			'explore.format.music' => 'Musica',
			'explore.format.other' => 'Altro',
			'explore.sourceMaterial.original' => 'Originale',
			'explore.sourceMaterial.manga' => 'Manga',
			'explore.sourceMaterial.lightNovel' => 'Light novel',
			'explore.sourceMaterial.novel' => 'Romanzo',
			'explore.sourceMaterial.visualNovel' => 'Visual novel',
			'explore.sourceMaterial.game' => 'Videogioco',
			'explore.sourceMaterial.webComic' => 'Web comic',
			'explore.sourceMaterial.musicRelease' => 'Musica',
			'explore.sourceMaterial.otherMedia' => 'Altro',
			'explore.creditRole.director' => 'Regista',
			'explore.creditRole.writer' => 'Sceneggiatore',
			'explore.creditRole.producer' => 'Produttore',
			'explore.creditRole.creator' => 'Creatore',
			'explore.creditRole.composer' => 'Compositore',
			'explore.relation.prequel' => 'Prequel',
			'explore.relation.sequel' => 'Sequel',
			'explore.relation.sideStory' => 'Storia secondaria',
			'explore.relation.spinOff' => 'Spin-off',
			'explore.relation.alternativeVersion' => 'Versione alternativa',
			'explore.relation.summary' => 'Riepilogo',
			'explore.relation.parentStory' => 'Storia originale',
			'explore.relation.adaptation' => 'Adattamento',
			'explore.relation.other' => 'Correlati',
			'explore.broadcast' => ({required Object day, required Object time}) => 'Va in onda ${day} alle ${time}',
			'explore.broadcastWithZone' => ({required Object day, required Object time, required Object timezone}) => 'Va in onda ${day} alle ${time} ${timezone}',
			'explore.detail.originalTitle' => 'Titolo originale',
			'explore.detail.alsoKnownAs' => 'Conosciuto anche come',
			'explore.detail.studios' => 'Studi',
			'explore.detail.country' => 'Paese',
			'explore.detail.language' => 'Lingua',
			'explore.detail.released' => 'Uscito',
			'explore.detail.physicalRelease' => 'Su disco',
			'explore.detail.ended' => 'Concluso',
			'explore.detail.addedOn' => ({required Object date}) => 'Aggiunto ${date}',
			'explore.detail.yourRating' => 'La tua valutazione',
			'explore.detail.budget' => 'Budget',
			'explore.detail.revenue' => 'Incassi',
			'explore.detail.contentAdvisory' => 'Guida all\'età',
			'explore.detail.tags' => 'Tag',
			'explore.detail.revealSpoilerTags' => 'Mostra tag spoiler',
			'explore.detail.links' => 'Link',
			'explore.detail.watchOn' => 'Guarda su',
			'explore.detail.watchTrailer' => 'Guarda trailer',
			'explore.detail.openOn' => ({required Object site}) => 'Apri su ${site}',
			'explore.detail.crew' => 'Cast tecnico',
			'explore.detail.ratings' => 'Valutazioni',
			'explore.detail.schedule' => 'Programmazione',
			'explore.detail.recommendedByUsers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'Consigliato da ${n} utente', other: 'Consigliato da ${n} utenti', ), 
			'explore.detail.recommendedBy' => ({required Object who}) => 'Consigliato da ${who}',
			'explore.detail.favoritedBy' => ({required Object who}) => 'Preferito da ${who}',
			'explore.detail.unairedEpisodes' => ({required Object n}) => '${n} non ancora in onda',
			'explore.detail.recommendedByPercent' => ({required Object percent}) => 'Consigliato dal ${percent} degli spettatori',
			'explore.detail.relatedTitles' => 'Titoli correlati',
			'explore.detail.background' => 'Contesto',
			'explore.totalResults' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: '${n} risultato', other: '${n} risultati', ), 
			'liveTv.title' => 'TV in diretta',
			'liveTv.guide' => 'Guida',
			'liveTv.noChannels' => 'Nessun canale disponibile',
			'liveTv.noDvr' => 'Nessun DVR configurato su alcun server',
			'liveTv.serverUnavailable' => 'Il server TV in diretta non è disponibile.',
			'liveTv.serverNotConnected' => 'Il server TV in diretta non è connesso.',
			'liveTv.noPrograms' => 'Nessun dato di programma disponibile',
			'liveTv.liveStreamFailed' => 'Streaming in diretta non riuscito',
			'liveTv.unknownProgram' => 'Programma sconosciuto',
			'liveTv.channelNumber' => ({required Object number}) => 'Canale ${number}',
			'liveTv.unknownChannel' => 'Canale sconosciuto',
			'liveTv.live' => 'IN DIRETTA',
			'liveTv.reloadGuide' => 'Ricarica la guida',
			'liveTv.searchGuide' => 'Cerca nella guida',
			'liveTv.searchHint' => 'Cerca canali e programmi',
			'liveTv.searchNoResults' => ({required Object query}) => 'Nessuna corrispondenza per "${query}"',
			'liveTv.channelsSection' => 'Canali',
			'liveTv.programsSection' => 'Programmi',
			'liveTv.now' => 'Ora',
			'liveTv.today' => 'Oggi',
			'liveTv.tomorrow' => 'Domani',
			'liveTv.midnight' => 'Mezzanotte',
			'liveTv.overnight' => 'Durante la notte',
			'liveTv.morning' => 'Mattina',
			'liveTv.daytime' => 'Giornata',
			'liveTv.evening' => 'Sera',
			'liveTv.lateNight' => 'Tarda notte',
			'liveTv.watchChannel' => 'Guarda il canale',
			'liveTv.favorites' => 'Preferiti',
			'liveTv.watchlist' => 'Lista da guardare',
			'liveTv.reorderFavorites' => 'Riordina i preferiti',
			'liveTv.noFavoriteChannels' => 'Nessun canale preferito',
			'liveTv.noFavoriteChannelsHint' => 'Mostra tutti i canali, quindi tieni premuto un canale per aggiungerlo ai preferiti.',
			'liveTv.showAllChannels' => 'Mostra tutti i canali',
			'liveTv.favoritesLoadFailed' => 'Impossibile caricare i preferiti. Controlla la connessione e riprova.',
			'liveTv.favoritesUpdateFailed' => 'Impossibile aggiornare i preferiti. Controlla la connessione e riprova.',
			'liveTv.joinSession' => 'Partecipa alla sessione in corso',
			'liveTv.watchFromStart' => ({required Object minutes}) => 'Guarda dall\'inizio (${minutes} min fa)',
			'liveTv.watchLive' => 'Guarda in diretta',
			'liveTv.goToLive' => 'Vai alla diretta',
			'liveTv.record' => 'Registra',
			'liveTv.recordEpisode' => 'Registra episodio',
			'liveTv.recordSeries' => 'Registra serie',
			'liveTv.recordOptions' => 'Opzioni di registrazione',
			'liveTv.saveTo' => 'Salva in',
			'liveTv.recordings' => 'Registrazioni',
			'liveTv.scheduledRecordings' => 'Programmate',
			'liveTv.recordingRules' => 'Regole di registrazione',
			'liveTv.noScheduledRecordings' => 'Nessuna registrazione in programma',
			'liveTv.manageRecording' => 'Gestisci registrazione',
			'liveTv.cancelRecording' => 'Annulla registrazione',
			'liveTv.cancelRecordingTitle' => 'Annullare questa registrazione?',
			'liveTv.cancelRecordingMessage' => ({required Object title}) => '${title} non sarà più registrato.',
			'liveTv.deleteRule' => 'Elimina regola',
			'liveTv.deleteRuleTitle' => 'Eliminare la regola di registrazione?',
			'liveTv.deleteRuleMessage' => ({required Object title}) => 'I prossimi episodi di ${title} non saranno registrati.',
			'liveTv.recordingScheduled' => 'Registrazione programmata',
			'liveTv.alreadyScheduled' => 'La registrazione di questo programma è già pianificata',
			'liveTv.dvrAdminRequired' => 'Le impostazioni DVR richiedono un account amministratore',
			'liveTv.recordingFailed' => 'Impossibile programmare la registrazione',
			'liveTv.recordingTargetMissing' => 'Impossibile determinare la libreria di registrazione',
			'liveTv.recordNotAvailable' => 'Registrazione non disponibile per questo programma',
			'liveTv.recordingCancelled' => 'Registrazione annullata',
			'liveTv.recordingRuleDeleted' => 'Regola di registrazione eliminata',
			'liveTv.processRecordingRules' => 'Rielabora le regole',
			'liveTv.recordingInProgress' => 'Registrazione in corso',
			'liveTv.recordingsCount' => ({required Object count}) => '${count} programmate',
			'liveTv.editRule' => 'Modifica regola',
			'liveTv.editRuleAction' => 'Modifica',
			'liveTv.recordingRuleUpdated' => 'Regola di registrazione aggiornata',
			'liveTv.guideReloadRequested' => 'Aggiornamento della guida richiesto',
			'liveTv.guideReloadFailed' => 'Impossibile aggiornare la guida',
			'liveTv.rulesProcessRequested' => 'Rielaborazione delle regole richiesta',
			'liveTv.rulesProcessFailed' => 'Impossibile rielaborare le regole di registrazione',
			'liveTv.recordSettings.startEarly' => 'Inizia in anticipo (secondi)',
			'liveTv.recordSettings.endLate' => 'Termina in ritardo (secondi)',
			'liveTv.recordSettings.newOnly' => 'Solo nuovi episodi',
			'liveTv.recordSettings.anyChannel' => 'Registra su qualsiasi canale',
			'liveTv.recordSettings.anyTime' => 'Registra a qualsiasi ora',
			'liveTv.recordSettings.skipInLibrary' => 'Salta gli episodi già presenti nella libreria',
			'liveTv.recordSettings.keepUpTo' => 'Episodi da conservare',
			'liveTv.recordSettings.keepUpToHint' => '0 conserva tutti gli episodi',
			'liveTv.invalidPlaybackData' => ({required Object product}) => '${product} ha restituito dati di riproduzione della TV in diretta non validi',
			'liveTv.failedToStartChannel' => 'Impossibile avviare il canale in diretta',
			'liveTv.failedToBuildStreamUrl' => 'Impossibile creare l\'URL dello stream',
			'liveTv.playbackStartFailed' => ({required Object reason}) => 'Impossibile avviare il canale: ${reason}',
			'liveTv.channelSwitchFailed' => ({required Object reason}) => 'Impossibile cambiare canale: ${reason}',
			'collections.title' => 'Raccolte',
			'collections.collection' => 'Raccolta',
			'collections.empty' => 'La raccolta è vuota',
			'collections.deleteCollection' => 'Elimina raccolta',
			'collections.deleteConfirm' => ({required Object title}) => 'Eliminare "${title}"? Non si può annullare.',
			'collections.deleted' => 'Raccolta eliminata',
			'collections.deleteFailed' => 'Impossibile eliminare la raccolta',
			'collections.deleteFailedWithError' => ({required Object error}) => 'Impossibile eliminare la raccolta: ${error}',
			'playlists.title' => 'Playlist',
			'playlists.playlist' => 'Playlist',
			'playlists.noPlaylists' => 'Nessuna playlist trovata',
			'playlists.delete' => 'Elimina playlist',
			'playlists.removeItem' => 'Rimuovi dalla playlist',
			'playlists.itemCount' => ({required Object count}) => '${count} elementi',
			'playlists.oneItem' => '1 elemento',
			'playlists.emptyPlaylist' => 'Questa playlist è vuota',
			'playlists.deleteConfirm' => 'Eliminare playlist?',
			'playlists.deleteMessage' => ({required Object name}) => 'Sei sicuro di voler eliminare "${name}"?',
			'playlists.deleted' => 'Playlist eliminata',
			'playlists.itemRemoved' => 'Rimosso dalla playlist',
			'playlists.errorDeleting' => 'Impossibile eliminare la playlist',
			'playlists.errorReordering' => 'Impossibile riordinare l\'elemento della playlist',
			'playlists.errorRemoving' => 'Impossibile rimuovere l\'elemento dalla playlist',
			'watchTogether.title' => 'Guarda insieme',
			'watchTogether.description' => 'Guarda contenuti in sincronia con amici e familiari',
			'watchTogether.createSession' => 'Crea sessione',
			'watchTogether.creating' => 'Creazione...',
			'watchTogether.joinSession' => 'Partecipa a una sessione',
			'watchTogether.joining' => 'Connessione...',
			'watchTogether.controlMode' => 'Modalità di controllo',
			'watchTogether.controlModeQuestion' => 'Chi può controllare la riproduzione?',
			'watchTogether.hostOnly' => 'Solo l\'host',
			'watchTogether.anyone' => 'Tutti',
			'watchTogether.hostingSession' => 'Stai ospitando la sessione',
			'watchTogether.inSession' => 'Sessione in corso',
			'watchTogether.sessionCode' => 'Codice della sessione',
			'watchTogether.openSessionControls' => 'Apri i controlli della sessione di Guarda insieme',
			'watchTogether.copySessionCode' => 'Copia il codice della sessione',
			'watchTogether.hostControlsPlayback' => 'L\'host controlla la riproduzione',
			'watchTogether.anyoneCanControl' => 'Tutti possono controllare la riproduzione',
			'watchTogether.hostControls' => 'L\'host controlla',
			'watchTogether.anyoneControls' => 'Tutti possono controllare',
			'watchTogether.participants' => 'Partecipanti',
			'watchTogether.host' => 'Host',
			'watchTogether.hostBadge' => 'HOST',
			'watchTogether.youAreHost' => 'Sei l\'host',
			'watchTogether.makeHost' => 'Rendi host',
			'watchTogether.makeHostQuestion' => 'Trasferire il ruolo di host?',
			'watchTogether.makeHostConfirm' => ({required Object name}) => '${name} controllerà la riproduzione e guiderà la sessione per tutti.',
			'watchTogether.transfer' => 'Trasferisci',
			'watchTogether.hostChangedTo' => ({required Object name}) => '${name} è ora l\'host',
			'watchTogether.youAreNowHost' => 'Ora sei l\'host',
			'watchTogether.hostTransferFailed' => ({required Object name}) => 'Impossibile rendere ${name} l\'host',
			'watchTogether.watchingWithOthers' => 'In visione con altri partecipanti',
			'watchTogether.endSession' => 'Termina la sessione',
			'watchTogether.leaveSession' => 'Abbandona la sessione',
			'watchTogether.endSessionQuestion' => 'Terminare la sessione?',
			'watchTogether.leaveSessionQuestion' => 'Abbandonare la sessione?',
			'watchTogether.endSessionConfirm' => 'Questo terminerà la sessione per tutti i partecipanti.',
			'watchTogether.leaveSessionConfirm' => 'Sarai rimosso dalla sessione.',
			'watchTogether.endSessionConfirmOverlay' => 'Questo terminerà la sessione di visione per tutti i partecipanti.',
			'watchTogether.leaveSessionConfirmOverlay' => 'Sarai disconnesso dalla sessione di visione.',
			'watchTogether.end' => 'Termina',
			'watchTogether.leave' => 'Abbandona',
			'watchTogether.syncing' => 'Sincronizzazione...',
			'watchTogether.joinWatchSession' => 'Partecipa alla sessione di visione',
			'watchTogether.enterCodeHint' => 'Inserisci codice di 5 caratteri',
			'watchTogether.pasteFromClipboard' => 'Incolla dagli appunti',
			'watchTogether.pleaseEnterCode' => 'Inserisci un codice della sessione',
			'watchTogether.codeMustBe5Chars' => 'Il codice della sessione deve contenere 5 caratteri',
			'watchTogether.joinInstructions' => 'Inserisci il codice della sessione dell\'host per partecipare.',
			'watchTogether.failedToCreate' => 'Impossibile creare la sessione',
			'watchTogether.failedToJoin' => 'Impossibile unirsi alla sessione',
			'watchTogether.sessionCodeCopied' => 'Codice della sessione copiato negli appunti',
			'watchTogether.relayUnreachable' => 'Il server relay non è raggiungibile. Eventuali blocchi dell\'ISP potrebbero impedire l\'uso di Guarda insieme.',
			'watchTogether.reconnectingToHost' => 'Riconnessione all\'host...',
			'watchTogether.currentPlayback' => 'Riproduzione corrente',
			'watchTogether.joinCurrentPlayback' => 'Unisciti alla riproduzione corrente',
			'watchTogether.joinCurrentPlaybackDescription' => 'Torna a ciò che l\'host sta guardando in questo momento',
			'watchTogether.failedToOpenCurrentPlayback' => 'Impossibile aprire la riproduzione corrente',
			'watchTogether.participantJoined' => ({required Object name}) => '${name} si è unito',
			'watchTogether.participantLeft' => ({required Object name}) => '${name} se ne è andato',
			'watchTogether.participantPaused' => ({required Object name}) => '${name} ha messo in pausa',
			'watchTogether.participantResumed' => ({required Object name}) => '${name} ha ripreso',
			'watchTogether.participantSeeked' => ({required Object name}) => '${name} ha cambiato la posizione di riproduzione',
			'watchTogether.participantChangedSpeed' => ({required Object name, required Object speed}) => '${name} ha impostato la velocità a ${speed}',
			'watchTogether.participantBuffering' => ({required Object name}) => '${name} è in buffering',
			'watchTogether.participantNeedsUpdate' => ({required Object name}) => '${name} usa una versione precedente dell\'app — sincronizzazione non disponibile',
			'watchTogether.resumingWithout' => ({required Object name}) => 'Ripresa senza ${name}',
			'watchTogether.waitingForParticipants' => 'In attesa che gli altri carichino...',
			'watchTogether.waitingForName' => ({required Object name}) => 'In attesa di ${name}...',
			'watchTogether.recentRooms' => 'Stanze usate di recente',
			'watchTogether.renameRoom' => 'Rinomina stanza',
			'watchTogether.removeRoom' => 'Rimuovi',
			'watchTogether.guestSwitchUnavailable' => 'Impossibile cambiare — server non disponibile per la sincronizzazione',
			'watchTogether.guestSwitchFailed' => 'Impossibile cambiare — contenuto non trovato su questo server',
			'watchTogether.defaultDisplayName' => 'Utente',
			'watchTogether.errors.timedOut' => 'Il server relay non ha risposto in tempo',
			'watchTogether.errors.connectionLost' => 'La connessione si è chiusa prima che la sessione fosse pronta',
			'watchTogether.errors.invalidRelayResponse' => 'Il server relay ha inviato una risposta imprevista',
			'watchTogether.errors.sessionEnded' => 'L’host ha terminato la sessione',
			'watchTogether.errors.sessionUnavailable' => 'Impossibile riprendere questa sessione. Partecipa a una stanza o creane una per continuare.',
			'downloads.title' => 'Download',
			'downloads.manage' => 'Gestisci',
			'downloads.tvShows' => 'Serie TV',
			'downloads.movies' => 'Film',
			'downloads.tracksQueued' => ({required Object count}) => '${count} brani in coda per il download',
			'downloads.noDownloads' => 'Ancora nessun download',
			'downloads.noDownloadsDescription' => 'I contenuti scaricati appariranno qui per la visualizzazione offline',
			'downloads.downloadNow' => 'Scarica',
			'downloads.deleteDownload' => 'Elimina il download',
			'downloads.retryDownload' => 'Riprova il download',
			'downloads.downloadQueued' => 'Download in coda',
			'downloads.downloadResumed' => 'Download ripreso',
			'downloads.serverErrorBitrate' => 'Errore server: il file può superare il limite di bitrate remoto',
			'downloads.storageFull' => 'I download sono stati interrotti per preservare lo spazio disponibile. Libera spazio o scegli un’altra posizione di download, quindi riprova.',
			'downloads.storageUnavailable' => 'I download sono stati interrotti perché non è stato possibile verificare lo spazio di archiviazione disponibile. Controlla la posizione di download e riprova.',
			'downloads.episodesQueued' => ({required Object count}) => '${count} episodi in coda per il download',
			'downloads.downloadDeleted' => 'Download eliminato',
			'downloads.deleteConfirm' => ({required Object title}) => 'Eliminare "${title}" da questo dispositivo?',
			'downloads.cancelledDownloadTitle' => 'Download annullato',
			'downloads.cancelledDownloadMessage' => 'Questo download è stato annullato. Cosa vuoi fare?',
			'downloads.allEpisodesAlreadyDownloaded' => 'Tutti gli episodi sono già stati scaricati',
			'downloads.resumeDownload' => 'Riprendi il download',
			'downloads.cancelledDownload' => 'Download annullato',
			'downloads.syncingFile' => ({required Object file, required Object status}) => '${file} (sincronizzazione ${status})',
			'downloads.downloadedFileClickToComplete' => ({required Object file}) => '${file} scaricato — fai clic per completare',
			'downloads.partialDownloadClickToComplete' => 'Scaricato parzialmente — fai clic per completare',
			'downloads.deleting' => 'Eliminazione...',
			'downloads.deletingWithProgress' => ({required Object title, required Object current, required Object total}) => 'Eliminazione di ${title}... (${current} di ${total})',
			'downloads.queuedTooltip' => 'In coda',
			'downloads.queuedFilesTooltip' => ({required Object files}) => 'In coda: ${files}',
			'downloads.downloadingTooltip' => 'Download in corso...',
			'downloads.downloadingFilesTooltip' => ({required Object files}) => 'Download di ${files}',
			'downloads.noDownloadsTree' => 'Nessun download',
			'downloads.pauseAll' => 'Metti tutto in pausa',
			'downloads.resumeAll' => 'Riprendi tutto',
			'downloads.deleteAll' => 'Elimina tutto',
			'downloads.selectVersion' => 'Seleziona la versione',
			'downloads.allEpisodes' => 'Tutti gli episodi',
			'downloads.unwatchedOnly' => 'Solo non visti',
			'downloads.nextNUnwatched' => ({required Object count}) => 'Prossimi ${count} episodi non visti',
			'downloads.customAmount' => 'Quantità personalizzata...',
			'downloads.includeSpecials' => 'Includi gli speciali',
			'downloads.howManyEpisodes' => 'Quanti episodi?',
			'downloads.invalidEpisodeCount' => 'Inserisci un numero di episodi valido.',
			'downloads.keepSynced' => 'Mantieni sincronizzato',
			'downloads.downloadOnce' => 'Scarica una volta',
			'downloads.keepNUnwatched' => ({required Object count}) => 'Mantieni ${count} episodi non visti',
			'downloads.editSyncRule' => 'Modifica regola di sincronizzazione',
			'downloads.removeSyncRule' => 'Rimuovi regola di sincronizzazione',
			'downloads.removeSyncRuleConfirm' => ({required Object title}) => 'Interrompere la sincronizzazione di "${title}"? Gli episodi scaricati verranno mantenuti.',
			'downloads.removeListSyncRuleConfirm' => ({required Object title}) => 'Interrompere la sincronizzazione di "${title}"?',
			'downloads.deleteSyncRuleDownloads' => 'Elimina anche i download associati',
			'downloads.deleteSyncRuleDownloadsDescription' => 'I download usati da un\'altra regola di sincronizzazione o da un altro profilo verranno conservati.',
			'downloads.syncRuleCreated' => ({required Object count}) => 'Regola di sincronizzazione creata — ${count} episodi non visti mantenuti',
			'downloads.syncRuleUpdated' => 'Regola di sincronizzazione aggiornata',
			'downloads.syncRuleRemoved' => 'Regola di sincronizzazione rimossa',
			'downloads.syncRuleAndDownloadsRemoved' => 'Regola di sincronizzazione e download associati rimossi',
			'downloads.syncRuleCleanupBusy' => 'Le regole di sincronizzazione sono in fase di aggiornamento. Riprova tra un momento.',
			'downloads.syncRuleCleanupUnavailable' => 'Non è stato possibile identificare in sicurezza i download associati. Riconnetti il server e riprova, oppure rimuovi la regola senza eliminare i download.',
			'downloads.syncedNewEpisodes' => ({required Object count, required Object title}) => '${count} nuovi episodi sincronizzati per ${title}',
			'downloads.activeSyncRules' => 'Regole di sincronizzazione',
			'downloads.noSyncRules' => 'Nessuna regola di sincronizzazione',
			'downloads.manageSyncRule' => 'Gestisci sincronizzazione',
			'downloads.editEpisodeCount' => 'Numero di episodi',
			'downloads.editSyncFilter' => 'Filtro di sincronizzazione',
			'downloads.syncAllItems' => 'Sincronizzazione di tutti gli elementi',
			'downloads.syncUnwatchedItems' => 'Sincronizzazione degli elementi non visti',
			'downloads.syncRuleServerContext' => ({required Object server, required Object status}) => 'Server: ${server} • ${status}',
			'downloads.syncRuleAvailable' => 'Disponibile',
			'downloads.syncRuleOffline' => 'Offline',
			'downloads.syncRuleSignInRequired' => 'Accesso richiesto',
			'downloads.syncRuleNotAvailableForProfile' => 'Non disponibile per il profilo attuale',
			'downloads.syncRuleUnknownServer' => 'Server sconosciuto',
			'downloads.syncRuleListCreated' => 'Regola di sincronizzazione creata',
			'downloads.backgroundWarning.bannerBlocked' => 'I download si interromperanno quando esci dall’app',
			'downloads.backgroundWarning.bannerDegraded' => 'I download in background potrebbero essere limitati',
			'downloads.backgroundWarning.bannerAction' => 'Dettagli',
			'downloads.backgroundWarning.sheetTitle' => 'I download in background sono bloccati',
			'downloads.backgroundWarning.sheetTitleDegraded' => 'I download in background potrebbero essere limitati',
			'downloads.backgroundWarning.sheetIntro' => 'Android impedisce a Plezy di scaricare in modo affidabile in background.',
			'downloads.backgroundWarning.sheetIntroDegraded' => 'Il dispositivo limita i momenti in cui Plezy può scaricare in background.',
			'downloads.backgroundWarning.reasonBackgroundRestricted' => 'L’uso in background di Plezy è limitato. Nelle impostazioni della batteria o dell’uso in background, seleziona «Senza restrizioni».',
			'downloads.backgroundWarning.reasonStandbyRestricted' => 'Android ha messo Plezy in uno stato di standby con restrizioni. Imposta l’uso della batteria su «Senza restrizioni».',
			'downloads.backgroundWarning.reasonDownloadChannelBlocked' => 'Le notifiche dei download sono disattivate, quindi l’avanzamento e i controlli potrebbero non essere disponibili.',
			'downloads.backgroundWarning.reasonNotificationsDisabled' => 'Le notifiche sono disattivate. Su Android 13 o versioni successive sono necessarie per i download prolungati in background.',
			'downloads.backgroundWarning.reasonDataSaver' => 'Il Risparmio dati è attivo e blocca i download in background tramite dati mobili. I download dovrebbero comunque funzionare su Wi-Fi.',
			'downloads.backgroundWarning.reasonOemUnknown' => 'I download si sono interrotti più volte mentre Plezy era in background. Controlla le impostazioni della batteria o dell’uso in background di Plezy.',
			'downloads.backgroundWarning.openSettings' => 'Apri le impostazioni',
			'downloads.backgroundWarning.stillNotWorking' => 'Guida specifica per il dispositivo',
			'downloads.backgroundWarning.stillNotWorkingDescription' => 'Consulta la procedura per il tuo dispositivo oppure invia un log da Impostazioni › Visualizza i log se il problema persiste.',
			'downloads.backgroundWarning.dialogTitle' => 'I download potrebbero non terminare',
			'downloads.backgroundWarning.dialogDownloadAnyway' => 'Scarica comunque',
			'downloads.backgroundWarning.dialogFixFirst' => 'Risolvi prima',
			'downloads.backgroundWarning.statusTile' => 'Download in background',
			'downloads.backgroundWarning.statusOk' => 'Esecuzione in background consentita',
			'downloads.backgroundWarning.statusBlocked' => 'Bloccati dalle impostazioni di sistema',
			'downloads.backgroundWarning.statusDegraded' => 'Limitati dalle impostazioni di sistema',
			'downloads.backgroundWarning.statusUnknown' => 'Non ancora verificato',
			'downloads.backgroundWarning.settingsUnavailable' => 'Impossibile aprire le impostazioni di sistema su questo dispositivo',
			'downloads.backgroundWarning.linkUnavailable' => 'Impossibile aprire dontkillmyapp.com su questo dispositivo',
			'downloads.options' => 'Opzioni download',
			'downloads.groupings.library' => 'Libreria',
			'downloads.unknownLibrary' => 'Libreria sconosciuta',
			_ => null,
		} ?? switch (path) {
			'downloads.unknownShow' => 'Serie sconosciuta',
			'downloads.unknownSeason' => 'Stagione sconosciuta',
			'downloads.unknownAlbum' => 'Album sconosciuto',
			'downloads.completedOfTotal' => ({required Object completed, required Object total}) => '${completed}/${total} completati',
			'downloads.errorFileNotFound' => 'File non trovato (404)',
			'downloads.errorDownloadFailed' => 'Download non riuscito',
			'downloads.errorPostProcessing' => ({required Object error}) => 'Post-elaborazione non riuscita: ${error}',
			'downloads.notificationDownloading' => 'Download in corso...',
			'downloads.notificationComplete' => 'Download completato',
			'downloads.notificationPaused' => 'Download in pausa',
			'shaders.title' => 'Shader',
			'shaders.noShaderDescription' => 'Nessun miglioramento video',
			'shaders.nvscalerDescription' => 'Ridimensionamento NVIDIA per video più nitido',
			'shaders.artcnnVariantNeutral' => 'Neutro',
			'shaders.artcnnVariantDenoise' => 'Riduzione rumore',
			'shaders.artcnnVariantDenoiseSharpen' => 'Riduzione rumore + nitidezza',
			'shaders.qualityFast' => 'Veloce',
			'shaders.qualityHQ' => 'Alta qualità',
			'shaders.mode' => 'Modalità',
			'shaders.importShader' => 'Importa shader',
			'shaders.customShaderDescription' => 'Shader GLSL personalizzato',
			'shaders.shaderImported' => 'Shader importato',
			'shaders.shaderImportFailed' => 'Impossibile importare lo shader',
			'shaders.deleteShader' => 'Elimina shader',
			'shaders.deleteShaderConfirm' => ({required Object name}) => 'Eliminare "${name}"?',
			'companionRemote.title' => 'Telecomando',
			'companionRemote.connectedTo' => ({required Object name}) => 'Connesso a ${name}',
			'companionRemote.unknownDevice' => 'Dispositivo sconosciuto',
			'companionRemote.session.startingServer' => 'Avvio del server remoto...',
			'companionRemote.session.hostAddress' => 'Indirizzo host',
			'companionRemote.session.connected' => 'Connesso',
			'companionRemote.session.serverRunning' => 'Server remoto attivo',
			'companionRemote.session.serverStopped' => 'Server remoto arrestato',
			'companionRemote.session.serverRunningDescription' => 'I dispositivi mobili della tua rete possono connettersi a questa app',
			'companionRemote.session.serverStoppedDescription' => 'Avvia il server per consentire ai dispositivi mobili di connettersi',
			'companionRemote.session.usePhoneToControl' => 'Usa il tuo dispositivo mobile per controllare questa app',
			'companionRemote.session.startServer' => 'Avvia server',
			'companionRemote.session.stopServer' => 'Arresta server',
			'companionRemote.session.minimize' => 'Riduci',
			'companionRemote.session.manualAddressHint' => 'Indirizzo di connessione manuale:',
			'companionRemote.pairing.discoveryDescription' => 'I dispositivi Plezy con lo stesso account PlezyFin appaiono qui',
			'companionRemote.pairing.hostAddressHint' => '192.168.1.100:48632',
			'companionRemote.pairing.connecting' => 'Connessione...',
			'companionRemote.pairing.searchingForDevices' => 'Ricerca dispositivi...',
			'companionRemote.pairing.noDevicesFound' => 'Nessun dispositivo trovato nella tua rete',
			'companionRemote.pairing.noDevicesHint' => 'Apri Plezy sul computer e usa la stessa rete Wi-Fi',
			'companionRemote.pairing.availableDevices' => 'Dispositivi disponibili',
			'companionRemote.pairing.manualConnection' => 'Connessione manuale',
			'companionRemote.pairing.cryptoInitFailed' => 'Impossibile avviare la connessione sicura. Accedi prima a PlezyFin.',
			'companionRemote.pairing.validationHostRequired' => 'Inserisci l\'indirizzo host',
			'companionRemote.pairing.validationHostFormat' => 'Il formato deve essere IP:porta (es. 192.168.1.100:48632)',
			'companionRemote.pairing.connectionTimedOut' => 'Tempo scaduto per la connessione. Usa la stessa rete su entrambi i dispositivi.',
			'companionRemote.pairing.sessionNotFound' => 'Dispositivo non trovato. Assicurati che Plezy sia in esecuzione sull\'host.',
			'companionRemote.pairing.authFailed' => 'Autenticazione non riuscita. Entrambi i dispositivi devono usare lo stesso account PlezyFin.',
			'companionRemote.pairing.failedToConnect' => ({required Object error}) => 'Connessione non riuscita: ${error}',
			'companionRemote.remote.disconnectConfirm' => 'Vuoi disconnetterti dalla sessione remota?',
			'companionRemote.remote.reconnecting' => 'Riconnessione...',
			'companionRemote.remote.attemptOf' => ({required Object current}) => 'Tentativo ${current} di 5',
			'companionRemote.remote.retryNow' => 'Riprova ora',
			'companionRemote.remote.tabRemote' => 'Telecomando',
			'companionRemote.remote.tabPlay' => 'Riproduci',
			'companionRemote.remote.tabMore' => 'Altro',
			'companionRemote.remote.menu' => 'Menu',
			'companionRemote.remote.tabNavigation' => 'Navigazione',
			'companionRemote.remote.tabDiscover' => 'Esplora',
			'companionRemote.remote.tabLibraries' => 'Librerie',
			'companionRemote.remote.tabSearch' => 'Cerca',
			'companionRemote.remote.tabDownloads' => 'Download',
			'companionRemote.remote.tabSettings' => 'Impostazioni',
			'companionRemote.remote.previous' => 'Precedente',
			'companionRemote.remote.playPause' => 'Riproduci/Pausa',
			'companionRemote.remote.next' => 'Successivo',
			'companionRemote.remote.seekBack' => 'Indietro',
			'companionRemote.remote.stop' => 'Interrompi',
			'companionRemote.remote.seekForward' => 'Avanti',
			'companionRemote.remote.volume' => 'Volume',
			'companionRemote.remote.volumeDown' => 'Abbassa',
			'companionRemote.remote.volumeUp' => 'Alza',
			'companionRemote.remote.fullscreen' => 'Schermo intero',
			'companionRemote.remote.subtitles' => 'Sottotitoli',
			'companionRemote.remote.audio' => 'Audio',
			'companionRemote.remote.searchHint' => 'Cerca sul computer...',
			'companionRemote.errors.noNetworkInterface' => 'Nessuna interfaccia di rete trovata',
			'companionRemote.errors.authenticationFailed' => 'Autenticazione non riuscita',
			'companionRemote.errors.serverStartFailed' => ({required Object error}) => 'Impossibile avviare il server remoto: ${error}',
			'companionRemote.errors.commandFailed' => ({required Object error}) => 'Impossibile inviare il comando remoto: ${error}',
			'companionRemote.errors.joinTimedOut' => 'Tempo scaduto durante la partecipazione alla sessione',
			'companionRemote.errors.failedToConnectAnyAddress' => 'Impossibile connettersi a qualsiasi indirizzo',
			'companionRemote.errors.connectionLostAfterAttempts' => ({required Object attempts}) => 'Connessione persa dopo ${attempts} tentativi',
			'companionRemote.errors.connectionLost' => 'Connessione persa',
			'companionRemote.closedBeforeAuth' => 'La connessione si è chiusa prima dell\'autenticazione',
			'videoSettings.playbackSpeed' => 'Velocità di riproduzione',
			'videoSettings.normalSpeed' => 'Normale',
			'videoSettings.sleepTimerActive' => ({required Object duration}) => 'Attivo (${duration})',
			'videoSettings.zoom' => 'Zoom',
			'videoSettings.sleepTimer' => 'Timer di spegnimento',
			'videoSettings.audioSync' => 'Sincronizzazione audio',
			'videoSettings.subtitleSync' => 'Sincronizzazione sottotitoli',
			'videoSettings.hdr' => 'HDR',
			'videoSettings.hdrUnsupported' => 'HDR non è disponibile qui: questo compositore desktop o questa uscita video non possono gestirlo.',
			'videoSettings.hdrToneMapping' => 'Mappatura dei toni HDR',
			'videoSettings.hdrToneMappingCompositor' => 'Compositore',
			'videoSettings.hdrToneMappingCompositorDescription' => 'Trasmette i metadati HDR della sorgente e lascia che il compositore desktop esegua la mappatura.',
			'videoSettings.hdrToneMappingPlayer' => 'Lettore',
			'videoSettings.hdrToneMappingPlayerDescription' => 'Esegue nel lettore la mappatura in base alla luminosità di picco dello schermo, quindi comunica il risultato al compositore.',
			'videoSettings.hdrToneMappingFailed' => 'Impossibile modificare la mappatura dei toni HDR: la modalità precedente è ancora attiva.',
			'videoSettings.audioOutput' => 'Uscita audio',
			'videoSettings.performanceOverlay' => 'Overlay prestazioni',
			'videoSettings.audioOutputStereo' => 'Stereo',
			'videoSettings.audioNormalization' => 'Normalizza il volume',
			'videoSettings.audioNormalizationDisablesPassthrough' => 'Decodifica l\'audio in PCM; il passthrough è disattivato mentre questa opzione è attiva',
			'videoSettings.audioNormalizationStereoMix' => 'Decodifica l\'audio in un mix stereo; il passthrough è disattivato mentre questa opzione è attiva',
			'videoSettings.audioDownmix' => 'Downmix in stereo',
			'performanceOverlay.color' => 'Colore',
			'performanceOverlay.performance' => 'Prestazioni',
			'performanceOverlay.buffer' => 'Buffer',
			'performanceOverlay.app' => 'App',
			'performanceOverlay.decoder' => 'Decoder',
			'performanceOverlay.rawDecoder' => 'Decoder raw',
			'performanceOverlay.tunneling' => 'Tunneling',
			'performanceOverlay.passthrough' => 'Passthrough',
			'performanceOverlay.aspect' => 'Proporzioni',
			'performanceOverlay.rotation' => 'Rotazione',
			'performanceOverlay.dvSource' => 'Sorgente DV',
			'performanceOverlay.dvPath' => 'Percorso DV',
			'performanceOverlay.p7Conversion' => 'Conv. P7',
			'performanceOverlay.sampleRate' => 'Frequenza camp.',
			'performanceOverlay.pixelFormat' => 'Formato pixel',
			'performanceOverlay.hwFormat' => 'Formato HW',
			'performanceOverlay.matrix' => 'Matrice',
			'performanceOverlay.primaries' => 'Colori primari',
			'performanceOverlay.transfer' => 'Trasferimento',
			'performanceOverlay.renderFps' => 'FPS rendering',
			'performanceOverlay.displayFps' => 'FPS display',
			'performanceOverlay.avSync' => 'Sync A/V',
			'performanceOverlay.dropped' => 'Scartati',
			'performanceOverlay.dvRpus' => 'DV RPU',
			'performanceOverlay.dvRpuAverage' => 'Media DV RPU',
			'performanceOverlay.dvSampleAverage' => 'Media camp. DV',
			'performanceOverlay.maxLuma' => 'Luma max',
			'performanceOverlay.minLuma' => 'Luma min',
			'performanceOverlay.maxCll' => 'MaxCLL',
			'performanceOverlay.maxFall' => 'MaxFALL',
			'performanceOverlay.cacheUsed' => 'Cache usata',
			'performanceOverlay.cacheLimit' => 'Limite cache',
			'performanceOverlay.speed' => 'Velocità',
			'performanceOverlay.player' => 'Lettore',
			'performanceOverlay.memory' => 'Memoria',
			'performanceOverlay.uiFps' => 'FPS UI',
			'performanceOverlay.fps' => 'FPS',
			'performanceOverlay.decoderAndroidHw' => 'Android HW',
			'performanceOverlay.decoderNvidiaHw' => 'NVIDIA HW',
			'performanceOverlay.decoderQualcommHw' => 'Qualcomm HW',
			'performanceOverlay.decoderMediatekHw' => 'MediaTek HW',
			'performanceOverlay.decoderExynosHw' => 'Exynos HW',
			'performanceOverlay.decoderSoftware' => 'Software',
			'performanceOverlay.decoderHardware' => 'Hardware',
			'performanceOverlay.tunnelingActive' => 'Attivo',
			'performanceOverlay.dvRpuFailed' => ({required Object converted, required Object failures}) => '${converted} (${failures} errori)',
			'externalPlayer.title' => 'Lettore esterno',
			'externalPlayer.useExternalPlayer' => 'Usa un lettore esterno',
			'externalPlayer.useExternalPlayerDescription' => 'Apri i video in un\'altra app',
			'externalPlayer.selectPlayer' => 'Seleziona il lettore',
			'externalPlayer.customPlayers' => 'Lettori personalizzati',
			'externalPlayer.systemDefault' => 'Predefinito di sistema',
			'externalPlayer.addCustomPlayer' => 'Aggiungi lettore personalizzato',
			'externalPlayer.playerName' => 'Nome del lettore',
			'externalPlayer.playerNameHint' => 'Il mio lettore',
			'externalPlayer.playerCommand' => 'Comando',
			'externalPlayer.playerPackage' => 'Nome pacchetto',
			'externalPlayer.playerUrlScheme' => 'Schema URL',
			'externalPlayer.off' => 'Disattivato',
			'externalPlayer.launchFailed' => 'Impossibile aprire il lettore esterno',
			'externalPlayer.appNotInstalled' => ({required Object name}) => '${name} non è installato',
			'externalPlayer.playInExternalPlayer' => 'Riproduci nel lettore esterno',
			'metadataEdit.editMetadata' => 'Modifica...',
			'metadataEdit.screenTitle' => 'Modifica metadati',
			'metadataEdit.basicInfo' => 'Informazioni di base',
			'metadataEdit.artwork' => 'Immagini',
			'metadataEdit.title' => 'Titolo',
			'metadataEdit.sortTitle' => 'Titolo di ordinamento',
			'metadataEdit.originalTitle' => 'Titolo originale',
			'metadataEdit.releaseDate' => 'Data di uscita',
			'metadataEdit.contentRating' => 'Classificazione per età',
			'metadataEdit.studio' => 'Studio',
			'metadataEdit.tagline' => 'Slogan',
			'metadataEdit.summary' => 'Trama',
			'metadataEdit.poster' => 'Poster',
			'metadataEdit.background' => 'Sfondo',
			'metadataEdit.logo' => 'Logo',
			'metadataEdit.squareArt' => 'Immagine quadrata',
			'metadataEdit.selectPoster' => 'Seleziona poster',
			'metadataEdit.selectBackground' => 'Seleziona sfondo',
			'metadataEdit.selectLogo' => 'Seleziona logo',
			'metadataEdit.selectSquareArt' => 'Seleziona immagine quadrata',
			'metadataEdit.fromUrl' => 'Da URL',
			'metadataEdit.uploadFile' => 'Carica file',
			'metadataEdit.enterImageUrl' => 'Inserisci URL immagine',
			'metadataEdit.imageUrl' => 'URL immagine',
			'metadataEdit.metadataUpdated' => 'Metadati aggiornati correttamente',
			'metadataEdit.metadataUpdateFailed' => 'Impossibile aggiornare i metadati',
			'metadataEdit.artworkUpdated' => 'Immagini aggiornate',
			'metadataEdit.artworkUpdateFailed' => 'Impossibile aggiornare le immagini',
			'metadataEdit.noArtworkAvailable' => 'Nessuna immagine disponibile',
			'metadataEdit.artworkOption' => ({required Object index}) => 'Opzione immagine ${index}',
			'metadataEdit.selectedArtworkOption' => ({required Object index}) => 'Opzione immagine ${index}, selezionata',
			'metadataEdit.notSet' => 'Non impostato',
			'metadataEdit.tags' => 'Tag',
			'metadataEdit.addTag' => 'Aggiungi tag',
			'metadataEdit.genre' => 'Genere',
			'metadataEdit.director' => 'Regista',
			'metadataEdit.writer' => 'Sceneggiatore',
			'metadataEdit.producer' => 'Produttore',
			'metadataEdit.country' => 'Paese',
			'metadataEdit.label' => 'Etichetta',
			'metadataEdit.quickTag' => 'Tag rapido...',
			'seerr.title' => 'Seerr',
			'seerr.connectTitle' => 'Connetti Seerr',
			'seerr.serverUrl' => 'URL del server',
			'seerr.serverUrlHelper' => 'L\'indirizzo della tua istanza Seerr',
			'seerr.checkServer' => 'Continua',
			'seerr.signInWithJellyfin' => 'Accedi con Jellyfin',
			'seerr.signInWithEmby' => 'Accedi con Emby',
			'seerr.signInWithLocal' => 'Usa un account locale',
			'seerr.email' => 'Email',
			'seerr.noSignInMethods' => 'Questa istanza Seerr non offre alcun metodo di accesso supportato da Plezy.',
			'seerr.instance' => 'Istanza',
			'seerr.disconnectConfirm' => 'Disconnettere Seerr?',
			'seerr.disconnectConfirmBody' => 'Plezy rimuoverà questa istanza Seerr. Potrai riconnetterla in qualsiasi momento.',
			'seerr.request' => 'Richiedi',
			'seerr.request4k' => 'Richiedi in 4K',
			'seerr.seasons' => 'Stagioni',
			'seerr.allSeasons' => 'Tutte le stagioni',
			'seerr.advancedOptions' => 'Avanzate',
			'seerr.destinationServer' => 'Server di destinazione',
			'seerr.qualityProfile' => 'Profilo di qualità',
			'seerr.rootFolder' => 'Cartella radice',
			'seerr.languageProfile' => 'Profilo della lingua',
			'seerr.tags' => 'Tag',
			'seerr.noTags' => 'Nessun tag',
			'seerr.defaultOption' => ({required Object name}) => '${name} (predefinito)',
			'seerr.animeNote' => 'Questa serie è un anime.',
			'seerr.requestSubmitted' => 'Richiesta inviata',
			'seerr.requestFailed' => ({required Object error}) => 'Richiesta non riuscita: ${error}',
			'seerr.requestsLoadFailed' => 'Impossibile caricare le opzioni di richiesta',
			'seerr.nothingToRequest' => 'Tutto è già disponibile o richiesto.',
			'seerr.statusAvailable' => 'Disponibile',
			'seerr.statusPartiallyAvailable' => 'Disponibile in parte',
			'seerr.statusRequested' => 'Richiesto',
			'seerr.statusProcessing' => 'In elaborazione',
			'seerr.statusBlocklisted' => 'Nella lista di blocco',
			'seerr.couldNotReach' => ({required Object url, required Object error}) => 'Impossibile raggiungere ${url}: ${error}',
			'seerr.noInstanceAtUrl' => ({required Object url, required Object status}) => 'Nessuna istanza Seerr all\'indirizzo ${url} (HTTP ${status})',
			'seerr.behindAuthProxy' => 'Un reverse proxy con autenticazione (SSO o autenticazione HTTP) ha risposto al posto di Seerr. Plezy non può accedere attraverso di esso: consenti al percorso /api/v1 di Seerr di bypassare il proxy per questa app, oppure usa un indirizzo che raggiunga Seerr direttamente.',
			'seerr.invalidUrl' => 'Inserisci un indirizzo del server come https://seerr.example.com',
			'seerr.quickConnectUnsupported' => 'Questa istanza Seerr non supporta Quick Connect. È necessaria la versione 3.4 o successiva di Seerr.',
			'seerr.notInitialized' => 'Questa istanza Seerr non ha completato la configurazione iniziale',
			'seerr.noStoredCredentials' => 'Nessuna credenziale salvata disponibile per effettuare nuovamente l\'accesso',
			'seerr.signInRejected' => 'L\'accesso è stato rifiutato',
			'seerr.noSessionCookie' => 'Seerr non ha generato un cookie di sessione',
			'seerr.freshCookieRejected' => 'Seerr ha rifiutato il nuovo cookie di sessione',
			'seerr.noUserInformation' => 'Seerr non ha restituito le informazioni sull\'utente',
			'seerr.sessionRejectedAfterReauth' => 'La sessione è stata rifiutata dopo aver effettuato nuovamente l\'accesso',
			'seerr.permissionDenied' => 'Seerr ha negato questa azione: il tuo account non dispone più dell\'autorizzazione richiesta',
			'seerr.permissionRevoked' => 'Non hai più l\'autorizzazione per richiederlo',
			'services.title' => 'Servizi',
			'services.hubSubtitle' => 'Richiedi nuovi titoli e collega integrazioni.',
			'services.integrations' => 'Integrazioni',
			'services.notConnected' => 'Non connesso',
			'services.connectedAs' => ({required Object username}) => 'Connesso come @${username}',
			'services.names.seerr' => 'Seerr',
			'addServer.addMediaBrowserTitle' => ({required Object product}) => 'Aggiungi server ${product}',
			'addServer.serverUrls' => 'URL del server',
			'addServer.serverUrlsHelper' => 'Sono consentiti più URL, separati da virgole.',
			'addServer.findServer' => 'Trova il server',
			'addServer.searchingLocalMediaBrowserServers' => ({required Object product}) => 'Ricerca di server ${product} locali...',
			'addServer.localMediaBrowserServers' => ({required Object product}) => 'Server ${product} locali',
			'addServer.username' => 'Nome utente',
			'addServer.password' => 'Password',
			'addServer.signIn' => 'Accedi',
			'addServer.change' => 'Modifica',
			'addServer.required' => 'Obbligatorio',
			'addServer.couldNotReachServer' => ({required Object error}) => 'Impossibile raggiungere il server: ${error}',
			'addServer.signInFailed' => ({required Object error}) => 'Accesso non riuscito: ${error}',
			'addServer.quickConnectFailed' => ({required Object error}) => 'Quick Connect non riuscito: ${error}',
			'addServer.enterMediaBrowserUrlError' => ({required Object product}) => 'Inserisci l\'URL del server ${product}',
			'addServer.addConnectionTitle' => 'Aggiungi connessione',
			'addServer.addConnectionTitleScoped' => ({required Object name}) => 'Aggiungi a ${name}',
			'addServer.connectToMediaBrowserCard' => ({required Object product}) => 'Connettiti a ${product}',
			'addServer.connectToMediaBrowserCardSubtitle' => 'Inserisci l\'URL del server, il nome utente e la password.',
			'addServer.connectToMediaBrowserCardSubtitleScoped' => ({required Object product, required Object name}) => 'Accedi al tuo server ${product}. Associato a ${name}.',
			'addServer.borrowFromAnotherProfile' => 'Prendi in prestito da un altro profilo',
			'addServer.borrowFromAnotherProfileSubtitle' => 'Riutilizza la connessione di un altro profilo. I profili protetti da PIN richiedono un PIN.',
			'addServer.invalidCredentials' => 'Nome utente o password non validi',
			'addServer.authResponseNotJson' => 'La risposta di autenticazione non era un JSON valido',
			'addServer.authResponseIncomplete' => 'La risposta di accesso del server era incompleta',
			'addServer.quickConnectRejected' => 'Quick Connect è stato rifiutato dal server',
			'addServer.quickConnectNotJson' => 'La risposta di Quick Connect non era un JSON valido',
			'addServer.quickConnectMissingFields' => 'Nella risposta di Quick Connect manca un codice o un segreto',
			'addServer.quickConnectPollRejected' => 'Il polling di Quick Connect è stato rifiutato dal server',
			'addServer.serverTimedOut' => 'Il server non ha risposto in tempo',
			'addServer.responseNotJson' => 'La risposta del server non era un JSON valido',
			'addServer.responseMissingIdentity' => ({required Object product}) => 'Nella risposta manca un ID o il nome del server: è un server ${product}?',
			'addServer.embyNotSupported' => ({required Object product}) => 'Questo è un server Emby. Plezy si connette solo a server ${product}.',
			'addServer.probeFailed' => ({required Object error}) => 'Impossibile raggiungere il server: ${error}',
			'addServer.enterAtLeastOneUrl' => ({required Object product}) => 'Inserisci almeno un URL di un server ${product}',
			'addServer.noReachableServer' => ({required Object product}) => 'Non è stato trovato alcun server ${product} raggiungibile',
			'addServer.urlsPointToDifferentServers' => ({required Object product}) => 'Questi URL rimandano a server ${product} diversi',
			'addServer.urlDoesNotMatchServer' => ({required Object product}) => 'Questo URL non corrisponde al server ${product}',
			'addServer.redirectUnsupported' => 'Il server ha reindirizzato a un URL non supportato',
			'addServer.redirectDifferentHost' => ({required Object product}) => 'Il server ha reindirizzato a un host diverso. Inserisci direttamente l\'URL finale del server ${product}.',
			'addServer.redirectInsecure' => 'Il server ha reindirizzato da HTTPS a un URL non sicuro',
			'addServer.redirectUnsupportedEnterFinal' => ({required Object product}) => 'Il server ha reindirizzato a un URL non supportato. Inserisci direttamente l\'URL finale del server ${product}.',
			'remoteVoice.title' => 'Ricerca vocale dal telecomando',
			'remoteVoice.description' => 'Riconoscimento vocale per il tasto microfono del telecomando TV',
			'remoteVoice.engine' => 'Motore vocale integrato',
			'remoteVoice.engineNotDownloaded' => ({required Object size}) => 'Non ancora scaricato (${size} MB). Si scarica da solo quando si collega un telecomando TV',
			'remoteVoice.engineDownloading' => ({required Object percent}) => 'Download in corso… ${percent}%',
			'remoteVoice.engineReady' => 'Scaricato. Si avvia quando si usa il microfono del telecomando',
			'remoteVoice.engineStarting' => 'Avvio…',
			'remoteVoice.engineRunning' => 'In esecuzione',
			'remoteVoice.engineFailed' => 'Non funziona. Tocca per riprovare; i log dicono di più',
			'remoteVoice.engineCertificates' => 'Impossibile scaricare: l\'elenco dei certificati di Windows non è aggiornato. Esegui Windows Update e riprova',
			'remoteVoice.engineNeedsRuntime' => 'Impossibile avviare: serve il runtime Microsoft Visual C++',
			'remoteVoice.engineNotUsed' => 'Non usato: sotto è impostato un indirizzo del server vocale',
			'remoteVoice.downloadFailed' => 'Download del motore vocale non riuscito',
			'remoteVoice.removeTitle' => 'Eliminare il motore vocale?',
			'remoteVoice.removeMessage' => 'Verrà riscaricato la prossima volta che si collega un telecomando TV.',
			'remoteVoice.model' => 'Modello vocale',
			'remoteVoice.modelStandard' => ({required Object size}) => 'Standard (${size} MB)',
			'remoteVoice.modelStandardHint' => 'Veloce, va bene per la maggior parte dei titoli',
			'remoteVoice.modelAccurate' => ({required Object size}) => 'Più preciso (${size} MB)',
			'remoteVoice.modelAccurateHint' => 'Migliore con nomi insoliti, un po\' più lento',
			'remoteVoice.server' => 'Indirizzo del server vocale',
			'remoteVoice.serverAutomatic' => 'Automatico: il motore integrato, oppure OpenWhispr se è in esecuzione',
			'remoteVoice.serverHint' => 'http://127.0.0.1:8178/inference',
			'remoteVoice.serverInvalid' => 'Inserisci un indirizzo che inizia con http:// o https://',
			'receiverVolume.title' => 'Volume del sintoamplificatore',
			'receiverVolume.description' => 'Invia i tasti volume del telecomando a un sintoamplificatore Onkyo o Integra',
			'receiverVolume.keysTarget' => 'I tasti del volume controllano',
			'receiverVolume.targetWindows' => 'Volume di Windows',
			'receiverVolume.targetWindowsHint' => 'Senza il desktop di Windows (il chiosco home theater), Plezy cambia da sé il volume di Windows',
			'receiverVolume.keepWindowsFull' => 'Mantieni il volume di Windows al 100%',
			'receiverVolume.keepWindowsFullHint' => 'Imposta il volume del PC al 100% all\'avvio di Plezy e lo ripristina se scende. Attivalo sul PC del cinema; lascialo disattivato sugli altri PC.',
			'receiverVolume.targetReceiver' => 'Sintoamplificatore Onkyo o Integra',
			'receiverVolume.enableHint' => 'Volume +, Volume - e Muto regolano il sintoamplificatore invece di Windows',
			'receiverVolume.address' => 'Indirizzo del sintoamplificatore',
			'receiverVolume.addressHint' => 'Indirizzo IP o nome, ad es. 192.168.1.50',
			'receiverVolume.addressNotSet' => 'Non impostato',
			'receiverVolume.addressInvalid' => 'Inserisci un indirizzo IP o un nome, senza http://',
			'receiverVolume.port' => 'Porta',
			'receiverVolume.find' => 'Trova sintoamplificatore',
			'receiverVolume.findHint' => 'Cerca sintoamplificatori Onkyo e Integra in questa rete',
			'receiverVolume.searching' => 'Ricerca in corso…',
			'receiverVolume.noneFound' => 'Nessun sintoamplificatore ha risposto',
			'receiverVolume.pickTitle' => 'Scegli un sintoamplificatore',
			'receiverVolume.test' => 'Prova',
			'receiverVolume.testHint' => 'Chiedi il volume al sintoamplificatore',
			'receiverVolume.testOk' => ({required Object volume}) => 'Sintoamplificatore raggiunto, volume ${volume}',
			'receiverVolume.testMuted' => 'Sintoamplificatore raggiunto, muto',
			'receiverVolume.unreachable' => 'Impossibile raggiungere il sintoamplificatore',
			'receiverVolume.muted' => 'Muto',
			'receiverVolume.badgeLabel' => ({required Object volume}) => 'Volume del sintoamplificatore ${volume}',
			'receiverVolume.windowsBadgeLabel' => ({required Object volume}) => 'Volume di Windows ${volume}',
			'receiverVolume.maxVolume' => 'Volume massimo',
			'receiverVolume.maxVolumeHint' => ({required Object volume}) => 'Plezy non alza mai il ricevitore oltre ${volume}',
			'receiverVolume.atMax' => ({required Object volume}) => '${volume} (max)',
			'receiverVolume.receiverControls' => 'Si regola sul ricevitore',
			'pictureTuning.settingTitle' => 'Immagine avanzata',
			'pictureTuning.settingDescription' => 'Aggiunge la regolazione dell\'immagine al lettore: tone mapping e uscita per gpu-next',
			'pictureTuning.title' => 'Regolazione immagine',
			'pictureTuning.preset' => 'Preset',
			'pictureTuning.notSet' => 'Predefinito',
			'pictureTuning.groups.output' => 'Uscita',
			'pictureTuning.groups.toneCurve' => 'Curva dei toni',
			'pictureTuning.groups.sceneMeasuring' => 'Misura delle scene',
			'pictureTuning.groups.contrast' => 'Contrasto',
			'pictureTuning.groups.colour' => 'Colore',
			'pictureTuning.groups.cleanUp' => 'Pulizia',
			'pictureTuning.groups.basic' => 'Base',
			'pictureTuning.rows.targetPeak' => 'Picco di destinazione',
			'pictureTuning.rows.targetContrast' => 'Contrasto di destinazione',
			'pictureTuning.rows.targetPrim' => 'Colori di destinazione',
			'pictureTuning.rows.targetTrc' => 'Gamma di destinazione',
			'pictureTuning.rows.toneMapping' => 'Curva',
			'pictureTuning.rows.toneMappingParam' => 'Intensità della curva',
			'pictureTuning.rows.hdrComputePeak' => 'Misura ogni scena',
			'pictureTuning.rows.hdrPeakPercentile' => 'Percentile del picco',
			'pictureTuning.rows.hdrPeakDecayRate' => 'Smorzamento del picco',
			'pictureTuning.rows.hdrSceneThresholdLow' => 'Cambio scena, basso',
			'pictureTuning.rows.hdrSceneThresholdHigh' => 'Cambio scena, alto',
			'pictureTuning.rows.hdrContrastRecovery' => 'Recupero del contrasto',
			'pictureTuning.rows.hdrContrastSmoothness' => 'Morbidezza del recupero',
			'pictureTuning.rows.gamutMappingMode' => 'Mappatura del gamut',
			'pictureTuning.rows.deband' => 'Debanding',
			'pictureTuning.rows.debandIterations' => 'Passaggi di debanding',
			'pictureTuning.rows.debandThreshold' => 'Intensità del debanding',
			'pictureTuning.rows.brightness' => 'Luminosità',
			'pictureTuning.rows.contrast' => 'Contrasto',
			'pictureTuning.rows.saturation' => 'Saturazione',
			'pictureTuning.rows.gamma' => 'Gamma',
			'pictureTuning.typeSdr' => 'SDR',
			'pictureTuning.typeHdr' => 'HDR10',
			'pictureTuning.typeHdr10Plus' => 'HDR10+',
			'pictureTuning.typeDolbyVision' => 'Dolby Vision',
			'pictureTuning.waiting' => 'In attesa dell\'immagine…',
			'pictureTuning.mastered' => ({required Object nits}) => 'Masterizzato a ${nits} nit',
			'pictureTuning.maxCll' => ({required Object value}) => 'MaxCLL ${value}',
			'pictureTuning.outputHdr' => 'Uscita: HDR',
			'pictureTuning.outputSdr' => 'Uscita: SDR',
			'pictureTuning.hdrHintNote' => 'L\'HDR di Windows è attivo, quindi colori e gamma di destinazione sono solo indicazioni',
			'pictureTuning.gpuPerFrame' => 'GPU per fotogramma',
			'pictureTuning.gpuTime' => ({required Object used, required Object budget}) => '${used} ms su ${budget} ms',
			'pictureTuning.tooHeavy' => 'Alcuni fotogrammi vengono persi. Queste impostazioni potrebbero essere troppo pesanti per questo PC.',
			'pictureTuning.compare' => 'Confronta A/B',
			'pictureTuning.showingEdits' => 'Mostrato: le tue modifiche (A)',
			'pictureTuning.showingSaved' => 'Mostrato: aspetto salvato (B)',
			'pictureTuning.showCurve' => 'Mostra curva',
			'pictureTuning.save' => 'Salva',
			'pictureTuning.saveAs' => 'Salva come…',
			'pictureTuning.saveForFilm' => 'Salva per questo film',
			'pictureTuning.forgetFilm' => 'Dimentica le impostazioni di questo film',
			'pictureTuning.filmHasOwn' => 'Questo film ha impostazioni proprie',
			'pictureTuning.savedForFilm' => 'Salvato per questo film',
			'pictureTuning.forgotFilm' => 'Impostazioni di questo film dimenticate',
			'pictureTuning.saveAsTitle' => 'Salva come nuovo preset',
			'pictureTuning.presetName' => 'Nome del preset',
			'pictureTuning.reset' => 'Ripristina',
			'pictureTuning.saved' => ({required Object name}) => 'Salvato in ${name}',
			'pictureTuning.okResetsHint' => 'OK su un numero lo riporta al valore predefinito',
			'pictureTuning.mostUseful' => 'Più utili',
			'pictureTuning.advanced' => 'Avanzate',
			'pictureTuning.help.preset' => 'I tuoi aspetti salvati. Sinistra o destra per cambiare; quello mostrato vale per ogni film di questo tipo.',
			'pictureTuning.help.targetPeak' => 'Quanto è luminoso il bianco del tuo schermo, in nit. Le luci HDR vengono adattate sotto. La calibrazione lo imposta; altrimenti parti da auto.',
			'pictureTuning.help.targetContrast' => 'Il contrasto del tuo schermo (bianco diviso nero). Aiuta le scene scure a conservare i dettagli. La calibrazione lo imposta; altrimenti lascia auto.',
			'pictureTuning.help.targetPrim' => 'La gamma di colori che Plezy invia. Abbinala al Color Space del proiettore (BT.709 o BT.2020); impostala solo se differiscono.',
			'pictureTuning.help.targetTrc' => 'La curva gamma che Plezy invia. Abbinala al Gamma Correction del proiettore; 2.4 o BT.1886 va bene in una stanza buia.',
			'pictureTuning.help.toneMapping' => 'Come la luminosità HDR viene compressa in ciò che lo schermo può mostrare. Spline (auto) è un buon inizio; bt.2446a appare un po\' più luminoso.',
			'pictureTuning.help.toneMappingParam' => 'Regola finemente la curva scelta; l\'effetto dipende dalla curva. Lascia default a meno che una curva sia quasi giusta.',
			'pictureTuning.help.hdrComputePeak' => 'Misura quanto è luminosa ogni scena, così i film scuri non vengono compressi inutilmente. Yes di solito è meglio e usa un po\' di GPU.',
			'pictureTuning.help.hdrPeakPercentile' => 'Ignora i punti più luminosi durante la misura, così una lampada non scurisce tutta l\'immagine. 99.995 è un buon inizio.',
			'pictureTuning.help.hdrPeakDecayRate' => 'Quanto velocemente la luminosità misurata segue il film. Più alto è più morbido ma più lento; circa 20 è un buon inizio.',
			'pictureTuning.help.hdrSceneThresholdLow' => 'Le variazioni di luminosità più piccole di questo valore (in dB) vengono seguite lentamente. Più basso reagisce prima; predefinito 1.',
			'pictureTuning.help.hdrSceneThresholdHigh' => 'Le variazioni più grandi di questo valore (in dB) contano come cambio di scena e vengono seguite subito. Predefinito 3.',
			'pictureTuning.help.hdrContrastRecovery' => 'Recupera i dettagli fini che il tone mapping appiattisce nelle zone chiare. 0 è spento; prova 0.3. Troppo alto sembra troppo nitido.',
			'pictureTuning.help.hdrContrastSmoothness' => 'Quanto è ampia l\'area su cui agisce il recupero del contrasto. Più alto è più morbido; predefinito 3.5.',
			'pictureTuning.help.gamutMappingMode' => 'Cosa succede ai colori più ricchi di quanto lo schermo possa mostrare. Perceptual (auto) li mantiene naturali; warn segna le zone fuori gamma.',
			'pictureTuning.help.deband' => 'Attenua le bande di colore, le strisce in cieli e ombre. Attivalo se vedi bande; usa un po\' di GPU.',
			'pictureTuning.help.debandIterations' => 'Quanti passaggi fa il debanding. Di più è più forte e lento; da 1 a 4 basta.',
			'pictureTuning.help.debandThreshold' => 'Quanto è forte il debanding. Troppo alto sfoca i dettagli; 48 è il punto di partenza abituale.',
			'pictureTuning.help.brightness' => 'Alza o abbassa le parti scure dell\'immagine. Regola prima il nero sul proiettore e usa questo per piccoli ritocchi; 0 è neutro.',
			'pictureTuning.help.contrast' => 'Allarga o restringe la distanza tra scuro e chiaro. Solo piccoli cambi; 0 è neutro.',
			'pictureTuning.help.saturation' => 'Quanto appaiono intensi i colori. 0 è neutro; cambia a piccoli passi.',
			'pictureTuning.help.gamma' => 'Schiarisce o scurisce i mezzitoni senza spostare nero o bianco. 0 è neutro.',
			'pictureTuning.projector.pictureMode' => 'Modalità immagine',
			'pictureTuning.projector.filmPictureMode' => 'Modalità immagine per questo film',
			'pictureTuning.projector.calibrationApplied' => 'Calibrazione applicata',
			'pictureTuning.projector.notCalibrated' => 'Non calibrata – nessuna correzione',
			'pictureTuning.projector.needsHomeAssistant' => 'Serve Home Assistant – modalità immagine non cambiata',
			'pictureTuning.projector.rowLabel' => 'Modalità immagine del proiettore',
			'pictureTuning.projector.help' => 'Cambia la modalità immagine del proiettore tramite Home Assistant; la calibrazione di quella modalità la segue. «Salva per questo film» mantiene la modalità per questo film e torna indietro alla fine.',
			'calibration.settingTitle' => 'Calibra proiettore',
			'calibration.settingDescription' => 'Misura lo schermo con una sonda USB e correggi l\'immagine',
			'calibration.calibrate' => 'Calibra',
			'calibration.title' => 'Calibra l\'immagine',
			'calibration.subtitle' => 'Plezy mostra patch di prova sul percorso dei film e legge la tua sonda.',
			'calibration.meter' => 'Sonda',
			'calibration.meterSearching' => 'Ricerca sonde…',
			'calibration.meterNone' => 'Nessuna sonda trovata',
			'calibration.meterAfterDownload' => 'Rilevata dopo il download di ArgyllCMS',
			'calibration.meterSimulated' => 'Sonda simulata (sviluppatore)',
			'calibration.correction' => 'Correzione',
			'calibration.correctionDefault' => 'Predefinita della sonda',
			'calibration.patchSet' => 'Set di patch',
			'calibration.setQuick' => 'Rapido',
			'calibration.setFull' => 'Completo',
			'calibration.setSummary' => ({required Object name, required Object count, required Object minutes}) => '${name} · ${count} patch · ~${minutes} min',
			'calibration.start' => 'Avvia',
			'calibration.findMeters' => 'Cerca sonde',
			'calibration.cancel' => 'Annulla',
			'calibration.beforeYouStart' => 'Prima di iniziare',
			'calibration.tipTripod' => 'Sonda su treppiede al posto principale, puntata al centro dello schermo',
			'calibration.tipDark' => 'Stanza buia',
			'calibration.tipWarm' => 'Proiettore acceso da almeno 30 minuti',
			'calibration.tipProjector' => 'Sul proiettore: miglioramenti immagine e Dynamic Control (dimming laser) disattivati',
			'calibration.toolReady' => 'ArgyllCMS pronto',
			'calibration.toolMissing' => ({required Object mb}) => 'ArgyllCMS verrà scaricato da argyllcms.com (${mb} MB)',
			'calibration.toolDownloading' => ({required Object percent}) => 'Download di ArgyllCMS… ${percent}%',
			'calibration.certificates' => 'Impossibile scaricare ArgyllCMS: l\'elenco dei certificati di Windows non è aggiornato. Esegui Windows Update e riprova',
			'calibration.lastCalibration' => 'Ultima calibrazione',
			'calibration.lastSummary' => ({required Object date, required Object deltaE, required Object nits}) => '${date} · ΔE medio ${deltaE} · bianco ${nits} nit',
			'calibration.noneYet' => 'Nessuna',
			'calibration.aimChecking' => 'Controllo puntamento: ricerca della dimensione patch…',
			'calibration.aimPassed' => ({required Object percent}) => 'Puntamento ok · dimensione patch ${percent}%',
			'calibration.aimUnsteady' => 'Le letture variano: controlla il treppiede',
			'calibration.aimDim' => 'Pochissima luce: la sonda punta allo schermo?',
			'calibration.patchOf' => ({required Object index, required Object count}) => 'Patch ${index} di ${count}',
			'calibration.timeLeft' => ({required Object minutes}) => '~${minutes} min rimanenti',
			'calibration.backCancels' => 'Indietro = annulla',
			'calibration.patchWhite' => 'Bianco',
			'calibration.patchBlack' => 'Nero',
			'calibration.patchGrey' => ({required Object percent}) => 'Grigio ${percent}%',
			'calibration.patchRed' => ({required Object percent}) => 'Rosso ${percent}%',
			'calibration.patchGreen' => ({required Object percent}) => 'Verde ${percent}%',
			'calibration.patchBlue' => ({required Object percent}) => 'Blu ${percent}%',
			'calibration.patchCyan' => 'Ciano',
			'calibration.patchMagenta' => 'Magenta',
			'calibration.patchYellow' => 'Giallo',
			'calibration.patchColour' => ({required Object index}) => 'Colore ${index}',
			'calibration.resultTitle' => 'Calibrazione completata',
			'calibration.resultSub' => ({required Object meter, required Object target, required Object count, required Object minutes}) => '${meter} · ${target} · ${count} patch · ${minutes} min',
			'calibration.greyError' => 'Errore dei grigi (ΔE)',
			_ => null,
		} ?? switch (path) {
			'calibration.gammaChart' => 'Gamma',
			'calibration.measured' => 'Misurato',
			'calibration.before' => 'prima',
			'calibration.after' => 'dopo',
			'calibration.afterPending' => 'dopo: premi Verifica',
			'calibration.white' => 'Bianco',
			'calibration.black' => 'Nero',
			'calibration.contrast' => 'Contrasto',
			'calibration.avgGreys' => 'ΔE medio grigi',
			'calibration.avgColours' => 'ΔE medio colori',
			'calibration.maxError' => 'ΔE max',
			'calibration.goesInto' => ({required Object name}) => 'Va nel preset «${name}»',
			'calibration.lutFile' => 'LUT di correzione',
			'calibration.nits' => ({required Object value}) => '${value} nit',
			'calibration.use' => 'Usa questa calibrazione',
			'calibration.verify' => 'Verifica',
			'calibration.discard' => 'Scarta',
			'calibration.stopped' => ({required Object error}) => 'Calibrazione interrotta: ${error}',
			'calibration.noModel' => 'Le letture non descrivono lo schermo. Controlla dove punta la sonda e riprova.',
			'calibration.checklist.subtitle' => 'Premi OK per spuntare ogni voce. Plezy lo ricorda: la prossima volta basta una pressione.',
			'calibration.checklist.groupProjector' => 'Proiettore',
			'calibration.checklist.groupRoom' => 'Stanza e Plezy',
			'calibration.checklist.meterTitle' => 'Collega il sensore e chiudi ogni app X-Rite o Calibrite',
			'calibration.checklist.meterWhy' => 'Un solo programma alla volta può usare il sensore.',
			'calibration.checklist.meterFound' => ({required Object name}) => 'Trovato: ${name}',
			'calibration.checklist.meterToolFirst' => ({required Object mb}) => 'Controlla di nuovo scarica prima ArgyllCMS (${mb} MB)',
			'calibration.checklist.checkAgain' => 'Controlla di nuovo',
			'calibration.checklist.tripodWhy' => 'Il sensore deve vedere lo schermo come lo vedi tu. Tienilo fuori dal fascio di luce perché non faccia ombra.',
			'calibration.checklist.warmWhy' => 'Luminosità e colore cambiano mentre il laser si scalda.',
			'calibration.checklist.presetTitle' => 'Scegli la modalità immagine in cui guardi i film',
			'calibration.checklist.presetWhy' => 'Una calibrazione vale solo per la modalità in cui è stata misurata. Reference è un buon inizio. Non cambiarla fino alla fine della misura.',
			'calibration.checklist.dynamicTitle' => 'Regolazione del laser spenta',
			'calibration.checklist.dynamicWhy' => 'Dynamic Control cambia la luminosità da solo, quindi le misure sarebbero sbagliate.',
			'calibration.checklist.dynamicHaWaiting' => 'Chiedo a Home Assistant di disattivarlo…',
			'calibration.checklist.dynamicHaOff' => 'Disattivato - da Home Assistant',
			'calibration.checklist.dynamicHaNotOff' => ({required Object value}) => 'Home Assistant indica ${value}: impostalo su Off nel menu del proiettore',
			'calibration.checklist.dynamicHaNoAnswer' => 'Nessuna risposta da Home Assistant: impostalo nel menu del proiettore',
			'calibration.checklist.enhancersTitle' => 'Miglioramenti immagine spenti',
			'calibration.checklist.enhancersWhy' => 'Modificano i campioni di prova, quindi Plezy correggerebbe la cosa sbagliata.',
			'calibration.checklist.colourTempTitle' => 'Temperatura colore D65',
			'calibration.checklist.colourTempWhy' => 'D65 è il bianco per cui sono fatti i film.',
			'calibration.checklist.spaceTitle' => ({required Object space, required Object gamma}) => 'Spazio colore ${space}, gamma ${gamma}',
			'calibration.checklist.spaceWhy' => 'Devono corrispondere all\'obiettivo che scegli dopo. Cambiali se scegli un altro obiettivo.',
			'calibration.checklist.darkWhy' => 'La luce sullo schermo fa misurare il nero troppo chiaro.',
			'calibration.checklist.hdrTitle' => ({required Object state}) => 'Uscita HDR di Plezy: ${state}',
			'calibration.checklist.hdrWhy' => 'Misura con la stessa impostazione con cui girano i film. Si cambia in Impostazioni › Riproduzione video.',
			'calibration.checklist.hdrOn' => 'attiva',
			'calibration.checklist.hdrOff' => 'disattiva',
			'calibration.checklist.ticked' => ({required Object done, required Object count}) => '${done} di ${count} fatti',
			'calibration.checklist.continueAction' => 'Continua',
			'calibration.checklist.sonyMenu' => ({required Object path}) => 'Menu Sony: ${path}',
			'calibration.checklist.dynamicHaOnContinue' => 'Home Assistant lo disattiva quando premi Continua',
			'calibration.useAnyway' => 'Usa comunque',
			'calibration.checks.title' => 'Controlli',
			'calibration.checks.ok' => 'Nessun problema. La correzione si può usare.',
			'calibration.checks.afterWorse' => ({required Object before, required Object after}) => 'La correzione ha peggiorato i grigi (${before} → ${after}). Non usarla.',
			'calibration.checks.afterHigh' => ({required Object value}) => 'Anche con la correzione i grigi sono molto sbagliati (media ${value}). Qualcosa non va nell\'impianto.',
			'calibration.checks.blackHigh' => ({required Object black, required Object contrast}) => 'Il nero misura ${black} cd/m² (contrasto ${contrast} : 1). La stanza è buia, la sonda è appoggiata bene e la scheda video è a gamma completa?',
			'calibration.checks.greysNotRising' => 'Alcuni grigi risultano più scuri del passo precedente: le letture erano instabili.',
			'calibration.checks.primaryOutside' => 'Un colore primario è fuori dai colori visibili: la sonda ha letto male.',
			'calibration.checks.notVerified' => 'Non verificata con la correzione attiva. Esegui Verifica prima di usarla.',
			'calibration.checks.whiteOff' => ({required Object kelvin}) => 'Prima della correzione il bianco era lontano da D65 (${kelvin} K).',
			'calibration.report.gamutTitle' => 'Gamut (CIE 1931)',
			'calibration.report.measuredGamut' => 'Triangolo verde: questo schermo',
			'calibration.report.coverage' => ({required Object name, required Object percent}) => 'Copre ${name}: ${percent}%',
			'calibration.report.gamutTip' => 'È il gamut della modalità in uso. Per il gamut più ampio del proiettore, imposta lo spazio colore su BT.2020 per una misura.',
			'calibration.report.whitePoint' => 'Punto di bianco',
			'calibration.report.kelvin' => ({required Object value}) => '${value} K',
			'calibration.report.offD65' => 'Distanza da D65 (Δu′v′)',
			'calibration.report.changeTitle' => 'Prima → dopo',
			'calibration.report.deltaLegend' => 'Errore di colore (ΔE): sotto 1 invisibile, sotto 3 difficile da notare, sopra 5 evidente.',
			'calibration.report.greySteps' => 'Scala di grigi',
			'calibration.report.save' => 'Salva rapporto',
			'calibration.report.saved' => ({required Object path}) => 'Rapporto salvato: ${path}',
			'calibration.report.readings' => 'Tutte le letture',
			'calibration.modes.label' => 'Modalità immagine',
			'calibration.modes.thisMode' => ({required Object mode}) => 'Questa modalità (${mode})',
			'calibration.modes.thisModeUnknown' => 'Questa modalità',
			'calibration.modes.all' => ({required Object count}) => 'Tutte le modalità (${count})',
			'calibration.modes.picked' => ({required Object count}) => 'Modalità scelte (${count})',
			'calibration.modes.pick' => 'Scegli modalità',
			'calibration.modes.pickTitle' => 'Modalità da calibrare',
			'calibration.modes.done' => 'Fatto',
			'calibration.modes.dimming' => 'Attenuazione laser',
			'calibration.modes.projectorSays' => ({required Object mode}) => 'Il proiettore indica: ${mode}',
			'calibration.modes.runOf' => ({required Object index, required Object total, required Object mode}) => 'Modalità ${index} di ${total}: ${mode}',
			'calibration.modes.switching' => ({required Object mode}) => 'Passaggio del proiettore a ${mode}…',
			'calibration.modes.settling' => 'In attesa che l\'immagine si stabilizzi…',
			'calibration.modes.backTo' => ({required Object mode}) => 'Ritorno del proiettore a ${mode}…',
			'calibration.modes.changedByHand' => ({required Object mode}) => 'La modalità immagine è cambiata durante la misura, quindi non è stato salvato nulla per ${mode}.',
			'calibration.modes.switchFailed' => ({required Object mode}) => 'Il proiettore non è passato a ${mode}, quindi è stata saltata.',
			'calibration.modes.summaryTitle' => 'Risultati della calibrazione',
			'calibration.modes.summarySub' => ({required Object count}) => '${count} modalità immagine misurate. È stato salvato un rapporto per ciascuna.',
			'calibration.modes.useAllGood' => 'Usa tutte quelle superate',
			'calibration.modes.used' => 'In uso',
			'calibration.modes.usedAll' => 'Calibrazioni salvate per le loro modalità immagine',
			'calibration.modes.greys' => ({required Object before, required Object after}) => 'Grigi ${before} → ${after}',
			'calibration.modes.colours' => ({required Object before, required Object after}) => 'Colori ${before} → ${after}',
			'calibration.modes.lastFor' => ({required Object mode, required Object date, required Object deltaE, required Object nits}) => '${mode}: ${date} · ΔE medio ${deltaE} · bianco ${nits} nit',
			'calibration.modes.unnamed' => 'Senza Home Assistant',
			'calibration.modes.savedFor' => ({required Object mode}) => 'Calibrazione salvata per ${mode}',
			'calibration.modes.settled' => ({required Object seconds}) => 'Stabile ${seconds} s dopo il cambio',
			'calibration.modes.notSettled' => ({required Object seconds}) => 'Ancora instabile dopo ${seconds} s; misurato comunque',
			'calibration.modes.settleFixed' => ({required Object seconds}) => 'Il misuratore non ha potuto rilevarlo, quindi ha atteso ${seconds} s',
			'calibration.modes.projectorOff' => 'Il proiettore è spento: Home Assistant non lo raggiunge',
			'plezyfinPeople.title' => ({required Object server}) => 'Persone su ${server}',
			'plezyfinPeople.lockedUntil' => ({required Object time}) => 'Bloccato fino alle ${time}',
			'plezyfinPeople.lockedNoTime' => 'Bloccato per ora. Riprova più tardi.',
			'plezyfinPeople.adminNeedsPin' => 'Questa persona deve avere un PIN prima che qualcuno possa passare a lei.',
			'plezyfinPeople.pinMustBe4' => 'Il PIN deve avere 4 cifre.',
			'plezyfinPeople.personGone' => 'Questa persona non è più sul server.',
			'plezyfinPeople.requestFailed' => 'Impossibile raggiungere PlezyFin. Riprova.',
			'plezyfinPeople.pinSectionTitle' => 'PIN PlezyFin',
			'plezyfinPeople.pinSectionHint' => 'Richiesto quando qualcuno ti sceglie su uno schermo condiviso.',
			'plezyfinPeople.currentPinTitle' => 'PIN attuale',
			'plezyfinPeople.pinSaved' => 'PIN salvato',
			'plezyfinPeople.pinRemoved' => 'PIN rimosso',
			'plezyfinPeople.confirmSwitchTitle' => ({required Object name}) => 'Passare a ${name}?',
			'plezyfinPeople.confirmSwitchMessage' => ({required Object name}) => 'Questo profilo Plezy accederà a PlezyFin come ${name}. Puoi tornare indietro da qui.',
			'plezyfinPeople.confirmSwitchAction' => 'Cambia',
			'plezyfinPeople.setPinFirstTitle' => 'Imposta prima il tuo PIN',
			'plezyfinPeople.setPinFirstMessage' => ({required Object name}) => 'Sei un amministratore senza PIN di PlezyFin. Impostane uno prima, così potrai tornare a ${name} in seguito.',
			'plezyfinPeople.setPinAction' => 'Imposta PIN',
			_ => null,
		};
	}
}
