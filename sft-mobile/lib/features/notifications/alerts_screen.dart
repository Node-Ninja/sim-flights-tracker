import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../data/sft_api.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../control/control_widgets.dart';
import 'alerts.dart';
import '../../core/l10n.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(alertsDeviceProvider);
    final subs = ref.watch(alertSubscriptionsProvider);
    final enabled = device.value != null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            ScreenHeader(
              eyebrow: context.l10n.pushNotificationsCaps,
              title: context.l10n.atcAlerts,
              showBack: true,
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.alertsIntro('$maxAlerts'),
              style: AppText.body(
                14,
                color: context.colors.textSoft,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            if (device.isLoading)
              const Padding(padding: EdgeInsets.all(24), child: Loading())
            else if (!enabled) ...[
              if (device.hasError) ...[
                Text(
                  describeError(context, device.error!),
                  style: AppText.body(
                    13,
                    color: context.colors.coralSoft,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _PrimaryButton(
                label: context.l10n.turnOnAlerts,
                onPressed: () =>
                    ref.read(alertsDeviceProvider.notifier).enable(),
              ),
            ] else ...[
              switch (subs) {
                AsyncData(:final value) when value.isEmpty => StateMessage(
                  message: context.l10n.noAlertsYet,
                  icon: Icons.notifications_none,
                ),
                AsyncData(:final value) => Column(
                  children: [for (final s in value) _AlertRow(sub: s)],
                ),
                AsyncError(:final error) => ErrorPanel(
                  error: error,
                  onRetry: () => ref.invalidate(alertSubscriptionsProvider),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Loading(),
                ),
              },
              const SizedBox(height: 18),
              _PrimaryButton(
                label: context.l10n.addAtcAlert,
                onPressed: (subs.value?.length ?? 0) >= maxAlerts
                    ? null
                    : () => _showAddSheet(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => const _AddAlertSheet(),
  );
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _PrimaryButton({required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.coral,
      foregroundColor: AppColors.onAccent,
      disabledBackgroundColor: context.colors.surfaceRaised,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: AppText.body(15, weight: FontWeight.w700),
    ),
    child: Text(label),
  );
}

class _AlertRow extends ConsumerStatefulWidget {
  final AlertSubscription sub;

  const _AlertRow({required this.sub});

  @override
  ConsumerState<_AlertRow> createState() => _AlertRowState();
}

class _AlertRowState extends ConsumerState<_AlertRow> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeError(context, e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.sub;
    final actions = ref.read(alertActionsProvider);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.hairline)),
      ),
      child: Row(
        children: [
          FacilityMark(Facility.fromCallsign(sub.callsign)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.callsign,
                  style: AppText.mono(
                    15,
                    weight: FontWeight.w700,
                    color: sub.active
                        ? context.colors.text
                        : context.colors.textMuted,
                  ),
                ),
                Text(
                  sub.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(12, color: context.colors.textMuted),
                ),
              ],
            ),
          ),
          Switch(
            value: sub.active,
            activeThumbColor: AppColors.teal,
            onChanged: _busy
                ? null
                : (v) => _run(() => actions.setActive(sub.callsign, v)),
          ),
          IconButton(
            tooltip: context.l10n.removeAlert,
            onPressed: _busy
                ? null
                : () => _run(() => actions.remove(sub.callsign)),
            icon: Icon(Icons.delete_outline, color: context.colors.textMuted),
          ),
        ],
      ),
    );
  }
}

const _airportFacilities = [
  Facility.delivery,
  Facility.ground,
  Facility.tower,
  Facility.approach,
  Facility.departure,
];

class _AddAlertSheet extends ConsumerStatefulWidget {
  const _AddAlertSheet();

  @override
  ConsumerState<_AddAlertSheet> createState() => _AddAlertSheetState();
}

class _AddAlertSheetState extends ConsumerState<_AddAlertSheet> {
  bool _area = false;
  Facility _facility = Facility.tower;
  final _airport = TextEditingController();
  final _areaQuery = TextEditingController();
  Sector? _sector;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _airport.dispose();
    _areaQuery.dispose();
    super.dispose();
  }

  String _sectorCallsign(Sector s) =>
      '${(s.callsign ?? s.boundary).replaceAll('-', '_').toUpperCase()}_CTR';

  Future<void> _save() async {
    String callsign;
    String label;
    if (_area) {
      final sector = _sector;
      if (sector == null) {
        return setState(() => _error = context.l10n.pickArea);
      }
      callsign = _sectorCallsign(sector);
      label = sector.name;
    } else {
      final code = _airport.text.trim().toUpperCase();
      final airport = ref.read(airportIndexProvider).value?[code];
      if (code.length < 3 || airport == null) {
        return setState(() => _error = context.l10n.invalidAirport);
      }
      callsign = '${code}_${_facility.code}';
      label = '${airport.name} ${_facility.label}';
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(alertActionsProvider)
          .add(callsign: callsign, label: label);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = describeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sectors = ref.watch(sectorsProvider).value ?? const <Sector>[];
    final q = _areaQuery.text.trim().toLowerCase();
    final matches = q.length < 2 || _sector != null
        ? const <Sector>[]
        : sectors
              .where(
                (s) =>
                    s.name.toLowerCase().contains(q) ||
                    s.icao.toLowerCase().contains(q) ||
                    (s.callsign ?? '').toLowerCase().contains(q),
              )
              .take(6)
              .toList();

    // Selected segments and chips fill with the scheme's secondary container
    // (coral by default); keep them teal so coral is left for the button.
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          secondaryContainer: AppColors.teal.withValues(alpha: 0.28),
          onSecondaryContainer: context.colors.tealBright,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.teal,
          selectionHandleColor: AppColors.teal,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.newAtcAlert, style: AppText.display(28)),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(context.l10n.airportTab),
                ),
                ButtonSegment(value: true, label: Text(context.l10n.areaTab)),
              ],
              selected: {_area},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() {
                _area = v.first;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            if (!_area) ...[
              TextField(
                controller: _airport,
                textCapitalization: TextCapitalization.characters,
                style: AppText.mono(16),
                decoration: InputDecoration(
                  hintText: context.l10n.airportIcaoHint,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in _airportFacilities)
                    ChoiceChip(
                      label: Text(facilityName(context.l10n, f)),
                      selected: _facility == f,
                      onSelected: (_) => setState(() => _facility = f),
                      avatar: FacilityMark(f),
                      showCheckmark: false,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.alertCodeNote,
                style: AppText.body(
                  12,
                  color: context.colors.textMuted,
                  height: 1.4,
                ),
              ),
            ] else ...[
              TextField(
                controller: _areaQuery,
                onChanged: (_) => setState(() => _sector = null),
                decoration: InputDecoration(
                  hintText: context.l10n.searchAreaHint,
                  suffixIcon: _sector == null
                      ? null
                      : Icon(Icons.check, color: context.colors.tealInk),
                ),
              ),
              for (final s in matches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.name, style: AppText.body(15)),
                  subtitle: Text(
                    _sectorCallsign(s),
                    style: AppText.mono(12, color: context.colors.textMuted),
                  ),
                  onTap: () => setState(() {
                    _sector = s;
                    _areaQuery.text = s.name;
                    FocusScope.of(context).unfocus();
                  }),
                ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: AppText.body(13, color: context.colors.coralSoft),
              ),
            ],
            const SizedBox(height: 18),
            _PrimaryButton(
              label: _saving ? context.l10n.creating : context.l10n.createAlert,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
