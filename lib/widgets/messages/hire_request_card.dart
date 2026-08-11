import 'package:flutter/material.dart';

import '../../providers/conversation_provider.dart';
import '../../services/navigation_service.dart';
import 'request_card_base.dart';

class HireRequestCard extends StatelessWidget {
  final RequestCardItem request;

  const HireRequestCard({Key? key, required this.request}) : super(key: key);

  void _openPost(BuildContext context) {
    if (request.postId.isNotEmpty) {
      PostNavigationService.openPostDetail(context, postId: request.postId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RequestCardBase(
      icon: Icons.work_outline,
      title: 'Hire Request',
      status: request.status,
      skillTag: request.skillTag,
      subtitle: request.description,
      onViewRequest: () => _openPost(context),
      onViewPost: () => _openPost(context),
    );
  }
}
