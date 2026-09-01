import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

/// 🩸 PHASE 3 - DOCUMENT TYPE ENUM (Top-level)
enum DocumentType {
  idProof,           // Aadhar, Passport, Driver's License
  medicalRecords,    // Lab reports, previous medical records
  prescriptionProof, // Doctor prescription for receivers
}

/// 🩸 PHASE 3 - FILE UPLOAD SERVICE
/// Handles secure file uploads to Firebase Storage with validation
class FileUploadService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Maximum file size: 10 MB
  static const int maxFileSize = 10 * 1024 * 1024;

  /// Allowed file extensions
  static const List<String> allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  /// Allowed MIME types
  static const List<String> allowedMimeTypes = [
    'application/pdf',
    'image/jpeg',
    'image/png',
  ];

  /// Upload configuration for each document type
  static Map<DocumentType, Map<String, dynamic>> documentConfig = {
    DocumentType.idProof: {
      'folder': 'documents/id_proof',
      'description': 'Identity Proof (Aadhar/Passport/DL)',
      'required': false,
    },
    DocumentType.medicalRecords: {
      'folder': 'documents/medical_records',
      'description': 'Medical Records & Lab Reports',
      'required': false,
    },
    DocumentType.prescriptionProof: {
      'folder': 'documents/prescriptions',
      'description': 'Doctor Prescription (For Receivers)',
      'required': false,
    },
  };

  /// Validate file before upload
  static Future<String?> validateFile(File? file) async {
    if (file == null) {
      return 'No file selected';
    }

    // Check file exists
    if (!await file.exists()) {
      return 'File does not exist';
    }

    // Get file size
    final fileSize = await file.length();
    if (fileSize > maxFileSize) {
      return 'File size exceeds 10 MB limit. Your file: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB';
    }

    // Check file extension
    final extension = file.path.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      return 'Invalid file type. Allowed: ${allowedExtensions.join(', ')}';
    }

    return null; // Valid
  }

  /// Pick and validate file from device
  static Future<File?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        final validationError = await validateFile(file);
        
        if (validationError != null) {
          throw validationError;
        }
        
        return file;
      }
      
      return null;
    } catch (e) {
      throw 'Failed to pick file: $e';
    }
  }

  /// Upload file to Firebase Storage with progress tracking
  static Future<String?> uploadFile({
    required File file,
    required String donorId,
    required DocumentType documentType,
    required Function(double) onProgress,
  }) async {
    try {
      // Validate file
      final validationError = await validateFile(file);
      if (validationError != null) {
        throw validationError;
      }

      // Create unique filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = file.path.split('.').last;
      final filename = '${donorId}_${documentType.name}_$timestamp.$extension';

      // Get folder path from config
      final folderPath = documentConfig[documentType]?['folder'] ?? 'documents/unknown';
      final storagePath = '$folderPath/$filename';

      // Upload file
      final reference = _storage.ref(storagePath);
      final uploadTask = reference.putFile(file);

      // Track progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      // Wait for upload to complete
      final taskSnapshot = await uploadTask;
      
      // Get download URL
      final downloadUrl = await taskSnapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw 'Upload failed: $e';
    }
  }

  /// Delete file from Firebase Storage
  static Future<void> deleteFile(String downloadUrl) async {
    try {
      // Extract reference from URL
      final reference = _storage.refFromURL(downloadUrl);
      await reference.delete();
    } catch (e) {
      throw 'Failed to delete file: $e';
    }
  }

  /// Get file info from Firebase Storage
  static Future<Map<String, dynamic>?> getFileInfo(String downloadUrl) async {
    try {
      final reference = _storage.refFromURL(downloadUrl);
      final metadata = await reference.getMetadata();
      
      return {
        'name': metadata.name,
        'size': metadata.size,
        'contentType': metadata.contentType,
        'updatedTime': metadata.updated,
      };
    } catch (e) {
      return null;
    }
  }
}

