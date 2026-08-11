import 'package:flutter/material.dart';

import '../common/glass_container.dart';

const _accent = Color(0xFF6C5DD3);
const _accentLight = Color(0xFF8D80FF);

class LocationPickerPanel extends StatelessWidget {
  final bool requiresLocation;
  final Map<String, double>? location;
  final VoidCallback onPickLocation;

  const LocationPickerPanel({
    Key? key,
    required this.requiresLocation,
    this.location,
    required this.onPickLocation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      blur: 14,
      color: Colors.white.withOpacity(0.035),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Location',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              if (requiresLocation) _PinButton(onTap: onPickLocation),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: !requiresLocation
                ? _StatusBlock(
                    key: const ValueKey('no-location'),
                    icon: Icons.location_off,
                    title: 'No location required',
                    subtitle: 'Switch to Shop or Wanted to pin a location.',
                  )
                : location == null
                ? _StatusBlock(
                    key: const ValueKey('unpinned'),
                    icon: Icons.place,
                    title: 'Location not pinned yet',
                    subtitle:
                        'Tap Pin location to choose where this post should appear.',
                  )
                : _StatusBlock(
                    key: const ValueKey('pinned'),
                    icon: Icons.place,
                    iconColor: _accentLight,
                    title:
                        'Pinned at ${location!['lat']?.toStringAsFixed(4)}, ${location!['lng']?.toStringAsFixed(4)}',
                    titleColor: Colors.white,
                    subtitle:
                        'You can change the pinned location by tapping the button again.',
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusBlock extends StatelessWidget {
  const _StatusBlock({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: iconColor ?? Colors.white.withOpacity(0.35),
          size: 34,
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: TextStyle(color: titleColor ?? Colors.white.withOpacity(0.75)),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
        ),
      ],
    );
  }
}

class _PinButton extends StatefulWidget {
  const _PinButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_PinButton> createState() => _PinButtonState();
}

class _PinButtonState extends State<_PinButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_accent, _accentLight]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Pin location',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
