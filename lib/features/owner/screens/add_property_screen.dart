import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:motareb/core/extensions/loc_extension.dart';
import 'package:motareb/core/theme/app_theme.dart';
import '../../../core/services/r2_upload_service.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _phoneController = TextEditingController();
  final _detailsController = TextEditingController();
  final _priceController = TextEditingController();

  final ValueNotifier<String?> _videoNotifier = ValueNotifier(null);
  final ValueNotifier<List<String>> _imagesNotifier = ValueNotifier([]);
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier(false);

  final List<File> _imageFiles = [];
  File? _videoFile;

  final Map<String, double> _uploadProgress = {};
  late String _tempDocId;

  final R2UploadService _uploadService = R2UploadService();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tempDocId = FirebaseFirestore.instance
        .collection('pending_properties')
        .doc()
        .id;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _detailsController.dispose();
    _priceController.dispose();
    _videoNotifier.dispose();
    _imagesNotifier.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final List<XFile> picked = await _picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1920,
    );

    if (picked.isNotEmpty) {
      for (final xfile in picked) {
        _imageFiles.add(File(xfile.path));
      }
      // Upload each image
      await _uploadImages();
    }
  }

  Future<void> _pickVideo() async {
    final XFile? picked = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 2),
    );

    if (picked != null) {
      _videoFile = File(picked.path);
      await _uploadVideo();
    }
  }

  Future<void> _uploadImages() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoadingNotifier.value = true;

    try {
      final List<String> uploadedUrls = List.from(_imagesNotifier.value);

      for (final file in _imageFiles) {
        final fileName = file.path.split('/').last;

        final url = await _uploadService.uploadFile(
          file,
          ownerId: user.uid,
          propertyUuid: _tempDocId,
          onProgress: (sent, total) {
            if (mounted) {
              setState(() {
                _uploadProgress[fileName] = sent / total;
              });
            }
          },
        );

        uploadedUrls.add(url);
        _uploadProgress.remove(fileName);
      }

      _imagesNotifier.value = uploadedUrls;
      _imageFiles.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل رفع الصور: $e')),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _uploadVideo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _videoFile == null) return;

    _isLoadingNotifier.value = true;
    final fileName = _videoFile!.path.split('/').last;

    try {
      final url = await _uploadService.uploadFile(
        _videoFile!,
        ownerId: user.uid,
        propertyUuid: _tempDocId,
        onProgress: (sent, total) {
          if (mounted) {
            setState(() {
              _uploadProgress[fileName] = sent / total;
            });
          }
        },
      );

      _videoNotifier.value = url;
      _uploadProgress.remove(fileName);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل رفع الفيديو: $e')),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _submitProperty() async {
    if (_phoneController.text.trim().isEmpty ||
        _detailsController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء جميع الحقول المطلوبة')),
      );
      return;
    }

    _isLoadingNotifier.value = true;

    try {
      final user = FirebaseAuth.instance.currentUser;
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      final propertyData = {
        'id': _tempDocId,
        'ownerId': user.uid,
        'ownerPhone': _phoneController.text.trim(),
        'description': _detailsController.text.trim(),
        'images': _imagesNotifier.value,
        'videoUrl': _videoNotifier.value,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0,
        'isVerified': false,
        'ownerDetails': userDoc.data() ?? {},
      };

      await FirebaseFirestore.instance
          .collection('pending_properties')
          .doc(_tempDocId)
          .set(propertyData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم إرسال العقار للمراجعة بنجاح ✅',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AppTheme.brandPrimary,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
        );
      }
    } finally {
      if (mounted) _isLoadingNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: isDark ? Colors.white70 : Colors.teal),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
          child: Text(
            'إضافة عقار جديد',
            style: GoogleFonts.cairo(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Images Section
                    _buildSectionLabel('الصور', Icons.photo_library_outlined),
                    const SizedBox(height: 12),
                    _buildImagesSection(isDark),
                    const SizedBox(height: 24),

                    // Video Section
                    _buildSectionLabel('الفيديو', Icons.videocam_outlined),
                    const SizedBox(height: 12),
                    _buildVideoSection(isDark),
                    const SizedBox(height: 24),

                    // Phone Field
                    _buildSectionLabel(context.loc.phoneNumber, Icons.phone_outlined),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _phoneController,
                      hint: '01xxxxxxxxx',
                      icon: Icons.phone_outlined,
                      isDark: isDark,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),

                    // Price Field
                    _buildSectionLabel(context.loc.price, Icons.attach_money),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _priceController,
                      hint: '2500',
                      icon: Icons.attach_money,
                      isDark: isDark,
                      keyboardType: TextInputType.number,
                      suffix: Text(
                        context.loc.currency,
                        style: GoogleFonts.cairo(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Details Field
                    _buildSectionLabel(context.loc.description, Icons.description_outlined),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _detailsController,
                      hint: 'وصف تفصيلي للعقار...',
                      icon: Icons.description_outlined,
                      isDark: isDark,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 24),

                    // Upload Progress
                    if (_uploadProgress.isNotEmpty) ...[
                      ..._uploadProgress.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: entry.value,
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppTheme.brandPrimary),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),

            // Submit Button
            ValueListenableBuilder<bool>(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, _) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    width: double.infinity,
                    height: 55,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF008695).withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submitProperty,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              'إرسال للمراجعة',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.brandPrimary),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[400]),
        prefixIcon: maxLines == 1
            ? Icon(icon, color: AppTheme.brandPrimary)
            : null,
        suffixIcon: suffix != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: suffix,
              )
            : null,
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppTheme.brandPrimary),
        ),
      ),
    );
  }

  Widget _buildImagesSection(bool isDark) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _imagesNotifier,
      builder: (context, images, _) {
        return Column(
          children: [
            if (images.isNotEmpty)
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            images[index],
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 120,
                              height: 120,
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              final updated = List<String>.from(images);
                              updated.removeAt(index);
                              _imagesNotifier.value = updated;
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            if (images.isNotEmpty) const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickImages,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.brandPrimary.withOpacity(0.3),
                  ),
                  borderRadius: BorderRadius.circular(15),
                  color: AppTheme.brandPrimary.withOpacity(0.05),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate_outlined,
                          color: AppTheme.brandPrimary),
                      const SizedBox(width: 8),
                      Text(
                        'إضافة صور',
                        style: GoogleFonts.cairo(
                          color: AppTheme.brandPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVideoSection(bool isDark) {
    return ValueListenableBuilder<String?>(
      valueListenable: _videoNotifier,
      builder: (context, videoUrl, _) {
        if (videoUrl != null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.videocam, color: AppTheme.brandPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'تم رفع الفيديو بنجاح ✅',
                    style: GoogleFonts.cairo(
                      color: AppTheme.brandPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _videoNotifier.value = null,
                  child: const Icon(Icons.close, color: Colors.red, size: 20),
                ),
              ],
            ),
          );
        }

        return GestureDetector(
          onTap: _pickVideo,
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.brandSecondary.withOpacity(0.3),
              ),
              borderRadius: BorderRadius.circular(15),
              color: AppTheme.brandSecondary.withOpacity(0.05),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videocam_outlined,
                      color: AppTheme.brandSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'إضافة فيديو',
                    style: GoogleFonts.cairo(
                      color: AppTheme.brandSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
