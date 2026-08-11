import 'package:flutter/material.dart';

import '../common/glass_container.dart';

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
    final width = MediaQuery.of(context).size.width;
    final isPhone = width < 400;

    final titleSize = isPhone ? 14.0 : 16.0;
    final bodySize = isPhone ? 12.0 : 14.0;
    final pillFontSize = isPhone ? 11.0 : 13.0;
    final panelPadding = isPhone ? 14.0 : 20.0;

    return GlassContainer(
      borderRadius: 20,
      blur: 14,
      color: Colors.white.withOpacity(0.035),
      // Gives the message text somewhere sensible to sit even when it's
      // short, without relying on Expanded (which needs a bounded-height
      // ancestor — this panel lives inside a SingleChildScrollView, whose
      // height is unbounded, so Expanded there throws on every frame).
      height: null,
      padding: EdgeInsets.all(panelPadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: isPhone ? 120 : 160),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Preview',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: titleSize,
              ),
            ),
            SizedBox(height: isPhone ? 10 : 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: postType != null
                  ? Container(
                      key: ValueKey(postType),
                      padding: EdgeInsets.symmetric(
                        horizontal: isPhone ? 10 : 12,
                        vertical: isPhone ? 4 : 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C5DD3), Color(0xFF8D80FF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        postType!,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: pillFontSize,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no-type')),
            ),
            if (postType != null) SizedBox(height: isPhone ? 10 : 16),
            Text(
              message.isNotEmpty ? message : 'Your message will appear here...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                fontSize: bodySize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
