import 'package:flutter/material.dart';
import '../../theme/pavio_spacing.dart';
import '../../widgets/pavio_menu_row.dart';
import '../auth/auth_repository.dart';
import 'amenities_repository.dart';
import 'amenities_screen.dart';

/// The way into amenities from Home. It takes no space at a hostel that offers none, or
/// while that is not known.
class AmenitiesEntry extends StatefulWidget {
  const AmenitiesEntry({super.key, required this.auth, this.repository});

  final AuthRepository auth;
  final AmenitiesRepository? repository;

  @override
  State<AmenitiesEntry> createState() => _AmenitiesEntryState();
}

class _AmenitiesEntryState extends State<AmenitiesEntry> {
  late final AmenitiesRepository _repository =
      widget.repository ?? AmenitiesRepository();
  bool _show = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final session = await widget.auth.currentSession();
      if (session == null) return;
      final overview = await _repository.overview(session.accessToken);
      var show = overview.amenities.isNotEmpty || overview.services.isNotEmpty;
      // After a plan lapses nothing new can be booked, but a booking already made can
      // still be cancelled, and things already handed over still collected.
      if (!show) {
        show =
            (await _repository.bookings(
              session.accessToken,
            )).any((b) => b.isCurrent) ||
            (await _repository.orders(
              session.accessToken,
            )).any((o) => o.needsAttention);
      }
      if (mounted) setState(() => _show = show);
    } catch (_) {
      // Non-fatal, like the other Home summaries.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: PavioSpacing.s12),
      child: PavioMenuRow(
        icon: Icons.local_laundry_service_outlined,
        label: 'Amenities',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                AmenitiesScreen(auth: widget.auth, repository: _repository),
          ),
        ),
      ),
    );
  }
}
