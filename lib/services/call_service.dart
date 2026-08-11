import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../constants.dart';
import 'websocket_service.dart';

enum CallType { voice, video }

enum CallState { idle, ringing, connecting, connected, failed, ended }

typedef CallEventCallback = void Function(Map<String, dynamic> payload);
typedef IceCandidateCallback = void Function(RTCIceCandidate candidate);
typedef CallStateCallback = void Function(CallState state);

typedef VoidCallback = void Function();

class CallService {
  final WebSocketService signalingService;
  RTCPeerConnection? _peerConnection;
  MediaStream? localStream;
  MediaStream? remoteStream;
  late CallType callType;
  CallState state = CallState.idle;
  bool isMuted = false;
  bool speakerOn = false;

  StreamSubscription<Map<String, dynamic>>? _signalingSubscription;

  VoidCallback? onInitiated;
  VoidCallback? onAnswered;
  VoidCallback? onRejected;
  VoidCallback? onEnded;
  VoidCallback? onCancelled;
  CallEventCallback? onIncoming;
  IceCandidateCallback? onIceCandidate;
  CallStateCallback? onStateChanged;

  CallService({required this.signalingService});

  Future<void> init() async {
    try {
      await signalingService.connect(
        AppConfig.signalingBaseUrl,
        forCall: true,
      );
    } catch (e, st) {
      debugPrint('CallService: signaling connect failed: $e');
      return;
    }
    _signalingSubscription = signalingService.callEvents.listen(
      _handleSignalingMessage,
    );
  }

  Future<void> startCall(String conversationId, CallType type) async {
    callType = type;
    _updateState(CallState.connecting);

    try {
      await _createLocalStream(type);
      await _createPeerConnection();
      await _setLocalTracks();

      final offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);

      signalingService.sendCallEvent({
        'type': 'call_offer',
        'conversationId': conversationId,
        'callType': type.name,
        'sdp': offer.sdp,
        'sdpType': offer.type,
      });

      onInitiated?.call();
    } catch (_) {
      _updateState(CallState.failed);
      await _cleanup();
      rethrow;
    }
  }

  Future<void> answerCall(
    String conversationId,
    String sdp,
    CallType type,
  ) async {
    callType = type;
    _updateState(CallState.connecting);
    await _createLocalStream(type);
    await _createPeerConnection();
    await _setLocalTracks();

    final remoteDesc = RTCSessionDescription(sdp, 'offer');
    await _peerConnection!.setRemoteDescription(remoteDesc);

    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    signalingService.sendCallEvent({
      'type': 'call_answer',
      'conversationId': conversationId,
      'sdp': answer.sdp,
      'sdpType': answer.type,
    });

    onAnswered?.call();
  }

  Future<void> hangUp(String conversationId) async {
    signalingService.sendCallEvent({
      'type': 'call_hangup',
      'conversationId': conversationId,
    });
    _updateState(CallState.ended);
    onEnded?.call();
    await _cleanup();
  }

  Future<void> cancelCall(String conversationId) async {
    signalingService.sendCallEvent({
      'type': 'call_cancelled',
      'conversationId': conversationId,
    });
    _updateState(CallState.ended);
    onCancelled?.call();
    await _cleanup();
  }

  Future<void> _createLocalStream(CallType type) async {
    final mediaConstraints = {
      'audio': true,
      'video': type == CallType.video
          ? {
              'facingMode': 'user',
              'width': {'ideal': 640},
              'height': {'ideal': 480},
            }
          : false,
    };

    localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
  }

  Future<void> _createPeerConnection() async {
    final configuration = <String, dynamic>{
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
    };

    _peerConnection = await createPeerConnection(configuration);

    _peerConnection!.onIceCandidate = (candidate) {
      onIceCandidate?.call(candidate);
      signalingService.sendCallEvent({
        'type': 'ice_candidate',
        'candidate': {
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        },
      });
    };

    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        remoteStream = event.streams.first;
        _updateState(CallState.connected);
      }
    };

    _peerConnection!.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        _updateState(CallState.failed);
      }
    };
  }

  Future<void> _setLocalTracks() async {
    if (localStream == null) return;
    for (final track in localStream!.getTracks()) {
      await _peerConnection?.addTrack(track, localStream!);
    }
  }

  Future<void> _handleSignalingMessage(Map<String, dynamic> message) async {
    final type = message['type'] as String?;
    if (type == null) return;

    switch (type) {
      case 'call_offer':
        _updateState(CallState.ringing);
        onIncoming?.call(message);
        break;
      case 'call_answer':
        final sdp = message['sdp'] as String?;
        if (sdp != null && _peerConnection != null) {
          await _peerConnection!.setRemoteDescription(
            RTCSessionDescription(sdp, 'answer'),
          );
          _updateState(CallState.connected);
        }
        break;
      case 'ice_candidate':
        final candidateData = message['candidate'] as Map<String, dynamic>?;
        if (candidateData != null && _peerConnection != null) {
          final mLineIndex = (candidateData['sdpMLineIndex'] as num?)?.toInt();
          final candidate = RTCIceCandidate(
            candidateData['candidate'] as String?,
            candidateData['sdpMid'] as String?,
            mLineIndex,
          );
          await _peerConnection!.addCandidate(candidate);
        }
        break;
      case 'call_hangup':
        _updateState(CallState.ended);
        onEnded?.call();
        await _cleanup();
        break;
      case 'call_cancelled':
        _updateState(CallState.ended);
        onCancelled?.call();
        await _cleanup();
        break;
      case 'call_rejected':
        _updateState(CallState.ended);
        onRejected?.call();
        await _cleanup();
        break;
      default:
        break;
    }
  }

  void _updateState(CallState newState) {
    state = newState;
    onStateChanged?.call(newState);
  }

  Future<void> _cleanup() async {
    await _peerConnection?.close();
    _peerConnection = null;
    await localStream?.dispose();
    localStream = null;
    remoteStream = null;
  }

  Future<void> dispose() async {
    await _signalingSubscription?.cancel();
    await _cleanup();
    // Only disconnect the call socket; do not dispose the shared
    // WebSocketService instance which would close global controllers.
    signalingService.disconnect(forCall: true);
  }
}
