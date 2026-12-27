import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoWidget extends StatefulWidget {
  final double radius;
  final String prefsKey;

  const ProfilePhotoWidget({
    super.key,
    this.radius = 48,
    this.prefsKey = 'profile_photo_b64',
  });

  @override
  State<ProfilePhotoWidget> createState() => _ProfilePhotoWidgetState();
}

class _ProfilePhotoWidgetState extends State<ProfilePhotoWidget> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _photoBytes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedPhoto();
  }

  Future<void> _loadSavedPhoto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(widget.prefsKey);
      if (encoded == null || encoded.isEmpty) return;

      final bytes = base64Decode(encoded);
      if (bytes.isEmpty || !mounted) return;
      setState(() => _photoBytes = bytes);
    } catch (_) {
      // Ignore invalid or legacy non-base64 entries.
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        imageQuality: 75,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (bytes.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(widget.prefsKey, base64Encode(bytes));

      if (!mounted) return;
      setState(() => _photoBytes = bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load photo: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _removePhoto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(widget.prefsKey);
      if (!mounted) return;
      setState(() => _photoBytes = null);
    } catch (_) {}
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_photoBytes != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Remove Photo',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _removePhoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editRadius = (widget.radius * 0.34).clamp(14.0, 20.0);

    return GestureDetector(
      onTap: _showPickerOptions,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: widget.radius,
            backgroundColor: const Color(0xFF9C27B0),
            backgroundImage:
                _photoBytes != null ? MemoryImage(_photoBytes!) : null,
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : _photoBytes == null
                    ? Icon(
                        Icons.person,
                        size: widget.radius,
                        color: Colors.white,
                      )
                    : null,
          ),
          CircleAvatar(
            radius: editRadius,
            backgroundColor: const Color(0xFF6A1B9A),
            child: Icon(
              Icons.edit,
              size: editRadius,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
