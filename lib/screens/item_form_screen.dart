import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/item.dart';
import '../services/supabase_service.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.existingItem});

  final Item? existingItem;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _selectedImageBytes;
  String? _selectedImageExtension;
  bool _isSubmitting = false;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    if (item != null) {
      _nameController.text = item.name;
      _descriptionController.text = item.description;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) {
        return;
      }
      final bytes = await image.readAsBytes();
      final extension = image.name.contains('.')
          ? image.name.split('.').last.toLowerCase()
          : 'jpg';

      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageExtension = extension;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image picker failed: $error')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_isEditing && _selectedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick an image.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('You must be logged in.');
      }

      String imageUrl = widget.existingItem?.imageUrl ?? '';
      if (_selectedImageBytes != null && _selectedImageExtension != null) {
        imageUrl = await supabaseService.uploadItemImage(
          userId: userId,
          bytes: _selectedImageBytes!,
          extension: _selectedImageExtension!,
        );
      }

      if (_isEditing) {
        await supabaseService.updateItem(
          id: widget.existingItem!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          imageUrl: imageUrl,
        );
      } else {
        await supabaseService.createItem(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          imageUrl: imageUrl,
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $error')),
      );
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
    final existingImageUrl = widget.existingItem?.imageUrl;
    final title = _isEditing ? 'Edit Item' : 'Add Item';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Name is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Description is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: _isSubmitting ? null : _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    _selectedImageBytes != null
                        ? 'Image Selected'
                        : (_isEditing ? 'Replace Image' : 'Pick Image'),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 200,
                    color: const Color(0xFFE5E7EB),
                    alignment: Alignment.center,
                    child: _selectedImageBytes != null
                        ? Image.memory(
                            _selectedImageBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          )
                        : (existingImageUrl != null && existingImageUrl.isNotEmpty
                              ? Image.network(
                                  existingImageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.broken_image_outlined,
                                    size: 48,
                                  ),
                                )
                              : const Icon(Icons.image_not_supported_outlined)),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: Text(_isSubmitting ? 'Saving...' : 'Save Item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
