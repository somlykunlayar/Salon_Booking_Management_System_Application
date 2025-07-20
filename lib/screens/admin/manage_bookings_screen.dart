import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AllBookingsScreen extends StatefulWidget {
  @override
  _AllBookingsScreenState createState() => _AllBookingsScreenState();
}

class _AllBookingsScreenState extends State<AllBookingsScreen> {
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    fetchAllBookings();
  }

  Future<void> fetchAllBookings() async {
    List<Map<String, dynamic>> allBookings = [];

    final bookingsSnapshot = await FirebaseFirestore.instance
        .collection('bookings')
        .orderBy('booking_start')
        .get();

    for (var bookingDoc in bookingsSnapshot.docs) {
      final bookingData = bookingDoc.data();

      final List<String> serviceIds = List<String>.from(bookingData['serviceIds'] ?? []);
      List<String> serviceNames = [];
      double totalPrice = 0;

      for (String id in serviceIds) {
        final serviceSnap = await FirebaseFirestore.instance.collection('services').doc(id).get();
        if (serviceSnap.exists) {
          final data = serviceSnap.data()!;
          serviceNames.add(data['serviceName'] ?? '');
          totalPrice += (data['price'] ?? 0).toDouble();
        }
      }

      allBookings.add({
        'bookingId': bookingDoc.id,
        'userId': bookingData['userId'] ?? '',
        'customerName': bookingData['userName'] ?? 'ບໍ່ຮູ້ຊື່',
        'customerPhone': bookingData['userPhone'] ?? 'ບໍ່ຮູ້ເບີ',
        'serviceNames': serviceNames,
        'totalPrice': totalPrice,
        'bookingStart': (bookingData['booking_start'] as Timestamp?)?.toDate(),
        'bookingEnd': (bookingData['booking_end'] as Timestamp?)?.toDate(),
      });
    }

    setState(() {
      bookings = allBookings;
    });
  }

  Future<void> deleteBooking(String bookingId) async {
    await FirebaseFirestore.instance.collection('bookings').doc(bookingId).delete();
    fetchAllBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ລາຍການຈອງທັງໝົດ", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3C8CE7),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            elevation: 4,
            child: ListTile(
              title: const Text("ຈຳນວນການຈອງ"),
              trailing: Text("${bookings.length} ລາຍການ", style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: bookings.isEmpty
                ? const Center(child: Text("ບໍ່ມີຂໍ້ມູນການຈອງ"))
                : ListView.builder(
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      final booking = bookings[index];
                      final start = booking['bookingStart'] as DateTime;
                      final end = booking['bookingEnd'] as DateTime;
                      final total = booking['totalPrice'] as double;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ListTile(
                          title: Text(
                            booking['serviceNames'].join(', '),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "ຊື່: ${booking['customerName']}\n"
                            "ເບີ: ${booking['customerPhone']}\n"
                            "ວັນທີ: ${start.day}/${start.month}/${start.year}\n"
                            "ເວລາ: ${start.hour}:${start.minute.toString().padLeft(2, '0')} - ${end.hour}:${end.minute.toString().padLeft(2, '0')}\n"
                            "ລາຄາລວມ: ${total.toStringAsFixed(0)} ກີບ",
                            style: const TextStyle(height: 1.4),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.green),
                                onPressed: () {
                                  // TODO: Implement edit
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  deleteBooking(booking['bookingId']);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
