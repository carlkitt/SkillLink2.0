import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

class RequestCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const RequestCard({Key? key, required this.data, this.onAccept, this.onDecline}) : super(key: key);

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final requester = widget.data['requester'] is Map ? widget.data['requester'] : null;
    final avatar = requester != null ? requester['avatarUrl'] as String? : null;
    final name = requester != null ? requester['name'] as String? : (widget.data['requesterName'] as String?) ?? 'Unknown';
    final handle = requester != null ? '@${(requester['handle'] ?? '').toString()}' : '';
    final post = widget.data['post'] is Map ? widget.data['post'] : null;
    final postTitle = post != null ? post['title'] as String? : widget.data['postTitle'] as String?;
    final skill = widget.data['skill'] as String? ?? '';
    final message = widget.data['message'] as String? ?? '';
    final status = widget.data['status'] as String? ?? 'pending';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16151F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF292636)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 20, backgroundImage: avatar != null ? NetworkImage(avatar) : null, backgroundColor: Colors.grey.shade800),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(name ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(color: const Color(0xFF2C273C), borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Text(status.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(handle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(color: const Color(0xFF27223A), borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.campaign, size: 14, color: Color(0xFF8D80FF)),
                    const SizedBox(width: 6),
                    Text(postTitle ?? 'Post', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (skill.isNotEmpty)
                Container(
                  decoration: BoxDecoration(color: const Color(0xFF27223A), borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Text(skill, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
            maxLines: _expanded ? 100 : 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(_expanded ? TablerIcons.chevron_up : TablerIcons.chevron_down, color: Colors.white70, size: 16),
                label: Text(_expanded ? 'Collapse' : 'Details', style: const TextStyle(color: Colors.white70)),
              ),
              const Spacer(),
              if (widget.onAccept != null)
                ElevatedButton(
                  onPressed: widget.onAccept,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF534AB7)),
                  child: const Text('Accept'),
                ),
              const SizedBox(width: 8),
              if (widget.onDecline != null)
                OutlinedButton(
                  onPressed: widget.onDecline,
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF292636))),
                  child: const Text('Decline', style: TextStyle(color: Colors.white70)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
