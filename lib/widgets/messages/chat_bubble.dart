import 'package:flutter/material.dart';
import '../../providers/conversation_provider.dart';

class ChatBubble extends StatelessWidget {
  final MessageItem message;

  const ChatBubble({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isOutgoing = message.isOutgoing;
    final bubbleColor = isOutgoing ? const Color(0xFF534AB7) : const Color(0xFF1E1D2A);
    final alignment = isOutgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isOutgoing ? 18 : 4),
      bottomRight: Radius.circular(isOutgoing ? 4 : 18),
    );

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Container(
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: radius,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: alignment,
            children: [
              if (message.mediaUrls.isNotEmpty)
                SizedBox(
                  height: 160,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: message.mediaUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          message.mediaUrls[index],
                          fit: BoxFit.cover,
                          width: 180,
                          height: 160,
                        ),
                      );
                    },
                  ),
                ),
              if (message.mediaUrls.isNotEmpty) const SizedBox(height: 10),
              Text(
                message.text,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    message.timestamp,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  if (isOutgoing) ...[
                    const SizedBox(width: 8),
                    _StatusIndicator(status: message.status),
                  ]
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final MessageStatus status;

  const _StatusIndicator({Key? key, required this.status}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final icon = status == MessageStatus.sending
        ? Icons.schedule
        : status == MessageStatus.sent
            ? Icons.check
            : status == MessageStatus.delivered
                ? Icons.done_all
                : Icons.done_all;
    final color = status == MessageStatus.read ? Colors.lightGreenAccent : Colors.white54;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          status.label,
          style: TextStyle(color: color, fontSize: 11),
        ),
      ],
    );
  }
}
