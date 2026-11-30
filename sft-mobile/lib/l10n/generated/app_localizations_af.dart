// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Afrikaans (`af`).
class AppLocalizationsAf extends AppLocalizations {
  AppLocalizationsAf([String locale = 'af']) : super(locale);

  @override
  String get tabHome => 'Tuis';

  @override
  String get tabControl => 'Beheer';

  @override
  String get tabFlights => 'Vlugte';

  @override
  String get tabMap => 'Kaart';

  @override
  String get tabMenu => 'Kieslys';

  @override
  String get back => 'Terug';

  @override
  String get tryAgain => 'Probeer weer';

  @override
  String get viewMore => 'Bekyk meer';

  @override
  String get loading => 'Laai tans…';

  @override
  String get remove => 'Verwyder';

  @override
  String get done => 'Klaar';

  @override
  String get details => 'Besonderhede';

  @override
  String get appNameCaps => 'SIM FLIGHTS TRACKER';

  @override
  String get agoJustNow => 'sopas';

  @override
  String agoSeconds(Object seconds) {
    return '$seconds s gelede';
  }

  @override
  String agoMinutes(Object minutes) {
    return '$minutes min gelede';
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
    return '$minutes min';
  }

  @override
  String leadHours(Object hours) {
    return '$hours h';
  }

  @override
  String eyebrowOnline(Object count, Object network) {
    return '$network · $count AANLYN';
  }

  @override
  String eyebrowAirborne(Object count, Object network) {
    return '$network · $count IN DIE LUG';
  }

  @override
  String eyebrowUpdated(Object ago, Object network) {
    return '$network · OPGEDATEER $ago';
  }

  @override
  String liveNetwork(Object network) {
    return 'LEWENDIG · $network';
  }

  @override
  String connectingNetwork(Object network) {
    return 'KOPPEL TANS · $network';
  }

  @override
  String lastUpdate(Object ago) {
    return 'LAASTE OPDATERING $ago';
  }

  @override
  String get pilotsInTheAir => 'vlieëniers\nin die lug';

  @override
  String get controllersLower => 'beheerders';

  @override
  String get observersLower => 'waarnemers';

  @override
  String get sectionEvents => 'Gebeure';

  @override
  String get sectionFlights => 'Vlugte';

  @override
  String get noFlightsOnline => 'Geen vlugte is nou aanlyn nie.';

  @override
  String get controlTitle => 'Beheer';

  @override
  String get searchAtcHint => 'Soek area-kode of lughawe-ICAO';

  @override
  String get noControllersOnline => 'Geen beheerders aanlyn nie.';

  @override
  String noPositionsMatch(Object query) {
    return 'Geen posisies pas by “$query” nie.';
  }

  @override
  String get noFurtherDetails =>
      'Geen verdere besonderhede vir hierdie posisie nie.';

  @override
  String get controllerLabel => 'Beheerder';

  @override
  String get onlineSince => 'Aanlyn sedert';

  @override
  String get controllerInfo => 'Beheerder-inligting';

  @override
  String get facilityDelivery => 'Delivery';

  @override
  String get facilityGround => 'Grond';

  @override
  String get facilityTower => 'Toring';

  @override
  String get facilityApproach => 'Benadering';

  @override
  String get facilityDeparture => 'Vertrek';

  @override
  String get facilityCenter => 'Area';

  @override
  String get facilityService => 'Vlugdiens';

  @override
  String get facilityObserver => 'Waarnemer';

  @override
  String get facilityOther => 'Ander';

  @override
  String get phaseBoarding => 'Instap';

  @override
  String get phaseCircuits => 'Sirkels';

  @override
  String get phaseDeparting => 'Vertrek';

  @override
  String get phaseEnRoute => 'Oppad';

  @override
  String get phaseArriving => 'Arriveer binnekort';

  @override
  String get phaseArrived => 'Gearriveer';

  @override
  String get phaseUnknown => 'Onbekend';

  @override
  String get flightsTitle => 'Vlugte';

  @override
  String get searchFlightHint => 'Soek met vlugnommer';

  @override
  String noFlightsMatch(Object query) {
    return 'Geen vlugte pas by “$query” nie.';
  }

  @override
  String get noFlightPlan => 'Geen vlugplan';

  @override
  String get statAlt => 'HGT';

  @override
  String get statGs => 'GS';

  @override
  String get statHdg => 'KRS';

  @override
  String flightGone(Object callsign) {
    return '$callsign is nie meer aan die netwerk gekoppel nie.';
  }

  @override
  String get crewCaptain => 'KAPT';

  @override
  String get crewCompany => 'MPY';

  @override
  String get crewAircraft => 'VLT';

  @override
  String get unknownPilot => 'Onbekende vlieënier';

  @override
  String get pilotInCommand => 'Gesagvoerder';

  @override
  String get unknownAircraft => 'Onbekende vliegtuig';

  @override
  String enginesCount(Object count) {
    return '$count enjins';
  }

  @override
  String get flightPlanCaps => 'VLUGPLAN';

  @override
  String get noFlightPlanFiled => 'Nog geen vlugplan ingedien nie.';

  @override
  String get altitude => 'Hoogte';

  @override
  String get speed => 'Spoed';

  @override
  String get groundSpeedShort => 'Grondspoed';

  @override
  String get heading => 'Koers';

  @override
  String get squawk => 'Squawk';

  @override
  String get eta => 'ETA';

  @override
  String get timeToDestinationCaps => 'TYD TOT BESTEMMING';

  @override
  String get nmTravelled => 'nm afgelê';

  @override
  String get nmToGo => 'nm oor';

  @override
  String totalDistance(Object distance) {
    return 'Totale afstand $distance nm';
  }

  @override
  String get filedAltitude => 'Ingediende hoogte';

  @override
  String get alternate => 'Uitwyk';

  @override
  String get aircraft => 'Vliegtuig';

  @override
  String get noRouteFiled => 'Geen roete ingedien nie.';

  @override
  String noFlightMatchingOnline(Object query) {
    return 'Geen vlug wat by “$query” pas, is aanlyn nie.';
  }

  @override
  String get airportsEyebrow => 'METAR · AANLOOPBANE · ATC';

  @override
  String get airportsTitle => 'Lughawens';

  @override
  String get searchAirportHint => 'Soek met lughawe-naam of ICAO';

  @override
  String get typeThreeLetters => 'Tik ten minste 3 letters en druk soek.';

  @override
  String noAirportsMatch(Object query) {
    return 'Geen lughawens pas by “$query” nie.';
  }

  @override
  String noAirportFound(Object icao) {
    return 'Geen lughawe vir $icao gevind nie.';
  }

  @override
  String elevationFt(Object feet) {
    return 'Hoogte $feet vt';
  }

  @override
  String get metar => 'METAR';

  @override
  String get noMetar => 'Geen METAR vir hierdie lughawe beskikbaar nie.';

  @override
  String get metarFailed => 'Kon nie die METAR laai nie.';

  @override
  String get runways => 'Aanloopbane';

  @override
  String get onlineControllers => 'Aanlyn beheerders';

  @override
  String get noAtcHere => 'Geen ATC is nou hier aanlyn nie.';

  @override
  String get atis => 'ATIS';

  @override
  String get frequenciesNavaids => 'Frekwensies · Navigasiehulpmiddels';

  @override
  String get eventsTitle => 'Gebeure';

  @override
  String noEventsOn(Object date) {
    return 'Geen gebeure op $date nie.';
  }

  @override
  String eventFinished(Object range) {
    return '$range · verby';
  }

  @override
  String get previousWeek => 'Vorige week';

  @override
  String get nextWeek => 'Volgende week';

  @override
  String get inProgressCaps => 'AAN DIE GANG';

  @override
  String get noEventDetails =>
      'Geen besonderhede vir hierdie gebeurtenis gepubliseer nie.';

  @override
  String get airportsCaption => 'Lughawens';

  @override
  String get routesCaption => 'Roetes';

  @override
  String get reminderChannelName => 'Gebeurtenisherinneringe';

  @override
  String get reminderChannelDescription =>
      'Herinneringe vir VATSIM- en IVAO-gebeure wat jy volg';

  @override
  String reminderBody(Object lead, Object time) {
    return 'Begin oor $lead · $time';
  }

  @override
  String reminderSetFor(Object event) {
    return 'Herinnering gestel vir $event';
  }

  @override
  String setReminderFor(Object event) {
    return 'Stel ’n herinnering vir $event';
  }

  @override
  String get remindMe => 'Herinner my';

  @override
  String reminderBeforeStart(Object lead) {
    return 'Herinnering $lead voor die begin';
  }

  @override
  String reminderConfirm(Object event, Object lead) {
    return 'Ek sal jou $lead voor $event herinner.';
  }

  @override
  String get notificationsOffReminders =>
      'Kennisgewings is afgeskakel vir Sim Flights Tracker. Laat dit toe in jou foon se instellings om herinneringe te kry.';

  @override
  String get remindMeCaps => 'HERINNER MY';

  @override
  String get reminderCaps => 'HERINNERING';

  @override
  String get eventStartsCaps => 'BEGIN';

  @override
  String reminderTooSoon(Object lead) {
    return 'Hierdie gebeurtenis begin oor minder as $lead, te gou vir ’n herinnering.';
  }

  @override
  String get beforeEventStarts => 'voor die gebeurtenis begin';

  @override
  String get setReminder => 'Stel herinnering';

  @override
  String get updateReminder => 'Werk herinnering by';

  @override
  String get removeReminder => 'Verwyder herinnering';

  @override
  String get unitMinCaps => 'MIN';

  @override
  String get unitHourCaps => 'UUR';

  @override
  String get unitHoursCaps => 'UUR';

  @override
  String leadBefore(Object lead) {
    return '$lead voor';
  }

  @override
  String get menuTitle => 'Kieslys';

  @override
  String get menuProfile => 'VATSIM-profiel';

  @override
  String get menuProfileSub => 'Jou profiel en vlugte';

  @override
  String get menuStats => 'Netwerkstatistiek';

  @override
  String get menuStatsSub => 'Top lugrederye, lughawens en vliegtuie nou';

  @override
  String get menuAirports => 'Soek ’n lughawe';

  @override
  String get menuAirportsSub => 'METAR, aanloopbane en aanlyn ATC';

  @override
  String get menuAlerts => 'Kennisgewings';

  @override
  String get menuAlertsSub => 'Waarskuwings wanneer ATC aanlyn kom';

  @override
  String get menuEvents => 'Gebeure';

  @override
  String get menuEventsSub => 'Wat op die netwerk aangaan';

  @override
  String get menuSettings => 'Instellings';

  @override
  String get menuSettingsSub => 'Netwerk, tyd, voorkoms en taal';

  @override
  String get menuFeature => 'Versoek ’n funksie';

  @override
  String get menuFeatureSub => 'Sê vir my wat om volgende te bou';

  @override
  String get menuAbout => 'Oor';

  @override
  String menuAboutSub(Object network) {
    return 'Sim Flights Tracker vir $network';
  }

  @override
  String get enjoyingSft => 'Geniet jy SFT? ';

  @override
  String get buyMeCoffee => 'Koop vir my ’n koffie';

  @override
  String get preferencesCaps => 'VOORKEURE';

  @override
  String get settingsTitle => 'Instellings';

  @override
  String get networkCaption => 'Netwerk';

  @override
  String get networkNoteVatsim =>
      'Vlugte, beheerders, gebeure, waarskuwings en die kaart volg hierdie netwerk.';

  @override
  String get networkNoteIvao =>
      'Vlugte, beheerders, gebeure, waarskuwings en die kaart volg hierdie netwerk. VATSIM-aanmelding en stemstasies word op IVAO versteek.';

  @override
  String get timesCaption => 'Tye';

  @override
  String get zuluUtc => 'Zulu (UTC)';

  @override
  String get localTime => 'Plaaslik';

  @override
  String nowTime(Object time) {
    return 'Nou: $time';
  }

  @override
  String get appearanceCaption => 'Voorkoms';

  @override
  String get themeSystem => 'Foon se instelling';

  @override
  String get themeLight => 'Lig';

  @override
  String get themeDark => 'Donker';

  @override
  String get languageCaption => 'Taal';

  @override
  String get languageSystem => 'Foontaal';

  @override
  String get vatsimAccount => 'VATSIM-rekening';

  @override
  String get notSignedIn => 'Nie aangemeld nie';

  @override
  String get signIn => 'Meld aan';

  @override
  String cidValue(Object cid) {
    return 'CID $cid';
  }

  @override
  String get alertsCaption => 'Waarskuwings';

  @override
  String get atcAlerts => 'ATC-waarskuwings';

  @override
  String get manage => 'Bestuur';

  @override
  String get feedbackCaps => 'TERUGVOER';

  @override
  String get requestFeatureTitle => 'Versoek ’n funksie';

  @override
  String get requestFeatureIntro =>
      'Het jy ’n idee vir ’n nuwe funksie of ’n verbetering aan die app? Laat weet my!';

  @override
  String get emailOptional => 'E-posadres (opsioneel)';

  @override
  String get emailInvalid => 'Dit lyk nie soos ’n e-posadres nie.';

  @override
  String get featureTitleHint => 'Funksietitel';

  @override
  String get featureTitleRequired => 'Gee jou idee ’n kort titel.';

  @override
  String get featureDescriptionHint =>
      'Beskryf die funksie wat jy graag in die app wil sien';

  @override
  String get featureDescriptionShort =>
      'Vertel my ’n bietjie meer (ten minste 10 karakters).';

  @override
  String get contactConsent =>
      'Ek stem in dat die ontwikkelaar my oor hierdie versoek mag kontak.';

  @override
  String get sending => 'Stuur tans…';

  @override
  String get submit => 'Stuur';

  @override
  String get requestSent => 'Dankie! Jou versoek is gestuur.';

  @override
  String get aboutTitle => 'Oor';

  @override
  String get aboutBody1 =>
      'Sim Flights Tracker volg vliegtuie wat lewendig op die VATSIM- en IVAO-netwerke is, met openbaar beskikbare data van albei. Dit is ’n persoonlike projek van Node-Ninja, gratis aangebied, en word nie deur VATSIM of IVAO onderskryf nie.';

  @override
  String get aboutBody2 =>
      'Alle name, logo’s en handelsmerke van derde partye, insluitend lugredery-handelsmerke, behoort aan hul eienaars. Hulle verskyn slegs vir inligting en impliseer geen verbintenis, borgskap of onderskrywing deur daardie eienaars nie. Hierdie app is nie verbonde aan, geborg of onderskryf deur enige lugredery of vlugsimulasienetwerk nie.';

  @override
  String get privacyPolicy => 'Privaatheidsbeleid';

  @override
  String versionBuild(Object build, Object version) {
    return 'Weergawe $version · bou $build';
  }

  @override
  String couldntOpen(Object url) {
    return 'Kon nie $url oopmaak nie';
  }

  @override
  String get tipJarCaps => 'FOOIEPOT';

  @override
  String get supportTitle => 'Ondersteun die app';

  @override
  String get thankYouCaptain => 'Dankie, Kaptein';

  @override
  String get supportThanksBody =>
      'Jou ondersteuning hou die bedieners aan die gang en nuwe funksies kom. Dit beteken baie.';

  @override
  String get supportIntro =>
      'Geniet jy Sim Flights Tracker? ’n Klein bydrae help om dit gratis te hou en te verbeter. ’n Gradering in die winkel help ook.';

  @override
  String get noSupportOptions =>
      'Geen ondersteuningsopsies is nou beskikbaar nie.';

  @override
  String get storeUnavailable =>
      'Die winkel is nie op hierdie toestel beskikbaar nie.';

  @override
  String get storeTimeout =>
      'Kon nie Google Play bereik nie. Maak seker dat die Play Store geïnstalleer is en dat jy aangemeld is.';

  @override
  String get paymentFailed =>
      'Die betaling het nie deurgegaan nie. Probeer asseblief later weer.';

  @override
  String get paymentsByGoogle =>
      'Betalings word deur Google Play hanteer. Vir ’n terugbetaling, sien Google Play se terugbetalingsbeleid.';

  @override
  String get refundPolicy => 'Google Play se terugbetalingsbeleid';

  @override
  String get vatsimProfileCaps => 'VATSIM-PROFIEL';

  @override
  String get signInWithVatsim => 'Meld aan met VATSIM';

  @override
  String get profileSignInIntro =>
      'Sien jou ure, vluggeskiedenis en beheergeskiedenis.';

  @override
  String get starting => 'Begin tans…';

  @override
  String get pilotRating => 'Vlieënier';

  @override
  String get controllerRating => 'Beheerder';

  @override
  String get flightHistory => 'Vluggeskiedenis';

  @override
  String get controlHistory => 'Beheergeskiedenis';

  @override
  String get nothingYet => 'Nog niks hier nie.';

  @override
  String get signOutVatsim => 'Meld af van VATSIM';

  @override
  String get pilotHours => 'Vlieënier-ure';

  @override
  String get atcHours => 'ATC-ure';

  @override
  String get supHours => 'SUP-ure';

  @override
  String get onlineNow => 'Aanlyn';

  @override
  String get signInCancelled =>
      'VATSIM-aanmelding is gekanselleer of het misluk.';

  @override
  String get signInStartFailed =>
      'Kon nie VATSIM-aanmelding begin nie. Probeer asseblief later weer.';

  @override
  String get statsTitle => 'Netwerkstatistiek';

  @override
  String get pilots => 'Vlieëniers';

  @override
  String get controllers => 'Beheerders';

  @override
  String get observers => 'Waarnemers';

  @override
  String get atcOnlineCaps => 'ATC AANLYN';

  @override
  String get topAirlinesCaps => 'TOP LUGREDERYE';

  @override
  String mostFromTo(Object from, Object to) {
    return 'Meeste van $from · meeste na $to';
  }

  @override
  String get busiestAirportsCaps => 'BESIGSTE LUGHAWENS';

  @override
  String get mostUsedAircraftCaps => 'MEES GEBRUIKTE VLIEGTUIE';

  @override
  String aircraftShareNote(Object total) {
    return 'Deel van die $total vlugte met \'n ingediende vliegtuigtipe';
  }

  @override
  String depArr(Object arr, Object dep) {
    return '$dep vertr · $arr aank';
  }

  @override
  String get departures => 'Vertrekke';

  @override
  String get arrivals => 'Aankomste';

  @override
  String get pushNotificationsCaps => 'KENNISGEWINGS';

  @override
  String alertsIntro(Object max) {
    return 'Kry ’n kennisgewing wanneer ’n beheerder aanlyn kom by ’n lughawe of area wat jy volg. Tot $max waarskuwings.';
  }

  @override
  String get turnOnAlerts => 'Skakel waarskuwings aan';

  @override
  String get noAlertsYet =>
      'Nog geen waarskuwings nie. Voeg een by vir jou tuislughawe of gunsteling-area.';

  @override
  String get addAtcAlert => 'Voeg ATC-waarskuwing by';

  @override
  String get removeAlert => 'Verwyder waarskuwing';

  @override
  String get pickArea => 'Kies ’n area uit die lys.';

  @override
  String get invalidAirport =>
      'Voer ’n geldige lughawe-ICAO-kode in, bv. EGLL.';

  @override
  String get newAtcAlert => 'Nuwe ATC-waarskuwing';

  @override
  String get airportTab => 'Lughawe';

  @override
  String get areaTab => 'Area (CTR)';

  @override
  String get airportIcaoHint => 'Lughawe-ICAO, bv. EGLL';

  @override
  String get alertCodeNote =>
      'Gebruik die kode wat beheerders in hul roepsein gebruik (sommige VSA-lughawens gebruik die FAA-kode, bv. JFK_TWR).';

  @override
  String get searchAreaHint => 'Soek area, bv. London of EGTT';

  @override
  String get creating => 'Skep tans…';

  @override
  String get createAlert => 'Skep waarskuwing';

  @override
  String get notificationsOffAlerts =>
      'Kennisgewings is afgeskakel vir Sim Flights Tracker. Laat dit toe in jou foon se instellings om ATC-waarskuwings te kry.';

  @override
  String get pushTokenFailed =>
      'Kon nie ’n kennisgewingtoken van Firebase kry nie. Probeer asseblief weer.';

  @override
  String get registerFailed =>
      'Kon nie hierdie toestel vir waarskuwings registreer nie. Probeer asseblief later weer.';

  @override
  String get turnOnAlertsFirst => 'Skakel eers waarskuwings aan.';

  @override
  String maxAlertsReached(Object max) {
    return 'Jy kan tot $max waarskuwings hê. Verwyder een om nog een by te voeg.';
  }

  @override
  String alertExists(Object callsign) {
    return 'Jy het reeds ’n waarskuwing vir $callsign.';
  }

  @override
  String get airlineDetailsCaps => 'LUGREDERY';

  @override
  String get callsignLabel => 'Roepsein';

  @override
  String get countryLabel => 'Land';

  @override
  String get icaoLabel => 'ICAO';

  @override
  String get iataLabel => 'IATA';

  @override
  String get virtualAirline => 'Virtuele lugredery';

  @override
  String get noAirlineDetails =>
      'Geen lugrederybesonderhede vir hierdie vlug nie.';

  @override
  String observedAt(Object time) {
    return 'Waargeneem $time';
  }

  @override
  String get navaids => 'Navigasiehulpmiddels';

  @override
  String get atisInformation => 'Inligting';

  @override
  String get errorOffline =>
      'Kan nie die bediener bereik nie. Kontroleer jou verbinding.';

  @override
  String get errorTimeout => 'Die bediener het te lank geneem om te antwoord.';

  @override
  String get errorRefused =>
      'Die bediener het hierdie versoek geweier (app-verifikasie het misluk).';

  @override
  String errorServer(Object code) {
    return 'Bedienerfout ($code).';
  }

  @override
  String get errorGeneric =>
      'Iets het verkeerd gegaan. Probeer asseblief weer.';

  @override
  String get errorAlertsRefused =>
      'Die kennisgewingbediener het die versoek geweier.';

  @override
  String get loaderText => 'Haal tans besonderhede';

  @override
  String get tipTitle => 'Tik om te verken';

  @override
  String get tipFlightDetails =>
      'Tik op die vlugnommer vir die lugredery, of op enige lughawe vir sy weer, aanloopbane en aanlyn ATC.';

  @override
  String get tipAirline => 'Lugredery';

  @override
  String get tipDeparture => 'Vertreklughawe';

  @override
  String get tipArrival => 'Aankomslughawe';

  @override
  String get gotIt => 'Verstaan';

  @override
  String get showTips => 'Wys wenke';

  @override
  String get showTipsSub => 'Wenke die eerste keer dat jy \'n skerm oopmaak';

  @override
  String get errTitleOffline => 'Jy is aflyn';

  @override
  String get errTitleTimeout => 'Die bediener neem te lank';

  @override
  String get errTitleServer => 'Iets het aan ons kant verkeerd geloop';

  @override
  String get errTitleGeneric => 'Kon dit nie laai nie';

  @override
  String flightGoneTitle(Object callsign) {
    return '$callsign het die netwerk verlaat';
  }

  @override
  String get flightGoneMessage =>
      'Die vlieënier het ontkoppel of die vlug is verby, so daar is nie meer lewendige data daarvoor nie.';

  @override
  String get backToFlights => 'Terug na vlugte';

  @override
  String get viewDetails => 'Bekyk besonderhede';

  @override
  String get cruiseSpeed => 'Kruisspoed';

  @override
  String get remarksCaps => 'Opmerkings';

  @override
  String get duration => 'Duur';

  @override
  String get aircraftTracked => 'Vliegtuie gevolg';

  @override
  String get aircraftSeen => 'Vliegtuie gesien';

  @override
  String get squawksAssigned => 'Squawks toegeken';

  @override
  String get noticeEyebrow => 'NOTAM · KENNISGEWING';

  @override
  String get serviceNotice => 'DIENSKENNISGEWING';

  @override
  String get dismissNotice => 'Maak kennisgewing toe';

  @override
  String get expandNotice => 'Wys die volle kennisgewing';

  @override
  String get collapseNotice => 'Vou kennisgewing in';

  @override
  String get offlineMessage =>
      'Kontroleer jou Wi-Fi of mobiele data. Die app gaan vanself voort sodra jy weer aanlyn is.';

  @override
  String get waitingForConnection => 'Wag vir \'n verbinding…';

  @override
  String get noMatchesTitle => 'Geen resultate nie';

  @override
  String get backToTheSkies => 'Terug na die lug';

  @override
  String get boardingPassCaps => 'INSTAPKAART';

  @override
  String get firstClassCaps => 'EERSTE KLAS';

  @override
  String get passFrom => 'VAN';

  @override
  String get passTo => 'NA';

  @override
  String get passFlight => 'Vlug';

  @override
  String get passDate => 'Datum';

  @override
  String get passSeat => 'Sitplek';

  @override
  String get passGate => 'Hek';

  @override
  String get passCoffee => '\'n Koffie vir die bemanning';

  @override
  String get yourFlightCaps => 'JOU VLUG';

  @override
  String get yourFlight => 'Jou vlug';

  @override
  String get allFlightsCaps => 'ALLE VLUGTE';

  @override
  String get youTag => 'JY';

  @override
  String get you => 'Jy';

  @override
  String connectedAs(Object cid) {
    return 'Gekoppel as $cid';
  }

  @override
  String get timeLeft => 'Tyd oor';

  @override
  String get distanceToGo => 'Nog';

  @override
  String get statLeft => 'OOR';

  @override
  String get destinationAtc => 'Bestemming-ATC';

  @override
  String get noAtcOnline => 'Geen aanlyn nie';

  @override
  String get showOnMap => 'Wys op kaart';

  @override
  String get goToMyFlight => 'Gaan na my vlug';

  @override
  String get runwayClosed => 'Gesluit';

  @override
  String get eventModeLive => 'GELEENTHEIDMODUS · REGSTREEKS';

  @override
  String get viewOnMap => 'Wys op kaart';

  @override
  String get exitEventMode => 'Verlaat';

  @override
  String get eventTrafficOnly => 'Wys net geleentheidsverkeer';

  @override
  String get eventTag => 'GELEENTHEID';

  @override
  String get eventFlightsLabel => 'vlugte';

  @override
  String get eventAirportsLabel => 'lughawens';

  @override
  String get tabEvents => 'Geleenthede';

  @override
  String get closeLabel => 'Maak toe';

  @override
  String get fullDetails => 'Alle besonderhede';

  @override
  String get follow => 'Volg';

  @override
  String get following => 'Volg tans';

  @override
  String get layerSectors => 'Sektore';

  @override
  String get layerTracks => 'Spore';

  @override
  String get layerBoundaries => 'Lughawe-grense';

  @override
  String get layerRings => 'Naderingsringe';

  @override
  String get layerTraffic => 'Verkeer';

  @override
  String get zoomIn => 'Zoem in';

  @override
  String get zoomOut => 'Zoem uit';

  @override
  String get searchMapHint => 'Vlug, lughawe, sektor';

  @override
  String inViewCount(String count) {
    return 'In sig $count';
  }

  @override
  String get atcShort => 'LVB';

  @override
  String get distanceLabel => 'Afstand';

  @override
  String get pilotLabel => 'Vlieënier';

  @override
  String get altitudeProfile => 'Hoogteprofiel';

  @override
  String get routeCaption => 'Roete';

  @override
  String get atcAlongRoute => 'LVB langs die roete';

  @override
  String get flightPlanCaption => 'Vlugplan';

  @override
  String get aircraftLabel => 'Vliegtuig';

  @override
  String nothingMatches(String query) {
    return 'Niks aanlyn stem ooreen met “$query” nie.';
  }

  @override
  String get liveNetworkTitle => 'Lewendige netwerk';

  @override
  String get searchEverythingHint => 'Soek vlug, lughawe of beheerder';

  @override
  String get controllersLabel => 'Beheerders';

  @override
  String get observersLabel => 'Waarnemers';

  @override
  String get openMap => 'Maak kaart oop';

  @override
  String get busiestAirports => 'Besigste lughawens · bewegings';

  @override
  String get allEvents => 'Alle geleenthede';

  @override
  String get noUpcomingEvents => 'Geen komende geleenthede nie.';

  @override
  String eventUntil(String time) {
    return 'Nou · tot $time';
  }

  @override
  String get liveTag => 'LEWENDIG';

  @override
  String get atcByType => 'Aanlyn LVB volgens tipe';

  @override
  String get searchFlightsTableHint => 'Soek roepsein, lughawe of tipe';

  @override
  String pilotsCount(String count) {
    return '$count VLIEËNIERS';
  }

  @override
  String get filterAll => 'Alles';

  @override
  String get filterArriving => 'Kom aan';

  @override
  String get filterAny => 'Enige';

  @override
  String get filterAirliner => 'Passasiersvliegtuig';

  @override
  String get filterGa => 'AL';

  @override
  String get filterHelicopter => 'Helikopter';

  @override
  String get airportFilterHint => 'ICAO, bv. EGLL';

  @override
  String get phaseCaption => 'Fase';

  @override
  String get aircraftCaption => 'Vliegtuig';

  @override
  String get airportCaption => 'Lughawe';

  @override
  String get colCallsign => 'Roepsein';

  @override
  String get colRoute => 'Roete';

  @override
  String get colType => 'Tipe';

  @override
  String get colAlt => 'Hoogte';

  @override
  String get colGs => 'GS';

  @override
  String get colProgress => 'Vordering';

  @override
  String get colFlight => 'Vlug';

  @override
  String get colFrom => 'Van';

  @override
  String get colTo => 'Na';

  @override
  String get colStatus => 'Status';

  @override
  String get ratingLabel => 'Gradering';

  @override
  String get onlineFor => 'Aanlyn vir';

  @override
  String get trafficInArea => 'Verkeer in gebied';

  @override
  String get statusLanded => 'Geland';

  @override
  String get statusFinal => 'Finaal';

  @override
  String get statusApproach => 'Nadering';

  @override
  String get statusDescending => 'Daal';

  @override
  String get statusNotDeparted => 'Nie vertrek nie';

  @override
  String get statusAtGate => 'By hek';

  @override
  String get statusTaxiing => 'Taxi';

  @override
  String get statusDeparted => 'Vertrek';

  @override
  String get liveCaps => 'LEWENDIG';

  @override
  String get nowCaps => 'NOU';

  @override
  String get noArrivalsNow => 'Tans geen aankomste aanlyn nie.';

  @override
  String get noDeparturesNow => 'Tans geen vertrekke aanlyn nie.';

  @override
  String get boardNoteArrivals =>
      'Aankomstye word geskat uit elke vliegtuig se lewendige posisie en grondspoed.';

  @override
  String get boardNoteDepartures =>
      'Status kom uit elke vliegtuig se lewendige posisie en spoed. Vlieëniers se ingediende tye is nie in die lewendige data nie.';

  @override
  String atcOnlineCount(int count) {
    return 'LVB aanlyn · $count';
  }

  @override
  String totalCount(int count) {
    return '$count totaal';
  }

  @override
  String get onTheGround => 'Om die lughawe';

  @override
  String get noEventsForFilter => 'Geen geleenthede om te wys nie.';

  @override
  String eyebrowUpcoming(String network, int count) {
    return '$network · $count KOMENDE';
  }

  @override
  String get filterToday => 'Vandag';

  @override
  String get filterThisWeek => 'Hierdie week';

  @override
  String get filterReminders => 'Herinnerings';

  @override
  String get todayCaps => 'Vandag';

  @override
  String get aboutCaption => 'Oor';

  @override
  String flightsNow(int count) {
    return '$count vlugte nou';
  }

  @override
  String get happeningNow => 'Gebeur nou';

  @override
  String get startsIn => 'Begin oor';

  @override
  String get startsLabel => 'Begin';

  @override
  String get endsLabel => 'Eindig';

  @override
  String get eventFlights => 'Geleentheidsvlugte';

  @override
  String get atcOnlineLabel => 'LVB aanlyn';

  @override
  String get showEventOnMap => 'Wys geleentheid op kaart';

  @override
  String eventTrafficCount(int count) {
    return 'Geleentheidsverkeer · $count vlugte';
  }

  @override
  String get menuGroupYou => 'Jy';

  @override
  String get menuGroupApp => 'Toep';

  @override
  String get menuGroupMore => 'Meer';

  @override
  String get menuSupport => 'Ondersteun die toep';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeLabelSub =>
      'Stelsel volg jou tablet se ligte of donker instelling';

  @override
  String get themeSystemTablet => 'Stelsel';

  @override
  String get mapStyleLabel => 'Kaartstyl';

  @override
  String get mapStyleSub => 'Pas by die toep se tema, of hou die kaart donker';

  @override
  String get mapStyleMatch => 'Pas by tema';

  @override
  String get mapStyleDark => 'Altyd donker';

  @override
  String get dataCaption => 'Data';

  @override
  String get timesSub => 'Hoe tye en aankomstye gewys word';

  @override
  String get languageSub => 'Foontale eerste, dan Engels';

  @override
  String get languageDevice => 'Toestel se taal';

  @override
  String eventTimeLeft(String time) {
    return '$time oor';
  }

  @override
  String get tabOnline => 'Aanlyn';

  @override
  String get tabBooked => 'Bespreek';

  @override
  String eyebrowBookedToday(String count, String network) {
    return '$network · $count VANDAG BESPREEK';
  }

  @override
  String get searchBookingsHint => 'Soek areakode of lughawe-ICAO';

  @override
  String get dayToday => 'Vandag';

  @override
  String get bookedNext2Hours => 'Volgende 2 uur';

  @override
  String get bookedLaterToday => 'Later vandag';

  @override
  String get bookingOnlineNow => 'Nou aanlyn';

  @override
  String get bookingNotOnlineYet => 'Nog nie aanlyn nie';

  @override
  String bookingStartsIn(String time) {
    return 'oor $time';
  }

  @override
  String get bookingTagEvent => 'Geleentheid';

  @override
  String get bookingTagTraining => 'Opleiding';

  @override
  String get bookingTagExam => 'Eksamen';

  @override
  String get bookingsFootnote =>
      'Tik op die klokkie vir \'n kennisgewing wanneer daardie posisie werklik aanlyn kom. Besprekings kom van VATSIM ATC Bookings.';

  @override
  String get noBookingsDay => 'Geen ATC vir hierdie dag bespreek nie.';

  @override
  String noBookingsMatch(String query) {
    return 'Geen besprekings pas by $query nie.';
  }

  @override
  String get bookedToday => 'Vandag bespreek';

  @override
  String get allBookings => 'Alle besprekings';

  @override
  String get noBookingsHere => 'Geen ATC is vandag hier bespreek nie.';

  @override
  String bookedBy(String cid) {
    return 'bespreek deur $cid';
  }

  @override
  String get bookingAlertBell =>
      'Laat weet my wanneer hierdie posisie aanlyn kom';

  @override
  String bookingAlertSet(String callsign) {
    return 'Jy kry \'n kennisgewing wanneer $callsign aanlyn kom.';
  }

  @override
  String bookedTimelineLabel(String airport) {
    return 'Vandag se ATC-besprekings by $airport';
  }

  @override
  String get timelineNow => 'NOU';

  @override
  String get filtersLabel => 'Filters';

  @override
  String filtersActive(String count) {
    return 'Filters, $count aktief';
  }

  @override
  String get filterAirliners => 'Passasiersvliegtuie';

  @override
  String get filterLightGa => 'Ligte GA';

  @override
  String get filterHelis => 'Helikopters';

  @override
  String get phaseOnGround => 'Op die grond';

  @override
  String get phaseClimbing => 'Klim';

  @override
  String get phaseCruising => 'Kruis';

  @override
  String get phaseDescending => 'Daal';

  @override
  String get groundShort => 'GND';

  @override
  String levelAndAbove(String level) {
    return '$level en hoër';
  }

  @override
  String levelBelow(String level) {
    return 'Onder $level';
  }

  @override
  String removeFilter(String name) {
    return 'Verwyder filter $name';
  }

  @override
  String filterShownOf(String total) {
    return 'van $total gewys';
  }

  @override
  String get filterMapTitle => 'Filter kaart';

  @override
  String get filterResetAll => 'Stel alles terug';

  @override
  String get filterPresets => 'VOORINSTELLINGS';

  @override
  String get filterWhatToShow => 'WAT OM TE WYS';

  @override
  String get filterAircraftType => 'VLIEGTUIGTIPE';

  @override
  String get flyingNow => 'Vlieg nou';

  @override
  String get filterTypeHint => 'Voeg \'n tipe by, bv. A320 of B738';

  @override
  String nothingFlyingMatches(String query) {
    return 'Niks wat vlieg pas by $query nie';
  }

  @override
  String filterAddCode(String code) {
    return 'Voeg $code by';
  }

  @override
  String get filterAirline => 'LUGDIENS';

  @override
  String get filterAirlineHint => 'Voeg \'n lugdiens by, bv. SAA of UAE';

  @override
  String get filterAltitude => 'HOOGTE';

  @override
  String get filterPhase => 'VLUGFASE';

  @override
  String get filterAlsoOnMap => 'OOK OP DIE KAART';

  @override
  String get filterAtcLayer => 'ATC-sektore en lughawens';

  @override
  String get filterAtcLayerNote => 'Bemande FIRs, naderingsirkels, toringkolle';

  @override
  String get filterFade => 'Vervaag ander verkeer';

  @override
  String get filterFadeNote =>
      'Hou uitgefiltreerde vliegtuie as dowwe kolle in plaas daarvan om hulle te versteek';

  @override
  String get presetNameHint => 'Naam van voorinstelling';

  @override
  String get saveLabel => 'Stoor';

  @override
  String get filterSavePreset => 'Stoor as voorinstelling';

  @override
  String filterShowFlights(String count) {
    return 'Wys $count vlugte';
  }

  @override
  String deletePreset(String name) {
    return 'Skrap voorinstelling $name';
  }

  @override
  String get worldView => 'Wêreldaansig';

  @override
  String get flatMap => 'Plat kaart';

  @override
  String get pilotsLower => 'vlieëniers';

  @override
  String get facingYou => 'na jou kant';

  @override
  String get globeHint => 'Sleep om te draai · knyp om in te zoem';

  @override
  String get spinWest => 'Draai wes';

  @override
  String get spinEast => 'Draai oos';

  @override
  String get dayNight => 'Dag / nag';

  @override
  String get staffedFir => 'Beman FIR';

  @override
  String get regionEurope => 'Europa';

  @override
  String get regionAfrica => 'Afrika';

  @override
  String get regionAsia => 'Asië';

  @override
  String get regionOceania => 'Oseanië';

  @override
  String get regionNorthAmerica => 'Noord-Amerika';

  @override
  String get regionSouthAmerica => 'Suid-Amerika';

  @override
  String get regionAtlantic => 'Atlantiese Oseaan';

  @override
  String get regionPacific => 'Stille Oseaan';

  @override
  String get regionIndianOcean => 'Indiese Oseaan';

  @override
  String get regionArctic => 'Arktika';

  @override
  String get regionAntarctica => 'Antarktika';

  @override
  String worldViewGlobeLabel(String count) {
    return 'Aardbol met $count lewendige vlugte. Sleep om te draai.';
  }

  @override
  String get atcHidden => 'ATC versteek';

  @override
  String get showAtcAgain => 'ATC versteek. Wys ATC-sektore en lughawens weer';
}
