import 'package:flutter/material.dart';
import '../../constants.dart';

class StatusFilterPills extends StatelessWidget {
  final String applicationStatus;
  final String hireStatus;
  final ValueChanged<String> onApplicationStatusChanged;
  final ValueChanged<String> onHireStatusChanged;

  const StatusFilterPills({
    Key? key,
    required this.applicationStatus,
    required this.hireStatus,
    required this.onApplicationStatusChanged,
    required this.onHireStatusChanged,
  }) : super(key: key);

  static const _statuses = ['pending', 'viewed', 'accepted', 'declined'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildGroup('Applications', applicationStatus, onApplicationStatusChanged)),
        const SizedBox(width: 12),
        Expanded(child: _buildGroup('Hire', hireStatus, onHireStatusChanged)),
      ],
    );
  }

  Widget _buildGroup(String label, String active, ValueChanged<String> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _statuses.map((s) {
            final selected = s == active;
            return ChoiceChip(
              label: Text(s.toUpperCase()),
              selected: selected,
              onSelected: (_) => onChanged(s),
              selectedColor: AppColors.accentPrimary,
              backgroundColor: AppColors.surfaceSecondary,
              labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70),
            );
          }).toList(),
        ),
      ],
    );
  }
}
