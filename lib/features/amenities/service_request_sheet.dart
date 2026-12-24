import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

const _per = {'piece': 'each', 'kg': 'a kg', 'bag': 'a bag'};

/// "₹10 each".
String itemPrice(ServiceItem item) =>
    '${formatPaise(item.price)} ${_per[item.unit] ?? item.unit}';

/// The days a drop-off can still be asked for, as India days.
List<String> dropOffDays(Service service, DateTime now) {
  final today = indiaDay(now);
  final time = indiaClock(now);
  final nowText =
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  return [
    for (var ahead = 0; ahead <= service.advanceDays; ahead++)
      indiaDay(now.add(Duration(days: ahead))),
  ].where((day) {
    if (day == today && nowText.compareTo(service.closesAt) >= 0) return false;
    // DateTime counts Monday as 1 and Sunday as 7.
    return !service.weeklyOffDays.contains(DateTime.parse(day).weekday % 7);
  }).toList();
}

/// Asking for a drop-off: which day, about how many things, and anything to know.
/// Pops true once the request is in.
class ServiceRequestSheet extends StatefulWidget {
  const ServiceRequestSheet({
    super.key,
    required this.auth,
    required this.repository,
    required this.service,
    required this.clock,
  });

  final AuthRepository auth;
  final AmenitiesRepository repository;
  final Service service;
  final DateTime Function() clock;

  @override
  State<ServiceRequestSheet> createState() => _ServiceRequestSheetState();
}

class _ServiceRequestSheetState extends State<ServiceRequestSheet> {
  late final List<String> _days = dropOffDays(widget.service, widget.clock());
  late String? _day = _days.isEmpty ? null : _days.first;
  final _note = TextEditingController();
  int _count = 5;
  bool _sending = false;
  String? _error;
  // Kept per request, so trying again after a lost reply does not ask twice.
  final _keys = <String, String>{};

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final note = _note.text.trim();
    try {
      final session = await widget.auth.currentSession();
      if (session == null) throw StateError('no active session');
      await widget.repository.requestOrder(
        session.accessToken,
        amenityId: widget.service.amenityId,
        dropOffDate: _day!,
        estimatedCount: _count,
        note: note.isEmpty ? null : note,
        idempotencyKey: _keys.putIfAbsent(
          '$_day|$_count|$note',
          newIdempotencyKey,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = error is ApiException
            ? error.message
            : 'That did not work. Try again';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    return Padding(
      // Lifts the sheet above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PavioSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(service.name, style: PavioText.h2),
              Text(
                'Ready about ${service.turnaroundHours} hours after you drop off.',
                style: muted,
              ),
              const SizedBox(height: PavioSpacing.s16),
              for (final item in service.items)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: PavioSpacing.s4,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(item.name, style: PavioText.body)),
                      Text(
                        itemPrice(item),
                        style: PavioText.body.copyWith(
                          color: PavioColors.gold800,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                'You pay for what the desk counts, on your next invoice.',
                style: muted,
              ),
              const SizedBox(height: PavioSpacing.s20),
              Text('Drop off on', style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              if (_days.isEmpty)
                Text('No day is open right now.', style: muted)
              else
                Wrap(
                  spacing: PavioSpacing.s8,
                  runSpacing: PavioSpacing.s4,
                  children: [
                    for (final day in _days)
                      ChoiceChip(
                        label: Text(dayLabel(day, widget.clock())),
                        selected: _day == day,
                        onSelected: _sending
                            ? null
                            : (_) => setState(() => _day = day),
                      ),
                  ],
                ),
              const SizedBox(height: PavioSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'About how many things',
                      style: PavioText.label,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fewer',
                    onPressed: _count > 1
                        ? () => setState(() => _count--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_count', style: PavioText.h3),
                  IconButton(
                    tooltip: 'More',
                    onPressed: _count < 500
                        ? () => setState(() => _count++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _note,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Anything to know (optional)',
                ),
              ),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: PavioText.body.copyWith(
                    color: PavioColors.negativeTextOnTint,
                  ),
                ),
                const SizedBox(height: PavioSpacing.s8),
              ],
              PavioPrimaryButton(
                label: 'Ask for drop-off',
                loading: _sending,
                onPressed: _day == null ? null : _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
