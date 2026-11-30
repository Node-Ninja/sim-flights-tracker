import 'json.dart';

class EventSummary {
  final int id;
  final String name;
  final DateTime start;
  final DateTime end;
  final String poster;

  const EventSummary({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    required this.poster,
  });

  bool isLive(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  factory EventSummary.fromJson(Json json) => EventSummary(
    id: integer(json['id']),
    name: str(json['name']),
    start: dateTime(json['startTime']) ?? DateTime.now().toUtc(),
    end: dateTime(json['endTime']) ?? DateTime.now().toUtc(),
    poster: str(json['poster']),
  );
}

class EventRoute {
  final String departure;
  final String arrival;
  final String route;

  const EventRoute(this.departure, this.arrival, this.route);
}

class EventDetails {
  final int id;
  final String name;
  final String link;
  final String shortDescription;
  final String description;
  final String banner;
  final DateTime? start;
  final DateTime? end;
  final List<String> airports;
  final List<EventRoute> routes;
  final List<String> organisers;

  const EventDetails({
    required this.id,
    required this.name,
    required this.link,
    required this.shortDescription,
    required this.description,
    required this.banner,
    this.start,
    this.end,
    this.airports = const [],
    this.routes = const [],
    this.organisers = const [],
  });

  factory EventDetails.fromJson(Json json) => EventDetails(
    id: integer(json['id']),
    name: str(json['name']),
    link: str(json['link']),
    shortDescription: str(json['short_description']),
    description: str(json['description']),
    banner: str(json['banner']),
    start: dateTime(json['start_time']),
    end: dateTime(json['end_time']),
    airports: list(
      json['airports'],
      (a) => str(a['icao']),
    ).where((s) => s.isNotEmpty).toList(),
    routes: list(
      json['routes'],
      (r) =>
          EventRoute(str(r['departure']), str(r['arrival']), str(r['route'])),
    ),
    organisers: list(
      json['organisers'],
      (o) => [
        o['division'],
        o['subdivision'],
      ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
    ).where((s) => s.isNotEmpty).toList(),
  );
}
