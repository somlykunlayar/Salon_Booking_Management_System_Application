import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EditBookingScreen extends StatefulWidget {
  final String bookingId;
  final List<String> serviceIds;

  const EditBookingScreen({
    super.key,
    required this.bookingId,
    required this.serviceIds,
  });

  @override
  State<EditBookingScreen> createState() => _EditBookingScreenState();
}

class _EditBookingScreenState extends State<EditBookingScreen> {
  List<Map<String, dynamic>> bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookingsWithServices();
  }

  Future<void> fetchBookingsWithServices() async {
    try {
      final bookingDoc = await FirebaseFirestore.instance
          .collection('bookings')
          .doc(widget.bookingId)
          .get();

      if (!bookingDoc.exists) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      final data = bookingDoc.data()!;
      final tsStart = data['booking_start'] as Timestamp?;
      final tsEnd = data['booking_end'] as Timestamp?;
      final bookingStart = tsStart?.toDate() ?? DateTime.now();
      final bookingEnd = tsEnd?.toDate() ?? DateTime.now();

      List<String> serviceNames = [];
      List<String> serviceImages = [];

      for (var serviceId in widget.serviceIds) {
        final serviceDoc = await FirebaseFirestore.instance
            .collection('services')
            .doc(serviceId)
            .get();

        if (serviceDoc.exists) {
          final serviceData = serviceDoc.data();
          serviceNames.add(serviceData?['serviceName'] ?? '');
          serviceImages.add(serviceData?['image'] ?? '');
        }
      }

      setState(() {
        bookings = [
          {
            'id': widget.bookingId,
            'serviceNames': serviceNames,
            'serviceImages': serviceImages,
            'bookingStart': bookingStart,
            'bookingEnd': bookingEnd,
          }
        ];
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching booking: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteBooking(String bookingId) async {
    await FirebaseFirestore.instance.collection('bookings').doc(bookingId).delete();
    Navigator.pop(context, true);
  }

  Future<void> editBookingDateTime(String bookingId) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (newDate == null) return;

    TimeOfDay? newTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (newTime == null) return;

    DateTime newStart = DateTime(
      newDate.year,
      newDate.month,
      newDate.day,
      newTime.hour,
      newTime.minute,
    );

    DateTime newEnd = newStart.add(const Duration(hours: 1));

    await FirebaseFirestore.instance.collection('bookings').doc(bookingId).update({
      'booking_start': Timestamp.fromDate(newStart),
      'booking_end': Timestamp.fromDate(newEnd),
    });

    await fetchBookingsWithServices();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ອັບເດດວັນທີແລະເວລາແລ້ວ')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ແກ້ໄຂການຈອງ', style: TextStyle(color: Colors.white)),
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
                    child: Text(
                      'ບໍ່ພົບຂໍ້ມູນການຈອງ',
                      style: TextStyle(fontSize: 18, color: Colors.black54),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      final booking = bookings[index];
                      final serviceNames = booking['serviceNames'] as List<String>;
                      final serviceImages = booking['serviceImages'] as List<String>;
                      final bookingStart = booking['bookingStart'] as DateTime;
                      final bookingEnd = booking['bookingEnd'] as DateTime;

                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: serviceImages.isNotEmpty
                                    ? Image.network(
                                        serviceImages[0],
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.image_not_supported, size: 30),
                                      ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      serviceNames.join(', '),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "ວັນທີ: ${DateFormat('d MMM y', 'lo').format(bookingStart)}",
                                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                                    ),
                                    Text(
                                      "ເວລາ: ${DateFormat('HH:mm').format(bookingStart)} - ${DateFormat('HH:mm').format(bookingEnd)}",
                                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_calendar, color: Colors.green),
                                    onPressed: () {
                                      editBookingDateTime(widget.bookingId);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('ລົບການຈອງ'),
                                          content: const Text('ຢືນຢັນການລົບການຈອງນີ້?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context),
                                              child: const Text('ຍົກເລີກ'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                deleteBooking(widget.bookingId);
                                              },
                                              child: const Text('ຢືນຢັນ'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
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
