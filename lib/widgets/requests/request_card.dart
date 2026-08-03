import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';
import '../../constants.dart';

class RequestCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const RequestCard({
    super.key,
    required this.data,
    this.onAccept,
    this.onDecline,
  });

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final requester = widget.data['requester'] is Map
        ? widget.data['requester'] as Map<String, dynamic>
        : null;
    final avatar = requester != null
        ? requester['avatarUrl']?.toString()
        : null;
    final name = requester != null
        ? (requester['name']?.toString() ?? 'Unknown')
        : (widget.data['requesterName']?.toString() ?? 'Unknown');
    final handle = requester != null
        ? '@${(requester['handle'] ?? '').toString()}'
        : '';
    final post = widget.data['post'] is Map
        ? widget.data['post'] as Map<String, dynamic>
        : null;
    final postTitle = post != null
        ? (post['title']?.toString() ?? 'Post')
        : (widget.data['postTitle']?.toString() ?? 'Post');
    final skill = (widget.data['skill']?.toString() ?? '');
    final message = (widget.data['message']?.toString() ?? '');
    final status = (widget.data['status']?.toString() ?? 'pending');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                backgroundColor: Colors.grey.shade800,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSecondary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      handle,
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        TablerIcons.file_text,
                        size: 14,
                        color: AppColors.accentPrimary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          postTitle,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (skill.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            maxLines: _expanded ? 100 : 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(
                  _expanded ? TablerIcons.chevron_up : TablerIcons.chevron_down,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
                label: Text(
                  _expanded ? 'Collapse' : 'Details',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const Spacer(),
              if (widget.onAccept != null)
                ElevatedButton(
                  onPressed: widget.onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPrimary,
                  ),
                  child: const Text('Accept'),
                ),
              const SizedBox(width: 8),
              if (widget.onDecline != null)
                OutlinedButton(
                  onPressed: widget.onDecline,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Text(
                    'Decline',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
