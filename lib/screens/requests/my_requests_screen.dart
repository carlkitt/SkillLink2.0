import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';
import '../../constants.dart';

import '../../services/api_service.dart';
import '../../widgets/requests/request_card.dart';
import '../../widgets/requests/status_filter_pills.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({Key? key}) : super(key: key);

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _applicationStatus = 'pending';
  String _hireStatus = 'pending';

  List<Map<String, dynamic>> _applications = [];
  List<Map<String, dynamic>> _hireRequests = [];
  bool _isLoading = false;
  int _appsFetchVersion = 0;
  int _hiresFetchVersion = 0;
  String? _applicationsError;
  String? _hireRequestsError;
  bool _pendingReload = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (_isLoading) {
      _pendingReload = true;
      return;
    }

    _pendingReload = false;
    final localAppVer = ++_appsFetchVersion;
    final localHireVer = ++_hiresFetchVersion;
    final requestedAppStatus = _applicationStatus;
    final requestedHireStatus = _hireStatus;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _applicationsError = null;
        _hireRequestsError = null;
      });
    }

    try {
      final apps = await ApiService.fetchApplications(status: requestedAppStatus);
      if (mounted && localAppVer == _appsFetchVersion && requestedAppStatus == _applicationStatus) {
        setState(() {
          _applications = apps;
          _applicationsError = null;
        });
      }
    } catch (_) {
      if (mounted && localAppVer == _appsFetchVersion && requestedAppStatus == _applicationStatus) {
        setState(() {
          _applicationsError = 'Failed to load applications.';
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to refresh applications.')));
      }
    }

    try {
      final hires = await ApiService.fetchHireRequests(status: requestedHireStatus);
      if (mounted && localHireVer == _hiresFetchVersion && requestedHireStatus == _hireStatus) {
        setState(() {
          _hireRequests = hires;
          _hireRequestsError = null;
        });
      }
    } catch (_) {
      if (mounted && localHireVer == _hiresFetchVersion && requestedHireStatus == _hireStatus) {
        setState(() {
          _hireRequestsError = 'Failed to load hire requests.';
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to refresh hire requests.')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (_pendingReload) {
      await _loadAll();
    }
  }

  Future<void> _updateHireStatus(String requestId, String status) async {
    try {
      await ApiService.updateRequestStatus(requestId, status);
      await _loadAll();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update status.')));
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.surfacePrimary,
        leading: IconButton(
          icon: const Icon(TablerIcons.arrow_left),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('My Requests'),
        actions: [
          IconButton(icon: const Icon(TablerIcons.refresh), onPressed: _loadAll),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Applications'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      _applications.length.toString(),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Hire Requests'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      _hireRequests.length.toString(),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: StatusFilterPills(
                applicationStatus: _applicationStatus,
                hireStatus: _hireStatus,
                onApplicationStatusChanged: (s) async {
                  final previous = _applicationStatus;
                  final localVer = ++_appsFetchVersion;
                  if (mounted) setState(() {
                    _applicationStatus = s;
                    _applicationsError = null;
                  });
                  try {
                    final apps = await ApiService.fetchApplications(status: s);
                    if (localVer != _appsFetchVersion) return; // superseded
                    if (mounted) setState(() {
                      _applications = apps;
                      _applicationsError = null;
                    });
                  } catch (e) {
                    if (mounted) {
                      setState(() => _applicationStatus = previous);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to load applications.')));
                    }
                  }
                },
                onHireStatusChanged: (s) async {
                  final previous = _hireStatus;
                  final localVer = ++_hiresFetchVersion;
                  if (mounted) setState(() {
                    _hireStatus = s;
                    _hireRequestsError = null;
                  });
                  try {
                    final hires = await ApiService.fetchHireRequests(status: s);
                    if (localVer != _hiresFetchVersion) return; // superseded
                    if (mounted) setState(() {
                      _hireRequests = hires;
                      _hireRequestsError = null;
                    });
                  } catch (e) {
                    if (mounted) {
                      setState(() => _hireStatus = previous);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to load hire requests.')));
                    }
                  }
                },
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildList(_applications, 'No applications for this filter.', _applicationsError),
                        _buildList(_hireRequests, 'No hire requests for this filter.', _hireRequestsError),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> items, String emptyText, String? errorText) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(errorText != null ? TablerIcons.alert_circle : TablerIcons.inbox, size: 48, color: Colors.white24),
            const SizedBox(height: 12),
            Text(
              errorText ?? emptyText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _loadAll, child: const Text('Refresh')),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return RequestCard(
          data: item,
          onAccept: item['recipient'] == null ? null : () => _updateHireStatus(item['id']?.toString() ?? '', 'accepted'),
          onDecline: item['recipient'] == null ? null : () => _updateHireStatus(item['id']?.toString() ?? '', 'declined'),
        );
      },
    );
  }
}
