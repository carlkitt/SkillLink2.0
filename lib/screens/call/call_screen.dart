import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import '../../providers/conversation_provider.dart';
import '../../services/call_service.dart';
import '../../services/auth_guard.dart';

class CallScreen extends StatefulWidget {
  final ConversationSummary conversation;
  final CallType callType;
  final CallService callService;

  const CallScreen({
    super.key,
    required this.conversation,
    required this.callType,
    required this.callService,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  late CallService _callService;
  late String _statusText;
  bool _hasPopped = false;
  bool _isEndingCall = false;

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;
    _callService = widget.callService;
    _statusText = 'Connecting...';
    _bindCallbacks();
  }

  void _bindCallbacks() {
    _callService.onEnded = _handleCallEnded;
    _callService.onCancelled = _handleCallEnded;
    _callService.onRejected = _handleCallEnded;
    _callService.onIncoming = (_) {};
    _callService.onIceCandidate = (_) {};
    _callService.onStateChanged = (state) {
      setState(() {
        switch (state) {
          case CallState.ringing:
            _statusText = 'Ringing...';
            break;
          case CallState.connecting:
            _statusText = 'Connecting...';
            break;
          case CallState.connected:
            _statusText = 'Connected';
            break;
          case CallState.failed:
            _statusText = 'Connection failed';
            break;
          case CallState.ended:
            _statusText = 'Call ended';
            break;
          case CallState.idle:
            _statusText = 'Idle';
            break;
        }
      });
    };
  }

  void _dismissCall() {
    if (_hasPopped || !mounted) return;
    _hasPopped = true;
    Navigator.of(context).pop();
  }

  void _handleCallEnded() {
    if (_isEndingCall) return;
    _dismissCall();
  }

  Future<void> _endCall() async {
    if (_hasPopped || _isEndingCall) return;
    _isEndingCall = true;

    try {
      if (_callService.state == CallState.ringing ||
          _callService.state == CallState.connecting) {
        await _callService.cancelCall(widget.conversation.id);
      } else {
        await _callService.hangUp(widget.conversation.id);
      }
    } catch (_) {
      // Fall through so the UI still dismisses even if signaling fails.
    }

    _dismissCall();
  }

  @override
  void dispose() {
    _teardownCallbacks();
    super.dispose();
  }

  void _teardownCallbacks() {
    _callService.onInitiated = null;
    _callService.onAnswered = null;
    _callService.onRejected = null;
    _callService.onEnded = null;
    _callService.onCancelled = null;
    _callService.onIncoming = null;
    _callService.onIceCandidate = null;
    _callService.onStateChanged = null;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_endCall());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopBar(),
                  Expanded(child: _buildBody()),
                  _buildControlRow(),
                  const SizedBox(height: 20),
                  _buildEndCallButton(),
                  const SizedBox(height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => unawaited(_endCall()),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(
                TablerIcons.chevron_down,
                color: Colors.white70,
                size: 20,
              ),
            ),
          ),
          const Expanded(child: SizedBox()),
          Text(
            widget.callType == CallType.voice ? 'Voice Call' : 'Video Call',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Expanded(child: SizedBox()),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildAvatarWithPulse(),
        const SizedBox(height: 18),
        Text(
          widget.conversation.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _statusText,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildAvatarWithPulse() {
    return Center(
      child: Container(
        width: 156,
        height: 156,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [AppColors.accentPrimary, Color(0x00000000)],
            radius: 0.8,
          ),
        ),
        child: Center(
          child: Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfacePrimary,
              border: Border.all(color: AppColors.accentPrimary, width: 2),
              image: DecorationImage(
                image: NetworkImage(widget.conversation.avatarUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildControlButton(TablerIcons.microphone, 'Mute', onTap: () {}),
          _buildControlButton(TablerIcons.volume, 'Speaker', onTap: () {}),
          _buildControlButton(TablerIcons.letter_case, 'Keypad', onTap: () {}),
          _buildControlButton(TablerIcons.dots, 'More', onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildControlButton(
    IconData icon,
    String label, {
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: Colors.white70, size: 22),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildEndCallButton() {
    return Center(
      child: GestureDetector(
        onTap: _endCall,
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE34F4F),
            boxShadow: [
              BoxShadow(
                color: const Color.fromRGBO(227, 79, 79, 0.45),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(TablerIcons.phone, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
