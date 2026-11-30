// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tswana (`tn`).
class AppLocalizationsTn extends AppLocalizations {
  AppLocalizationsTn([String locale = 'tn']) : super(locale);

  @override
  String get tabHome => 'Gae';

  @override
  String get tabControl => 'Balaodi';

  @override
  String get tabFlights => 'Difofane';

  @override
  String get tabMap => 'Mmepe';

  @override
  String get tabMenu => 'Menu';

  @override
  String get back => 'Boela morago';

  @override
  String get tryAgain => 'Leka gape';

  @override
  String get viewMore => 'Tse dingwe';

  @override
  String get loading => 'E a tsenya…';

  @override
  String get remove => 'Tlosa';

  @override
  String get done => 'Go fedile';

  @override
  String get details => 'Dintlha';

  @override
  String get appNameCaps => 'SIM FLIGHTS TRACKER';

  @override
  String get agoJustNow => 'jaanong';

  @override
  String agoSeconds(Object seconds) {
    return 'metsotswana e le $seconds e fetileng';
  }

  @override
  String agoMinutes(Object minutes) {
    return 'metsotso e le $minutes e fetileng';
  }

  @override
  String durationHoursMinutes(Object hours, Object minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationMinutes(Object minutes) {
    return '${minutes}m';
  }

  @override
  String leadMinutes(Object minutes) {
    return 'metsotso e le $minutes';
  }

  @override
  String leadHours(Object hours) {
    return 'diura di le $hours';
  }

  @override
  String eyebrowOnline(Object count, Object network) {
    return '$network · $count BA LENG TENG';
  }

  @override
  String eyebrowAirborne(Object count, Object network) {
    return '$network · $count MO LOAPENG';
  }

  @override
  String eyebrowUpdated(Object ago, Object network) {
    return '$network · E NTSHITSWE $ago';
  }

  @override
  String liveNetwork(Object network) {
    return 'GA JAANONG · $network';
  }

  @override
  String connectingNetwork(Object network) {
    return 'E A GOKAGANYA · $network';
  }

  @override
  String lastUpdate(Object ago) {
    return 'GA BOFELO $ago';
  }

  @override
  String get pilotsInTheAir => 'bafofisi\nmo loapeng';

  @override
  String get controllersLower => 'balaodi';

  @override
  String get observersLower => 'balekodi';

  @override
  String get sectionEvents => 'Ditiragatso';

  @override
  String get sectionFlights => 'Difofane';

  @override
  String get noFlightsOnline => 'Ga gona difofane jaanong.';

  @override
  String get controlTitle => 'Balaodi';

  @override
  String get searchAtcHint => 'Senka ka khoutu ya karolo kgotsa ICAO';

  @override
  String get noControllersOnline => 'Ga gona balaodi ba ba leng teng.';

  @override
  String noPositionsMatch(Object query) {
    return 'Ga gona maemo a a tshwanang le “$query”.';
  }

  @override
  String get noFurtherDetails => 'Ga gona dintlha tse dingwe ka maemo a.';

  @override
  String get controllerLabel => 'Molaodi';

  @override
  String get onlineSince => 'E le teng go tloga';

  @override
  String get controllerInfo => 'Tshedimosetso ya molaodi';

  @override
  String get facilityDelivery => 'Merero';

  @override
  String get facilityGround => 'Fatshe';

  @override
  String get facilityTower => 'Tower';

  @override
  String get facilityApproach => 'Go Atamela';

  @override
  String get facilityDeparture => 'Go Tloga';

  @override
  String get facilityCenter => 'Center';

  @override
  String get facilityService => 'Tirelo ya difofane';

  @override
  String get facilityObserver => 'Molekodi';

  @override
  String get facilityOther => 'Tse dingwe';

  @override
  String get phaseBoarding => 'Ba namela';

  @override
  String get phaseCircuits => 'Ya dikologa';

  @override
  String get phaseDeparting => 'Ya tloga';

  @override
  String get phaseEnRoute => 'Mo tseleng';

  @override
  String get phaseArriving => 'E gaufi le go goroga';

  @override
  String get phaseArrived => 'Gorogile';

  @override
  String get phaseUnknown => 'Ga go itsagale';

  @override
  String get flightsTitle => 'Difofane';

  @override
  String get searchFlightHint => 'Senka ka nomoro ya sefofane';

  @override
  String noFlightsMatch(Object query) {
    return 'Ga gona difofane tse di tshwanang le “$query”.';
  }

  @override
  String get noFlightPlan => 'Ga gona morero wa go fofa';

  @override
  String get statAlt => 'BOG';

  @override
  String get statGs => 'LBL';

  @override
  String get statHdg => 'NTL';

  @override
  String flightGone(Object callsign) {
    return '$callsign ga e sa tlhole e le mo neteweking.';
  }

  @override
  String get crewCaptain => 'MOK';

  @override
  String get crewCompany => 'KGM';

  @override
  String get crewAircraft => 'SFF';

  @override
  String get unknownPilot => 'Mofofisi yo o sa itsiweng';

  @override
  String get pilotInCommand => 'Mofofisi yo o eteletseng pele';

  @override
  String get unknownAircraft => 'Sefofane se se sa itsiweng';

  @override
  String enginesCount(Object count) {
    return 'dienjene di le $count';
  }

  @override
  String get flightPlanCaps => 'MORERO WA GO FOFA';

  @override
  String get noFlightPlanFiled => 'Ga go ise go romelwe morero wa go fofa.';

  @override
  String get altitude => 'Bogodimo';

  @override
  String get speed => 'Lebelo';

  @override
  String get groundSpeedShort => 'Lebelo fatshe';

  @override
  String get heading => 'Ntlha';

  @override
  String get squawk => 'Squawk';

  @override
  String get eta => 'ETA';

  @override
  String get timeToDestinationCaps => 'NAKO YA GO GOROGA';

  @override
  String get nmTravelled => 'nm e tsamailwe';

  @override
  String get nmToGo => 'nm e setse';

  @override
  String totalDistance(Object distance) {
    return 'Sekgala sotlhe $distance nm';
  }

  @override
  String get filedAltitude => 'Bogodimo jo bo kwadilweng';

  @override
  String get alternate => 'Boemafofane jo bongwe';

  @override
  String get aircraft => 'Sefofane';

  @override
  String get noRouteFiled => 'Ga go a romelwa tsela.';

  @override
  String noFlightMatchingOnline(Object query) {
    return 'Ga gona sefofane se se tshwanang le “$query” jaanong.';
  }

  @override
  String get airportsEyebrow => 'METAR · DITSELA · ATC';

  @override
  String get airportsTitle => 'Maemafofane';

  @override
  String get searchAirportHint => 'Senka ka leina la boemafofane kgotsa ICAO';

  @override
  String get typeThreeLetters =>
      'Kwala ditlhaka di le 3 bonnye o tobetse senka.';

  @override
  String noAirportsMatch(Object query) {
    return 'Ga gona maemafofane a a tshwanang le “$query”.';
  }

  @override
  String noAirportFound(Object icao) {
    return 'Ga go a bonwa boemafofane jwa $icao.';
  }

  @override
  String elevationFt(Object feet) {
    return 'Bogodimo $feet ft';
  }

  @override
  String get metar => 'METAR';

  @override
  String get noMetar => 'Ga gona METAR ya boemafofane jo.';

  @override
  String get metarFailed => 'Ga go a kgonega go tsenya METAR.';

  @override
  String get runways => 'Ditsela';

  @override
  String get onlineControllers => 'Balaodi ba ba leng teng';

  @override
  String get noAtcHere => 'Ga gona ATC fa jaanong.';

  @override
  String get atis => 'ATIS';

  @override
  String get frequenciesNavaids => 'Diforikwensi · Dithuso tsa tsela';

  @override
  String get eventsTitle => 'Ditiragatso';

  @override
  String noEventsOn(Object date) {
    return 'Ga gona ditiragatso ka $date.';
  }

  @override
  String eventFinished(Object range) {
    return '$range · e fedile';
  }

  @override
  String get previousWeek => 'Beke e e fetileng';

  @override
  String get nextWeek => 'Beke e e tlang';

  @override
  String get inProgressCaps => 'E TSWELETSE';

  @override
  String get noEventDetails => 'Ga go a phasaladiwa dintlha ka tiragalo e.';

  @override
  String get airportsCaption => 'Maemafofane';

  @override
  String get routesCaption => 'Ditsela';

  @override
  String get reminderChannelName => 'Dikgopotso tsa ditiragatso';

  @override
  String get reminderChannelDescription =>
      'Dikgopotso tsa ditiragatso tsa VATSIM le IVAO';

  @override
  String reminderBody(Object lead, Object time) {
    return 'E simolola mo $lead · $time';
  }

  @override
  String reminderSetFor(Object event) {
    return 'Kgopotso e beilwe ya $event';
  }

  @override
  String setReminderFor(Object event) {
    return 'Baya kgopotso ya $event';
  }

  @override
  String get remindMe => 'Nkgopotse';

  @override
  String reminderBeforeStart(Object lead) {
    return 'Kgopotso $lead pele e simolola';
  }

  @override
  String reminderConfirm(Object event, Object lead) {
    return 'Ke tla go gopotsa $lead pele ga $event.';
  }

  @override
  String get notificationsOffReminders =>
      'Dikitsiso di timilwe mo Sim Flights Tracker. Di letlelele mo dipaakanyong tsa founu go amogela dikgopotso.';

  @override
  String get remindMeCaps => 'NKGOPOTSE';

  @override
  String get reminderCaps => 'KGOPOTSO';

  @override
  String get eventStartsCaps => 'TSHIMOLOGO';

  @override
  String reminderTooSoon(Object lead) {
    return 'Tiragalo e e simolola mo nakong e e kwa tlase ga $lead, go bonako thata go ka baya kgopotso.';
  }

  @override
  String get beforeEventStarts => 'pele tiragalo e simolola';

  @override
  String get setReminder => 'Baya kgopotso';

  @override
  String get updateReminder => 'Fetola kgopotso';

  @override
  String get removeReminder => 'Tlosa kgopotso';

  @override
  String get unitMinCaps => 'METS';

  @override
  String get unitHourCaps => 'URA';

  @override
  String get unitHoursCaps => 'DIURA';

  @override
  String leadBefore(Object lead) {
    return '$lead pele';
  }

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuProfile => 'Profaele ya VATSIM';

  @override
  String get menuProfileSub => 'Profaele ya gago le difofane';

  @override
  String get menuStats => 'Dipalopalo tsa neteweke';

  @override
  String get menuStatsSub =>
      'Dikgamphani, maemafofane le difofane tse di kwa godimo jaanong';

  @override
  String get menuAirports => 'Senka Boemafofane';

  @override
  String get menuAirportsSub => 'METAR, ditsela le ATC e e leng teng';

  @override
  String get menuAlerts => 'Dikitsiso';

  @override
  String get menuAlertsSub => 'Ditemoso fa ATC e tsena';

  @override
  String get menuEvents => 'Ditiragatso';

  @override
  String get menuEventsSub => 'Se se diragalang mo neteweking';

  @override
  String get menuSettings => 'Dipaakanyo';

  @override
  String get menuSettingsSub => 'Neteweke, nako, ponagalo le loleme';

  @override
  String get menuFeature => 'Kopa tshegetso';

  @override
  String get menuFeatureSub => 'Mpolelela se ke tshwanetseng go se dira';

  @override
  String get menuAbout => 'Ka ga';

  @override
  String menuAboutSub(Object network) {
    return 'Sim Flights Tracker ya $network';
  }

  @override
  String get enjoyingSft => 'A o itumelela SFT? ';

  @override
  String get buyMeCoffee => 'Nthekele kofi';

  @override
  String get preferencesCaps => 'DIKGETHO';

  @override
  String get settingsTitle => 'Dipaakanyo';

  @override
  String get networkCaption => 'Neteweke';

  @override
  String get networkNoteVatsim =>
      'Difofane, balaodi, ditiragatso, ditemoso le mmepe di latela neteweke e.';

  @override
  String get networkNoteIvao =>
      'Difofane, balaodi, ditiragatso, ditemoso le mmepe di latela neteweke e. Go tsena ka VATSIM le diteishene tsa lentswe di fitlhilwe mo IVAO.';

  @override
  String get timesCaption => 'Dinako';

  @override
  String get zuluUtc => 'Zulu (UTC)';

  @override
  String get localTime => 'Ya selegae';

  @override
  String nowTime(Object time) {
    return 'Jaanong: $time';
  }

  @override
  String get appearanceCaption => 'Ponagalo';

  @override
  String get themeSystem => 'Ya founu';

  @override
  String get themeLight => 'Lesedi';

  @override
  String get themeDark => 'Lefifi';

  @override
  String get languageCaption => 'Loleme';

  @override
  String get languageSystem => 'Loleme lwa founu';

  @override
  String get vatsimAccount => 'Akhaonto ya VATSIM';

  @override
  String get notSignedIn => 'Ga o a tsena';

  @override
  String get signIn => 'Tsena';

  @override
  String cidValue(Object cid) {
    return 'CID $cid';
  }

  @override
  String get alertsCaption => 'Ditemoso';

  @override
  String get atcAlerts => 'Ditemoso tsa ATC';

  @override
  String get manage => 'Laola';

  @override
  String get feedbackCaps => 'MAIKUTLO';

  @override
  String get requestFeatureTitle => 'Kopa tshegetso';

  @override
  String get requestFeatureIntro =>
      'A o na le kakanyo ya tiro e ntšha kgotsa tokafatso ya app? Ntitsise!';

  @override
  String get emailOptional => 'Aterese ya imeile (ga e a tlhokega)';

  @override
  String get emailInvalid => 'Seo ga se lebege jaaka aterese ya imeile.';

  @override
  String get featureTitleHint => 'Leina la tshegetso';

  @override
  String get featureTitleRequired =>
      'Naya kakanyo ya gago leina le le khutshwane.';

  @override
  String get featureDescriptionHint =>
      'Tlhalosa tshegetso e o ratang go e bona mo app';

  @override
  String get featureDescriptionShort =>
      'Mpolelela go le gontsi (ditlhaka di le 10 bonnye).';

  @override
  String get contactConsent =>
      'Ke dumela gore modiri a ikgolaganye le nna ka kopo e.';

  @override
  String get sending => 'E a romelwa…';

  @override
  String get submit => 'Romela';

  @override
  String get requestSent => 'Ke a leboga! Kopo ya gago e rometswe.';

  @override
  String get aboutTitle => 'Ka ga';

  @override
  String get aboutBody1 =>
      'Sim Flights Tracker e latela difofane tse di leng mo dineteweking tsa VATSIM le IVAO, e dirisa tshedimosetso e e phatlalatseng ya tsone. Ke porojeke ya Node-Ninja e e neelwang mahala, e sa amogelwang ke VATSIM kgotsa IVAO.';

  @override
  String get aboutBody2 =>
      'Maina otlhe, matshwao le matshwao a kgwebo a batho ba bangwe, go akaretsa a dikgamphani tsa difofane, ke a beng ba one. A bontshiwa fela go naya tshedimosetso mme ga a kaye kamano, tshegetso kgotsa kamogelo go tswa go beng ba one. App e ga e amane le, ga e tshegediwe kgotsa go amogelwa ke kgamphani epe ya difofane kgotsa neteweke ya go fofa ka maitirelo.';

  @override
  String get privacyPolicy => 'Pholisi ya sephiri';

  @override
  String versionBuild(Object build, Object version) {
    return 'Kgatiso $version · kago $build';
  }

  @override
  String couldntOpen(Object url) {
    return 'Ga go a kgonega go bula $url';
  }

  @override
  String get tipJarCaps => 'SEKOTLOLO SA MPHO';

  @override
  String get supportTitle => 'Tshegetsa app';

  @override
  String get thankYouCaptain => 'Ke a leboga, Mokaptene';

  @override
  String get supportThanksBody =>
      'Tshegetso ya gago e tswelela go tsamaisa diseva le go tlisa ditiro tse dintšha. E raya go le gontsi.';

  @override
  String get supportIntro =>
      'A o itumelela Sim Flights Tracker? Kabelo e nnye e thusa go e boloka e le mahala e bile e tokafala. Go e naya dinaledi mo lebenkeleng go thusa le gone.';

  @override
  String get noSupportOptions => 'Ga gona ditsela tsa tshegetso jaanong.';

  @override
  String get storeUnavailable => 'Lebenkele ga le yo mo sedirisiweng se.';

  @override
  String get storeTimeout =>
      'Ga go a kgonega go fitlhelela Google Play. Netefatsa gore Play Store e tsentswe le gore o tsene.';

  @override
  String get paymentFailed =>
      'Tuelo ga e a atlega. Ka kopo leka gape moragonyana.';

  @override
  String get paymentsByGoogle =>
      'Dituelo di laolwa ke Google Play. Go busediwa madi, bona pholisi ya Google Play.';

  @override
  String get refundPolicy => 'Pholisi ya Google Play ya go busetsa madi';

  @override
  String get vatsimProfileCaps => 'PROFAELE YA VATSIM';

  @override
  String get signInWithVatsim => 'Tsena ka VATSIM';

  @override
  String get profileSignInIntro =>
      'Bona diura tsa gago, histori ya go fofa le ya go laola.';

  @override
  String get starting => 'E a simolola…';

  @override
  String get pilotRating => 'Mofofisi';

  @override
  String get controllerRating => 'Molaodi';

  @override
  String get flightHistory => 'Histori ya go fofa';

  @override
  String get controlHistory => 'Histori ya go laola';

  @override
  String get nothingYet => 'Ga go sepe fa.';

  @override
  String get signOutVatsim => 'Tswa mo VATSIM';

  @override
  String get pilotHours => 'Diura tsa go fofa';

  @override
  String get atcHours => 'Diura tsa go laola';

  @override
  String get supHours => 'Diura tsa SUP';

  @override
  String get onlineNow => 'E le teng';

  @override
  String get signInCancelled =>
      'Go tsena ka VATSIM go khanseletswe kgotsa ga go a atlega.';

  @override
  String get signInStartFailed =>
      'Ga go a kgonega go simolola go tsena ka VATSIM. Ka kopo leka gape moragonyana.';

  @override
  String get statsTitle => 'Dipalopalo';

  @override
  String get pilots => 'Bafofisi';

  @override
  String get controllers => 'Balaodi';

  @override
  String get observers => 'Balekodi';

  @override
  String get atcOnlineCaps => 'ATC E E LENG TENG';

  @override
  String get topAirlinesCaps => 'DIKGAMPHANI TSE DI KWA GODIMO';

  @override
  String mostFromTo(Object from, Object to) {
    return 'Bontsi go tswa $from · bontsi go ya $to';
  }

  @override
  String get busiestAirportsCaps => 'MAEMAFOFANE A A TLHAKANETSENG';

  @override
  String get mostUsedAircraftCaps => 'DIFOFANE TSE DI DIRISIWANG THATA';

  @override
  String aircraftShareNote(Object total) {
    return 'Seabe mo difofaneng di le $total tse di kwadileng mofuta wa sefofane';
  }

  @override
  String depArr(Object arr, Object dep) {
    return '$dep tloga · $arr goroga';
  }

  @override
  String get departures => 'Go tloga';

  @override
  String get arrivals => 'Go goroga';

  @override
  String get pushNotificationsCaps => 'DIKITSISO';

  @override
  String alertsIntro(Object max) {
    return 'Amogela kitsiso fa molaodi a tsena kwa boemafofaneng kgotsa karolong e o e latelang. Go fitlha ditemoso di le $max.';
  }

  @override
  String get turnOnAlerts => 'Tshuba ditemoso';

  @override
  String get noAlertsYet =>
      'Ga go ise go nne le ditemoso. Tsenya nngwe ya boemafofane jwa gago kgotsa karolo e o e ratang.';

  @override
  String get addAtcAlert => 'Tsenya temoso ya ATC';

  @override
  String get removeAlert => 'Tlosa temoso';

  @override
  String get pickArea => 'Tlhopha karolo mo lenaneong.';

  @override
  String get invalidAirport => 'Kwala khoutu e e siameng ya ICAO, sk. EGLL.';

  @override
  String get newAtcAlert => 'Temoso e ntšha ya ATC';

  @override
  String get airportTab => 'Boemafofane';

  @override
  String get areaTab => 'Karolo (CTR)';

  @override
  String get airportIcaoHint => 'ICAO ya boemafofane, sk. EGLL';

  @override
  String get alertCodeNote =>
      'Dirisa khoutu e balaodi ba e dirisang mo leineng la pitso (maemafofane mangwe a USA a dirisa khoutu ya FAA, sk. JFK_TWR).';

  @override
  String get searchAreaHint => 'Senka karolo, sk. London kgotsa EGTT';

  @override
  String get creating => 'E a dirwa…';

  @override
  String get createAlert => 'Dira temoso';

  @override
  String get notificationsOffAlerts =>
      'Dikitsiso di timilwe mo Sim Flights Tracker. Di letlelele mo dipaakanyong tsa founu go amogela ditemoso tsa ATC.';

  @override
  String get pushTokenFailed =>
      'Ga go a kgonega go bona token go tswa Firebase. Ka kopo leka gape.';

  @override
  String get registerFailed =>
      'Ga go a kgonega go kwadisa sedirisiwa se go amogela ditemoso. Ka kopo leka gape moragonyana.';

  @override
  String get turnOnAlertsFirst => 'Tshuba ditemoso pele.';

  @override
  String maxAlertsReached(Object max) {
    return 'O ka nna le ditemoso di le $max. Tlosa nngwe go tsenya e nngwe.';
  }

  @override
  String alertExists(Object callsign) {
    return 'O setse o na le temoso ya $callsign.';
  }

  @override
  String get airlineDetailsCaps => 'KGAMPHANI YA DIFOFANE';

  @override
  String get callsignLabel => 'Leina la pitso';

  @override
  String get countryLabel => 'Naga';

  @override
  String get icaoLabel => 'ICAO';

  @override
  String get iataLabel => 'IATA';

  @override
  String get virtualAirline => 'Kgamphani ya maitirelo';

  @override
  String get noAirlineDetails =>
      'Ga gona dintlha tsa kgamphani ya sefofane se.';

  @override
  String observedAt(Object time) {
    return 'E lebeletswe ka $time';
  }

  @override
  String get navaids => 'Dithuso tsa tsela';

  @override
  String get atisInformation => 'Tshedimosetso';

  @override
  String get errorOffline =>
      'Ga go kgonege go fitlhelela seva. Lekola kgokagano ya gago.';

  @override
  String get errorTimeout => 'Seva e tsere lobaka lo lo leele go araba.';

  @override
  String get errorRefused =>
      'Seva e ganne kopo e (netefatso ya app ga e a atlega).';

  @override
  String errorServer(Object code) {
    return 'Phoso ya seva ($code).';
  }

  @override
  String get errorGeneric => 'Go na le se se senyegileng. Ka kopo leka gape.';

  @override
  String get errorAlertsRefused => 'Seva ya dikitsiso e ganne kopo.';

  @override
  String get loaderText => 'Ema gannyane';

  @override
  String get tipTitle => 'Tobetsa go batlisisa';

  @override
  String get tipFlightDetails =>
      'Tobetsa nomoro ya sefofane go bona khampani ya difofane, kgotsa boemafofane go bona maemo a bosa, ditselana tsa go fofa le ATC e e mo inthaneteng.';

  @override
  String get tipAirline => 'Khampani ya difofane';

  @override
  String get tipDeparture => 'Boemafofane jwa go tloga';

  @override
  String get tipArrival => 'Boemafofane jwa go goroga';

  @override
  String get gotIt => 'Ke tlhalogantse';

  @override
  String get showTips => 'Bontsha dikgakololo';

  @override
  String get showTipsSub => 'Dikgakololo fa o bula sekirini la ntlha';

  @override
  String get errTitleOffline => 'Ga o a golagana';

  @override
  String get errTitleTimeout => 'Seva e tsaya nako e telele';

  @override
  String get errTitleServer => 'Go na le phoso ka fa go rona';

  @override
  String get errTitleGeneric => 'Ga go a kgonega go tsenya se';

  @override
  String flightGoneTitle(Object callsign) {
    return '$callsign o tlogile mo neteweke';
  }

  @override
  String get flightGoneMessage =>
      'Mokgweetsi o kgaogile kgotsa sefofane se fetile, ka jalo ga go tlhole go na le data ya jaanong.';

  @override
  String get backToFlights => 'Boela kwa difofaneng';

  @override
  String get viewDetails => 'Bona dintlha';

  @override
  String get cruiseSpeed => 'Lebelo la go fofa';

  @override
  String get remarksCaps => 'Dikakgelo';

  @override
  String get duration => 'Paka';

  @override
  String get aircraftTracked => 'Difofane tse di latetsweng';

  @override
  String get aircraftSeen => 'Difofane tse di bonweng';

  @override
  String get squawksAssigned => 'Di-squawk tse di abilweng';

  @override
  String get noticeEyebrow => 'NOTAM · KITSISO';

  @override
  String get serviceNotice => 'KITSISO SA TIRELO';

  @override
  String get dismissNotice => 'Tlosa kitsiso';

  @override
  String get expandNotice => 'Bontsha kitsiso yotlhe';

  @override
  String get collapseNotice => 'Phutha kitsiso';

  @override
  String get offlineMessage =>
      'Tlhola Wi-Fi kgotsa data ya selefounu. App e tla tswelela ka bo yona fa o boela mo inthaneteng.';

  @override
  String get waitingForConnection => 'E emetse kgokagano…';

  @override
  String get noMatchesTitle => 'Ga go na dipoelo';

  @override
  String get backToTheSkies => 'Boela kwa loaping';

  @override
  String get boardingPassCaps => 'KARATA YA GO PALAMA';

  @override
  String get firstClassCaps => 'SETLHOPHA SA NTLHA';

  @override
  String get passFrom => 'GO TSWA';

  @override
  String get passTo => 'GO YA';

  @override
  String get passFlight => 'Sefofane';

  @override
  String get passDate => 'Letlha';

  @override
  String get passSeat => 'Setulo';

  @override
  String get passGate => 'Kgoro';

  @override
  String get passCoffee => 'Kofi ya badiri';

  @override
  String get yourFlightCaps => 'SEFOFANE SA GAGO';

  @override
  String get yourFlight => 'Sefofane sa gago';

  @override
  String get allFlightsCaps => 'DIFOFANE TSOTLHE';

  @override
  String get youTag => 'WENA';

  @override
  String get you => 'Wena';

  @override
  String connectedAs(Object cid) {
    return 'O golagane jaaka $cid';
  }

  @override
  String get timeLeft => 'Nako e e setseng';

  @override
  String get distanceToGo => 'E e setseng';

  @override
  String get statLeft => 'E SETSE';

  @override
  String get destinationAtc => 'ATC ya kwa o yang';

  @override
  String get noAtcOnline => 'Ga go ope';

  @override
  String get showOnMap => 'Bontsha mo mmapeng';

  @override
  String get goToMyFlight => 'Ya kwa sefofaneng sa me';

  @override
  String get runwayClosed => 'E tswetswe';

  @override
  String get eventModeLive => 'MOKGWA WA TIRAGALO · JAANONG';

  @override
  String get viewOnMap => 'Bona mo mmapeng';

  @override
  String get exitEventMode => 'Tswa';

  @override
  String get eventTrafficOnly => 'Bontsha sephatlo sa tiragalo fela';

  @override
  String get eventTag => 'TIRAGALO';

  @override
  String get eventFlightsLabel => 'difofane';

  @override
  String get eventAirportsLabel => 'maemelafofane';

  @override
  String get tabEvents => 'Ditiragalo';

  @override
  String get closeLabel => 'Tswala';

  @override
  String get fullDetails => 'Dintlha tsotlhe';

  @override
  String get follow => 'Latela';

  @override
  String get following => 'E a latela';

  @override
  String get layerSectors => 'Dikarolo';

  @override
  String get layerTracks => 'Ditsela';

  @override
  String get layerBoundaries => 'Melelwane ya boemelafofane';

  @override
  String get layerRings => 'Dikgole tsa katamelo';

  @override
  String get layerTraffic => 'Sephethephethe';

  @override
  String get zoomIn => 'Godisa';

  @override
  String get zoomOut => 'Nyenyefatsa';

  @override
  String get searchMapHint => 'Sefofane, boemelafofane, karolo';

  @override
  String inViewCount(String count) {
    return 'Tse di bonalang $count';
  }

  @override
  String get atcShort => 'ATC';

  @override
  String get distanceLabel => 'Sekgala';

  @override
  String get pilotLabel => 'Mokgweetsi';

  @override
  String get altitudeProfile => 'Boemo jwa bogodimo';

  @override
  String get routeCaption => 'Tsela';

  @override
  String get atcAlongRoute => 'ATC mo tseleng';

  @override
  String get flightPlanCaption => 'Leano la sefofane';

  @override
  String get aircraftLabel => 'Sefofane';

  @override
  String nothingMatches(String query) {
    return 'Ga go na sepe se se tshwanang le “$query”.';
  }

  @override
  String get liveNetworkTitle => 'Neteweke e e tshelang';

  @override
  String get searchEverythingHint =>
      'Batla sefofane, boemelafofane kgotsa molaodi';

  @override
  String get controllersLabel => 'Balaodi';

  @override
  String get observersLabel => 'Badisa';

  @override
  String get openMap => 'Bula mmapa';

  @override
  String get busiestAirports => 'Maemelafofane a a tshwaregileng · metsamao';

  @override
  String get allEvents => 'Ditiragalo tsotlhe';

  @override
  String get noUpcomingEvents => 'Ga go na ditiragalo tse di tlang.';

  @override
  String eventUntil(String time) {
    return 'Jaanong · go fitlha $time';
  }

  @override
  String get liveTag => 'E A TSHELA';

  @override
  String get atcByType => 'ATC mo inthaneteng ka mofuta';

  @override
  String get searchFlightsTableHint =>
      'Batla leina la sefofane, boemelafofane kgotsa mofuta';

  @override
  String pilotsCount(String count) {
    return 'BAKGWEETSI $count';
  }

  @override
  String get filterAll => 'Tsotlhe';

  @override
  String get filterArriving => 'E a goroga';

  @override
  String get filterAny => 'Epe';

  @override
  String get filterAirliner => 'Sefofane sa bapagami';

  @override
  String get filterGa => 'GA';

  @override
  String get filterHelicopter => 'Helikopotara';

  @override
  String get airportFilterHint => 'ICAO, sk. EGLL';

  @override
  String get phaseCaption => 'Karolo';

  @override
  String get aircraftCaption => 'Sefofane';

  @override
  String get airportCaption => 'Boemelafofane';

  @override
  String get colCallsign => 'Leina';

  @override
  String get colRoute => 'Tsela';

  @override
  String get colType => 'Mofuta';

  @override
  String get colAlt => 'Bog.';

  @override
  String get colGs => 'GS';

  @override
  String get colProgress => 'Tswelelopele';

  @override
  String get colFlight => 'Sefofane';

  @override
  String get colFrom => 'Go tswa';

  @override
  String get colTo => 'Go ya';

  @override
  String get colStatus => 'Maemo';

  @override
  String get ratingLabel => 'Boemo';

  @override
  String get onlineFor => 'E mo inthaneteng';

  @override
  String get trafficInArea => 'Sephethephethe mo kgaolong';

  @override
  String get statusLanded => 'E fitlhile';

  @override
  String get statusFinal => 'Ya bofelo';

  @override
  String get statusApproach => 'Katamelo';

  @override
  String get statusDescending => 'E a fologa';

  @override
  String get statusNotDeparted => 'Ga e a tloga';

  @override
  String get statusAtGate => 'Kwa kgorong';

  @override
  String get statusTaxiing => 'E a tsamaya mo fatshe';

  @override
  String get statusDeparted => 'E tlogile';

  @override
  String get liveCaps => 'E A TSHELA';

  @override
  String get nowCaps => 'JAANONG';

  @override
  String get noArrivalsNow => 'Ga go na tse di gorogang gone jaanong.';

  @override
  String get noDeparturesNow => 'Ga go na tse di tlogang gone jaanong.';

  @override
  String get boardNoteArrivals =>
      'Dinako di fopholediwa go tswa mo boemong le lebelo la sefofane.';

  @override
  String get boardNoteDepartures =>
      'Maemo a tswa mo boemong le lebelong la sefofane. Dinako tsa bakgweetsi ga di yo mo tshedimosetsong.';

  @override
  String atcOnlineCount(int count) {
    return 'ATC mo inthaneteng · $count';
  }

  @override
  String totalCount(int count) {
    return '$count tsotlhe';
  }

  @override
  String get onTheGround => 'Go dikologa boemelafofane';

  @override
  String get noEventsForFilter => 'Ga go na ditiragalo tse di ka bontshiwang.';

  @override
  String eyebrowUpcoming(String network, int count) {
    return '$network · $count TSE DI TLANG';
  }

  @override
  String get filterToday => 'Gompieno';

  @override
  String get filterThisWeek => 'Beke eno';

  @override
  String get filterReminders => 'Dikgopotso';

  @override
  String get todayCaps => 'Gompieno';

  @override
  String get aboutCaption => 'Ka ga';

  @override
  String flightsNow(int count) {
    return 'difofane di le $count jaanong';
  }

  @override
  String get happeningNow => 'E diragala jaanong';

  @override
  String get startsIn => 'E simolola mo go';

  @override
  String get startsLabel => 'E simolola';

  @override
  String get endsLabel => 'E fela';

  @override
  String get eventFlights => 'Difofane tsa tiragalo';

  @override
  String get atcOnlineLabel => 'ATC mo inthaneteng';

  @override
  String get showEventOnMap => 'Bontsha tiragalo mo mmapeng';

  @override
  String eventTrafficCount(int count) {
    return 'Sephethephethe sa tiragalo · difofane di le $count';
  }

  @override
  String get menuGroupYou => 'Wena';

  @override
  String get menuGroupApp => 'Tiriso';

  @override
  String get menuGroupMore => 'Tse dingwe';

  @override
  String get menuSupport => 'Tshegetsa tiriso';

  @override
  String get themeLabel => 'Setaele';

  @override
  String get themeLabelSub => 'Tsamaiso e latela thulaganyo ya tablet ya gago';

  @override
  String get themeSystemTablet => 'Tsamaiso';

  @override
  String get mapStyleLabel => 'Setaele sa mmapa';

  @override
  String get mapStyleSub =>
      'Latela setaele sa tiriso, kgotsa mmapa o nne lefifi';

  @override
  String get mapStyleMatch => 'Latela setaele';

  @override
  String get mapStyleDark => 'Lefifi ka metlha';

  @override
  String get dataCaption => 'Tshedimosetso';

  @override
  String get timesSub => 'Ka fa dinako di bontshiwang ka gone';

  @override
  String get languageSub => 'Dipuo tsa sedirisiwa pele, morago Seesimane';

  @override
  String get languageDevice => 'Puo ya sedirisiwa';

  @override
  String eventTimeLeft(String time) {
    return '$time e e setseng';
  }

  @override
  String get tabOnline => 'Ba leng teng';

  @override
  String get tabBooked => 'Ba beeleditswe';

  @override
  String eyebrowBookedToday(String count, String network) {
    return '$network · $count BA BEELEDITSWE GOMPIENO';
  }

  @override
  String get searchBookingsHint =>
      'Batla khoutu ya kgaolo kgotsa ICAO ya boemafofane';

  @override
  String get dayToday => 'Gompieno';

  @override
  String get bookedNext2Hours => 'Diura di le 2 tse di tlang';

  @override
  String get bookedLaterToday => 'Moragonyana gompieno';

  @override
  String get bookingOnlineNow => 'O teng jaanong';

  @override
  String get bookingNotOnlineYet => 'Ga a ise a tsene';

  @override
  String bookingStartsIn(String time) {
    return 'mo go $time';
  }

  @override
  String get bookingTagEvent => 'Tiragalo';

  @override
  String get bookingTagTraining => 'Katiso';

  @override
  String get bookingTagExam => 'Tlhatlhobo';

  @override
  String get bookingsFootnote =>
      'Tobetsa tshipi go amogela kitsiso fa maemo ao a tsena tota. Dibeelelo di tswa kwa VATSIM ATC Bookings.';

  @override
  String get noBookingsDay => 'Ga go na ATC e e beeleditsweng letsatsi leno.';

  @override
  String noBookingsMatch(String query) {
    return 'Ga go na dibeelelo tse di tsamaisanang le $query.';
  }

  @override
  String get bookedToday => 'Ba beeleditswe gompieno';

  @override
  String get allBookings => 'Dibeelelo tsotlhe';

  @override
  String get noBookingsHere => 'Ga go na ATC e e beeleditsweng fa gompieno.';

  @override
  String bookedBy(String cid) {
    return 'e beeleditswe ke $cid';
  }

  @override
  String get bookingAlertBell => 'Ntlhagisa fa maemo a a tsena';

  @override
  String bookingAlertSet(String callsign) {
    return 'O tla amogela kitsiso fa $callsign a tsena.';
  }

  @override
  String bookedTimelineLabel(String airport) {
    return 'Dibeelelo tsa ATC tsa gompieno kwa $airport';
  }

  @override
  String get timelineNow => 'JAANONG';

  @override
  String get filtersLabel => 'Ditlhotlhi';

  @override
  String filtersActive(String count) {
    return 'Ditlhotlhi, $count di dira';
  }

  @override
  String get filterAirliners => 'Difofane tsa dikompone';

  @override
  String get filterLightGa => 'GA e potlana';

  @override
  String get filterHelis => 'Dihelikopotara';

  @override
  String get phaseOnGround => 'Mo fatshe';

  @override
  String get phaseClimbing => 'E a tlhatlogela';

  @override
  String get phaseCruising => 'E fofa ka thelelo';

  @override
  String get phaseDescending => 'E a fologa';

  @override
  String get groundShort => 'GND';

  @override
  String levelAndAbove(String level) {
    return '$level le go feta';
  }

  @override
  String levelBelow(String level) {
    return 'Ka fa tlase ga $level';
  }

  @override
  String removeFilter(String name) {
    return 'Tlosa setlhotlhi $name';
  }

  @override
  String filterShownOf(String total) {
    return 'go tswa mo go $total tse di bontshiwang';
  }

  @override
  String get filterMapTitle => 'Tlhotlha mmepe';

  @override
  String get filterResetAll => 'Busetsa tsotlhe';

  @override
  String get filterPresets => 'TSE DI BOLOKILWENG';

  @override
  String get filterWhatToShow => 'SE SE BONTSHIWANG';

  @override
  String get filterAircraftType => 'MOFUTA WA SEFOFANE';

  @override
  String get flyingNow => 'Tse di fofang jaanong';

  @override
  String get filterTypeHint => 'Tsenya mofuta, sk. A320 kgotsa B738';

  @override
  String nothingFlyingMatches(String query) {
    return 'Ga go sepe se se fofang se se tshwanang le $query';
  }

  @override
  String filterAddCode(String code) {
    return 'Tsenya $code';
  }

  @override
  String get filterAirline => 'KOMPONE YA DIFOFANE';

  @override
  String get filterAirlineHint => 'Tsenya kompone, sk. SAA kgotsa UAE';

  @override
  String get filterAltitude => 'BOGODIMO';

  @override
  String get filterPhase => 'KGATO YA LOFOFO';

  @override
  String get filterAlsoOnMap => 'GAPE MO MMEPENG';

  @override
  String get filterAtcLayer => 'Dikarolo tsa ATC le maemafofane';

  @override
  String get filterAtcLayerNote =>
      'Di-FIR tse di nang le batho, didikologo tsa approach, dikhutlo tsa tora';

  @override
  String get filterFade => 'Fifatsa difofane tse dingwe';

  @override
  String get filterFadeNote =>
      'Bontsha difofane tse di tlhotlhilweng jaaka dikhutlo tse di fifetseng go na le go di fitlha';

  @override
  String get presetNameHint => 'Leina la se se bolokilweng';

  @override
  String get saveLabel => 'Boloka';

  @override
  String get filterSavePreset => 'Boloka jaaka setlhotlhi';

  @override
  String filterShowFlights(String count) {
    return 'Bontsha maeto a le $count';
  }

  @override
  String deletePreset(String name) {
    return 'Phimola $name';
  }

  @override
  String get worldView => 'Lefatshe lotlhe';

  @override
  String get flatMap => 'Mmapa o o phaphathi';

  @override
  String get pilotsLower => 'bakgweetsi';

  @override
  String get facingYou => 'tse di go lebileng';

  @override
  String get globeHint => 'Gogela go dikologa · tsholetsa ka menwana go godisa';

  @override
  String get spinWest => 'Dikolosa go ya bophirima';

  @override
  String get spinEast => 'Dikolosa go ya botlhaba';

  @override
  String get dayNight => 'Motshegare / bosigo';

  @override
  String get staffedFir => 'FIR e e laolwang';

  @override
  String get regionEurope => 'Yuropa';

  @override
  String get regionAfrica => 'Aforika';

  @override
  String get regionAsia => 'Asia';

  @override
  String get regionOceania => 'Oseania';

  @override
  String get regionNorthAmerica => 'Amerika Bokone';

  @override
  String get regionSouthAmerica => 'Amerika Borwa';

  @override
  String get regionAtlantic => 'Lewatle la Atlantic';

  @override
  String get regionPacific => 'Lewatle la Pacific';

  @override
  String get regionIndianOcean => 'Lewatle la India';

  @override
  String get regionArctic => 'Arctic';

  @override
  String get regionAntarctica => 'Antarctica';

  @override
  String worldViewGlobeLabel(String count) {
    return 'Lefatshe le le bontshang mafofa a $count a a gona jaanong. Gogela go dikologa.';
  }

  @override
  String get atcHidden => 'ATC e fitlhilwe';

  @override
  String get showAtcAgain =>
      'ATC e fitlhilwe. Bontsha gape dikarolo tsa ATC le maemafofane';
}
