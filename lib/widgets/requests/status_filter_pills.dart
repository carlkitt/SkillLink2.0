import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 560;

        final appGroup = _FilterGroup(
          label: 'Applications',
          icon: TablerIcons.send,
          active: applicationStatus,
          statuses: _statuses,
          onChanged: onApplicationStatusChanged,
        );
        final hireGroup = _FilterGroup(
          label: 'Hire Requests',
          icon: TablerIcons.briefcase,
          active: hireStatus,
          statuses: _statuses,
          onChanged: onHireStatusChanged,
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [appGroup, const SizedBox(height: 14), hireGroup],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: appGroup),
            Container(
              width: 1,
              height: 56,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: AppColors.border,
            ),
            Expanded(child: hireGroup),
          ],
        );
      },
    );
  }
}

class _FilterGroup extends StatelessWidget {
  final String label;
  final IconData icon;
  final String active;
  final List<String> statuses;
  final ValueChanged<String> onChanged;

  const _FilterGroup({
    required this.label,
    required this.icon,
    required this.active,
    required this.statuses,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.textHint),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textHint,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              for (int i = 0; i < statuses.length; i++) ...[
                _StatusPill(
                  label: statuses[i],
                  selected: statuses[i] == active,
                  onTap: () => onChanged(statuses[i]),
                ),
                if (i != statuses.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<_StatusPill>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [AppColors.accentPrimary, Color(0xFF6c4fd4)],
                  )
                : null,
            color: selected ? null : AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.border,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.accentPrimary.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: selected ? 6 : 0,
                height: 6,
                margin: EdgeInsets.only(right: selected ? 6 : 0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                child: Text(_capitalize(widget.label)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
