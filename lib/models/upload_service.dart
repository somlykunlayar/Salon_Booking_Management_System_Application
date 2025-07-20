import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

Future<String?> uploadImageToCloudinary(XFile imageFile, Uint8List? webImage) async {
  const cloudName = 'dkilrwes8'; 
  const uploadPreset = 'flutter_upload';

  final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
  final request = http.MultipartRequest('POST', url);
  request.fields['upload_preset'] = uploadPreset;

  if (kIsWeb && webImage != null) {
    request.files.add(http.MultipartFile.fromBytes(
      'file',
      webImage,
      filename: 'upload.jpg',
    ));
  } else {
    request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
  }

  final response = await request.send();
  if (response.statusCode == 200) {
    final resString = await response.stream.bytesToString();
    final resJson = jsonDecode(resString);
    return resJson['secure_url']; 
  } else {
    print("Upload failed: ${response.statusCode}");
    return null;
  }
}
