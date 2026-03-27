import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/driver_provider.dart';
import '../../utils/error_handler.dart';

class DocumentsUploadScreen extends StatefulWidget {
  const DocumentsUploadScreen({super.key});

  @override
  State<DocumentsUploadScreen> createState() => _DocumentsUploadScreenState();
}

class _DocumentsUploadScreenState extends State<DocumentsUploadScreen> {
  final _picker = ImagePicker();
  final Map<String, String?> _docs = {
    'DL': null,
    'RC': null,
    'INSURANCE': null,
    'AADHAAR': null,
    'PAN': null
  };
  final Map<String, bool> _uploading = {};

  void _onUpload(String type) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    
    setState(() => _uploading[type] = true);
    try {
      await context.read<DriverProvider>().uploadDocument(filePath: image.path, docType: type);
      setState(() => _docs[type] = image.path);
      if (mounted) showSuccessSnackbar(context, '$type Uploaded Successfully!');
    } catch (e) {
      if (mounted) showErrorSnackbar(context, e);
    } finally {
      if (mounted) setState(() => _uploading[type] = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Driver Documents')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: _docs.keys.map((type) => _buildDocCard(type)).toList(),
        ),
      ),
    );
  }

  Widget _buildDocCard(String type) {
    final bool uploaded = _docs[type] != null;
    final bool isUploading = _uploading[type] ?? false;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: (uploaded ? Colors.green : Colors.grey).withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(uploaded ? Icons.check : Icons.description, color: uploaded ? Colors.green : Colors.grey),
        ),
        title: Text(type.replaceAll('_', ' '), style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: uploaded ? const Text('✓ Document uploaded', style: TextStyle(color: Colors.green)) : const Text('Requires photo upload'),
        trailing: isUploading 
          ? const CircularProgressIndicator()
          : IconButton(onPressed: () => _onUpload(type), icon: Icon(uploaded ? Icons.refresh : Icons.file_upload)),
      ),
    );
  }
}
