import 'package:flutter/material.dart';

class PostPreviewPanel extends StatelessWidget {
  final String? postType;
  final String message;

  const PostPreviewPanel({
    Key? key,
    required this.postType,
    required this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pill = postType != null
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF534AB7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(postType!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          )
        : const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16151F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A2838)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Preview', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 16),
          if (postType != null) pill,
          if (postType != null) const SizedBox(height: 16),
          Expanded(
            child: Text(
              message.isNotEmpty ? message : 'Your message will appear here...',
              style: const TextStyle(color: Color(0xFFB4B4C1), fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
