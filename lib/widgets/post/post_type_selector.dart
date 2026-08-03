import 'package:flutter/material.dart';

class PostTypeSelector extends StatelessWidget {
  final String? selectedType;
  final ValueChanged<String> onTypeSelected;

  const PostTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
  });

  static const List<PostTypeInfo> _types = [
    PostTypeInfo('Skill Showcase', Icons.work, false),
    PostTypeInfo('Wanted Post', Icons.search, true),
    PostTypeInfo('Announcement', Icons.campaign, false),
    PostTypeInfo('Availability', Icons.check_box, false),
  ];

  static const PostTypeInfo shopType = PostTypeInfo('Shop', Icons.shopping_cart, true);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Post type', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _types.map((typeInfo) {
            return _TypeCard(
              name: typeInfo.name,
              icon: typeInfo.icon,
              showBadge: typeInfo.showBadge,
              isSelected: selectedType == typeInfo.name,
              onTap: () => onTypeSelected(typeInfo.name),
            );
          }).toList(),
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

class _TypeCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final borderColor = isSelected ? const Color(0xFF534AB7) : const Color(0xFF2A2838);
    final background = isSelected ? const Color(0xFF312B5B) : const Color(0xFF16151F);

    final child = Container(
      width: isFullWidth ? double.infinity : 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF1B1931),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                if (showBadge) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2838),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('0', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: child,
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
