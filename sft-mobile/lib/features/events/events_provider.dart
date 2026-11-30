import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/live_data_provider.dart';
import '../../data/models/event.dart';
import '../../data/sft_api.dart';

/// All published events for the current network, earliest first.
final eventsProvider = FutureProvider<List<EventSummary>>((ref) async {
  final events = await ref
      .read(sftApiProvider)
      .events(ref.watch(networkProvider));
  return events..sort((a, b) => a.start.compareTo(b.start));
});

final eventDetailsProvider = FutureProvider.family<EventDetails?, int>(
  (ref, id) =>
      ref.read(sftApiProvider).eventDetails(id, ref.watch(networkProvider)),
);

/// Events that have not finished yet.
List<EventSummary> upcoming(List<EventSummary> events) {
  final now = DateTime.now().toUtc();
  return events.where((e) => e.end.isAfter(now)).toList();
}
