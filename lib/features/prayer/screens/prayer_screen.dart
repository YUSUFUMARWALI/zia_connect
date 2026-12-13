import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/prayer_model.dart';
import '../services/prayer_service.dart';
import '../widgets/prayer_card.dart';

/// Prayer times, countdown and Qiblah bearing for the airport location.
class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key, this.service});

  final PrayerService? service;

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  late final PrayerService _service = widget.service ?? PrayerService();

  PrayerMethod _method = PrayerMethod.mwl;
  PrayerTimes? _today;
  DateTime? _tomorrowFajr;
  String? _errorMessage;
  bool _isLoading = true;

  late DateTime _now = DateTime.now();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _load();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final method = await _service.loadDefaultMethod();
    if (!mounted) return;

    setState(() => _method = method);
    _calculate();
  }

  void _calculate() {
    final now = DateTime.now();
    try {
      final today = _service.timesFor(date: now, method: _method);
      final tomorrow = _service.timesFor(
        date: now.add(const Duration(days: 1)),
        method: _method,
      );
      setState(() {
        _today = today;
        _tomorrowFajr = tomorrow.fajr;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      setState(() {
        _today = null;
        _tomorrowFajr = null;
        _isLoading = false;
        _errorMessage = context.l10n.dataUnavailable;
      });
    }
  }

  PrayerTime? get _nextPrayer {
    final today = _today;
    if (today == null) return null;
    final next = today.nextToday(_now);
    if (next != null) return next;
    final tomorrow = _tomorrowFajr;
    if (tomorrow == null) return null;
    return PrayerTime(PrayerName.fajr, tomorrow);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = _today;
    final next = _nextPrayer;
    final current = today?.current(_now);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerTitle)),
      body: SafeArea(
        child: _isLoading
            ? const LoadingView()
            : today == null
            ? ErrorStateView(
                message: _errorMessage ?? l10n.dataUnavailable,
                onRetry: () async => _load(),
              )
            : RefreshIndicator(
                onRefresh: () async => _calculate(),
                child: ContentWidth(
                  maxWidth: 640,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.nextPrayerLabel,
                                style: theme.textTheme.labelMedium,
                              ),
                              const SizedBox(height: 4),
                              if (next == null)
                                Text(
                                  l10n.dataUnavailable,
                                  style: theme.textTheme.titleMedium,
                                )
                              else ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        next.name.label(l10n),
                                        style: theme.textTheme.headlineSmall,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.time(next.time),
                                      style: theme.textTheme.titleLarge,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  '${l10n.timeRemainingLabel}: '
                                  '${AppFormatters.duration(next.time.difference(_now))}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                              if (current != null) ...[
                                const SizedBox(height: AppSpacing.sm),
                                StatusChip(
                                  label:
                                      '${l10n.currentPrayerLabel}: '
                                      '${current.name.label(l10n)}',
                                  color: theme.colorScheme.primary,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<PrayerMethod>(
                        initialValue: _method,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.calculationMethodLabel,
                        ),
                        items: [
                          for (final method in PrayerMethod.values)
                            DropdownMenuItem(
                              value: method,
                              child: Text(method.label(l10n)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _method = value);
                          _calculate();
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final entry in today.entries)
                        PrayerCard(
                          entry: entry,
                          isNext: next != null &&
                              next.name == entry.name &&
                              next.time.day == entry.time.day,
                          isCurrent: current != null &&
                              current.name == entry.name,
                        ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.explore_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    l10n.qiblahTitle,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                '${l10n.qiblahBearingLabel}: '
                                '${_service.qiblahBearing.toStringAsFixed(1)}°',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                l10n.qiblahNote,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      InlineMessage(
                        message: l10n.prayerSourceNote,
                        isError: false,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${l10n.locationLabel}: ${l10n.airportLocation}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
