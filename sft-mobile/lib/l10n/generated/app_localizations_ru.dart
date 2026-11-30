// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get tabHome => 'Главная';

  @override
  String get tabControl => 'Диспетчеры';

  @override
  String get tabFlights => 'Рейсы';

  @override
  String get tabMap => 'Карта';

  @override
  String get tabMenu => 'Меню';

  @override
  String get back => 'Назад';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get viewMore => 'Ещё';

  @override
  String get loading => 'Загрузка…';

  @override
  String get remove => 'Удалить';

  @override
  String get done => 'Готово';

  @override
  String get details => 'Подробнее';

  @override
  String get appNameCaps => 'SIM FLIGHTS TRACKER';

  @override
  String get agoJustNow => 'только что';

  @override
  String agoSeconds(Object seconds) {
    return '$seconds с назад';
  }

  @override
  String agoMinutes(Object minutes) {
    return '$minutes мин назад';
  }

  @override
  String durationHoursMinutes(Object hours, Object minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationMinutes(Object minutes) {
    return '$minutes мин';
  }

  @override
  String leadMinutes(Object minutes) {
    return '$minutes мин';
  }

  @override
  String leadHours(Object hours) {
    return '$hours ч';
  }

  @override
  String eyebrowOnline(Object count, Object network) {
    return '$network · $count В СЕТИ';
  }

  @override
  String eyebrowAirborne(Object count, Object network) {
    return '$network · $count В ВОЗДУХЕ';
  }

  @override
  String eyebrowUpdated(Object ago, Object network) {
    return '$network · ОБНОВЛЕНО $ago';
  }

  @override
  String liveNetwork(Object network) {
    return 'ОНЛАЙН · $network';
  }

  @override
  String connectingNetwork(Object network) {
    return 'ПОДКЛЮЧЕНИЕ · $network';
  }

  @override
  String lastUpdate(Object ago) {
    return 'ОБНОВЛЕНО $ago';
  }

  @override
  String get pilotsInTheAir => 'пилотов\nв воздухе';

  @override
  String get controllersLower => 'диспетчеров';

  @override
  String get observersLower => 'наблюдателей';

  @override
  String get sectionEvents => 'События';

  @override
  String get sectionFlights => 'Рейсы';

  @override
  String get noFlightsOnline => 'Сейчас нет рейсов в сети.';

  @override
  String get controlTitle => 'Диспетчеры';

  @override
  String get searchAtcHint => 'Код района или ICAO аэропорта';

  @override
  String get noControllersOnline => 'Нет диспетчеров в сети.';

  @override
  String noPositionsMatch(Object query) {
    return 'Нет позиций по запросу «$query».';
  }

  @override
  String get noFurtherDetails => 'Нет подробностей об этой позиции.';

  @override
  String get controllerLabel => 'Диспетчер';

  @override
  String get onlineSince => 'В сети с';

  @override
  String get controllerInfo => 'Информация диспетчера';

  @override
  String get facilityDelivery => 'Деливери';

  @override
  String get facilityGround => 'Руление';

  @override
  String get facilityTower => 'Вышка';

  @override
  String get facilityApproach => 'Подход';

  @override
  String get facilityDeparture => 'Вылет';

  @override
  String get facilityCenter => 'Центр';

  @override
  String get facilityService => 'Полётно-информационная служба';

  @override
  String get facilityObserver => 'Наблюдатель';

  @override
  String get facilityOther => 'Другое';

  @override
  String get phaseBoarding => 'Посадка';

  @override
  String get phaseCircuits => 'Круги';

  @override
  String get phaseDeparting => 'Взлёт';

  @override
  String get phaseEnRoute => 'В пути';

  @override
  String get phaseArriving => 'Скоро прибытие';

  @override
  String get phaseArrived => 'Прибыл';

  @override
  String get phaseUnknown => 'Неизвестно';

  @override
  String get flightsTitle => 'Рейсы';

  @override
  String get searchFlightHint => 'Поиск по номеру рейса';

  @override
  String noFlightsMatch(Object query) {
    return 'Нет рейсов по запросу «$query».';
  }

  @override
  String get noFlightPlan => 'Нет плана полёта';

  @override
  String get statAlt => 'ВЫС';

  @override
  String get statGs => 'ПС';

  @override
  String get statHdg => 'КУРС';

  @override
  String flightGone(Object callsign) {
    return '$callsign больше не подключён к сети.';
  }

  @override
  String get crewCaptain => 'КВС';

  @override
  String get crewCompany => 'АК';

  @override
  String get crewAircraft => 'ВС';

  @override
  String get unknownPilot => 'Неизвестный пилот';

  @override
  String get pilotInCommand => 'Командир воздушного судна';

  @override
  String get unknownAircraft => 'Неизвестное ВС';

  @override
  String enginesCount(Object count) {
    return 'двигателей: $count';
  }

  @override
  String get flightPlanCaps => 'ПЛАН ПОЛЁТА';

  @override
  String get noFlightPlanFiled => 'План полёта ещё не подан.';

  @override
  String get altitude => 'Высота';

  @override
  String get speed => 'Скорость';

  @override
  String get groundSpeedShort => 'Путевая';

  @override
  String get heading => 'Курс';

  @override
  String get squawk => 'Сквок';

  @override
  String get eta => 'Прибытие';

  @override
  String get timeToDestinationCaps => 'ВРЕМЯ ДО ПРИБЫТИЯ';

  @override
  String get nmTravelled => 'nm пройдено';

  @override
  String get nmToGo => 'nm осталось';

  @override
  String totalDistance(Object distance) {
    return 'Всего $distance nm';
  }

  @override
  String get filedAltitude => 'Заявленная высота';

  @override
  String get alternate => 'Запасной';

  @override
  String get aircraft => 'Воздушное судно';

  @override
  String get noRouteFiled => 'Маршрут не подан.';

  @override
  String noFlightMatchingOnline(Object query) {
    return 'Рейс «$query» сейчас не в сети.';
  }

  @override
  String get airportsEyebrow => 'METAR · ВПП · УВД';

  @override
  String get airportsTitle => 'Аэропорты';

  @override
  String get searchAirportHint => 'Название аэропорта или ICAO';

  @override
  String get typeThreeLetters => 'Введите не менее 3 букв и нажмите поиск.';

  @override
  String noAirportsMatch(Object query) {
    return 'Нет аэропортов по запросу «$query».';
  }

  @override
  String noAirportFound(Object icao) {
    return 'Аэропорт $icao не найден.';
  }

  @override
  String elevationFt(Object feet) {
    return 'Превышение $feet ft';
  }

  @override
  String get metar => 'METAR';

  @override
  String get noMetar => 'Для этого аэропорта нет METAR.';

  @override
  String get metarFailed => 'Не удалось загрузить METAR.';

  @override
  String get runways => 'ВПП';

  @override
  String get onlineControllers => 'Диспетчеры в сети';

  @override
  String get noAtcHere => 'Сейчас здесь нет УВД.';

  @override
  String get atis => 'ATIS';

  @override
  String get frequenciesNavaids => 'Частоты · Радиосредства';

  @override
  String get eventsTitle => 'События';

  @override
  String noEventsOn(Object date) {
    return 'Нет событий на $date.';
  }

  @override
  String eventFinished(Object range) {
    return '$range · завершено';
  }

  @override
  String get previousWeek => 'Предыдущая неделя';

  @override
  String get nextWeek => 'Следующая неделя';

  @override
  String get inProgressCaps => 'ИДЁТ';

  @override
  String get noEventDetails => 'Подробности об этом событии не опубликованы.';

  @override
  String get airportsCaption => 'Аэропорты';

  @override
  String get routesCaption => 'Маршруты';

  @override
  String get reminderChannelName => 'Напоминания о событиях';

  @override
  String get reminderChannelDescription =>
      'Напоминания о событиях VATSIM и IVAO';

  @override
  String reminderBody(Object lead, Object time) {
    return 'Начало через $lead · $time';
  }

  @override
  String reminderSetFor(Object event) {
    return 'Напоминание о «$event» установлено';
  }

  @override
  String setReminderFor(Object event) {
    return 'Напомнить о «$event»';
  }

  @override
  String get remindMe => 'Напомнить';

  @override
  String reminderBeforeStart(Object lead) {
    return 'Напоминание за $lead до начала';
  }

  @override
  String reminderConfirm(Object event, Object lead) {
    return 'Напомню за $lead до «$event».';
  }

  @override
  String get notificationsOffReminders =>
      'Уведомления для Sim Flights Tracker отключены. Разрешите их в настройках телефона, чтобы получать напоминания.';

  @override
  String get remindMeCaps => 'НАПОМНИТЬ';

  @override
  String get reminderCaps => 'НАПОМИНАНИЕ';

  @override
  String get eventStartsCaps => 'НАЧАЛО';

  @override
  String reminderTooSoon(Object lead) {
    return 'Событие начнётся меньше чем через $lead, для напоминания уже слишком поздно.';
  }

  @override
  String get beforeEventStarts => 'до начала события';

  @override
  String get setReminder => 'Установить';

  @override
  String get updateReminder => 'Изменить';

  @override
  String get removeReminder => 'Удалить напоминание';

  @override
  String get unitMinCaps => 'МИН';

  @override
  String get unitHourCaps => 'ЧАС';

  @override
  String get unitHoursCaps => 'ЧАСА';

  @override
  String leadBefore(Object lead) {
    return 'за $lead';
  }

  @override
  String get menuTitle => 'Меню';

  @override
  String get menuProfile => 'Профиль VATSIM';

  @override
  String get menuProfileSub => 'Ваш профиль и полёты';

  @override
  String get menuStats => 'Статистика сети';

  @override
  String get menuStatsSub => 'Лидеры среди авиакомпаний, аэропортов и ВС';

  @override
  String get menuAirports => 'Поиск аэропорта';

  @override
  String get menuAirportsSub => 'METAR, ВПП и УВД в сети';

  @override
  String get menuAlerts => 'Уведомления';

  @override
  String get menuAlertsSub => 'Оповещения о выходе УВД в эфир';

  @override
  String get menuEvents => 'События';

  @override
  String get menuEventsSub => 'Что происходит в сети';

  @override
  String get menuSettings => 'Настройки';

  @override
  String get menuSettingsSub => 'Сеть, время, оформление и язык';

  @override
  String get menuFeature => 'Предложить функцию';

  @override
  String get menuFeatureSub => 'Подскажите, что сделать дальше';

  @override
  String get menuAbout => 'О приложении';

  @override
  String menuAboutSub(Object network) {
    return 'Sim Flights Tracker для $network';
  }

  @override
  String get enjoyingSft => 'Нравится SFT? ';

  @override
  String get buyMeCoffee => 'Угостите кофе';

  @override
  String get preferencesCaps => 'ПАРАМЕТРЫ';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get networkCaption => 'Сеть';

  @override
  String get networkNoteVatsim =>
      'Рейсы, диспетчеры, события, оповещения и карта показываются для этой сети.';

  @override
  String get networkNoteIvao =>
      'Рейсы, диспетчеры, события, оповещения и карта показываются для этой сети. Вход в VATSIM и голосовые станции на IVAO скрыты.';

  @override
  String get timesCaption => 'Время';

  @override
  String get zuluUtc => 'Zulu (UTC)';

  @override
  String get localTime => 'Местное';

  @override
  String nowTime(Object time) {
    return 'Сейчас: $time';
  }

  @override
  String get appearanceCaption => 'Оформление';

  @override
  String get themeSystem => 'Как на телефоне';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get languageCaption => 'Язык';

  @override
  String get languageSystem => 'Язык телефона';

  @override
  String get vatsimAccount => 'Аккаунт VATSIM';

  @override
  String get notSignedIn => 'Вход не выполнен';

  @override
  String get signIn => 'Войти';

  @override
  String cidValue(Object cid) {
    return 'CID $cid';
  }

  @override
  String get alertsCaption => 'Оповещения';

  @override
  String get atcAlerts => 'Оповещения УВД';

  @override
  String get manage => 'Управлять';

  @override
  String get feedbackCaps => 'ОТЗЫВ';

  @override
  String get requestFeatureTitle => 'Предложить функцию';

  @override
  String get requestFeatureIntro =>
      'Есть идея новой функции или улучшения? Расскажите!';

  @override
  String get emailOptional => 'Эл. почта (необязательно)';

  @override
  String get emailInvalid => 'Это не похоже на адрес эл. почты.';

  @override
  String get featureTitleHint => 'Название функции';

  @override
  String get featureTitleRequired => 'Дайте идее короткое название.';

  @override
  String get featureDescriptionHint =>
      'Опишите функцию, которую хотите видеть в приложении';

  @override
  String get featureDescriptionShort =>
      'Расскажите подробнее (не менее 10 символов).';

  @override
  String get contactConsent =>
      'Я согласен, чтобы разработчик связался со мной по этому запросу.';

  @override
  String get sending => 'Отправка…';

  @override
  String get submit => 'Отправить';

  @override
  String get requestSent => 'Спасибо! Запрос отправлен.';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String get aboutBody1 =>
      'Sim Flights Tracker отслеживает воздушные суда в сетях VATSIM и IVAO по общедоступным данным обеих сетей. Это личный бесплатный проект Node-Ninja, не одобренный VATSIM или IVAO.';

  @override
  String get aboutBody2 =>
      'Все сторонние названия, логотипы и товарные знаки, включая бренды авиакомпаний, принадлежат их владельцам. Они приводятся только для информации и не означают связи, спонсорства или одобрения со стороны владельцев. Приложение не связано с какими-либо авиакомпаниями или сетями авиасимуляции и не спонсируется и не одобряется ими.';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String versionBuild(Object build, Object version) {
    return 'Версия $version · сборка $build';
  }

  @override
  String couldntOpen(Object url) {
    return 'Не удалось открыть $url';
  }

  @override
  String get tipJarCaps => 'ПОДДЕРЖКА';

  @override
  String get supportTitle => 'Поддержать приложение';

  @override
  String get thankYouCaptain => 'Спасибо, командир';

  @override
  String get supportThanksBody =>
      'Ваша поддержка помогает серверам работать, а новым функциям появляться. Это очень ценно.';

  @override
  String get supportIntro =>
      'Нравится Sim Flights Tracker? Небольшой вклад помогает сохранить его бесплатным и развивать. Оценка в магазине тоже помогает.';

  @override
  String get noSupportOptions => 'Сейчас варианты поддержки недоступны.';

  @override
  String get storeUnavailable => 'Магазин недоступен на этом устройстве.';

  @override
  String get storeTimeout =>
      'Не удалось связаться с Google Play. Проверьте, что Play Маркет установлен и вы вошли в аккаунт.';

  @override
  String get paymentFailed => 'Платёж не прошёл. Попробуйте позже.';

  @override
  String get paymentsByGoogle =>
      'Платежи обрабатывает Google Play. О возврате средств читайте в правилах Google Play.';

  @override
  String get refundPolicy => 'Правила возврата Google Play';

  @override
  String get vatsimProfileCaps => 'ПРОФИЛЬ VATSIM';

  @override
  String get signInWithVatsim => 'Войти через VATSIM';

  @override
  String get profileSignInIntro =>
      'Ваши часы, история полётов и диспетчерской работы.';

  @override
  String get starting => 'Запуск…';

  @override
  String get pilotRating => 'Пилот';

  @override
  String get controllerRating => 'Диспетчер';

  @override
  String get flightHistory => 'История полётов';

  @override
  String get controlHistory => 'История УВД';

  @override
  String get nothingYet => 'Пока ничего нет.';

  @override
  String get signOutVatsim => 'Выйти из VATSIM';

  @override
  String get pilotHours => 'Часы пилота';

  @override
  String get atcHours => 'Часы УВД';

  @override
  String get supHours => 'Часы SUP';

  @override
  String get onlineNow => 'В сети';

  @override
  String get signInCancelled => 'Вход через VATSIM отменён или не удался.';

  @override
  String get signInStartFailed =>
      'Не удалось начать вход через VATSIM. Попробуйте позже.';

  @override
  String get statsTitle => 'Статистика сети';

  @override
  String get pilots => 'Пилоты';

  @override
  String get controllers => 'Диспетчеры';

  @override
  String get observers => 'Наблюдатели';

  @override
  String get atcOnlineCaps => 'УВД В СЕТИ';

  @override
  String get topAirlinesCaps => 'ЛИДЕРЫ СРЕДИ АВИАКОМПАНИЙ';

  @override
  String mostFromTo(Object from, Object to) {
    return 'Чаще из $from · чаще в $to';
  }

  @override
  String get busiestAirportsCaps => 'САМЫЕ ЗАГРУЖЕННЫЕ АЭРОПОРТЫ';

  @override
  String get mostUsedAircraftCaps => 'САМЫЕ ПОПУЛЯРНЫЕ ВС';

  @override
  String aircraftShareNote(Object total) {
    return 'Доля среди $total рейсов с указанным типом ВС';
  }

  @override
  String depArr(Object arr, Object dep) {
    return '$dep выл · $arr приб';
  }

  @override
  String get departures => 'Вылеты';

  @override
  String get arrivals => 'Прилёты';

  @override
  String get pushNotificationsCaps => 'PUSH-УВЕДОМЛЕНИЯ';

  @override
  String alertsIntro(Object max) {
    return 'Получайте уведомление, когда диспетчер выходит в эфир в аэропорту или районе, за которым вы следите. До $max оповещений.';
  }

  @override
  String get turnOnAlerts => 'Включить оповещения';

  @override
  String get noAlertsYet =>
      'Пока нет оповещений. Добавьте для своего аэропорта или любимого района.';

  @override
  String get addAtcAlert => 'Добавить оповещение';

  @override
  String get removeAlert => 'Удалить оповещение';

  @override
  String get pickArea => 'Выберите район из списка.';

  @override
  String get invalidAirport => 'Введите корректный код ICAO, например EGLL.';

  @override
  String get newAtcAlert => 'Новое оповещение';

  @override
  String get airportTab => 'Аэропорт';

  @override
  String get areaTab => 'Район (CTR)';

  @override
  String get airportIcaoHint => 'ICAO аэропорта, напр. EGLL';

  @override
  String get alertCodeNote =>
      'Используйте код из позывного диспетчера (некоторые аэропорты США используют код FAA, напр. JFK_TWR).';

  @override
  String get searchAreaHint => 'Район, напр. London или EGTT';

  @override
  String get creating => 'Создание…';

  @override
  String get createAlert => 'Создать';

  @override
  String get notificationsOffAlerts =>
      'Уведомления для Sim Flights Tracker отключены. Разрешите их в настройках телефона, чтобы получать оповещения УВД.';

  @override
  String get pushTokenFailed =>
      'Не удалось получить push-токен Firebase. Попробуйте ещё раз.';

  @override
  String get registerFailed =>
      'Не удалось зарегистрировать устройство для оповещений. Попробуйте позже.';

  @override
  String get turnOnAlertsFirst => 'Сначала включите оповещения.';

  @override
  String maxAlertsReached(Object max) {
    return 'Можно иметь не более $max оповещений. Удалите одно, чтобы добавить новое.';
  }

  @override
  String alertExists(Object callsign) {
    return 'Оповещение для $callsign уже есть.';
  }

  @override
  String get airlineDetailsCaps => 'АВИАКОМПАНИЯ';

  @override
  String get callsignLabel => 'Позывной';

  @override
  String get countryLabel => 'Страна';

  @override
  String get icaoLabel => 'ИКАО';

  @override
  String get iataLabel => 'ИАТА';

  @override
  String get virtualAirline => 'Виртуальная авиакомпания';

  @override
  String get noAirlineDetails => 'Нет данных об авиакомпании этого рейса.';

  @override
  String observedAt(Object time) {
    return 'Наблюдение $time';
  }

  @override
  String get navaids => 'Радиосредства';

  @override
  String get atisInformation => 'Информация';

  @override
  String get errorOffline => 'Нет связи с сервером. Проверьте подключение.';

  @override
  String get errorTimeout => 'Сервер слишком долго не отвечал.';

  @override
  String get errorRefused =>
      'Сервер отклонил запрос (не пройдена проверка приложения).';

  @override
  String errorServer(Object code) {
    return 'Ошибка сервера ($code).';
  }

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errorAlertsRefused => 'Сервер уведомлений отклонил запрос.';

  @override
  String get loaderText => 'Получение данных';

  @override
  String get tipTitle => 'Нажмите, чтобы узнать больше';

  @override
  String get tipFlightDetails =>
      'Нажмите на номер рейса, чтобы узнать об авиакомпании, или на аэропорт — погода, полосы и диспетчеры онлайн.';

  @override
  String get tipAirline => 'Авиакомпания';

  @override
  String get tipDeparture => 'Аэропорт вылета';

  @override
  String get tipArrival => 'Аэропорт прилёта';

  @override
  String get gotIt => 'Понятно';

  @override
  String get showTips => 'Показывать подсказки';

  @override
  String get showTipsSub => 'Подсказки при первом открытии экрана';

  @override
  String get errTitleOffline => 'Нет подключения';

  @override
  String get errTitleTimeout => 'Сервер отвечает слишком долго';

  @override
  String get errTitleServer => 'Что-то пошло не так на нашей стороне';

  @override
  String get errTitleGeneric => 'Не удалось загрузить';

  @override
  String flightGoneTitle(Object callsign) {
    return '$callsign покинул сеть';
  }

  @override
  String get flightGoneMessage =>
      'Пилот отключился или рейс завершён, поэтому данных в реальном времени больше нет.';

  @override
  String get backToFlights => 'Назад к рейсам';

  @override
  String get viewDetails => 'Подробнее';

  @override
  String get cruiseSpeed => 'Крейсерская скорость';

  @override
  String get remarksCaps => 'Примечания';

  @override
  String get duration => 'Длительность';

  @override
  String get aircraftTracked => 'Сопровождалось ВС';

  @override
  String get aircraftSeen => 'Замечено ВС';

  @override
  String get squawksAssigned => 'Назначено кодов';

  @override
  String get noticeEyebrow => 'NOTAM · ОБЪЯВЛЕНИЕ';

  @override
  String get serviceNotice => 'СЛУЖЕБНОЕ СООБЩЕНИЕ';

  @override
  String get dismissNotice => 'Закрыть уведомление';

  @override
  String get expandNotice => 'Показать полностью';

  @override
  String get collapseNotice => 'Свернуть уведомление';

  @override
  String get offlineMessage =>
      'Проверьте Wi-Fi или мобильный интернет. Приложение продолжит работу само, как только связь появится.';

  @override
  String get waitingForConnection => 'Ожидание подключения…';

  @override
  String get noMatchesTitle => 'Ничего не найдено';

  @override
  String get backToTheSkies => 'Обратно в небо';

  @override
  String get boardingPassCaps => 'ПОСАДОЧНЫЙ ТАЛОН';

  @override
  String get firstClassCaps => 'ПЕРВЫЙ КЛАСС';

  @override
  String get passFrom => 'ОТКУДА';

  @override
  String get passTo => 'КУДА';

  @override
  String get passFlight => 'Рейс';

  @override
  String get passDate => 'Дата';

  @override
  String get passSeat => 'Место';

  @override
  String get passGate => 'Выход';

  @override
  String get passCoffee => 'Кофе для экипажа';

  @override
  String get yourFlightCaps => 'ВАШ РЕЙС';

  @override
  String get yourFlight => 'Ваш рейс';

  @override
  String get allFlightsCaps => 'ВСЕ РЕЙСЫ';

  @override
  String get youTag => 'ВЫ';

  @override
  String get you => 'Вы';

  @override
  String connectedAs(Object cid) {
    return 'Подключены как $cid';
  }

  @override
  String get timeLeft => 'Осталось';

  @override
  String get distanceToGo => 'До цели';

  @override
  String get statLeft => 'ОСТ';

  @override
  String get destinationAtc => 'УВД прибытия';

  @override
  String get noAtcOnline => 'Нет в сети';

  @override
  String get showOnMap => 'На карте';

  @override
  String get goToMyFlight => 'К моему рейсу';

  @override
  String get runwayClosed => 'Закрыта';

  @override
  String get eventModeLive => 'РЕЖИМ СОБЫТИЯ · В ЭФИРЕ';

  @override
  String get viewOnMap => 'Показать на карте';

  @override
  String get exitEventMode => 'Выйти';

  @override
  String get eventTrafficOnly => 'Только трафик события';

  @override
  String get eventTag => 'СОБЫТИЕ';

  @override
  String get eventFlightsLabel => 'рейсов';

  @override
  String get eventAirportsLabel => 'аэропортов';

  @override
  String get tabEvents => 'События';

  @override
  String get closeLabel => 'Закрыть';

  @override
  String get fullDetails => 'Подробнее';

  @override
  String get follow => 'Следить';

  @override
  String get following => 'Слежение';

  @override
  String get layerSectors => 'Секторы';

  @override
  String get layerTracks => 'Треки';

  @override
  String get layerBoundaries => 'Границы аэропортов';

  @override
  String get layerRings => 'Круги подхода';

  @override
  String get layerTraffic => 'Трафик';

  @override
  String get zoomIn => 'Приблизить';

  @override
  String get zoomOut => 'Отдалить';

  @override
  String get searchMapHint => 'Рейс, аэропорт, сектор';

  @override
  String inViewCount(String count) {
    return 'В обзоре $count';
  }

  @override
  String get atcShort => 'УВД';

  @override
  String get distanceLabel => 'Расстояние';

  @override
  String get pilotLabel => 'Пилот';

  @override
  String get altitudeProfile => 'Профиль высоты';

  @override
  String get routeCaption => 'Маршрут';

  @override
  String get atcAlongRoute => 'УВД на маршруте';

  @override
  String get flightPlanCaption => 'План полёта';

  @override
  String get aircraftLabel => 'Самолёт';

  @override
  String nothingMatches(String query) {
    return 'Ничего не найдено по запросу «$query».';
  }

  @override
  String get liveNetworkTitle => 'Сеть онлайн';

  @override
  String get searchEverythingHint => 'Рейс, аэропорт или диспетчер';

  @override
  String get controllersLabel => 'Диспетчеры';

  @override
  String get observersLabel => 'Наблюдатели';

  @override
  String get openMap => 'Открыть карту';

  @override
  String get busiestAirports => 'Самые загруженные аэропорты · движения';

  @override
  String get allEvents => 'Все события';

  @override
  String get noUpcomingEvents => 'Нет предстоящих событий.';

  @override
  String eventUntil(String time) {
    return 'Сейчас · до $time';
  }

  @override
  String get liveTag => 'ОНЛАЙН';

  @override
  String get atcByType => 'УВД онлайн по типам';

  @override
  String get searchFlightsTableHint => 'Позывной, аэропорт или тип';

  @override
  String pilotsCount(String count) {
    return 'ПИЛОТОВ: $count';
  }

  @override
  String get filterAll => 'Все';

  @override
  String get filterArriving => 'Прибывают';

  @override
  String get filterAny => 'Любой';

  @override
  String get filterAirliner => 'Лайнер';

  @override
  String get filterGa => 'АОН';

  @override
  String get filterHelicopter => 'Вертолёт';

  @override
  String get airportFilterHint => 'ICAO, напр. EGLL';

  @override
  String get phaseCaption => 'Этап';

  @override
  String get aircraftCaption => 'Самолёт';

  @override
  String get airportCaption => 'Аэропорт';

  @override
  String get colCallsign => 'Позывной';

  @override
  String get colRoute => 'Маршрут';

  @override
  String get colType => 'Тип';

  @override
  String get colAlt => 'Выс.';

  @override
  String get colGs => 'ПС';

  @override
  String get colProgress => 'Прогресс';

  @override
  String get colFlight => 'Рейс';

  @override
  String get colFrom => 'Откуда';

  @override
  String get colTo => 'Куда';

  @override
  String get colStatus => 'Статус';

  @override
  String get ratingLabel => 'Рейтинг';

  @override
  String get onlineFor => 'Онлайн';

  @override
  String get trafficInArea => 'Трафик в зоне';

  @override
  String get statusLanded => 'Приземлился';

  @override
  String get statusFinal => 'Финальная';

  @override
  String get statusApproach => 'Заход';

  @override
  String get statusDescending => 'Снижение';

  @override
  String get statusNotDeparted => 'Не вылетел';

  @override
  String get statusAtGate => 'У выхода';

  @override
  String get statusTaxiing => 'Руление';

  @override
  String get statusDeparted => 'Вылетел';

  @override
  String get liveCaps => 'ОНЛАЙН';

  @override
  String get nowCaps => 'СЕЙЧАС';

  @override
  String get noArrivalsNow => 'Сейчас нет прибывающих рейсов.';

  @override
  String get noDeparturesNow => 'Сейчас нет вылетающих рейсов.';

  @override
  String get boardNoteArrivals =>
      'Время прибытия рассчитывается по текущему положению и путевой скорости самолёта.';

  @override
  String get boardNoteDepartures =>
      'Статус определяется по текущему положению и скорости. Плановое время вылета в данных не передаётся.';

  @override
  String atcOnlineCount(int count) {
    return 'УВД онлайн · $count';
  }

  @override
  String totalCount(int count) {
    return 'всего $count';
  }

  @override
  String get onTheGround => 'Вокруг аэропорта';

  @override
  String get noEventsForFilter => 'Нет событий для показа.';

  @override
  String eyebrowUpcoming(String network, int count) {
    return '$network · ПРЕДСТОИТ: $count';
  }

  @override
  String get filterToday => 'Сегодня';

  @override
  String get filterThisWeek => 'На этой неделе';

  @override
  String get filterReminders => 'Напоминания';

  @override
  String get todayCaps => 'Сегодня';

  @override
  String get aboutCaption => 'О событии';

  @override
  String flightsNow(int count) {
    return 'рейсов сейчас: $count';
  }

  @override
  String get happeningNow => 'Идёт сейчас';

  @override
  String get startsIn => 'Начнётся через';

  @override
  String get startsLabel => 'Начало';

  @override
  String get endsLabel => 'Конец';

  @override
  String get eventFlights => 'Рейсы события';

  @override
  String get atcOnlineLabel => 'УВД онлайн';

  @override
  String get showEventOnMap => 'Показать на карте';

  @override
  String eventTrafficCount(int count) {
    return 'Трафик события · рейсов: $count';
  }

  @override
  String get menuGroupYou => 'Вы';

  @override
  String get menuGroupApp => 'Приложение';

  @override
  String get menuGroupMore => 'Ещё';

  @override
  String get menuSupport => 'Поддержать приложение';

  @override
  String get themeLabel => 'Тема';

  @override
  String get themeLabelSub => '«Система» следует настройке планшета';

  @override
  String get themeSystemTablet => 'Система';

  @override
  String get mapStyleLabel => 'Стиль карты';

  @override
  String get mapStyleSub => 'Как в теме приложения или всегда тёмная';

  @override
  String get mapStyleMatch => 'Как тема';

  @override
  String get mapStyleDark => 'Всегда тёмная';

  @override
  String get dataCaption => 'Данные';

  @override
  String get timesSub => 'Как показывать время';

  @override
  String get languageSub => 'Сначала языки устройства, затем английский';

  @override
  String get languageDevice => 'Язык устройства';

  @override
  String eventTimeLeft(String time) {
    return 'осталось $time';
  }

  @override
  String get tabOnline => 'В сети';

  @override
  String get tabBooked => 'Брони';

  @override
  String eyebrowBookedToday(String count, String network) {
    return '$network · $count БРОНЕЙ СЕГОДНЯ';
  }

  @override
  String get searchBookingsHint => 'Код зоны или ICAO аэропорта';

  @override
  String get dayToday => 'Сегодня';

  @override
  String get bookedNext2Hours => 'Ближайшие 2 часа';

  @override
  String get bookedLaterToday => 'Позже сегодня';

  @override
  String get bookingOnlineNow => 'Сейчас в сети';

  @override
  String get bookingNotOnlineYet => 'Ещё не в сети';

  @override
  String bookingStartsIn(String time) {
    return 'через $time';
  }

  @override
  String get bookingTagEvent => 'Событие';

  @override
  String get bookingTagTraining => 'Обучение';

  @override
  String get bookingTagExam => 'Экзамен';

  @override
  String get bookingsFootnote =>
      'Нажмите на колокольчик, чтобы получить уведомление, когда позиция действительно выйдет в эфир. Брони из VATSIM ATC Bookings.';

  @override
  String get noBookingsDay => 'На этот день брони УВД нет.';

  @override
  String noBookingsMatch(String query) {
    return 'Нет броней по запросу $query.';
  }

  @override
  String get bookedToday => 'Брони на сегодня';

  @override
  String get allBookings => 'Все брони';

  @override
  String get noBookingsHere => 'Сегодня здесь нет броней УВД.';

  @override
  String bookedBy(String cid) {
    return 'бронь $cid';
  }

  @override
  String get bookingAlertBell => 'Сообщить, когда позиция выйдет в эфир';

  @override
  String bookingAlertSet(String callsign) {
    return 'Вы получите уведомление, когда $callsign выйдет в эфир.';
  }

  @override
  String bookedTimelineLabel(String airport) {
    return 'Брони УВД на сегодня: $airport';
  }

  @override
  String get timelineNow => 'СЕЙЧАС';

  @override
  String get filtersLabel => 'Фильтры';

  @override
  String filtersActive(String count) {
    return 'Фильтры, активно: $count';
  }

  @override
  String get filterAirliners => 'Авиалайнеры';

  @override
  String get filterLightGa => 'Лёгкая АОН';

  @override
  String get filterHelis => 'Вертолёты';

  @override
  String get phaseOnGround => 'На земле';

  @override
  String get phaseClimbing => 'Набор';

  @override
  String get phaseCruising => 'Крейсер';

  @override
  String get phaseDescending => 'Снижение';

  @override
  String get groundShort => 'ЗЕМЛЯ';

  @override
  String levelAndAbove(String level) {
    return '$level и выше';
  }

  @override
  String levelBelow(String level) {
    return 'Ниже $level';
  }

  @override
  String removeFilter(String name) {
    return 'Убрать фильтр $name';
  }

  @override
  String filterShownOf(String total) {
    return 'из $total показано';
  }

  @override
  String get filterMapTitle => 'Фильтр карты';

  @override
  String get filterResetAll => 'Сбросить всё';

  @override
  String get filterPresets => 'НАБОРЫ';

  @override
  String get filterWhatToShow => 'ЧТО ПОКАЗЫВАТЬ';

  @override
  String get filterAircraftType => 'ТИП ВС';

  @override
  String get flyingNow => 'Сейчас в воздухе';

  @override
  String get filterTypeHint => 'Добавьте тип, напр. A320 или B738';

  @override
  String nothingFlyingMatches(String query) {
    return 'Нет рейсов, подходящих под $query';
  }

  @override
  String filterAddCode(String code) {
    return 'Добавить $code';
  }

  @override
  String get filterAirline => 'АВИАКОМПАНИЯ';

  @override
  String get filterAirlineHint => 'Добавьте авиакомпанию, напр. SAA или UAE';

  @override
  String get filterAltitude => 'ВЫСОТА';

  @override
  String get filterPhase => 'ЭТАП ПОЛЁТА';

  @override
  String get filterAlsoOnMap => 'ТАКЖЕ НА КАРТЕ';

  @override
  String get filterAtcLayer => 'Секторы УВД и аэропорты';

  @override
  String get filterAtcLayerNote => 'Активные РПИ, круги подхода, точки вышек';

  @override
  String get filterFade => 'Приглушить остальной трафик';

  @override
  String get filterFadeNote =>
      'Показывать отфильтрованные самолёты бледными точками, а не скрывать их';

  @override
  String get presetNameHint => 'Название набора';

  @override
  String get saveLabel => 'Сохранить';

  @override
  String get filterSavePreset => 'Сохранить набор';

  @override
  String filterShowFlights(String count) {
    return 'Показать рейсы: $count';
  }

  @override
  String deletePreset(String name) {
    return 'Удалить набор $name';
  }

  @override
  String get worldView => 'Глобус';

  @override
  String get flatMap => 'Плоская карта';

  @override
  String get pilotsLower => 'пилотов';

  @override
  String get facingYou => 'на виду';

  @override
  String get globeHint =>
      'Тяните, чтобы вращать · сведите пальцы для увеличения';

  @override
  String get spinWest => 'Повернуть на запад';

  @override
  String get spinEast => 'Повернуть на восток';

  @override
  String get dayNight => 'День / ночь';

  @override
  String get staffedFir => 'Активные FIR';

  @override
  String get regionEurope => 'Европа';

  @override
  String get regionAfrica => 'Африка';

  @override
  String get regionAsia => 'Азия';

  @override
  String get regionOceania => 'Океания';

  @override
  String get regionNorthAmerica => 'Северная Америка';

  @override
  String get regionSouthAmerica => 'Южная Америка';

  @override
  String get regionAtlantic => 'Атлантика';

  @override
  String get regionPacific => 'Тихий океан';

  @override
  String get regionIndianOcean => 'Индийский океан';

  @override
  String get regionArctic => 'Арктика';

  @override
  String get regionAntarctica => 'Антарктида';

  @override
  String worldViewGlobeLabel(String count) {
    return 'Глобус: рейсов онлайн — $count. Тяните, чтобы вращать.';
  }

  @override
  String get atcHidden => 'УВД скрыто';

  @override
  String get showAtcAgain =>
      'УВД скрыто. Снова показать секторы УВД и аэропорты';
}
