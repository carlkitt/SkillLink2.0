import 'package:flutter/material.dart';

const _accent = Color(0xFF6C5DD3);
const _accentLight = Color(0xFF8D80FF);
const _panel = Color(0xFF16151F);
const _border = Color(0xFF2A2838);

class PostTypeSelector extends StatelessWidget {
  final String? selectedType;
  final ValueChanged<String> onTypeSelected;

  const PostTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
  });

  static const List<PostTypeInfo> _types = [
    PostTypeInfo('Skill Showcase', Icons.work_outline, false),
    PostTypeInfo('Wanted Post', Icons.search, true),
    PostTypeInfo('Announcement', Icons.campaign_outlined, false),
    PostTypeInfo('Availability', Icons.check_circle_outline, false),
  ];

  static const PostTypeInfo shopType = PostTypeInfo(
    'Shop',
    Icons.shopping_cart_outlined,
    true,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Two columns whenever there's room for them, one column
            // on the narrowest phones so labels never truncate/wrap
            // mid-word the way a fixed 160px card did.
            final twoColumns = constraints.maxWidth >= 320;
            final spacing = 12.0;
            final itemWidth = twoColumns
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: _types.map((typeInfo) {
                return SizedBox(
                  width: itemWidth,
                  child: _TypeCard(
                    name: typeInfo.name,
                    icon: typeInfo.icon,
                    showBadge: typeInfo.showBadge,
                    isSelected: selectedType == typeInfo.name,
                    onTap: () => onTypeSelected(typeInfo.name),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        _TypeCard(
          name: shopType.name,
          icon: shopType.icon,
          showBadge: shopType.showBadge,
          isSelected: selectedType == shopType.name,
          onTap: () => onTypeSelected(shopType.name),
          isFullWidth: true,
        ),
      ],
    );
  }
}

class _TypeCard extends StatefulWidget {
  final String name;
  final IconData icon;
  final bool showBadge;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isFullWidth;

  const _TypeCard({
    required this.name,
    required this.icon,
    required this.showBadge,
    required this.isSelected,
    required this.onTap,
    this.isFullWidth = false,
  });

  @override
  State<_TypeCard> createState() => _TypeCardState();
}

class _TypeCardState extends State<_TypeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: widget.isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? _accent.withOpacity(0.16)
                : _panel.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected
                  ? _accentLight.withOpacity(0.8)
                  : _border,
              width: widget.isSelected ? 1.6 : 1,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: _accent.withOpacity(0.3),
                      blurRadius: 18,
                      spreadRadius: -4,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: widget.isSelected
                      ? const LinearGradient(colors: [_accent, _accentLight])
                      : null,
                  color: widget.isSelected ? null : const Color(0xFF1B1931),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    if (widget.showBadge) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '0',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: widget.isSelected ? 1 : 0,
                child: const Icon(
                  Icons.check_circle,
                  color: _accentLight,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PostTypeInfo {
  final String name;
  final IconData icon;
  final bool showBadge;

  const PostTypeInfo(this.name, this.icon, this.showBadge);
}
