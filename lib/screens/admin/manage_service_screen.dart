import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker_web/image_picker_web.dart';
import '../../../services/cloudinary_service.dart';

class ManagerServiceScreen extends StatefulWidget {
  const ManagerServiceScreen({super.key});

  @override
  State<ManagerServiceScreen> createState() => _ManagerServiceScreenState();
}

class _ManagerServiceScreenState extends State<ManagerServiceScreen> {
  String searchQuery = '';

  void _editServiceDialog(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final nameController = TextEditingController(text: data['serviceName'] ?? '');
    final priceController = TextEditingController(text: data['price']?.toString() ?? '');
    final durationController = TextEditingController(text: data['duration']?.toString() ?? '');
    Uint8List? localWebImage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text("ແກ້ໄຂບໍລິການ"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'ຊື່ບໍລິການ')),
                TextField(controller: priceController, decoration: const InputDecoration(labelText: 'ລາຄາ')),
                TextField(controller: durationController, decoration: const InputDecoration(labelText: 'ໄລຍະເວລາ')),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picked = await ImagePickerWeb.getImageAsBytes();
                    if (picked != null) {
                      setStateDialog(() {
                        localWebImage = picked;
                      });
                    }
                  },
                  icon: const Icon(Icons.image),
                  label: const Text('ເລືອກຮູບໃໝ່'),
                ),
                if (localWebImage != null) Image.memory(localWebImage!, height: 100),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                String imageUrl = data['image'] ?? '';
                if (localWebImage != null) {
                  imageUrl = await CloudinaryService.uploadImage(null, localWebImage!);
                }
                await FirebaseFirestore.instance.collection('services').doc(doc.id).update({
                  'serviceName': nameController.text,
                  'price': int.tryParse(priceController.text) ?? 0,
                  'duration': durationController.text,
                  'image': imageUrl,
                });
                Navigator.pop(context);
              },
              child: const Text('ບັນທຶກ'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ຍົກເລີກ'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteService(String id) async {
    await FirebaseFirestore.instance.collection('services').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ຈັດການບໍລິການ"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'ຄົ້ນຫາບໍລິການ',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection('services').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;
                final filtered = docs.where((doc) {
                  final name = (doc['serviceName'] ?? '').toString().toLowerCase();
                  return name.contains(searchQuery);
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final doc = filtered[index];
                    final data = doc.data() as Map<String, dynamic>? ?? {};
                    return Card(
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            data['image'] ?? '',
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                          ),
                        ),
                        title: Text(data['serviceName'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ລາຄາ: ${data['price'] ?? ''} ກີບ'),
                            Text('ໄລຍະເວລາ: ${data['duration'] ?? ''} ນາທີ'),
                          ],
                        ),
                        trailing: Wrap(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.green),
                              onPressed: () => _editServiceDialog(doc),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteService(doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
