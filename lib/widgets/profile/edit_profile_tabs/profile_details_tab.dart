import 'package:flutter/material.dart';

class ProfileDetailsTab extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController professionController;
  final TextEditingController bioController;
  final TextEditingController phoneController;
  final TextEditingController emailController;

  const ProfileDetailsTab({
    required this.nameController,
    required this.professionController,
    required this.bioController,
    required this.phoneController,
    required this.emailController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildField(label: 'Name', controller: nameController),
        const SizedBox(height: 16),
        _buildField(label: 'Profession', controller: professionController),
        const SizedBox(height: 16),
        _buildField(label: 'Bio', controller: bioController, maxLines: 4),
        const SizedBox(height: 16),
        _buildField(
          label: 'Phone',
          controller: phoneController,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        _buildField(
          label: 'Email',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1E1D2A),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
