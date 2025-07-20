import 'dart:io';
import 'dart:typed_data';
import 'package:final_salon_booking_system/services/cloudinary_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final durationController = TextEditingController();

  Uint8List? _webImage;
  XFile? _pickedFile;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _pickedFile = picked;
          _webImage = bytes;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("ການເລືອກຮູບລົ້ມເຫຼວ: $e")),
      );
    }
  }

  Future<void> _saveService() async {
    final isImagePicked = kIsWeb ? _webImage != null : _pickedFile != null;

    if (!_formKey.currentState!.validate() || !isImagePicked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ກະລຸນາປ້ອນຂໍ້ມູນ ແລະ ເລືອກຮູບພາບ!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final imageUrl = await CloudinaryService.uploadImage(_pickedFile, _webImage);
      final docRef = FirebaseFirestore.instance.collection('services').doc();

      final price = double.tryParse(priceController.text.trim()) ?? 0;
      final duration = int.tryParse(durationController.text.trim()) ?? 0;

      await docRef.set({
        'id': docRef.id,
        'serviceName': nameController.text.trim(),
        'price': price,
        'duration': duration,
        'image': imageUrl,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ເພີ່ມບໍລິການສຳເລັດ!")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = _webImage != null
        ? Image.memory(_webImage!, width: 120, height: 120, fit: BoxFit.cover)
        : (_pickedFile != null
            ? Image.file(File(_pickedFile!.path), width: 120, height: 120, fit: BoxFit.cover)
            : Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.camera_alt, size: 50, color: Colors.grey[700]),
              ));

    return Scaffold(
      appBar: AppBar(
        title: const Text("ເພີ່ມບໍລິການ"),
        backgroundColor: Colors.blueGrey,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(onTap: _pickImage, child: selectedImage),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "ຊື່ບໍລິການ"),
                  validator: (value) => value == null || value.isEmpty ? "ກະລຸນາປ້ອນຊື່" : null,
                ),
                TextFormField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: "ລາຄາ"),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty ? "ກະລຸນາປ້ອນລາຄາ" : null,
                ),
                TextFormField(
                  controller: durationController,
                  decoration: const InputDecoration(labelText: "ໄລຍະເວລາ (ນາທີ)"),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty ? "ກະລຸນາປ້ອນໄລຍະເວລາ" : null,
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _saveService,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 95, 200, 253),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        ),
                        child: const Text("ເພີ່ມ"),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
