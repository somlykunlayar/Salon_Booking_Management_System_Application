import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:final_salon_booking_system/screens/home/edit_booking_screen.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  List<Map<String, dynamic>> bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          bookings = [];
          isLoading = false;
        });
        return;
      }

      final snap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: user.uid)
          .orderBy('booking_start', descending: true)
          .get();

      final results = <Map<String, dynamic>>[];

      for (final b in snap.docs) {
        final data = b.data();

        final startTs = data['booking_start'] as Timestamp?;
        final endTs = data['booking_end'] as Timestamp?;
        if (startTs == null || endTs == null) continue;

        final serviceIds = List<String>.from(data['serviceIds'] ?? []);
        final serviceNames = <String>[];
        final serviceImages = <String>[];

        for (final id in serviceIds) {
          final svc = await FirebaseFirestore.instance.collection('services').doc(id).get();
          if (svc.exists) {
            final s = svc.data()!;
            serviceNames.add(s['serviceName'] ?? '');
            serviceImages.add(s['image'] ?? '');
          }
        }

        results.add({
          'id': b.id,
          'serviceIds': serviceIds,
          'serviceNames': serviceNames,
          'serviceImages': serviceImages,
          'start': startTs.toDate(),
          'end': endTs.toDate(),
        });
      }

      setState(() {
        bookings = results;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('fetch error: $e');
      setState(() {
        bookings = [];
        isLoading = false;
      });
    }
  }

  Future<void> _deleteBooking(String id) async {
    await FirebaseFirestore.instance.collection('bookings').doc(id).delete();
    await _fetchBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ປະຫວັດການຈອງ', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6A1B9A),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : bookings.isEmpty
                ? const Center(
                    child: Text('ທ່ານຍັງບໍ່ມີການຈອງ', style: TextStyle(fontSize: 18)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    itemBuilder: (context, i) {
                      final b = bookings[i];
                      final names = b['serviceNames'] as List<String>;
                      final images = b['serviceImages'] as List<String>;
                      final start = b['start'] as DateTime;
                      final end = b['end'] as DateTime;
                      final isPast = end.isBefore(DateTime.now());

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: images.isNotEmpty
                                    ? Image.network(images[0], width: 80, height: 80, fit: BoxFit.cover)
                                    : Container(
                                        width: 80,
                                        height: 80,
                                        color: Colors.grey.shade300,
                                        child: const Icon(Icons.image_not_supported),
                                      ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      names.join(', '),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    const SizedBox(height: 6),
                                    Text('ວັນທີ: ${DateFormat('d MMM y').format(start)}'),
                                    Text('ເວລາ: ${DateFormat('HH:mm').format(start)} - ${DateFormat('HH:mm').format(end)}'),
                                    if (isPast)
                                      const Text(
                                        'ໝົດເວລາຈອງ',
                                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                      ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        if (!isPast)
                                          IconButton(
                                            icon: const Icon(Icons.edit, color: Colors.indigo),
                                            onPressed: () async {
                                              final result = await Navigator.push<bool>(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => EditBookingScreen(
                                                    bookingId: b['id'] as String,
                                                    serviceIds: b['serviceIds'] as List<String>,
                                                  ),
                                                ),
                                              );
                                              if (result == true) _fetchBookings();
                                            },
                                          ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title: const Text('ຢືນຢັນການລົບ'),
                                              content: const Text('ຕ້ອງການລົບການຈອງນີ້ແທ້ບໍ?'),
                                              actions: [
                                                TextButton(
                                                  child: const Text('ຍົກເລີກ'),
                                                  onPressed: () => Navigator.pop(context),
                                                ),
                                                TextButton(
                                                  child: const Text('ລົບ'),
                                                  onPressed: () async {
                                                    Navigator.pop(context);
                                                    await _deleteBooking(b['id'] as String);
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
