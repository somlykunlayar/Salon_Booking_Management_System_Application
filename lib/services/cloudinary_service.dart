import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'dkilrwes8'; // 
  static const String uploadPreset = 'flutter_upload'; //

  static Future<String> uploadImage(XFile? imageFile, Uint8List? webImage) async {
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final request = http.MultipartRequest('POST', url);
    request.fields['upload_preset'] = uploadPreset;

    if (kIsWeb && webImage != null) {
      request.files.add(http.MultipartFile.fromBytes('file', webImage, filename: 'upload.jpg'));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    } else {
      throw Exception("No image provided");
    }

    final response = await request.send();
    if (response.statusCode == 200) {
      final resString = await response.stream.bytesToString();
      final resJson = jsonDecode(resString);
      return resJson['secure_url'];
    } else {
      throw Exception("Failed to upload image");
    }
  }
}
