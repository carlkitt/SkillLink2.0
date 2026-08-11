import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';
import '../../constants.dart';
import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/auth_guard.dart';
import '../../services/api_service.dart';
import '../../widgets/navigation/app_nav_rail.dart';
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
    if (!requireAuth(context)) return;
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
      final apps = await ApiService.fetchApplications(
        status: requestedAppStatus,
      );
      if (mounted &&
          localAppVer == _appsFetchVersion &&
          requestedAppStatus == _applicationStatus) {
        setState(() {
          _applications = apps;
          _applicationsError = null;
        });
      }
    } catch (_) {
      if (mounted &&
          localAppVer == _appsFetchVersion &&
          requestedAppStatus == _applicationStatus) {
        setState(() {
          _applicationsError = 'Failed to load applications.';
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to refresh applications.')),
        );
      }
    }

    try {
      final hires = await ApiService.fetchHireRequests(
        status: requestedHireStatus,
      );
      if (mounted &&
          localHireVer == _hiresFetchVersion &&
          requestedHireStatus == _hireStatus) {
        setState(() {
          _hireRequests = hires;
          _hireRequestsError = null;
        });
      }
    } catch (_) {
      if (mounted &&
          localHireVer == _hiresFetchVersion &&
          requestedHireStatus == _hireStatus) {
        setState(() {
          _hireRequestsError = 'Failed to load hire requests.';
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to refresh hire requests.')),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update status.')),
        );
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: SafeArea(
            child: Row(
              children: [
                if (!compact)
                  AppNavigation(
                    activeItem: AppNavItem.home,
                    compact: compact,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      _buildHeader(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                        child: StatusFilterPills(
                          applicationStatus: _applicationStatus,
                          hireStatus: _hireStatus,
                          onApplicationStatusChanged: (s) async {
                            final previous = _applicationStatus;
                            final localVer = ++_appsFetchVersion;
                            if (mounted)
                              setState(() {
                                _applicationStatus = s;
                                _applicationsError = null;
                              });
                            try {
                              final apps = await ApiService.fetchApplications(
                                status: s,
                              );
                              if (localVer != _appsFetchVersion)
                                return; // superseded
                              if (mounted)
                                setState(() {
                                  _applications = apps;
                                  _applicationsError = null;
                                });
                            } catch (e) {
                              if (mounted) {
                                setState(() => _applicationStatus = previous);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Failed to load applications.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          onHireStatusChanged: (s) async {
                            final previous = _hireStatus;
                            final localVer = ++_hiresFetchVersion;
                            if (mounted)
                              setState(() {
                                _hireStatus = s;
                                _hireRequestsError = null;
                              });
                            try {
                              final hires = await ApiService.fetchHireRequests(
                                status: s,
                              );
                              if (localVer != _hiresFetchVersion)
                                return; // superseded
                              if (mounted)
                                setState(() {
                                  _hireRequests = hires;
                                  _hireRequestsError = null;
                                });
                            } catch (e) {
                              if (mounted) {
                                setState(() => _hireStatus = previous);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Failed to load hire requests.',
                                    ),
                                  ),
                                );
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
                                  _buildList(
                                    _applications,
                                    'No applications for this filter.',
                                    _applicationsError,
                                  ),
                                  _buildList(
                                    _hireRequests,
                                    'No hire requests for this filter.',
                                    _hireRequestsError,
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: compact
              ? AppNavigation(
                  activeItem: AppNavItem.home,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfacePrimary,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 56,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(TablerIcons.arrow_left),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Expanded(
                  child: Text(
                    'My Requests',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(TablerIcons.refresh),
                  onPressed: _loadAll,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Applications'),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSecondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _applications.length.toString(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSecondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _hireRequests.length.toString(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacementNamed('/nearby');
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacementNamed('/post');
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacementNamed('/messages');
        break;
      case AppNavItem.profile:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }

  void _openProfile() {
    Navigator.of(context).pushReplacementNamed('/profile');
  }

  Widget _buildList(
    List<Map<String, dynamic>> items,
    String emptyText,
    String? errorText,
  ) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              errorText != null ? TablerIcons.alert_circle : TablerIcons.inbox,
              size: 48,
              color: Colors.white24,
            ),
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
        // Server now normalizes `id` fields on responses. Rely on `id`.
        final recipient = item['recipient'];
        final recipientId = recipient is Map ? (recipient['id']?.toString()) : (recipient?.toString());
        final isRecipient = recipientId != null && recipientId == AuthProvider.userId;

        final requestId = (item['id'] as String?) ?? '';

        return RequestCard(
          data: item,
          onAccept: isRecipient && requestId.isNotEmpty
              ? () => _updateHireStatus(requestId, 'accepted')
              : null,
          onDecline: isRecipient && requestId.isNotEmpty
              ? () => _updateHireStatus(requestId, 'declined')
              : null,
        );
      },
    );
  }
}
