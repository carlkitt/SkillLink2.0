import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

class FilterPanel extends StatelessWidget {
  final String selectedSkill;
  final TextEditingController radiusController;
  final List<String> skillOptions;
  final ValueChanged<String> onSkillChanged;
  final ValueChanged<String> onRadiusChanged;
  final VoidCallback onSearch;

  const FilterPanel({
    super.key,
    required this.selectedSkill,
    required this.radiusController,
    required this.skillOptions,
    required this.onSkillChanged,
    required this.onRadiusChanged,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16151F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A2838)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(TablerIcons.filter, color: Colors.white70),
              const SizedBox(width: 10),
              Text('Filter posts nearby', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedSkill,
            dropdownColor: const Color(0xFF16151F),
            iconEnabledColor: Colors.white70,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1E1D2A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            items: skillOptions
                .map((skill) => DropdownMenuItem(value: skill, child: Text(skill, style: const TextStyle(color: Colors.white))))
                .toList(),
            onChanged: (value) {
              if (value != null) onSkillChanged(value);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: radiusController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: const Icon(TablerIcons.ruler, color: Colors.white70),
              hintText: 'Radius (km)',
              hintStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: const Color(0xFF1E1D2A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onChanged: onRadiusChanged,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF534AB7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Search', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
