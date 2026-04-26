import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lecture_provider.dart';
import '../../models/lecture_model.dart';
import '../../widgets/app_theme.dart';

class UploadLectureScreen extends StatefulWidget {
  const UploadLectureScreen({super.key});

  @override
  State<UploadLectureScreen> createState() => _UploadLectureScreenState();
}

class _UploadLectureScreenState extends State<UploadLectureScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _youtubeUrlController = TextEditingController();
  File? _selectedPdf;
  String? _pdfFileName;
  String? _videoIdPreview;

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _youtubeUrlController.dispose();
    super.dispose();
  }

  void _onYoutubeUrlChanged(String url) {
    final videoId = LectureModel.extractVideoId(url);
    setState(() {
      _videoIdPreview = videoId;
    });
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedPdf = File(result.files.single.path!);
        _pdfFileName = result.files.single.name;
      });
    }
  }

  Future<void> _handleUpload() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final lectureProvider = context.read<LectureProvider>();

    final success = await lectureProvider.uploadLecture(
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      youtubeUrl: _youtubeUrlController.text.trim(),
      uploadedBy: authProvider.userModel!.uid,
      pdfFile: _selectedPdf,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lecture uploaded successfully!'),
          backgroundColor: AppTheme.accent,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lectureProvider.error ?? 'Failed to upload lecture'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Upload Lecture',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Lecture Title',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. Introduction to Calculus',
                  prefixIcon: Icon(Icons.title, color: AppTheme.textSecondary),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Subject
              const Text(
                'Subject',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _subjectController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. Mathematics',
                  prefixIcon: Icon(
                    Icons.subject,
                    color: AppTheme.textSecondary,
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a subject';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // YouTube URL
              const Text(
                'YouTube Video URL',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _youtubeUrlController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'https://www.youtube.com/watch?v=...',
                  prefixIcon: Icon(
                    Icons.play_circle_outline,
                    color: AppTheme.textSecondary,
                  ),
                ),
                onChanged: _onYoutubeUrlChanged,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a YouTube URL';
                  }
                  if (LectureModel.extractVideoId(v) == null) {
                    return 'Invalid YouTube URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // YouTube preview
              if (_videoIdPreview != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accent, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      'https://img.youtube.com/vi/$_videoIdPreview/mqdefault.jpg',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 100,
                        color: AppTheme.surface,
                        child: const Center(
                          child: Text(
                            'Preview unavailable',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // PDF Picker
              const Text(
                'Lecture Notes (PDF)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickPdf,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedPdf != null
                          ? AppTheme.accent
                          : AppTheme.divider,
                      style: _selectedPdf != null
                          ? BorderStyle.solid
                          : BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _selectedPdf != null
                            ? Icons.picture_as_pdf
                            : Icons.upload_file_outlined,
                        size: 36,
                        color: _selectedPdf != null
                            ? AppTheme.accent
                            : AppTheme.textSecondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedPdf != null
                            ? _pdfFileName ?? 'PDF selected'
                            : 'Tap to select a PDF file',
                        style: TextStyle(
                          fontSize: 13,
                          color: _selectedPdf != null
                              ? AppTheme.accent
                              : AppTheme.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_selectedPdf == null)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Optional',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Upload button
              Consumer<LectureProvider>(
                builder: (_, provider, _) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _handleUpload,
                    child: provider.isLoading
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Uploading...'),
                            ],
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cloud_upload_outlined),
                              SizedBox(width: 8),
                              Text('Upload Lecture'),
                            ],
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
}
