import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/upload_service.dart';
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
      final secureUrl = await UploadService.pickAndUploadImage(fromCamera: fromCamera);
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

  void _pickLocation() {
    setState(() {
      _location = {'lat': 14.5995, 'lng': 120.9842};
    });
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
        const SnackBar(content: Text('Please pin a location for this post type.')),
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post created successfully.')));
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to create post: $error')));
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
    return Scaffold(
      backgroundColor: const Color(0xFF0D0C14),
      appBar: AppBar(
        title: const Text('Create post'),
        backgroundColor: const Color(0xFF16151F),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Form(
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
                        Text(_typeError!, style: const TextStyle(color: Colors.redAccent)),
                      ],
                      const SizedBox(height: 20),
                      const Text('Skills / tags', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _tagController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Add skill or tag',
                                hintStyle: const TextStyle(color: Color(0xFF6E6B80)),
                                filled: true,
                                fillColor: const Color(0xFF16151F),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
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
                              child: const Icon(Icons.add, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _tags
                            .map((tag) => Chip(
                                  label: Text(tag, style: const TextStyle(color: Colors.white)),
                                  backgroundColor: const Color(0xFF2A2838),
                                  deleteIconColor: Colors.white,
                                  onDeleted: () => setState(() => _tags.remove(tag)),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      const Text('What are you sharing?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _messageController,
                          maxLines: null,
                          expands: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Your message',
                            hintStyle: const TextStyle(color: Color(0xFF6E6B80)),
                            filled: true,
                            fillColor: const Color(0xFF16151F),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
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
                      const Text('Photos', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _pickImage(false),
                              icon: const Icon(Icons.photo),
                              label: const Text('Gallery'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF16151F),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                                backgroundColor: const Color(0xFF16151F),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_uploadError != null) ...[
                        const SizedBox(height: 12),
                        Text(_uploadError!, style: const TextStyle(color: Colors.redAccent)),
                      ],
                      if (_imageUrls.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _imageUrls
                              .asMap()
                              .entries
                              .map((entry) => Chip(
                                    label: Text('Image ${entry.key + 1}', style: const TextStyle(color: Colors.white)),
                                    backgroundColor: const Color(0xFF2A2838),
                                    deleteIconColor: Colors.white,
                                    onDeleted: () => setState(() => _imageUrls.removeAt(entry.key)),
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitPost,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF534AB7),
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Post', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
