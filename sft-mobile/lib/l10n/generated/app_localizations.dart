import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_af.dart';
import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tn.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('af'),
    Locale('en'),
    Locale('id'),
    Locale('ru'),
    Locale('tn'),
  ];

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get tabControl;

  /// No description provided for @tabFlights.
  ///
  /// In en, this message translates to:
  /// **'Flights'**
  String get tabFlights;

  /// No description provided for @tabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// No description provided for @tabMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get tabMenu;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get viewMore;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @appNameCaps.
  ///
  /// In en, this message translates to:
  /// **'SIM FLIGHTS TRACKER'**
  String get appNameCaps;

  /// No description provided for @agoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoJustNow;

  /// No description provided for @agoSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s ago'**
  String agoSeconds(Object seconds);

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String agoMinutes(Object minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutes(Object hours, Object minutes);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutes(Object minutes);

  /// No description provided for @leadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String leadMinutes(Object minutes);

  /// No description provided for @leadHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String leadHours(Object hours);

  /// No description provided for @eyebrowOnline.
  ///
  /// In en, this message translates to:
  /// **'{network} · {count} ONLINE'**
  String eyebrowOnline(Object count, Object network);

  /// No description provided for @eyebrowAirborne.
  ///
  /// In en, this message translates to:
  /// **'{network} · {count} AIRBORNE'**
  String eyebrowAirborne(Object count, Object network);

  /// No description provided for @eyebrowUpdated.
  ///
  /// In en, this message translates to:
  /// **'{network} · UPDATED {ago}'**
  String eyebrowUpdated(Object ago, Object network);

  /// No description provided for @liveNetwork.
  ///
  /// In en, this message translates to:
  /// **'LIVE · {network}'**
  String liveNetwork(Object network);

  /// No description provided for @connectingNetwork.
  ///
  /// In en, this message translates to:
  /// **'CONNECTING · {network}'**
  String connectingNetwork(Object network);

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'LAST UPDATE {ago}'**
  String lastUpdate(Object ago);

  /// No description provided for @pilotsInTheAir.
  ///
  /// In en, this message translates to:
  /// **'pilots\nin the air'**
  String get pilotsInTheAir;

  /// No description provided for @controllersLower.
  ///
  /// In en, this message translates to:
  /// **'controllers'**
  String get controllersLower;

  /// No description provided for @observersLower.
  ///
  /// In en, this message translates to:
  /// **'observers'**
  String get observersLower;

  /// No description provided for @sectionEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get sectionEvents;

  /// No description provided for @sectionFlights.
  ///
  /// In en, this message translates to:
  /// **'Flights'**
  String get sectionFlights;

  /// No description provided for @noFlightsOnline.
  ///
  /// In en, this message translates to:
  /// **'No flights online right now.'**
  String get noFlightsOnline;

  /// No description provided for @controlTitle.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get controlTitle;

  /// No description provided for @searchAtcHint.
  ///
  /// In en, this message translates to:
  /// **'Search area code or airport ICAO'**
  String get searchAtcHint;

  /// No description provided for @noControllersOnline.
  ///
  /// In en, this message translates to:
  /// **'No controllers online.'**
  String get noControllersOnline;

  /// No description provided for @noPositionsMatch.
  ///
  /// In en, this message translates to:
  /// **'No positions match “{query}”.'**
  String noPositionsMatch(Object query);

  /// No description provided for @noFurtherDetails.
  ///
  /// In en, this message translates to:
  /// **'No further details for this position.'**
  String get noFurtherDetails;

  /// No description provided for @controllerLabel.
  ///
  /// In en, this message translates to:
  /// **'Controller'**
  String get controllerLabel;

  /// No description provided for @onlineSince.
  ///
  /// In en, this message translates to:
  /// **'Online since'**
  String get onlineSince;

  /// No description provided for @controllerInfo.
  ///
  /// In en, this message translates to:
  /// **'Controller info'**
  String get controllerInfo;

  /// No description provided for @facilityDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get facilityDelivery;

  /// No description provided for @facilityGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get facilityGround;

  /// No description provided for @facilityTower.
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get facilityTower;

  /// No description provided for @facilityApproach.
  ///
  /// In en, this message translates to:
  /// **'Approach'**
  String get facilityApproach;

  /// No description provided for @facilityDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get facilityDeparture;

  /// No description provided for @facilityCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get facilityCenter;

  /// No description provided for @facilityService.
  ///
  /// In en, this message translates to:
  /// **'Flight service'**
  String get facilityService;

  /// No description provided for @facilityObserver.
  ///
  /// In en, this message translates to:
  /// **'Observer'**
  String get facilityObserver;

  /// No description provided for @facilityOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get facilityOther;

  /// No description provided for @phaseBoarding.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get phaseBoarding;

  /// No description provided for @phaseCircuits.
  ///
  /// In en, this message translates to:
  /// **'Circuits'**
  String get phaseCircuits;

  /// No description provided for @phaseDeparting.
  ///
  /// In en, this message translates to:
  /// **'Departing'**
  String get phaseDeparting;

  /// No description provided for @phaseEnRoute.
  ///
  /// In en, this message translates to:
  /// **'En route'**
  String get phaseEnRoute;

  /// No description provided for @phaseArriving.
  ///
  /// In en, this message translates to:
  /// **'Arriving shortly'**
  String get phaseArriving;

  /// No description provided for @phaseArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get phaseArrived;

  /// No description provided for @phaseUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get phaseUnknown;

  /// No description provided for @flightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flights'**
  String get flightsTitle;

  /// No description provided for @searchFlightHint.
  ///
  /// In en, this message translates to:
  /// **'Search with flight number'**
  String get searchFlightHint;

  /// No description provided for @noFlightsMatch.
  ///
  /// In en, this message translates to:
  /// **'No flights match “{query}”.'**
  String noFlightsMatch(Object query);

  /// No description provided for @noFlightPlan.
  ///
  /// In en, this message translates to:
  /// **'No flight plan'**
  String get noFlightPlan;

  /// No description provided for @statAlt.
  ///
  /// In en, this message translates to:
  /// **'ALT'**
  String get statAlt;

  /// No description provided for @statGs.
  ///
  /// In en, this message translates to:
  /// **'GS'**
  String get statGs;

  /// No description provided for @statHdg.
  ///
  /// In en, this message translates to:
  /// **'HDG'**
  String get statHdg;

  /// No description provided for @flightGone.
  ///
  /// In en, this message translates to:
  /// **'{callsign} is no longer connected to the network.'**
  String flightGone(Object callsign);

  /// No description provided for @crewCaptain.
  ///
  /// In en, this message translates to:
  /// **'CAPT'**
  String get crewCaptain;

  /// No description provided for @crewCompany.
  ///
  /// In en, this message translates to:
  /// **'CO'**
  String get crewCompany;

  /// No description provided for @crewAircraft.
  ///
  /// In en, this message translates to:
  /// **'ACFT'**
  String get crewAircraft;

  /// No description provided for @unknownPilot.
  ///
  /// In en, this message translates to:
  /// **'Unknown pilot'**
  String get unknownPilot;

  /// No description provided for @pilotInCommand.
  ///
  /// In en, this message translates to:
  /// **'Pilot in command'**
  String get pilotInCommand;

  /// No description provided for @unknownAircraft.
  ///
  /// In en, this message translates to:
  /// **'Unknown aircraft'**
  String get unknownAircraft;

  /// No description provided for @enginesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} engines'**
  String enginesCount(Object count);

  /// No description provided for @flightPlanCaps.
  ///
  /// In en, this message translates to:
  /// **'FLIGHT PLAN'**
  String get flightPlanCaps;

  /// No description provided for @noFlightPlanFiled.
  ///
  /// In en, this message translates to:
  /// **'No flight plan filed yet.'**
  String get noFlightPlanFiled;

  /// No description provided for @altitude.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get altitude;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @groundSpeedShort.
  ///
  /// In en, this message translates to:
  /// **'Ground spd'**
  String get groundSpeedShort;

  /// No description provided for @heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get heading;

  /// No description provided for @squawk.
  ///
  /// In en, this message translates to:
  /// **'Squawk'**
  String get squawk;

  /// No description provided for @eta.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get eta;

  /// No description provided for @timeToDestinationCaps.
  ///
  /// In en, this message translates to:
  /// **'TIME TO DESTINATION'**
  String get timeToDestinationCaps;

  /// No description provided for @nmTravelled.
  ///
  /// In en, this message translates to:
  /// **'nm travelled'**
  String get nmTravelled;

  /// No description provided for @nmToGo.
  ///
  /// In en, this message translates to:
  /// **'nm to go'**
  String get nmToGo;

  /// No description provided for @totalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance {distance} nm'**
  String totalDistance(Object distance);

  /// No description provided for @filedAltitude.
  ///
  /// In en, this message translates to:
  /// **'Filed altitude'**
  String get filedAltitude;

  /// No description provided for @alternate.
  ///
  /// In en, this message translates to:
  /// **'Alternate'**
  String get alternate;

  /// No description provided for @aircraft.
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get aircraft;

  /// No description provided for @noRouteFiled.
  ///
  /// In en, this message translates to:
  /// **'No route filed.'**
  String get noRouteFiled;

  /// No description provided for @noFlightMatchingOnline.
  ///
  /// In en, this message translates to:
  /// **'No flight matching “{query}” is online.'**
  String noFlightMatchingOnline(Object query);

  /// No description provided for @airportsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'METAR · RUNWAYS · ATC'**
  String get airportsEyebrow;

  /// No description provided for @airportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Airports'**
  String get airportsTitle;

  /// No description provided for @searchAirportHint.
  ///
  /// In en, this message translates to:
  /// **'Search with airport name or ICAO'**
  String get searchAirportHint;

  /// No description provided for @typeThreeLetters.
  ///
  /// In en, this message translates to:
  /// **'Type at least 3 letters and press search.'**
  String get typeThreeLetters;

  /// No description provided for @noAirportsMatch.
  ///
  /// In en, this message translates to:
  /// **'No airports match “{query}”.'**
  String noAirportsMatch(Object query);

  /// No description provided for @noAirportFound.
  ///
  /// In en, this message translates to:
  /// **'No airport found for {icao}.'**
  String noAirportFound(Object icao);

  /// No description provided for @elevationFt.
  ///
  /// In en, this message translates to:
  /// **'Elevation {feet} ft'**
  String elevationFt(Object feet);

  /// No description provided for @metar.
  ///
  /// In en, this message translates to:
  /// **'METAR'**
  String get metar;

  /// No description provided for @noMetar.
  ///
  /// In en, this message translates to:
  /// **'No METAR available for this airport.'**
  String get noMetar;

  /// No description provided for @metarFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the METAR.'**
  String get metarFailed;

  /// No description provided for @runways.
  ///
  /// In en, this message translates to:
  /// **'Runways'**
  String get runways;

  /// No description provided for @onlineControllers.
  ///
  /// In en, this message translates to:
  /// **'Online controllers'**
  String get onlineControllers;

  /// No description provided for @noAtcHere.
  ///
  /// In en, this message translates to:
  /// **'No ATC online here right now.'**
  String get noAtcHere;

  /// No description provided for @atis.
  ///
  /// In en, this message translates to:
  /// **'ATIS'**
  String get atis;

  /// No description provided for @frequenciesNavaids.
  ///
  /// In en, this message translates to:
  /// **'Frequencies · Navaids'**
  String get frequenciesNavaids;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @noEventsOn.
  ///
  /// In en, this message translates to:
  /// **'No events on {date}.'**
  String noEventsOn(Object date);

  /// No description provided for @eventFinished.
  ///
  /// In en, this message translates to:
  /// **'{range} · finished'**
  String eventFinished(Object range);

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @inProgressCaps.
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get inProgressCaps;

  /// No description provided for @noEventDetails.
  ///
  /// In en, this message translates to:
  /// **'No details published for this event.'**
  String get noEventDetails;

  /// No description provided for @airportsCaption.
  ///
  /// In en, this message translates to:
  /// **'Airports'**
  String get airportsCaption;

  /// No description provided for @routesCaption.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get routesCaption;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Event reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for VATSIM and IVAO events you follow'**
  String get reminderChannelDescription;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Starts in {lead} · {time}'**
  String reminderBody(Object lead, Object time);

  /// No description provided for @reminderSetFor.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {event}'**
  String reminderSetFor(Object event);

  /// No description provided for @setReminderFor.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder for {event}'**
  String setReminderFor(Object event);

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @reminderBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Reminder {lead} before the start'**
  String reminderBeforeStart(Object lead);

  /// No description provided for @reminderConfirm.
  ///
  /// In en, this message translates to:
  /// **'I’ll remind you {lead} before {event}.'**
  String reminderConfirm(Object event, Object lead);

  /// No description provided for @notificationsOffReminders.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Sim Flights Tracker. Allow them in your phone’s settings to get reminders.'**
  String get notificationsOffReminders;

  /// No description provided for @remindMeCaps.
  ///
  /// In en, this message translates to:
  /// **'REMIND ME'**
  String get remindMeCaps;

  /// No description provided for @reminderCaps.
  ///
  /// In en, this message translates to:
  /// **'REMINDER'**
  String get reminderCaps;

  /// No description provided for @eventStartsCaps.
  ///
  /// In en, this message translates to:
  /// **'EVENT STARTS'**
  String get eventStartsCaps;

  /// No description provided for @reminderTooSoon.
  ///
  /// In en, this message translates to:
  /// **'This event starts in under {lead}, too soon for a reminder.'**
  String reminderTooSoon(Object lead);

  /// No description provided for @beforeEventStarts.
  ///
  /// In en, this message translates to:
  /// **'before the event starts'**
  String get beforeEventStarts;

  /// No description provided for @setReminder.
  ///
  /// In en, this message translates to:
  /// **'Set reminder'**
  String get setReminder;

  /// No description provided for @updateReminder.
  ///
  /// In en, this message translates to:
  /// **'Update reminder'**
  String get updateReminder;

  /// No description provided for @removeReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get removeReminder;

  /// No description provided for @unitMinCaps.
  ///
  /// In en, this message translates to:
  /// **'MIN'**
  String get unitMinCaps;

  /// No description provided for @unitHourCaps.
  ///
  /// In en, this message translates to:
  /// **'HOUR'**
  String get unitHourCaps;

  /// No description provided for @unitHoursCaps.
  ///
  /// In en, this message translates to:
  /// **'HOURS'**
  String get unitHoursCaps;

  /// No description provided for @leadBefore.
  ///
  /// In en, this message translates to:
  /// **'{lead} before'**
  String leadBefore(Object lead);

  /// No description provided for @menuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// No description provided for @menuProfile.
  ///
  /// In en, this message translates to:
  /// **'VATSIM Profile'**
  String get menuProfile;

  /// No description provided for @menuProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Your profile and flights'**
  String get menuProfileSub;

  /// No description provided for @menuStats.
  ///
  /// In en, this message translates to:
  /// **'Network Statistics'**
  String get menuStats;

  /// No description provided for @menuStatsSub.
  ///
  /// In en, this message translates to:
  /// **'Top airlines, airports and aircraft right now'**
  String get menuStatsSub;

  /// No description provided for @menuAirports.
  ///
  /// In en, this message translates to:
  /// **'Airport Search'**
  String get menuAirports;

  /// No description provided for @menuAirportsSub.
  ///
  /// In en, this message translates to:
  /// **'METAR, runways and online ATC'**
  String get menuAirportsSub;

  /// No description provided for @menuAlerts.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get menuAlerts;

  /// No description provided for @menuAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Alerts when ATC comes online'**
  String get menuAlertsSub;

  /// No description provided for @menuEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get menuEvents;

  /// No description provided for @menuEventsSub.
  ///
  /// In en, this message translates to:
  /// **'What’s on across the network'**
  String get menuEventsSub;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Network, time, appearance and language'**
  String get menuSettingsSub;

  /// No description provided for @menuFeature.
  ///
  /// In en, this message translates to:
  /// **'Request a feature'**
  String get menuFeature;

  /// No description provided for @menuFeatureSub.
  ///
  /// In en, this message translates to:
  /// **'Tell me what to build next'**
  String get menuFeatureSub;

  /// No description provided for @menuAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get menuAbout;

  /// No description provided for @menuAboutSub.
  ///
  /// In en, this message translates to:
  /// **'Sim Flights Tracker for {network}'**
  String menuAboutSub(Object network);

  /// No description provided for @enjoyingSft.
  ///
  /// In en, this message translates to:
  /// **'Enjoying SFT? '**
  String get enjoyingSft;

  /// No description provided for @buyMeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get buyMeCoffee;

  /// No description provided for @preferencesCaps.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferencesCaps;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @networkCaption.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get networkCaption;

  /// No description provided for @networkNoteVatsim.
  ///
  /// In en, this message translates to:
  /// **'Flights, controllers, events, alerts and the map follow this network.'**
  String get networkNoteVatsim;

  /// No description provided for @networkNoteIvao.
  ///
  /// In en, this message translates to:
  /// **'Flights, controllers, events, alerts and the map follow this network. VATSIM sign-in and voice stations are hidden on IVAO.'**
  String get networkNoteIvao;

  /// No description provided for @timesCaption.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get timesCaption;

  /// No description provided for @zuluUtc.
  ///
  /// In en, this message translates to:
  /// **'Zulu (UTC)'**
  String get zuluUtc;

  /// No description provided for @localTime.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get localTime;

  /// No description provided for @nowTime.
  ///
  /// In en, this message translates to:
  /// **'Now: {time}'**
  String nowTime(Object time);

  /// No description provided for @appearanceCaption.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceCaption;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone setting'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageCaption.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageCaption;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @vatsimAccount.
  ///
  /// In en, this message translates to:
  /// **'VATSIM account'**
  String get vatsimAccount;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @cidValue.
  ///
  /// In en, this message translates to:
  /// **'CID {cid}'**
  String cidValue(Object cid);

  /// No description provided for @alertsCaption.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsCaption;

  /// No description provided for @atcAlerts.
  ///
  /// In en, this message translates to:
  /// **'ATC alerts'**
  String get atcAlerts;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @feedbackCaps.
  ///
  /// In en, this message translates to:
  /// **'FEEDBACK'**
  String get feedbackCaps;

  /// No description provided for @requestFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a feature'**
  String get requestFeatureTitle;

  /// No description provided for @requestFeatureIntro.
  ///
  /// In en, this message translates to:
  /// **'Have an idea for a new feature or an improvement to the app? Let me know!'**
  String get requestFeatureIntro;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email address (optional)'**
  String get emailOptional;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t look like an email address.'**
  String get emailInvalid;

  /// No description provided for @featureTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Feature title'**
  String get featureTitleHint;

  /// No description provided for @featureTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Give your idea a short title.'**
  String get featureTitleRequired;

  /// No description provided for @featureDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the feature you would like to see in the app'**
  String get featureDescriptionHint;

  /// No description provided for @featureDescriptionShort.
  ///
  /// In en, this message translates to:
  /// **'Tell me a little more (at least 10 characters).'**
  String get featureDescriptionShort;

  /// No description provided for @contactConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to be contacted by the developer about this request.'**
  String get contactConsent;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your request has been sent.'**
  String get requestSent;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBody1.
  ///
  /// In en, this message translates to:
  /// **'Sim Flights Tracker tracks aircraft that are live on the VATSIM and IVAO networks, using publicly available data from both. It is a personal project by Node-Ninja, offered free of charge, and is not endorsed by VATSIM or IVAO.'**
  String get aboutBody1;

  /// No description provided for @aboutBody2.
  ///
  /// In en, this message translates to:
  /// **'All third-party names, logos and trademarks, including airline brands, belong to their owners. They appear for information only and do not imply any affiliation with, sponsorship by or endorsement from those owners. This app is not affiliated with, sponsored by or endorsed by any airline or flight simulation network.'**
  String get aboutBody2;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @versionBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · build {build}'**
  String versionBuild(Object build, Object version);

  /// No description provided for @couldntOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open {url}'**
  String couldntOpen(Object url);

  /// No description provided for @tipJarCaps.
  ///
  /// In en, this message translates to:
  /// **'TIP JAR'**
  String get tipJarCaps;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the app'**
  String get supportTitle;

  /// No description provided for @thankYouCaptain.
  ///
  /// In en, this message translates to:
  /// **'Thank you, Captain'**
  String get thankYouCaptain;

  /// No description provided for @supportThanksBody.
  ///
  /// In en, this message translates to:
  /// **'Your support keeps the servers running and new features coming. It means a lot.'**
  String get supportThanksBody;

  /// No description provided for @supportIntro.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Sim Flights Tracker? A small contribution helps keep it free and improving. A rating on the store helps too.'**
  String get supportIntro;

  /// No description provided for @noSupportOptions.
  ///
  /// In en, this message translates to:
  /// **'No support options are available right now.'**
  String get noSupportOptions;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store isn’t available on this device.'**
  String get storeUnavailable;

  /// No description provided for @storeTimeout.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach Google Play. Check that the Play Store is installed and you’re signed in.'**
  String get storeTimeout;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment didn’t go through. Please try again later.'**
  String get paymentFailed;

  /// No description provided for @paymentsByGoogle.
  ///
  /// In en, this message translates to:
  /// **'Payments are handled by Google Play. For a refund, see Google Play’s refund policy.'**
  String get paymentsByGoogle;

  /// No description provided for @refundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Google Play refund policy'**
  String get refundPolicy;

  /// No description provided for @vatsimProfileCaps.
  ///
  /// In en, this message translates to:
  /// **'VATSIM PROFILE'**
  String get vatsimProfileCaps;

  /// No description provided for @signInWithVatsim.
  ///
  /// In en, this message translates to:
  /// **'Sign in with VATSIM'**
  String get signInWithVatsim;

  /// No description provided for @profileSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'See your hours, flight history and control history.'**
  String get profileSignInIntro;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get starting;

  /// No description provided for @pilotRating.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get pilotRating;

  /// No description provided for @controllerRating.
  ///
  /// In en, this message translates to:
  /// **'Controller'**
  String get controllerRating;

  /// No description provided for @flightHistory.
  ///
  /// In en, this message translates to:
  /// **'Flight history'**
  String get flightHistory;

  /// No description provided for @controlHistory.
  ///
  /// In en, this message translates to:
  /// **'Control history'**
  String get controlHistory;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get nothingYet;

  /// No description provided for @signOutVatsim.
  ///
  /// In en, this message translates to:
  /// **'Sign out of VATSIM'**
  String get signOutVatsim;

  /// No description provided for @pilotHours.
  ///
  /// In en, this message translates to:
  /// **'Pilot hours'**
  String get pilotHours;

  /// No description provided for @atcHours.
  ///
  /// In en, this message translates to:
  /// **'ATC hours'**
  String get atcHours;

  /// No description provided for @supHours.
  ///
  /// In en, this message translates to:
  /// **'SUP hours'**
  String get supHours;

  /// No description provided for @onlineNow.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineNow;

  /// No description provided for @signInCancelled.
  ///
  /// In en, this message translates to:
  /// **'VATSIM sign-in was cancelled or failed.'**
  String get signInCancelled;

  /// No description provided for @signInStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start VATSIM sign-in. Please try again later.'**
  String get signInStartFailed;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Network stats'**
  String get statsTitle;

  /// No description provided for @pilots.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get pilots;

  /// No description provided for @controllers.
  ///
  /// In en, this message translates to:
  /// **'Controllers'**
  String get controllers;

  /// No description provided for @observers.
  ///
  /// In en, this message translates to:
  /// **'Observers'**
  String get observers;

  /// No description provided for @atcOnlineCaps.
  ///
  /// In en, this message translates to:
  /// **'ATC ONLINE'**
  String get atcOnlineCaps;

  /// No description provided for @topAirlinesCaps.
  ///
  /// In en, this message translates to:
  /// **'TOP AIRLINES'**
  String get topAirlinesCaps;

  /// No description provided for @mostFromTo.
  ///
  /// In en, this message translates to:
  /// **'Most from {from} · most to {to}'**
  String mostFromTo(Object from, Object to);

  /// No description provided for @busiestAirportsCaps.
  ///
  /// In en, this message translates to:
  /// **'BUSIEST AIRPORTS'**
  String get busiestAirportsCaps;

  /// No description provided for @mostUsedAircraftCaps.
  ///
  /// In en, this message translates to:
  /// **'MOST USED AIRCRAFT'**
  String get mostUsedAircraftCaps;

  /// No description provided for @aircraftShareNote.
  ///
  /// In en, this message translates to:
  /// **'Share of the {total} flights with a filed aircraft type'**
  String aircraftShareNote(Object total);

  /// No description provided for @depArr.
  ///
  /// In en, this message translates to:
  /// **'{dep} dep · {arr} arr'**
  String depArr(Object arr, Object dep);

  /// No description provided for @departures.
  ///
  /// In en, this message translates to:
  /// **'Departures'**
  String get departures;

  /// No description provided for @arrivals.
  ///
  /// In en, this message translates to:
  /// **'Arrivals'**
  String get arrivals;

  /// No description provided for @pushNotificationsCaps.
  ///
  /// In en, this message translates to:
  /// **'PUSH NOTIFICATIONS'**
  String get pushNotificationsCaps;

  /// No description provided for @alertsIntro.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when a controller comes online at an airport or area you follow. Up to {max} alerts.'**
  String alertsIntro(Object max);

  /// No description provided for @turnOnAlerts.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts'**
  String get turnOnAlerts;

  /// No description provided for @noAlertsYet.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet. Add one for your home airport or favourite area.'**
  String get noAlertsYet;

  /// No description provided for @addAtcAlert.
  ///
  /// In en, this message translates to:
  /// **'Add ATC alert'**
  String get addAtcAlert;

  /// No description provided for @removeAlert.
  ///
  /// In en, this message translates to:
  /// **'Remove alert'**
  String get removeAlert;

  /// No description provided for @pickArea.
  ///
  /// In en, this message translates to:
  /// **'Pick an area from the list.'**
  String get pickArea;

  /// No description provided for @invalidAirport.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid airport ICAO code, e.g. EGLL.'**
  String get invalidAirport;

  /// No description provided for @newAtcAlert.
  ///
  /// In en, this message translates to:
  /// **'New ATC alert'**
  String get newAtcAlert;

  /// No description provided for @airportTab.
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get airportTab;

  /// No description provided for @areaTab.
  ///
  /// In en, this message translates to:
  /// **'Area (CTR)'**
  String get areaTab;

  /// No description provided for @airportIcaoHint.
  ///
  /// In en, this message translates to:
  /// **'Airport ICAO, e.g. EGLL'**
  String get airportIcaoHint;

  /// No description provided for @alertCodeNote.
  ///
  /// In en, this message translates to:
  /// **'Use the code the controllers use in their callsign (some US airports use the FAA code, e.g. JFK_TWR).'**
  String get alertCodeNote;

  /// No description provided for @searchAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Search area, e.g. London or EGTT'**
  String get searchAreaHint;

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get creating;

  /// No description provided for @createAlert.
  ///
  /// In en, this message translates to:
  /// **'Create alert'**
  String get createAlert;

  /// No description provided for @notificationsOffAlerts.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Sim Flights Tracker. Allow them in your phone’s settings to get ATC alerts.'**
  String get notificationsOffAlerts;

  /// No description provided for @pushTokenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t get a push token from Firebase. Please try again.'**
  String get pushTokenFailed;

  /// No description provided for @registerFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t register this device for alerts. Please try again later.'**
  String get registerFailed;

  /// No description provided for @turnOnAlertsFirst.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts first.'**
  String get turnOnAlertsFirst;

  /// No description provided for @maxAlertsReached.
  ///
  /// In en, this message translates to:
  /// **'You can have up to {max} alerts. Remove one to add another.'**
  String maxAlertsReached(Object max);

  /// No description provided for @alertExists.
  ///
  /// In en, this message translates to:
  /// **'You already have an alert for {callsign}.'**
  String alertExists(Object callsign);

  /// No description provided for @airlineDetailsCaps.
  ///
  /// In en, this message translates to:
  /// **'AIRLINE'**
  String get airlineDetailsCaps;

  /// No description provided for @callsignLabel.
  ///
  /// In en, this message translates to:
  /// **'Callsign'**
  String get callsignLabel;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @icaoLabel.
  ///
  /// In en, this message translates to:
  /// **'ICAO'**
  String get icaoLabel;

  /// No description provided for @iataLabel.
  ///
  /// In en, this message translates to:
  /// **'IATA'**
  String get iataLabel;

  /// No description provided for @virtualAirline.
  ///
  /// In en, this message translates to:
  /// **'Virtual airline'**
  String get virtualAirline;

  /// No description provided for @noAirlineDetails.
  ///
  /// In en, this message translates to:
  /// **'No airline details for this flight.'**
  String get noAirlineDetails;

  /// No description provided for @observedAt.
  ///
  /// In en, this message translates to:
  /// **'Observed {time}'**
  String observedAt(Object time);

  /// No description provided for @navaids.
  ///
  /// In en, this message translates to:
  /// **'Navaids'**
  String get navaids;

  /// No description provided for @atisInformation.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get atisInformation;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the server. Check your connection.'**
  String get errorOffline;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer.'**
  String get errorTimeout;

  /// No description provided for @errorRefused.
  ///
  /// In en, this message translates to:
  /// **'The server refused this request (app verification failed).'**
  String get errorRefused;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error ({code}).'**
  String errorServer(Object code);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorAlertsRefused.
  ///
  /// In en, this message translates to:
  /// **'The notifications server refused the request.'**
  String get errorAlertsRefused;

  /// No description provided for @loaderText.
  ///
  /// In en, this message translates to:
  /// **'Fetching details'**
  String get loaderText;

  /// No description provided for @tipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to explore'**
  String get tipTitle;

  /// No description provided for @tipFlightDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap the flight number for the airline, or either airport for its weather, runways and online ATC.'**
  String get tipFlightDetails;

  /// No description provided for @tipAirline.
  ///
  /// In en, this message translates to:
  /// **'Airline'**
  String get tipAirline;

  /// No description provided for @tipDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure airport'**
  String get tipDeparture;

  /// No description provided for @tipArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival airport'**
  String get tipArrival;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @showTips.
  ///
  /// In en, this message translates to:
  /// **'Show tips'**
  String get showTips;

  /// No description provided for @showTipsSub.
  ///
  /// In en, this message translates to:
  /// **'Hints the first time you open a screen'**
  String get showTipsSub;

  /// No description provided for @errTitleOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get errTitleOffline;

  /// No description provided for @errTitleTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long'**
  String get errTitleTimeout;

  /// No description provided for @errTitleServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side'**
  String get errTitleServer;

  /// No description provided for @errTitleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get errTitleGeneric;

  /// No description provided for @flightGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{callsign} has left the network'**
  String flightGoneTitle(Object callsign);

  /// No description provided for @flightGoneMessage.
  ///
  /// In en, this message translates to:
  /// **'The pilot disconnected or the flight has ended, so there\'s no live data for it any more.'**
  String get flightGoneMessage;

  /// No description provided for @backToFlights.
  ///
  /// In en, this message translates to:
  /// **'Back to flights'**
  String get backToFlights;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @cruiseSpeed.
  ///
  /// In en, this message translates to:
  /// **'Cruise speed'**
  String get cruiseSpeed;

  /// No description provided for @remarksCaps.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarksCaps;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @aircraftTracked.
  ///
  /// In en, this message translates to:
  /// **'Aircraft tracked'**
  String get aircraftTracked;

  /// No description provided for @aircraftSeen.
  ///
  /// In en, this message translates to:
  /// **'Aircraft seen'**
  String get aircraftSeen;

  /// No description provided for @squawksAssigned.
  ///
  /// In en, this message translates to:
  /// **'Squawks assigned'**
  String get squawksAssigned;

  /// No description provided for @noticeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'NOTAM · NOTICE'**
  String get noticeEyebrow;

  /// No description provided for @serviceNotice.
  ///
  /// In en, this message translates to:
  /// **'SERVICE NOTICE'**
  String get serviceNotice;

  /// No description provided for @dismissNotice.
  ///
  /// In en, this message translates to:
  /// **'Dismiss notice'**
  String get dismissNotice;

  /// No description provided for @expandNotice.
  ///
  /// In en, this message translates to:
  /// **'Show the full notice'**
  String get expandNotice;

  /// No description provided for @collapseNotice.
  ///
  /// In en, this message translates to:
  /// **'Collapse notice'**
  String get collapseNotice;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your Wi-Fi or mobile data. The app picks up again by itself as soon as you\'re back online.'**
  String get offlineMessage;

  /// No description provided for @waitingForConnection.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a connection…'**
  String get waitingForConnection;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatchesTitle;

  /// No description provided for @backToTheSkies.
  ///
  /// In en, this message translates to:
  /// **'Back to the skies'**
  String get backToTheSkies;

  /// No description provided for @boardingPassCaps.
  ///
  /// In en, this message translates to:
  /// **'BOARDING PASS'**
  String get boardingPassCaps;

  /// No description provided for @firstClassCaps.
  ///
  /// In en, this message translates to:
  /// **'FIRST CLASS'**
  String get firstClassCaps;

  /// No description provided for @passFrom.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get passFrom;

  /// No description provided for @passTo.
  ///
  /// In en, this message translates to:
  /// **'TO'**
  String get passTo;

  /// No description provided for @passFlight.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get passFlight;

  /// No description provided for @passDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get passDate;

  /// No description provided for @passSeat.
  ///
  /// In en, this message translates to:
  /// **'Seat'**
  String get passSeat;

  /// No description provided for @passGate.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get passGate;

  /// No description provided for @passCoffee.
  ///
  /// In en, this message translates to:
  /// **'A coffee for the crew'**
  String get passCoffee;

  /// No description provided for @yourFlightCaps.
  ///
  /// In en, this message translates to:
  /// **'YOUR FLIGHT'**
  String get yourFlightCaps;

  /// No description provided for @yourFlight.
  ///
  /// In en, this message translates to:
  /// **'Your flight'**
  String get yourFlight;

  /// No description provided for @allFlightsCaps.
  ///
  /// In en, this message translates to:
  /// **'ALL FLIGHTS'**
  String get allFlightsCaps;

  /// No description provided for @youTag.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get youTag;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @connectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected as {cid}'**
  String connectedAs(Object cid);

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @distanceToGo.
  ///
  /// In en, this message translates to:
  /// **'To go'**
  String get distanceToGo;

  /// No description provided for @statLeft.
  ///
  /// In en, this message translates to:
  /// **'LEFT'**
  String get statLeft;

  /// No description provided for @destinationAtc.
  ///
  /// In en, this message translates to:
  /// **'Destination ATC'**
  String get destinationAtc;

  /// No description provided for @noAtcOnline.
  ///
  /// In en, this message translates to:
  /// **'None online'**
  String get noAtcOnline;

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get showOnMap;

  /// No description provided for @goToMyFlight.
  ///
  /// In en, this message translates to:
  /// **'Go to my flight'**
  String get goToMyFlight;

  /// No description provided for @runwayClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get runwayClosed;

  /// No description provided for @eventModeLive.
  ///
  /// In en, this message translates to:
  /// **'EVENT MODE · LIVE'**
  String get eventModeLive;

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get viewOnMap;

  /// No description provided for @exitEventMode.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitEventMode;

  /// No description provided for @eventTrafficOnly.
  ///
  /// In en, this message translates to:
  /// **'Show event traffic only'**
  String get eventTrafficOnly;

  /// No description provided for @eventTag.
  ///
  /// In en, this message translates to:
  /// **'EVENT'**
  String get eventTag;

  /// No description provided for @eventFlightsLabel.
  ///
  /// In en, this message translates to:
  /// **'flights'**
  String get eventFlightsLabel;

  /// No description provided for @eventAirportsLabel.
  ///
  /// In en, this message translates to:
  /// **'airports'**
  String get eventAirportsLabel;

  /// No description provided for @tabEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get tabEvents;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @fullDetails.
  ///
  /// In en, this message translates to:
  /// **'Full details'**
  String get fullDetails;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @layerSectors.
  ///
  /// In en, this message translates to:
  /// **'Sectors'**
  String get layerSectors;

  /// No description provided for @layerTracks.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get layerTracks;

  /// No description provided for @layerBoundaries.
  ///
  /// In en, this message translates to:
  /// **'Airport boundaries'**
  String get layerBoundaries;

  /// No description provided for @layerRings.
  ///
  /// In en, this message translates to:
  /// **'Approach rings'**
  String get layerRings;

  /// No description provided for @layerTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get layerTraffic;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @searchMapHint.
  ///
  /// In en, this message translates to:
  /// **'Flight, airport, sector'**
  String get searchMapHint;

  /// No description provided for @inViewCount.
  ///
  /// In en, this message translates to:
  /// **'In view {count}'**
  String inViewCount(String count);

  /// No description provided for @atcShort.
  ///
  /// In en, this message translates to:
  /// **'ATC'**
  String get atcShort;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @pilotLabel.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get pilotLabel;

  /// No description provided for @altitudeProfile.
  ///
  /// In en, this message translates to:
  /// **'Altitude profile'**
  String get altitudeProfile;

  /// No description provided for @routeCaption.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeCaption;

  /// No description provided for @atcAlongRoute.
  ///
  /// In en, this message translates to:
  /// **'ATC along the route'**
  String get atcAlongRoute;

  /// No description provided for @flightPlanCaption.
  ///
  /// In en, this message translates to:
  /// **'Flight plan'**
  String get flightPlanCaption;

  /// No description provided for @aircraftLabel.
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get aircraftLabel;

  /// No description provided for @nothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing online matches “{query}”.'**
  String nothingMatches(String query);

  /// No description provided for @liveNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Live network'**
  String get liveNetworkTitle;

  /// No description provided for @searchEverythingHint.
  ///
  /// In en, this message translates to:
  /// **'Find flight, airport or controller'**
  String get searchEverythingHint;

  /// No description provided for @controllersLabel.
  ///
  /// In en, this message translates to:
  /// **'Controllers'**
  String get controllersLabel;

  /// No description provided for @observersLabel.
  ///
  /// In en, this message translates to:
  /// **'Observers'**
  String get observersLabel;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// No description provided for @busiestAirports.
  ///
  /// In en, this message translates to:
  /// **'Busiest airports · movements'**
  String get busiestAirports;

  /// No description provided for @allEvents.
  ///
  /// In en, this message translates to:
  /// **'All events'**
  String get allEvents;

  /// No description provided for @noUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No events coming up.'**
  String get noUpcomingEvents;

  /// No description provided for @eventUntil.
  ///
  /// In en, this message translates to:
  /// **'Now · until {time}'**
  String eventUntil(String time);

  /// No description provided for @liveTag.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveTag;

  /// No description provided for @atcByType.
  ///
  /// In en, this message translates to:
  /// **'Online ATC by type'**
  String get atcByType;

  /// No description provided for @searchFlightsTableHint.
  ///
  /// In en, this message translates to:
  /// **'Search callsign, airport or type'**
  String get searchFlightsTableHint;

  /// No description provided for @pilotsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} PILOTS'**
  String pilotsCount(String count);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterArriving.
  ///
  /// In en, this message translates to:
  /// **'Arriving'**
  String get filterArriving;

  /// No description provided for @filterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterAny;

  /// No description provided for @filterAirliner.
  ///
  /// In en, this message translates to:
  /// **'Airliner'**
  String get filterAirliner;

  /// No description provided for @filterGa.
  ///
  /// In en, this message translates to:
  /// **'GA'**
  String get filterGa;

  /// No description provided for @filterHelicopter.
  ///
  /// In en, this message translates to:
  /// **'Helicopter'**
  String get filterHelicopter;

  /// No description provided for @airportFilterHint.
  ///
  /// In en, this message translates to:
  /// **'ICAO, e.g. EGLL'**
  String get airportFilterHint;

  /// No description provided for @phaseCaption.
  ///
  /// In en, this message translates to:
  /// **'Phase'**
  String get phaseCaption;

  /// No description provided for @aircraftCaption.
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get aircraftCaption;

  /// No description provided for @airportCaption.
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get airportCaption;

  /// No description provided for @colCallsign.
  ///
  /// In en, this message translates to:
  /// **'Callsign'**
  String get colCallsign;

  /// No description provided for @colRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get colRoute;

  /// No description provided for @colType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @colAlt.
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get colAlt;

  /// No description provided for @colGs.
  ///
  /// In en, this message translates to:
  /// **'GS'**
  String get colGs;

  /// No description provided for @colProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get colProgress;

  /// No description provided for @colFlight.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get colFlight;

  /// No description provided for @colFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get colFrom;

  /// No description provided for @colTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get colTo;

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get colStatus;

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingLabel;

  /// No description provided for @onlineFor.
  ///
  /// In en, this message translates to:
  /// **'Online for'**
  String get onlineFor;

  /// No description provided for @trafficInArea.
  ///
  /// In en, this message translates to:
  /// **'Traffic in area'**
  String get trafficInArea;

  /// No description provided for @statusLanded.
  ///
  /// In en, this message translates to:
  /// **'Landed'**
  String get statusLanded;

  /// No description provided for @statusFinal.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get statusFinal;

  /// No description provided for @statusApproach.
  ///
  /// In en, this message translates to:
  /// **'Approach'**
  String get statusApproach;

  /// No description provided for @statusDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get statusDescending;

  /// No description provided for @statusNotDeparted.
  ///
  /// In en, this message translates to:
  /// **'Not departed'**
  String get statusNotDeparted;

  /// No description provided for @statusAtGate.
  ///
  /// In en, this message translates to:
  /// **'At gate'**
  String get statusAtGate;

  /// No description provided for @statusTaxiing.
  ///
  /// In en, this message translates to:
  /// **'Taxiing'**
  String get statusTaxiing;

  /// No description provided for @statusDeparted.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get statusDeparted;

  /// No description provided for @liveCaps.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveCaps;

  /// No description provided for @nowCaps.
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get nowCaps;

  /// No description provided for @noArrivalsNow.
  ///
  /// In en, this message translates to:
  /// **'No arrivals online right now.'**
  String get noArrivalsNow;

  /// No description provided for @noDeparturesNow.
  ///
  /// In en, this message translates to:
  /// **'No departures online right now.'**
  String get noDeparturesNow;

  /// No description provided for @boardNoteArrivals.
  ///
  /// In en, this message translates to:
  /// **'ETAs are estimates from each aircraft\'s live position and ground speed.'**
  String get boardNoteArrivals;

  /// No description provided for @boardNoteDepartures.
  ///
  /// In en, this message translates to:
  /// **'Status comes from each aircraft\'s live position and speed. Pilots\' filed times aren\'t in the live data.'**
  String get boardNoteDepartures;

  /// No description provided for @atcOnlineCount.
  ///
  /// In en, this message translates to:
  /// **'ATC online · {count}'**
  String atcOnlineCount(int count);

  /// No description provided for @totalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String totalCount(int count);

  /// No description provided for @onTheGround.
  ///
  /// In en, this message translates to:
  /// **'Around the airport'**
  String get onTheGround;

  /// No description provided for @noEventsForFilter.
  ///
  /// In en, this message translates to:
  /// **'No events to show.'**
  String get noEventsForFilter;

  /// No description provided for @eyebrowUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{network} · {count} UPCOMING'**
  String eyebrowUpcoming(String network, int count);

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get filterThisWeek;

  /// No description provided for @filterReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get filterReminders;

  /// No description provided for @todayCaps.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayCaps;

  /// No description provided for @aboutCaption.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutCaption;

  /// No description provided for @flightsNow.
  ///
  /// In en, this message translates to:
  /// **'{count} flights now'**
  String flightsNow(int count);

  /// No description provided for @happeningNow.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get happeningNow;

  /// No description provided for @startsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in'**
  String get startsIn;

  /// No description provided for @startsLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get startsLabel;

  /// No description provided for @endsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get endsLabel;

  /// No description provided for @eventFlights.
  ///
  /// In en, this message translates to:
  /// **'Event flights'**
  String get eventFlights;

  /// No description provided for @atcOnlineLabel.
  ///
  /// In en, this message translates to:
  /// **'ATC online'**
  String get atcOnlineLabel;

  /// No description provided for @showEventOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show event on map'**
  String get showEventOnMap;

  /// No description provided for @eventTrafficCount.
  ///
  /// In en, this message translates to:
  /// **'Event traffic · {count} flights'**
  String eventTrafficCount(int count);

  /// No description provided for @menuGroupYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get menuGroupYou;

  /// No description provided for @menuGroupApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get menuGroupApp;

  /// No description provided for @menuGroupMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get menuGroupMore;

  /// No description provided for @menuSupport.
  ///
  /// In en, this message translates to:
  /// **'Support the app'**
  String get menuSupport;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeLabelSub.
  ///
  /// In en, this message translates to:
  /// **'System follows your tablet\'s light or dark setting'**
  String get themeLabelSub;

  /// No description provided for @themeSystemTablet.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystemTablet;

  /// No description provided for @mapStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Map style'**
  String get mapStyleLabel;

  /// No description provided for @mapStyleSub.
  ///
  /// In en, this message translates to:
  /// **'Match the app theme, or keep the map dark'**
  String get mapStyleSub;

  /// No description provided for @mapStyleMatch.
  ///
  /// In en, this message translates to:
  /// **'Match theme'**
  String get mapStyleMatch;

  /// No description provided for @mapStyleDark.
  ///
  /// In en, this message translates to:
  /// **'Always dark'**
  String get mapStyleDark;

  /// No description provided for @dataCaption.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataCaption;

  /// No description provided for @timesSub.
  ///
  /// In en, this message translates to:
  /// **'How times and ETAs are shown'**
  String get timesSub;

  /// No description provided for @languageSub.
  ///
  /// In en, this message translates to:
  /// **'Phone languages first, then English'**
  String get languageSub;

  /// No description provided for @languageDevice.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageDevice;

  /// No description provided for @eventTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String eventTimeLeft(String time);

  /// No description provided for @tabOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get tabOnline;

  /// No description provided for @tabBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get tabBooked;

  /// No description provided for @eyebrowBookedToday.
  ///
  /// In en, this message translates to:
  /// **'{network} · {count} BOOKED TODAY'**
  String eyebrowBookedToday(String count, String network);

  /// No description provided for @searchBookingsHint.
  ///
  /// In en, this message translates to:
  /// **'Search area code or airport ICAO'**
  String get searchBookingsHint;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @bookedNext2Hours.
  ///
  /// In en, this message translates to:
  /// **'Next 2 hours'**
  String get bookedNext2Hours;

  /// No description provided for @bookedLaterToday.
  ///
  /// In en, this message translates to:
  /// **'Later today'**
  String get bookedLaterToday;

  /// No description provided for @bookingOnlineNow.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get bookingOnlineNow;

  /// No description provided for @bookingNotOnlineYet.
  ///
  /// In en, this message translates to:
  /// **'Not online yet'**
  String get bookingNotOnlineYet;

  /// No description provided for @bookingStartsIn.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String bookingStartsIn(String time);

  /// No description provided for @bookingTagEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get bookingTagEvent;

  /// No description provided for @bookingTagTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get bookingTagTraining;

  /// No description provided for @bookingTagExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get bookingTagExam;

  /// No description provided for @bookingsFootnote.
  ///
  /// In en, this message translates to:
  /// **'Tap the bell to get a push when that position actually comes online. Bookings come from VATSIM ATC Bookings.'**
  String get bookingsFootnote;

  /// No description provided for @noBookingsDay.
  ///
  /// In en, this message translates to:
  /// **'No ATC booked for this day.'**
  String get noBookingsDay;

  /// No description provided for @noBookingsMatch.
  ///
  /// In en, this message translates to:
  /// **'No bookings match {query}.'**
  String noBookingsMatch(String query);

  /// No description provided for @bookedToday.
  ///
  /// In en, this message translates to:
  /// **'Booked today'**
  String get bookedToday;

  /// No description provided for @allBookings.
  ///
  /// In en, this message translates to:
  /// **'All bookings'**
  String get allBookings;

  /// No description provided for @noBookingsHere.
  ///
  /// In en, this message translates to:
  /// **'No ATC booked here today.'**
  String get noBookingsHere;

  /// No description provided for @bookedBy.
  ///
  /// In en, this message translates to:
  /// **'booked by {cid}'**
  String bookedBy(String cid);

  /// No description provided for @bookingAlertBell.
  ///
  /// In en, this message translates to:
  /// **'Alert me when this position comes online'**
  String get bookingAlertBell;

  /// No description provided for @bookingAlertSet.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a push when {callsign} comes online.'**
  String bookingAlertSet(String callsign);

  /// No description provided for @bookedTimelineLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s ATC bookings at {airport}'**
  String bookedTimelineLabel(String airport);

  /// No description provided for @timelineNow.
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get timelineNow;

  /// No description provided for @filtersLabel.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersLabel;

  /// No description provided for @filtersActive.
  ///
  /// In en, this message translates to:
  /// **'Filters, {count} active'**
  String filtersActive(String count);

  /// No description provided for @filterAirliners.
  ///
  /// In en, this message translates to:
  /// **'Airliners'**
  String get filterAirliners;

  /// No description provided for @filterLightGa.
  ///
  /// In en, this message translates to:
  /// **'Light GA'**
  String get filterLightGa;

  /// No description provided for @filterHelis.
  ///
  /// In en, this message translates to:
  /// **'Helis'**
  String get filterHelis;

  /// No description provided for @phaseOnGround.
  ///
  /// In en, this message translates to:
  /// **'On ground'**
  String get phaseOnGround;

  /// No description provided for @phaseClimbing.
  ///
  /// In en, this message translates to:
  /// **'Climbing'**
  String get phaseClimbing;

  /// No description provided for @phaseCruising.
  ///
  /// In en, this message translates to:
  /// **'Cruising'**
  String get phaseCruising;

  /// No description provided for @phaseDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get phaseDescending;

  /// No description provided for @groundShort.
  ///
  /// In en, this message translates to:
  /// **'GND'**
  String get groundShort;

  /// No description provided for @levelAndAbove.
  ///
  /// In en, this message translates to:
  /// **'{level} and above'**
  String levelAndAbove(String level);

  /// No description provided for @levelBelow.
  ///
  /// In en, this message translates to:
  /// **'Below {level}'**
  String levelBelow(String level);

  /// No description provided for @removeFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove filter {name}'**
  String removeFilter(String name);

  /// No description provided for @filterShownOf.
  ///
  /// In en, this message translates to:
  /// **'of {total} shown'**
  String filterShownOf(String total);

  /// No description provided for @filterMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter map'**
  String get filterMapTitle;

  /// No description provided for @filterResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get filterResetAll;

  /// No description provided for @filterPresets.
  ///
  /// In en, this message translates to:
  /// **'PRESETS'**
  String get filterPresets;

  /// No description provided for @filterWhatToShow.
  ///
  /// In en, this message translates to:
  /// **'WHAT TO SHOW'**
  String get filterWhatToShow;

  /// No description provided for @filterAircraftType.
  ///
  /// In en, this message translates to:
  /// **'AIRCRAFT TYPE'**
  String get filterAircraftType;

  /// No description provided for @flyingNow.
  ///
  /// In en, this message translates to:
  /// **'Flying now'**
  String get flyingNow;

  /// No description provided for @filterTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Add a type, e.g. A320 or B738'**
  String get filterTypeHint;

  /// No description provided for @nothingFlyingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing flying matches {query}'**
  String nothingFlyingMatches(String query);

  /// No description provided for @filterAddCode.
  ///
  /// In en, this message translates to:
  /// **'Add {code}'**
  String filterAddCode(String code);

  /// No description provided for @filterAirline.
  ///
  /// In en, this message translates to:
  /// **'AIRLINE'**
  String get filterAirline;

  /// No description provided for @filterAirlineHint.
  ///
  /// In en, this message translates to:
  /// **'Add an airline, e.g. SAA or UAE'**
  String get filterAirlineHint;

  /// No description provided for @filterAltitude.
  ///
  /// In en, this message translates to:
  /// **'ALTITUDE'**
  String get filterAltitude;

  /// No description provided for @filterPhase.
  ///
  /// In en, this message translates to:
  /// **'FLIGHT PHASE'**
  String get filterPhase;

  /// No description provided for @filterAlsoOnMap.
  ///
  /// In en, this message translates to:
  /// **'ALSO ON THE MAP'**
  String get filterAlsoOnMap;

  /// No description provided for @filterAtcLayer.
  ///
  /// In en, this message translates to:
  /// **'ATC sectors and airports'**
  String get filterAtcLayer;

  /// No description provided for @filterAtcLayerNote.
  ///
  /// In en, this message translates to:
  /// **'Staffed FIRs, approach circles, tower dots'**
  String get filterAtcLayerNote;

  /// No description provided for @filterFade.
  ///
  /// In en, this message translates to:
  /// **'Fade other traffic'**
  String get filterFade;

  /// No description provided for @filterFadeNote.
  ///
  /// In en, this message translates to:
  /// **'Keep filtered-out planes as faint dots instead of hiding them'**
  String get filterFadeNote;

  /// No description provided for @presetNameHint.
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get presetNameHint;

  /// No description provided for @saveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// No description provided for @filterSavePreset.
  ///
  /// In en, this message translates to:
  /// **'Save as preset'**
  String get filterSavePreset;

  /// No description provided for @filterShowFlights.
  ///
  /// In en, this message translates to:
  /// **'Show {count} flights'**
  String filterShowFlights(String count);

  /// No description provided for @deletePreset.
  ///
  /// In en, this message translates to:
  /// **'Delete preset {name}'**
  String deletePreset(String name);

  /// No description provided for @worldView.
  ///
  /// In en, this message translates to:
  /// **'World view'**
  String get worldView;

  /// No description provided for @flatMap.
  ///
  /// In en, this message translates to:
  /// **'Flat map'**
  String get flatMap;

  /// No description provided for @pilotsLower.
  ///
  /// In en, this message translates to:
  /// **'pilots'**
  String get pilotsLower;

  /// No description provided for @facingYou.
  ///
  /// In en, this message translates to:
  /// **'facing you'**
  String get facingYou;

  /// No description provided for @globeHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to spin · pinch to zoom in'**
  String get globeHint;

  /// No description provided for @spinWest.
  ///
  /// In en, this message translates to:
  /// **'Spin west'**
  String get spinWest;

  /// No description provided for @spinEast.
  ///
  /// In en, this message translates to:
  /// **'Spin east'**
  String get spinEast;

  /// No description provided for @dayNight.
  ///
  /// In en, this message translates to:
  /// **'Day / night'**
  String get dayNight;

  /// No description provided for @staffedFir.
  ///
  /// In en, this message translates to:
  /// **'Staffed FIR'**
  String get staffedFir;

  /// No description provided for @regionEurope.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get regionEurope;

  /// No description provided for @regionAfrica.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get regionAfrica;

  /// No description provided for @regionAsia.
  ///
  /// In en, this message translates to:
  /// **'Asia'**
  String get regionAsia;

  /// No description provided for @regionOceania.
  ///
  /// In en, this message translates to:
  /// **'Oceania'**
  String get regionOceania;

  /// No description provided for @regionNorthAmerica.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get regionNorthAmerica;

  /// No description provided for @regionSouthAmerica.
  ///
  /// In en, this message translates to:
  /// **'South America'**
  String get regionSouthAmerica;

  /// No description provided for @regionAtlantic.
  ///
  /// In en, this message translates to:
  /// **'Atlantic'**
  String get regionAtlantic;

  /// No description provided for @regionPacific.
  ///
  /// In en, this message translates to:
  /// **'Pacific'**
  String get regionPacific;

  /// No description provided for @regionIndianOcean.
  ///
  /// In en, this message translates to:
  /// **'Indian Ocean'**
  String get regionIndianOcean;

  /// No description provided for @regionArctic.
  ///
  /// In en, this message translates to:
  /// **'Arctic'**
  String get regionArctic;

  /// No description provided for @regionAntarctica.
  ///
  /// In en, this message translates to:
  /// **'Antarctica'**
  String get regionAntarctica;

  /// No description provided for @worldViewGlobeLabel.
  ///
  /// In en, this message translates to:
  /// **'Globe showing {count} live flights. Drag to spin.'**
  String worldViewGlobeLabel(String count);

  /// No description provided for @atcHidden.
  ///
  /// In en, this message translates to:
  /// **'ATC hidden'**
  String get atcHidden;

  /// No description provided for @showAtcAgain.
  ///
  /// In en, this message translates to:
  /// **'ATC hidden. Show ATC sectors and airports again'**
  String get showAtcAgain;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['af', 'en', 'id', 'ru', 'tn'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'af':
      return AppLocalizationsAf();
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'ru':
      return AppLocalizationsRu();
    case 'tn':
      return AppLocalizationsTn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
