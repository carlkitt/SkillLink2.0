import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../services/auth_guard.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/post/location_picker_panel.dart';
import '../../widgets/post/post_preview_panel.dart';
import '../../widgets/post/post_type_selector.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({Key? key}) : super(key: key);

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPostType;
  final List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final List<String> _imageUrls = [];
  Map<String, double>? _location;
  String? _typeError;
  bool _isSubmitting = false;
  String? _uploadError;

  bool get _requiresLocation {
    return _selectedPostType == 'Wanted Post' || _selectedPostType == 'Shop';
  }

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;
  }

  @override
  void dispose() {
    _tagController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool fromCamera) async {
    try {
      setState(() {
        _uploadError = null;
      });
      final secureUrl = await UploadService.pickAndUploadImage(
        fromCamera: fromCamera,
      );
      setState(() {
        _imageUrls.add(secureUrl);
      });
    } catch (error) {
      setState(() {
        _uploadError = error.toString();
      });
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isEmpty) return;

    setState(() {
      _tags.add(tag);
      _tagController.clear();
    });
  }

  void _pickLocation() async {
    final pinned = await showDialog<Map<String, double>>(
      context: context,
      builder: (context) => _LocationPickerDialog(initialLocation: _location),
    );

    if (pinned != null) {
      setState(() {
        _location = pinned;
      });
    }
  }

  Future<void> _submitPost() async {
    if (_selectedPostType == null) {
      setState(() {
        _typeError = 'Please select a post type.';
      });
      return;
    }

    if (_requiresLocation && _location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please pin a location for this post type.'),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _typeError = null;
    });

    try {
      await ApiService.createPost(
        type: _selectedPostType!,
        tags: _tags,
        message: _messageController.text.trim(),
        imageUrls: _imageUrls,
        location: _location,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post created successfully.')),
        );
        setState(() {
          _selectedPostType = null;
          _tags.clear();
          _messageController.clear();
          _imageUrls.clear();
          _location = null;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create post: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: const Color(0xFF0D0C14),
          appBar: AppBar(
            title: const Text('Create post'),
            backgroundColor: const Color(0xFF16151F),
            elevation: 0,
          ),
          body: SafeArea(
            child: Row(
              children: [
                AppNavRail(
                  activeItem: AppNavItem.post,
                  compact: compact,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 800;

                        final mainContent = Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PostTypeSelector(
                                selectedType: _selectedPostType,
                                onTypeSelected: (type) {
                                  setState(() {
                                    _selectedPostType = type;
                                    _typeError = null;
                                    if (!_requiresLocation) {
                                      _location = null;
                                    }
                                  });
                                },
                              ),
                              if (_typeError != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _typeError!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              const Text(
                                'Skills / tags',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _tagController,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Add skill or tag',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF6E6B80),
                                        ),
                                        filled: true,
                                        fillColor: const Color(0xFF16151F),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                      onFieldSubmitted: (_) => _addTag(),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: _addTag,
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      height: 54,
                                      width: 54,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF534AB7),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _tags
                                    .map(
                                      (tag) => Chip(
                                        label: Text(
                                          tag,
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        backgroundColor: const Color(
                                          0xFF2A2838,
                                        ),
                                        deleteIconColor: Colors.white,
                                        onDeleted: () =>
                                            setState(() => _tags.remove(tag)),
                                      ),
                                    )
                                    .toList(),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'What are you sharing?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _messageController,
                                  maxLines: null,
                                  expands: true,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Your message',
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF6E6B80),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFF16151F),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter a message.';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Photos',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _pickImage(false),
                                      icon: const Icon(Icons.photo),
                                      label: const Text('Gallery'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF16151F,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _pickImage(true),
                                      icon: const Icon(Icons.camera_alt),
                                      label: const Text('Camera'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF16151F,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_uploadError != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _uploadError!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                              if (_imageUrls.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _imageUrls
                                      .asMap()
                                      .entries
                                      .map(
                                        (entry) => Chip(
                                          label: Text(
                                            'Image ${entry.key + 1}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFF2A2838,
                                          ),
                                          deleteIconColor: Colors.white,
                                          onDeleted: () => setState(
                                            () =>
                                                _imageUrls.removeAt(entry.key),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _isSubmitting ? null : _submitPost,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF534AB7),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Post',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        );

                        final sidePanel = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LocationPickerPanel(
                              requiresLocation: _requiresLocation,
                              location: _location,
                              onPickLocation: _pickLocation,
                            ),
                            const SizedBox(height: 20),
                            Expanded(
                              child: PostPreviewPanel(
                                postType: _selectedPostType,
                                message: _messageController.text.trim(),
                              ),
                            ),
                          ],
                        );

                        return isNarrow
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: mainContent),
                                  const SizedBox(height: 20),
                                  SizedBox(height: 420, child: sidePanel),
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 2, child: mainContent),
                                  const SizedBox(width: 20),
                                  Expanded(flex: 1, child: sidePanel),
                                ],
                              );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const NearbyScreen()),
        );
        break;
      case AppNavItem.post:
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MessagesScreen()),
        );
        break;
      case AppNavItem.profile:
        final userId = AuthProvider.userId ?? '';
        if (userId.isEmpty) {
          return;
        }
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
        );
        break;
    }
  }

  void _openProfile() {
    final userId = AuthProvider.userId ?? '';
    if (userId.isEmpty) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)));
  }
}

class _LocationPickerDialog extends StatefulWidget {
  final Map<String, double>? initialLocation;

  const _LocationPickerDialog({Key? key, this.initialLocation})
    : super(key: key);

  @override
  State<_LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<_LocationPickerDialog> {
  late double _lat;
  late double _lng;

  @override
  void initState() {
    super.initState();
    _lat = widget.initialLocation?['lat'] ?? 14.5995;
    _lng = widget.initialLocation?['lng'] ?? 120.9842;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF16151F),
      title: const Text('Pin location', style: TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Enter coordinates for where this post applies.',
            style: TextStyle(color: Color(0xFFB4B4C1), fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: _lat.toStringAsFixed(6),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Latitude',
              labelStyle: const TextStyle(color: Color(0xFFB4B4C1)),
              filled: true,
              fillColor: const Color(0xFF0D0C14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onChanged: (value) => _lat = double.tryParse(value) ?? _lat,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: _lng.toStringAsFixed(6),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Longitude',
              labelStyle: const TextStyle(color: Color(0xFFB4B4C1)),
              filled: true,
              fillColor: const Color(0xFF0D0C14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onChanged: (value) => _lng = double.tryParse(value) ?? _lng,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Color(0xFFB4B4C1)),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop({'lat': _lat, 'lng': _lng});
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF534AB7),
          ),
          child: const Text('Pin location'),
        ),
      ],
    );
  }
}
