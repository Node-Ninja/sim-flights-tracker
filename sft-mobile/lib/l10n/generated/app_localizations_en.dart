// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabHome => 'Home';

  @override
  String get tabControl => 'Control';

  @override
  String get tabFlights => 'Flights';

  @override
  String get tabMap => 'Map';

  @override
  String get tabMenu => 'Menu';

  @override
  String get back => 'Back';

  @override
  String get tryAgain => 'Try again';

  @override
  String get viewMore => 'View more';

  @override
  String get loading => 'Loading…';

  @override
  String get remove => 'Remove';

  @override
  String get done => 'Done';

  @override
  String get details => 'Details';

  @override
  String get appNameCaps => 'SIM FLIGHTS TRACKER';

  @override
  String get agoJustNow => 'just now';

  @override
  String agoSeconds(Object seconds) {
    return '$seconds s ago';
  }

  @override
  String agoMinutes(Object minutes) {
    return '$minutes min ago';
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
    return '$network · $count ONLINE';
  }

  @override
  String eyebrowAirborne(Object count, Object network) {
    return '$network · $count AIRBORNE';
  }

  @override
  String eyebrowUpdated(Object ago, Object network) {
    return '$network · UPDATED $ago';
  }

  @override
  String liveNetwork(Object network) {
    return 'LIVE · $network';
  }

  @override
  String connectingNetwork(Object network) {
    return 'CONNECTING · $network';
  }

  @override
  String lastUpdate(Object ago) {
    return 'LAST UPDATE $ago';
  }

  @override
  String get pilotsInTheAir => 'pilots\nin the air';

  @override
  String get controllersLower => 'controllers';

  @override
  String get observersLower => 'observers';

  @override
  String get sectionEvents => 'Events';

  @override
  String get sectionFlights => 'Flights';

  @override
  String get noFlightsOnline => 'No flights online right now.';

  @override
  String get controlTitle => 'Control';

  @override
  String get searchAtcHint => 'Search area code or airport ICAO';

  @override
  String get noControllersOnline => 'No controllers online.';

  @override
  String noPositionsMatch(Object query) {
    return 'No positions match “$query”.';
  }

  @override
  String get noFurtherDetails => 'No further details for this position.';

  @override
  String get controllerLabel => 'Controller';

  @override
  String get onlineSince => 'Online since';

  @override
  String get controllerInfo => 'Controller info';

  @override
  String get facilityDelivery => 'Delivery';

  @override
  String get facilityGround => 'Ground';

  @override
  String get facilityTower => 'Tower';

  @override
  String get facilityApproach => 'Approach';

  @override
  String get facilityDeparture => 'Departure';

  @override
  String get facilityCenter => 'Center';

  @override
  String get facilityService => 'Flight service';

  @override
  String get facilityObserver => 'Observer';

  @override
  String get facilityOther => 'Other';

  @override
  String get phaseBoarding => 'Boarding';

  @override
  String get phaseCircuits => 'Circuits';

  @override
  String get phaseDeparting => 'Departing';

  @override
  String get phaseEnRoute => 'En route';

  @override
  String get phaseArriving => 'Arriving shortly';

  @override
  String get phaseArrived => 'Arrived';

  @override
  String get phaseUnknown => 'Unknown';

  @override
  String get flightsTitle => 'Flights';

  @override
  String get searchFlightHint => 'Search with flight number';

  @override
  String noFlightsMatch(Object query) {
    return 'No flights match “$query”.';
  }

  @override
  String get noFlightPlan => 'No flight plan';

  @override
  String get statAlt => 'ALT';

  @override
  String get statGs => 'GS';

  @override
  String get statHdg => 'HDG';

  @override
  String flightGone(Object callsign) {
    return '$callsign is no longer connected to the network.';
  }

  @override
  String get crewCaptain => 'CAPT';

  @override
  String get crewCompany => 'CO';

  @override
  String get crewAircraft => 'ACFT';

  @override
  String get unknownPilot => 'Unknown pilot';

  @override
  String get pilotInCommand => 'Pilot in command';

  @override
  String get unknownAircraft => 'Unknown aircraft';

  @override
  String enginesCount(Object count) {
    return '$count engines';
  }

  @override
  String get flightPlanCaps => 'FLIGHT PLAN';

  @override
  String get noFlightPlanFiled => 'No flight plan filed yet.';

  @override
  String get altitude => 'Altitude';

  @override
  String get speed => 'Speed';

  @override
  String get groundSpeedShort => 'Ground spd';

  @override
  String get heading => 'Heading';

  @override
  String get squawk => 'Squawk';

  @override
  String get eta => 'ETA';

  @override
  String get timeToDestinationCaps => 'TIME TO DESTINATION';

  @override
  String get nmTravelled => 'nm travelled';

  @override
  String get nmToGo => 'nm to go';

  @override
  String totalDistance(Object distance) {
    return 'Total distance $distance nm';
  }

  @override
  String get filedAltitude => 'Filed altitude';

  @override
  String get alternate => 'Alternate';

  @override
  String get aircraft => 'Aircraft';

  @override
  String get noRouteFiled => 'No route filed.';

  @override
  String noFlightMatchingOnline(Object query) {
    return 'No flight matching “$query” is online.';
  }

  @override
  String get airportsEyebrow => 'METAR · RUNWAYS · ATC';

  @override
  String get airportsTitle => 'Airports';

  @override
  String get searchAirportHint => 'Search with airport name or ICAO';

  @override
  String get typeThreeLetters => 'Type at least 3 letters and press search.';

  @override
  String noAirportsMatch(Object query) {
    return 'No airports match “$query”.';
  }

  @override
  String noAirportFound(Object icao) {
    return 'No airport found for $icao.';
  }

  @override
  String elevationFt(Object feet) {
    return 'Elevation $feet ft';
  }

  @override
  String get metar => 'METAR';

  @override
  String get noMetar => 'No METAR available for this airport.';

  @override
  String get metarFailed => 'Couldn’t load the METAR.';

  @override
  String get runways => 'Runways';

  @override
  String get onlineControllers => 'Online controllers';

  @override
  String get noAtcHere => 'No ATC online here right now.';

  @override
  String get atis => 'ATIS';

  @override
  String get frequenciesNavaids => 'Frequencies · Navaids';

  @override
  String get eventsTitle => 'Events';

  @override
  String noEventsOn(Object date) {
    return 'No events on $date.';
  }

  @override
  String eventFinished(Object range) {
    return '$range · finished';
  }

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get inProgressCaps => 'IN PROGRESS';

  @override
  String get noEventDetails => 'No details published for this event.';

  @override
  String get airportsCaption => 'Airports';

  @override
  String get routesCaption => 'Routes';

  @override
  String get reminderChannelName => 'Event reminders';

  @override
  String get reminderChannelDescription =>
      'Reminders for VATSIM and IVAO events you follow';

  @override
  String reminderBody(Object lead, Object time) {
    return 'Starts in $lead · $time';
  }

  @override
  String reminderSetFor(Object event) {
    return 'Reminder set for $event';
  }

  @override
  String setReminderFor(Object event) {
    return 'Set a reminder for $event';
  }

  @override
  String get remindMe => 'Remind me';

  @override
  String reminderBeforeStart(Object lead) {
    return 'Reminder $lead before the start';
  }

  @override
  String reminderConfirm(Object event, Object lead) {
    return 'I’ll remind you $lead before $event.';
  }

  @override
  String get notificationsOffReminders =>
      'Notifications are turned off for Sim Flights Tracker. Allow them in your phone’s settings to get reminders.';

  @override
  String get remindMeCaps => 'REMIND ME';

  @override
  String get reminderCaps => 'REMINDER';

  @override
  String get eventStartsCaps => 'EVENT STARTS';

  @override
  String reminderTooSoon(Object lead) {
    return 'This event starts in under $lead, too soon for a reminder.';
  }

  @override
  String get beforeEventStarts => 'before the event starts';

  @override
  String get setReminder => 'Set reminder';

  @override
  String get updateReminder => 'Update reminder';

  @override
  String get removeReminder => 'Remove reminder';

  @override
  String get unitMinCaps => 'MIN';

  @override
  String get unitHourCaps => 'HOUR';

  @override
  String get unitHoursCaps => 'HOURS';

  @override
  String leadBefore(Object lead) {
    return '$lead before';
  }

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuProfile => 'VATSIM Profile';

  @override
  String get menuProfileSub => 'Your profile and flights';

  @override
  String get menuStats => 'Network Statistics';

  @override
  String get menuStatsSub => 'Top airlines, airports and aircraft right now';

  @override
  String get menuAirports => 'Airport Search';

  @override
  String get menuAirportsSub => 'METAR, runways and online ATC';

  @override
  String get menuAlerts => 'Notifications';

  @override
  String get menuAlertsSub => 'Alerts when ATC comes online';

  @override
  String get menuEvents => 'Events';

  @override
  String get menuEventsSub => 'What’s on across the network';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuSettingsSub => 'Network, time, appearance and language';

  @override
  String get menuFeature => 'Request a feature';

  @override
  String get menuFeatureSub => 'Tell me what to build next';

  @override
  String get menuAbout => 'About';

  @override
  String menuAboutSub(Object network) {
    return 'Sim Flights Tracker for $network';
  }

  @override
  String get enjoyingSft => 'Enjoying SFT? ';

  @override
  String get buyMeCoffee => 'Buy me a coffee';

  @override
  String get preferencesCaps => 'PREFERENCES';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get networkCaption => 'Network';

  @override
  String get networkNoteVatsim =>
      'Flights, controllers, events, alerts and the map follow this network.';

  @override
  String get networkNoteIvao =>
      'Flights, controllers, events, alerts and the map follow this network. VATSIM sign-in and voice stations are hidden on IVAO.';

  @override
  String get timesCaption => 'Times';

  @override
  String get zuluUtc => 'Zulu (UTC)';

  @override
  String get localTime => 'Local';

  @override
  String nowTime(Object time) {
    return 'Now: $time';
  }

  @override
  String get appearanceCaption => 'Appearance';

  @override
  String get themeSystem => 'Phone setting';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageCaption => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get vatsimAccount => 'VATSIM account';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get signIn => 'Sign in';

  @override
  String cidValue(Object cid) {
    return 'CID $cid';
  }

  @override
  String get alertsCaption => 'Alerts';

  @override
  String get atcAlerts => 'ATC alerts';

  @override
  String get manage => 'Manage';

  @override
  String get feedbackCaps => 'FEEDBACK';

  @override
  String get requestFeatureTitle => 'Request a feature';

  @override
  String get requestFeatureIntro =>
      'Have an idea for a new feature or an improvement to the app? Let me know!';

  @override
  String get emailOptional => 'Email address (optional)';

  @override
  String get emailInvalid => 'That doesn’t look like an email address.';

  @override
  String get featureTitleHint => 'Feature title';

  @override
  String get featureTitleRequired => 'Give your idea a short title.';

  @override
  String get featureDescriptionHint =>
      'Describe the feature you would like to see in the app';

  @override
  String get featureDescriptionShort =>
      'Tell me a little more (at least 10 characters).';

  @override
  String get contactConsent =>
      'I agree to be contacted by the developer about this request.';

  @override
  String get sending => 'Sending…';

  @override
  String get submit => 'Submit';

  @override
  String get requestSent => 'Thanks! Your request has been sent.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody1 =>
      'Sim Flights Tracker tracks aircraft that are live on the VATSIM and IVAO networks, using publicly available data from both. It is a personal project by Node-Ninja, offered free of charge, and is not endorsed by VATSIM or IVAO.';

  @override
  String get aboutBody2 =>
      'All third-party names, logos and trademarks, including airline brands, belong to their owners. They appear for information only and do not imply any affiliation with, sponsorship by or endorsement from those owners. This app is not affiliated with, sponsored by or endorsed by any airline or flight simulation network.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String versionBuild(Object build, Object version) {
    return 'Version $version · build $build';
  }

  @override
  String couldntOpen(Object url) {
    return 'Couldn’t open $url';
  }

  @override
  String get tipJarCaps => 'TIP JAR';

  @override
  String get supportTitle => 'Support the app';

  @override
  String get thankYouCaptain => 'Thank you, Captain';

  @override
  String get supportThanksBody =>
      'Your support keeps the servers running and new features coming. It means a lot.';

  @override
  String get supportIntro =>
      'Enjoying Sim Flights Tracker? A small contribution helps keep it free and improving. A rating on the store helps too.';

  @override
  String get noSupportOptions => 'No support options are available right now.';

  @override
  String get storeUnavailable => 'The store isn’t available on this device.';

  @override
  String get storeTimeout =>
      'Couldn’t reach Google Play. Check that the Play Store is installed and you’re signed in.';

  @override
  String get paymentFailed =>
      'The payment didn’t go through. Please try again later.';

  @override
  String get paymentsByGoogle =>
      'Payments are handled by Google Play. For a refund, see Google Play’s refund policy.';

  @override
  String get refundPolicy => 'Google Play refund policy';

  @override
  String get vatsimProfileCaps => 'VATSIM PROFILE';

  @override
  String get signInWithVatsim => 'Sign in with VATSIM';

  @override
  String get profileSignInIntro =>
      'See your hours, flight history and control history.';

  @override
  String get starting => 'Starting…';

  @override
  String get pilotRating => 'Pilot';

  @override
  String get controllerRating => 'Controller';

  @override
  String get flightHistory => 'Flight history';

  @override
  String get controlHistory => 'Control history';

  @override
  String get nothingYet => 'Nothing here yet.';

  @override
  String get signOutVatsim => 'Sign out of VATSIM';

  @override
  String get pilotHours => 'Pilot hours';

  @override
  String get atcHours => 'ATC hours';

  @override
  String get supHours => 'SUP hours';

  @override
  String get onlineNow => 'Online';

  @override
  String get signInCancelled => 'VATSIM sign-in was cancelled or failed.';

  @override
  String get signInStartFailed =>
      'Couldn’t start VATSIM sign-in. Please try again later.';

  @override
  String get statsTitle => 'Network stats';

  @override
  String get pilots => 'Pilots';

  @override
  String get controllers => 'Controllers';

  @override
  String get observers => 'Observers';

  @override
  String get atcOnlineCaps => 'ATC ONLINE';

  @override
  String get topAirlinesCaps => 'TOP AIRLINES';

  @override
  String mostFromTo(Object from, Object to) {
    return 'Most from $from · most to $to';
  }

  @override
  String get busiestAirportsCaps => 'BUSIEST AIRPORTS';

  @override
  String get mostUsedAircraftCaps => 'MOST USED AIRCRAFT';

  @override
  String aircraftShareNote(Object total) {
    return 'Share of the $total flights with a filed aircraft type';
  }

  @override
  String depArr(Object arr, Object dep) {
    return '$dep dep · $arr arr';
  }

  @override
  String get departures => 'Departures';

  @override
  String get arrivals => 'Arrivals';

  @override
  String get pushNotificationsCaps => 'PUSH NOTIFICATIONS';

  @override
  String alertsIntro(Object max) {
    return 'Get a notification when a controller comes online at an airport or area you follow. Up to $max alerts.';
  }

  @override
  String get turnOnAlerts => 'Turn on alerts';

  @override
  String get noAlertsYet =>
      'No alerts yet. Add one for your home airport or favourite area.';

  @override
  String get addAtcAlert => 'Add ATC alert';

  @override
  String get removeAlert => 'Remove alert';

  @override
  String get pickArea => 'Pick an area from the list.';

  @override
  String get invalidAirport => 'Enter a valid airport ICAO code, e.g. EGLL.';

  @override
  String get newAtcAlert => 'New ATC alert';

  @override
  String get airportTab => 'Airport';

  @override
  String get areaTab => 'Area (CTR)';

  @override
  String get airportIcaoHint => 'Airport ICAO, e.g. EGLL';

  @override
  String get alertCodeNote =>
      'Use the code the controllers use in their callsign (some US airports use the FAA code, e.g. JFK_TWR).';

  @override
  String get searchAreaHint => 'Search area, e.g. London or EGTT';

  @override
  String get creating => 'Creating…';

  @override
  String get createAlert => 'Create alert';

  @override
  String get notificationsOffAlerts =>
      'Notifications are turned off for Sim Flights Tracker. Allow them in your phone’s settings to get ATC alerts.';

  @override
  String get pushTokenFailed =>
      'Couldn’t get a push token from Firebase. Please try again.';

  @override
  String get registerFailed =>
      'Couldn’t register this device for alerts. Please try again later.';

  @override
  String get turnOnAlertsFirst => 'Turn on alerts first.';

  @override
  String maxAlertsReached(Object max) {
    return 'You can have up to $max alerts. Remove one to add another.';
  }

  @override
  String alertExists(Object callsign) {
    return 'You already have an alert for $callsign.';
  }

  @override
  String get airlineDetailsCaps => 'AIRLINE';

  @override
  String get callsignLabel => 'Callsign';

  @override
  String get countryLabel => 'Country';

  @override
  String get icaoLabel => 'ICAO';

  @override
  String get iataLabel => 'IATA';

  @override
  String get virtualAirline => 'Virtual airline';

  @override
  String get noAirlineDetails => 'No airline details for this flight.';

  @override
  String observedAt(Object time) {
    return 'Observed $time';
  }

  @override
  String get navaids => 'Navaids';

  @override
  String get atisInformation => 'Information';

  @override
  String get errorOffline => 'Can’t reach the server. Check your connection.';

  @override
  String get errorTimeout => 'The server took too long to answer.';

  @override
  String get errorRefused =>
      'The server refused this request (app verification failed).';

  @override
  String errorServer(Object code) {
    return 'Server error ($code).';
  }

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorAlertsRefused =>
      'The notifications server refused the request.';

  @override
  String get loaderText => 'Fetching details';

  @override
  String get tipTitle => 'Tap to explore';

  @override
  String get tipFlightDetails =>
      'Tap the flight number for the airline, or either airport for its weather, runways and online ATC.';

  @override
  String get tipAirline => 'Airline';

  @override
  String get tipDeparture => 'Departure airport';

  @override
  String get tipArrival => 'Arrival airport';

  @override
  String get gotIt => 'Got it';

  @override
  String get showTips => 'Show tips';

  @override
  String get showTipsSub => 'Hints the first time you open a screen';

  @override
  String get errTitleOffline => 'You\'re offline';

  @override
  String get errTitleTimeout => 'The server is taking too long';

  @override
  String get errTitleServer => 'Something went wrong on our side';

  @override
  String get errTitleGeneric => 'Couldn\'t load this';

  @override
  String flightGoneTitle(Object callsign) {
    return '$callsign has left the network';
  }

  @override
  String get flightGoneMessage =>
      'The pilot disconnected or the flight has ended, so there\'s no live data for it any more.';

  @override
  String get backToFlights => 'Back to flights';

  @override
  String get viewDetails => 'View details';

  @override
  String get cruiseSpeed => 'Cruise speed';

  @override
  String get remarksCaps => 'Remarks';

  @override
  String get duration => 'Duration';

  @override
  String get aircraftTracked => 'Aircraft tracked';

  @override
  String get aircraftSeen => 'Aircraft seen';

  @override
  String get squawksAssigned => 'Squawks assigned';

  @override
  String get noticeEyebrow => 'NOTAM · NOTICE';

  @override
  String get serviceNotice => 'SERVICE NOTICE';

  @override
  String get dismissNotice => 'Dismiss notice';

  @override
  String get expandNotice => 'Show the full notice';

  @override
  String get collapseNotice => 'Collapse notice';

  @override
  String get offlineMessage =>
      'Check your Wi-Fi or mobile data. The app picks up again by itself as soon as you\'re back online.';

  @override
  String get waitingForConnection => 'Waiting for a connection…';

  @override
  String get noMatchesTitle => 'No matches';

  @override
  String get backToTheSkies => 'Back to the skies';

  @override
  String get boardingPassCaps => 'BOARDING PASS';

  @override
  String get firstClassCaps => 'FIRST CLASS';

  @override
  String get passFrom => 'FROM';

  @override
  String get passTo => 'TO';

  @override
  String get passFlight => 'Flight';

  @override
  String get passDate => 'Date';

  @override
  String get passSeat => 'Seat';

  @override
  String get passGate => 'Gate';

  @override
  String get passCoffee => 'A coffee for the crew';

  @override
  String get yourFlightCaps => 'YOUR FLIGHT';

  @override
  String get yourFlight => 'Your flight';

  @override
  String get allFlightsCaps => 'ALL FLIGHTS';

  @override
  String get youTag => 'YOU';

  @override
  String get you => 'You';

  @override
  String connectedAs(Object cid) {
    return 'Connected as $cid';
  }

  @override
  String get timeLeft => 'Time left';

  @override
  String get distanceToGo => 'To go';

  @override
  String get statLeft => 'LEFT';

  @override
  String get destinationAtc => 'Destination ATC';

  @override
  String get noAtcOnline => 'None online';

  @override
  String get showOnMap => 'Show on map';

  @override
  String get goToMyFlight => 'Go to my flight';

  @override
  String get runwayClosed => 'Closed';

  @override
  String get eventModeLive => 'EVENT MODE · LIVE';

  @override
  String get viewOnMap => 'View on map';

  @override
  String get exitEventMode => 'Exit';

  @override
  String get eventTrafficOnly => 'Show event traffic only';

  @override
  String get eventTag => 'EVENT';

  @override
  String get eventFlightsLabel => 'flights';

  @override
  String get eventAirportsLabel => 'airports';

  @override
  String get tabEvents => 'Events';

  @override
  String get closeLabel => 'Close';

  @override
  String get fullDetails => 'Full details';

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get layerSectors => 'Sectors';

  @override
  String get layerTracks => 'Tracks';

  @override
  String get layerBoundaries => 'Airport boundaries';

  @override
  String get layerRings => 'Approach rings';

  @override
  String get layerTraffic => 'Traffic';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get searchMapHint => 'Flight, airport, sector';

  @override
  String inViewCount(String count) {
    return 'In view $count';
  }

  @override
  String get atcShort => 'ATC';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get pilotLabel => 'Pilot';

  @override
  String get altitudeProfile => 'Altitude profile';

  @override
  String get routeCaption => 'Route';

  @override
  String get atcAlongRoute => 'ATC along the route';

  @override
  String get flightPlanCaption => 'Flight plan';

  @override
  String get aircraftLabel => 'Aircraft';

  @override
  String nothingMatches(String query) {
    return 'Nothing online matches “$query”.';
  }

  @override
  String get liveNetworkTitle => 'Live network';

  @override
  String get searchEverythingHint => 'Find flight, airport or controller';

  @override
  String get controllersLabel => 'Controllers';

  @override
  String get observersLabel => 'Observers';

  @override
  String get openMap => 'Open map';

  @override
  String get busiestAirports => 'Busiest airports · movements';

  @override
  String get allEvents => 'All events';

  @override
  String get noUpcomingEvents => 'No events coming up.';

  @override
  String eventUntil(String time) {
    return 'Now · until $time';
  }

  @override
  String get liveTag => 'LIVE';

  @override
  String get atcByType => 'Online ATC by type';

  @override
  String get searchFlightsTableHint => 'Search callsign, airport or type';

  @override
  String pilotsCount(String count) {
    return '$count PILOTS';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterArriving => 'Arriving';

  @override
  String get filterAny => 'Any';

  @override
  String get filterAirliner => 'Airliner';

  @override
  String get filterGa => 'GA';

  @override
  String get filterHelicopter => 'Helicopter';

  @override
  String get airportFilterHint => 'ICAO, e.g. EGLL';

  @override
  String get phaseCaption => 'Phase';

  @override
  String get aircraftCaption => 'Aircraft';

  @override
  String get airportCaption => 'Airport';

  @override
  String get colCallsign => 'Callsign';

  @override
  String get colRoute => 'Route';

  @override
  String get colType => 'Type';

  @override
  String get colAlt => 'Alt';

  @override
  String get colGs => 'GS';

  @override
  String get colProgress => 'Progress';

  @override
  String get colFlight => 'Flight';

  @override
  String get colFrom => 'From';

  @override
  String get colTo => 'To';

  @override
  String get colStatus => 'Status';

  @override
  String get ratingLabel => 'Rating';

  @override
  String get onlineFor => 'Online for';

  @override
  String get trafficInArea => 'Traffic in area';

  @override
  String get statusLanded => 'Landed';

  @override
  String get statusFinal => 'Final';

  @override
  String get statusApproach => 'Approach';

  @override
  String get statusDescending => 'Descending';

  @override
  String get statusNotDeparted => 'Not departed';

  @override
  String get statusAtGate => 'At gate';

  @override
  String get statusTaxiing => 'Taxiing';

  @override
  String get statusDeparted => 'Departed';

  @override
  String get liveCaps => 'LIVE';

  @override
  String get nowCaps => 'NOW';

  @override
  String get noArrivalsNow => 'No arrivals online right now.';

  @override
  String get noDeparturesNow => 'No departures online right now.';

  @override
  String get boardNoteArrivals =>
      'ETAs are estimates from each aircraft\'s live position and ground speed.';

  @override
  String get boardNoteDepartures =>
      'Status comes from each aircraft\'s live position and speed. Pilots\' filed times aren\'t in the live data.';

  @override
  String atcOnlineCount(int count) {
    return 'ATC online · $count';
  }

  @override
  String totalCount(int count) {
    return '$count total';
  }

  @override
  String get onTheGround => 'Around the airport';

  @override
  String get noEventsForFilter => 'No events to show.';

  @override
  String eyebrowUpcoming(String network, int count) {
    return '$network · $count UPCOMING';
  }

  @override
  String get filterToday => 'Today';

  @override
  String get filterThisWeek => 'This week';

  @override
  String get filterReminders => 'Reminders';

  @override
  String get todayCaps => 'Today';

  @override
  String get aboutCaption => 'About';

  @override
  String flightsNow(int count) {
    return '$count flights now';
  }

  @override
  String get happeningNow => 'Happening now';

  @override
  String get startsIn => 'Starts in';

  @override
  String get startsLabel => 'Starts';

  @override
  String get endsLabel => 'Ends';

  @override
  String get eventFlights => 'Event flights';

  @override
  String get atcOnlineLabel => 'ATC online';

  @override
  String get showEventOnMap => 'Show event on map';

  @override
  String eventTrafficCount(int count) {
    return 'Event traffic · $count flights';
  }

  @override
  String get menuGroupYou => 'You';

  @override
  String get menuGroupApp => 'App';

  @override
  String get menuGroupMore => 'More';

  @override
  String get menuSupport => 'Support the app';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeLabelSub =>
      'System follows your tablet\'s light or dark setting';

  @override
  String get themeSystemTablet => 'System';

  @override
  String get mapStyleLabel => 'Map style';

  @override
  String get mapStyleSub => 'Match the app theme, or keep the map dark';

  @override
  String get mapStyleMatch => 'Match theme';

  @override
  String get mapStyleDark => 'Always dark';

  @override
  String get dataCaption => 'Data';

  @override
  String get timesSub => 'How times and ETAs are shown';

  @override
  String get languageSub => 'Phone languages first, then English';

  @override
  String get languageDevice => 'Device language';

  @override
  String eventTimeLeft(String time) {
    return '$time left';
  }

  @override
  String get tabOnline => 'Online';

  @override
  String get tabBooked => 'Booked';

  @override
  String eyebrowBookedToday(String count, String network) {
    return '$network · $count BOOKED TODAY';
  }

  @override
  String get searchBookingsHint => 'Search area code or airport ICAO';

  @override
  String get dayToday => 'Today';

  @override
  String get bookedNext2Hours => 'Next 2 hours';

  @override
  String get bookedLaterToday => 'Later today';

  @override
  String get bookingOnlineNow => 'Online now';

  @override
  String get bookingNotOnlineYet => 'Not online yet';

  @override
  String bookingStartsIn(String time) {
    return 'in $time';
  }

  @override
  String get bookingTagEvent => 'Event';

  @override
  String get bookingTagTraining => 'Training';

  @override
  String get bookingTagExam => 'Exam';

  @override
  String get bookingsFootnote =>
      'Tap the bell to get a push when that position actually comes online. Bookings come from VATSIM ATC Bookings.';

  @override
  String get noBookingsDay => 'No ATC booked for this day.';

  @override
  String noBookingsMatch(String query) {
    return 'No bookings match $query.';
  }

  @override
  String get bookedToday => 'Booked today';

  @override
  String get allBookings => 'All bookings';

  @override
  String get noBookingsHere => 'No ATC booked here today.';

  @override
  String bookedBy(String cid) {
    return 'booked by $cid';
  }

  @override
  String get bookingAlertBell => 'Alert me when this position comes online';

  @override
  String bookingAlertSet(String callsign) {
    return 'You\'ll get a push when $callsign comes online.';
  }

  @override
  String bookedTimelineLabel(String airport) {
    return 'Today\'s ATC bookings at $airport';
  }

  @override
  String get timelineNow => 'NOW';

  @override
  String get filtersLabel => 'Filters';

  @override
  String filtersActive(String count) {
    return 'Filters, $count active';
  }

  @override
  String get filterAirliners => 'Airliners';

  @override
  String get filterLightGa => 'Light GA';

  @override
  String get filterHelis => 'Helis';

  @override
  String get phaseOnGround => 'On ground';

  @override
  String get phaseClimbing => 'Climbing';

  @override
  String get phaseCruising => 'Cruising';

  @override
  String get phaseDescending => 'Descending';

  @override
  String get groundShort => 'GND';

  @override
  String levelAndAbove(String level) {
    return '$level and above';
  }

  @override
  String levelBelow(String level) {
    return 'Below $level';
  }

  @override
  String removeFilter(String name) {
    return 'Remove filter $name';
  }

  @override
  String filterShownOf(String total) {
    return 'of $total shown';
  }

  @override
  String get filterMapTitle => 'Filter map';

  @override
  String get filterResetAll => 'Reset all';

  @override
  String get filterPresets => 'PRESETS';

  @override
  String get filterWhatToShow => 'WHAT TO SHOW';

  @override
  String get filterAircraftType => 'AIRCRAFT TYPE';

  @override
  String get flyingNow => 'Flying now';

  @override
  String get filterTypeHint => 'Add a type, e.g. A320 or B738';

  @override
  String nothingFlyingMatches(String query) {
    return 'Nothing flying matches $query';
  }

  @override
  String filterAddCode(String code) {
    return 'Add $code';
  }

  @override
  String get filterAirline => 'AIRLINE';

  @override
  String get filterAirlineHint => 'Add an airline, e.g. SAA or UAE';

  @override
  String get filterAltitude => 'ALTITUDE';

  @override
  String get filterPhase => 'FLIGHT PHASE';

  @override
  String get filterAlsoOnMap => 'ALSO ON THE MAP';

  @override
  String get filterAtcLayer => 'ATC sectors and airports';

  @override
  String get filterAtcLayerNote => 'Staffed FIRs, approach circles, tower dots';

  @override
  String get filterFade => 'Fade other traffic';

  @override
  String get filterFadeNote =>
      'Keep filtered-out planes as faint dots instead of hiding them';

  @override
  String get presetNameHint => 'Preset name';

  @override
  String get saveLabel => 'Save';

  @override
  String get filterSavePreset => 'Save as preset';

  @override
  String filterShowFlights(String count) {
    return 'Show $count flights';
  }

  @override
  String deletePreset(String name) {
    return 'Delete preset $name';
  }

  @override
  String get worldView => 'World view';

  @override
  String get flatMap => 'Flat map';

  @override
  String get pilotsLower => 'pilots';

  @override
  String get facingYou => 'facing you';

  @override
  String get globeHint => 'Drag to spin · pinch to zoom in';

  @override
  String get spinWest => 'Spin west';

  @override
  String get spinEast => 'Spin east';

  @override
  String get dayNight => 'Day / night';

  @override
  String get staffedFir => 'Staffed FIR';

  @override
  String get regionEurope => 'Europe';

  @override
  String get regionAfrica => 'Africa';

  @override
  String get regionAsia => 'Asia';

  @override
  String get regionOceania => 'Oceania';

  @override
  String get regionNorthAmerica => 'North America';

  @override
  String get regionSouthAmerica => 'South America';

  @override
  String get regionAtlantic => 'Atlantic';

  @override
  String get regionPacific => 'Pacific';

  @override
  String get regionIndianOcean => 'Indian Ocean';

  @override
  String get regionArctic => 'Arctic';

  @override
  String get regionAntarctica => 'Antarctica';

  @override
  String worldViewGlobeLabel(String count) {
    return 'Globe showing $count live flights. Drag to spin.';
  }

  @override
  String get atcHidden => 'ATC hidden';

  @override
  String get showAtcAgain => 'ATC hidden. Show ATC sectors and airports again';
}
