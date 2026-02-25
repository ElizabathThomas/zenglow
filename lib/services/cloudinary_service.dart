import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  // CONFIGURATION - TO BE FILLED BY USER or via Settings
  // For now, these are placeholders.
  static const String cloudName = "dfpaggrt2";
  static const String uploadPreset = "zenglow_services";

  static Future<String?> uploadImage(XFile imageFile, {String? folder}) async {
    if (cloudName == "your_cloud_name" ||
        uploadPreset == "your_upload_preset") {
      throw Exception(
        "Cloudinary not configured. Please set your Cloud Name and Upload Preset in cloudinary_service.dart",
      );
    }

    final url = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
    );

    try {
      final bytes = await imageFile.readAsBytes();
      final request = http.MultipartRequest("POST", url)
        ..fields['upload_preset'] = uploadPreset;

      if (folder != null) {
        request.fields['folder'] = folder;
      }

      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: imageFile.name),
      );

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseData);
        return jsonResponse['secure_url'];
      } else {
        final errorJson = jsonDecode(responseData);
        final errorMessage = errorJson['error']?['message'] ?? "Unknown error";
        throw Exception(
          "Cloudinary Error: $errorMessage (Status: ${response.statusCode})",
        );
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Upload failed: $e");
    }
  }
}
