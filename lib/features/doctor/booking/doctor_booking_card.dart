import 'package:flutter/material.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'package:dentalink/core/models/doctor_booking.dart';

class DoctorBookingCard extends StatefulWidget {
  final DoctorBooking booking;
  final VoidCallback? onDetailPressed;

  const DoctorBookingCard({
    super.key,
    required this.booking,
    this.onDetailPressed,
  });

  @override
  State<DoctorBookingCard> createState() => _DoctorBookingCardState();
}

class _DoctorBookingCardState extends State<DoctorBookingCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B4FAA),
            Color(0xFF1F6DCF),
            Color(0xFF2A8EE7),
            Color(0xFF41B8FF),
            Color(0xFF66D5FF),
          ],
          stops: [0.0, 0.45, 0.8, 0.95, 1.0],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            offset: const Offset(0, 10),
            blurRadius: 22,
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          initiallyExpanded: _isExpanded,
          onExpansionChanged: (expanded) {
            setState(() {
              _isExpanded = expanded;
            });
          },
          tilePadding: const EdgeInsets.all(20),
          childrenPadding: const EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: 20,
          ),
          backgroundColor: Colors.transparent,
          collapsedBackgroundColor: Colors.transparent,
          title: _buildCollapsedContent(),
          iconColor: Colors.white,
          collapsedIconColor: Colors.white,
          trailing: _QueueBadge(queueNumber: widget.booking.queueNumber),
          children: [_buildExpandedContent()],
        ),
      ),
    );
  }

  Widget _buildCollapsedContent() {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.white.withValues(alpha: 0.25),
          backgroundImage: widget.booking.patientPhoto != null
              ? NetworkImage(widget.booking.patientPhoto!)
              : null,
          child: widget.booking.patientPhoto == null
              ? const Icon(Icons.person, color: Colors.white, size: 32)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.booking.patientName ?? 'Nama Pasien',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'Jadwal: ${widget.booking.startTime ?? '00:00:00'} | ${widget.booking.bookingDate}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        _buildSectionTitle('Informasi Lengkap'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 18,
          runSpacing: 12,
          children: [
            _InfoRow(
              label: 'Nama Lengkap',
              value: widget.booking.patient?.user.fullName ??
                  widget.booking.patientName ??
                  'Nama Pasien',
            ),
            _InfoRow(
              label: 'Tanggal Lahir',
              value: widget.booking.patient?.user.formattedBirthDate ?? '-',
            ),
            _InfoRow(
              label: 'Umur',
              value: widget.booking.patient?.user.age.toString() ?? '-',
            ),
            _InfoRow(
              label: 'Jenis Kelamin',
              value: widget.booking.patient?.user.gender ?? '-',
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildSectionTitle('Pelayanan Yang Dipesan'),
        const SizedBox(height: 12),
        _buildServicesList(),
        const SizedBox(height: 20),
        _buildSectionTitle('Keluhan Pasien'),
        const SizedBox(height: 10),
        Text(
          widget.booking.complaint ?? 'Tidak ada keluhan',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            height: 1.5,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 20),
        Center(
          child: ElevatedButton(
            onPressed: widget.onDetailPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.darkBlue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Lihat Detail',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String label) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }

  Widget _buildServicesList() {
    final services = widget.booking.serviceObjects?.map((s) => s.name).toList() ??
                   widget.booking.services ??
                   [];

    if (services.isEmpty) {
      return const Text(
        'Tidak ada layanan yang dipesan',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
        ),
      );
    }

    final splitIndex = (services.length / 2).ceil();
    final firstColumn = services.sublist(0, splitIndex);
    final secondColumn = services.sublist(splitIndex);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _ServiceListColumn(items: firstColumn)),
        const SizedBox(width: 16),
        Expanded(child: _ServiceListColumn(items: secondColumn)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueBadge extends StatelessWidget {
  final int queueNumber;

  const _QueueBadge({required this.queueNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Center(
          child: Text(
            queueNumber.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: AppColors.darkBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceListColumn extends StatelessWidget {
  final List<String> items;

  const _ServiceListColumn({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '• ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
