import 'package:flutter/material.dart';
import '../common/glass_container.dart';

/// Shared animated glass shell for the hire-request / application-sent
/// cards so both stay visually consistent and only differ in content.
class RequestCardBase extends StatelessWidget {
  const RequestCardBase({
    super.key,
    required this.icon,
    required this.title,
    required this.status,
    required this.skillTag,
    required this.onViewRequest,
    required this.onViewPost,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String status;
  final String skillTag;
  final String? subtitle;
  final VoidCallback onViewRequest;
  final VoidCallback onViewPost;

  @override
  Widget build(BuildContext context) {
    final isSmallPhone = MediaQuery.of(context).size.width < 360;

    return FadeSlideIn(
      child: GlassContainer(
        borderRadius: 20,
        color: const Color(0xFF6C5DD3).withOpacity(0.10),
        borderColor: const Color(0xFF8D80FF).withOpacity(0.25),
        padding: EdgeInsets.all(isSmallPhone ? 14 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C5DD3), Color(0xFF8D80FF)],
                    ),
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: isSmallPhone ? 14 : 15,
                    ),
                  ),
                ),
                _StatusPill(status: status),
              ],
            ),
            const SizedBox(height: 12),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              Text(
                subtitle!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: isSmallPhone ? 12.5 : 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Text(
                  skillTag,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 260;
                final buttons = [
                  _ActionButton(
                    label: 'View Request',
                    filled: true,
                    onTap: onViewRequest,
                  ),
                  _ActionButton(
                    label: 'View Post',
                    filled: false,
                    onTap: onViewPost,
                  ),
                ];
                if (stacked) {
                  return Column(
                    children: [
                      SizedBox(width: double.infinity, child: buttons[0]),
                      const SizedBox(height: 8),
                      SizedBox(width: double.infinity, child: buttons[1]),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: buttons[0]),
                    const SizedBox(width: 10),
                    Expanded(child: buttons[1]),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: const TextStyle(color: Colors.white70, fontSize: 11.5),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: widget.filled
                ? const LinearGradient(
                    colors: [Color(0xFF6C5DD3), Color(0xFF8D80FF)],
                  )
                : null,
            color: widget.filled ? null : Colors.white.withOpacity(0.04),
            border: widget.filled
                ? null
                : Border.all(color: Colors.white.withOpacity(0.14)),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
