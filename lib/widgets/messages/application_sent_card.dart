import 'package:flutter/material.dart';

import '../../providers/conversation_provider.dart';
import '../../services/navigation_service.dart';
import 'request_card_base.dart';

class ApplicationSentCard extends StatelessWidget {
  final RequestCardItem request;

  const ApplicationSentCard({Key? key, required this.request})
    : super(key: key);

  void _openPost(BuildContext context) {
    if (request.postId.isNotEmpty) {
      PostNavigationService.openPostDetail(context, postId: request.postId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RequestCardBase(
      icon: Icons.send,
      title: 'Application Sent',
      status: request.status,
      skillTag: request.skillTag,
      subtitle: 'To ${request.recipientName}',
      onViewRequest: () => _openPost(context),
      onViewPost: () => _openPost(context),
    );
  }
}
