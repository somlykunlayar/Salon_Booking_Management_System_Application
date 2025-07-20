import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SelectDateTimeScreen extends StatefulWidget {
  final List<String> selectedServiceIds;
  final String? bookingId;
  final DateTime? existingDate;
  final TimeOfDay? existingTime;

  const SelectDateTimeScreen({
    super.key,
    required this.selectedServiceIds,
    this.bookingId,
    this.existingDate,
    this.existingTime,
  });

  @override
  State<SelectDateTimeScreen> createState() => _SelectDateTimeScreenState();
}

class _SelectDateTimeScreenState extends State<SelectDateTimeScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  List<String> selectedServiceNames = [];
  Map<String, int> serviceDurations = {};
  List<TimeOfDay> unavailableTimes = [];

  final List<TimeOfDay> allTimeSlots = List.generate(
    17,
    (index) => TimeOfDay(hour: 9 + (index ~/ 2), minute: index % 2 == 0 ? 0 : 30),
  );

  @override
  void initState() {
    super.initState();
    selectedDate = widget.existingDate;
    selectedTime = widget.existingTime;
    fetchSelectedServices();
    if (selectedDate != null) {
      loadUnavailableTimes();
    }
  }

  Future<void> fetchSelectedServices() async {
    print("Fetching services for IDs: ${widget.selectedServiceIds}");

    if (widget.selectedServiceIds.isEmpty) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('services')
        .where(FieldPath.documentId, whereIn: widget.selectedServiceIds)
        .get();

    final names = <String>[];
    final durations = <String, int>{};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      names.add(data['serviceName'] ?? 'Unknown');
      durations[doc.id] = (data['duration'] is int)
          ? data['duration']
          : int.tryParse(data['duration'].toString()) ?? 0;
    }

    print("Loaded services: $names");

    setState(() {
      selectedServiceNames = names;
      serviceDurations = durations;
    });
  }

  int get totalServiceMinutes => widget.selectedServiceIds
      .map((id) => serviceDurations[id] ?? 0)
      .fold(0, (a, b) => a + b);

  String formatTotalTime(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours > 0) {
      return '$hours ຊົวมົง ${remainingMinutes > 0 ? '$remainingMinutes ນາทີ' : ''}';
    } else {
      return '$remainingMinutes ນາทີ';
    }
  }

  Future<void> loadUnavailableTimes() async {
    if (selectedDate == null) return;

    final startOfDay = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    Query bookingsQuery = FirebaseFirestore.instance
        .collection('bookings')
        .where('booking_start', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('booking_start', isLessThan: Timestamp.fromDate(endOfDay));

    if (widget.bookingId != null) {
      bookingsQuery = bookingsQuery.where(FieldPath.documentId, isNotEqualTo: widget.bookingId);
    }

    final snapshot = await bookingsQuery.get();
    final blocked = <TimeOfDay>{};

    for (var doc in snapshot.docs) {
      final start = (doc['booking_start'] as Timestamp).toDate();
      final end = (doc['booking_end'] as Timestamp).toDate();

      for (var slot in allTimeSlots) {
        final slotStart = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day, slot.hour, slot.minute);
        final slotEnd = slotStart.add(Duration(minutes: totalServiceMinutes));
        if (slotStart.isBefore(end) && slotEnd.isAfter(start)) {
          blocked.add(slot);
        }
      }
    }

    setState(() {
      unavailableTimes = blocked.toList();
    });
  }

  Future<void> confirmBooking() async {
    if (selectedDate == null || selectedTime == null) return;

    final bookingStart = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );
    final bookingEnd = bookingStart.add(Duration(minutes: totalServiceMinutes));

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ບໍ່ພົບຂໍ້ມູນຜູ້ໃຊ້')),
      );
      return;
    }

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
    final userData = userDoc.data() ?? {};

    final bookingData = {
      'userId': currentUser.uid,
      'userName': userData['name'] ?? 'ບໍ່ຮູ້ຊື່',
      'userPhone': userData['phone'] ?? 'ບໍ່ຮູ້ເບີ',
      'serviceIds': widget.selectedServiceIds,
      'booking_start': Timestamp.fromDate(bookingStart),
      'booking_end': Timestamp.fromDate(bookingEnd),
      'created_at': Timestamp.now(),
    };

    if (widget.bookingId != null) {
      await FirebaseFirestore.instance.collection('bookings').doc(widget.bookingId).update(bookingData);
    } else {
      await FirebaseFirestore.instance.collection('bookings').add(bookingData);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ຈອງຄິວສຳເລັດ')),
      );
      Navigator.pop(context);
    }
  }

  Widget buildTimeSlotGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: allTimeSlots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.3,
      ),
      itemBuilder: (context, index) {
        final time = allTimeSlots[index];
        final slotStart = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day, time.hour, time.minute);
        final slotEnd = slotStart.add(Duration(minutes: totalServiceMinutes));

        bool isUnavailable = unavailableTimes.any((unavailable) {
          final uStart = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day, unavailable.hour, unavailable.minute);
          final uEnd = uStart.add(Duration(minutes: totalServiceMinutes));
          return slotStart.isBefore(uEnd) && slotEnd.isAfter(uStart);
        });

        final isSelected = selectedTime == time;

        return OutlinedButton(
          onPressed: isUnavailable ? null : () => setState(() => selectedTime = time),
          style: OutlinedButton.styleFrom(
            backgroundColor: isUnavailable
                ? Colors.grey[300]
                : isSelected
                    ? Colors.green[100]
                    : Colors.white,
            side: BorderSide(
              color: isSelected ? Colors.green : Colors.blueAccent,
              width: 1.5,
            ),
          ),
          child: Text(
            time.format(context),
            style: TextStyle(
              color: isUnavailable
                  ? Colors.grey
                  : isSelected
                      ? Colors.green[900]
                      : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ເລືອກວັນ & ເວລາ'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('ບົລິການເລືອກ:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: selectedServiceNames
                  .map((name) => Chip(
                        label: Text(name),
                        backgroundColor: Colors.pinkAccent.shade100,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
            Text(
              'ເວລາາລວມທັງຢັງຫັດ: ${formatTotalTime(totalServiceMinutes)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                    selectedTime = null;
                  });
                  await loadUnavailableTimes();
                }
              },
              child: Text(selectedDate == null
                  ? 'เລືອກວັນ'
                  : 'ວັນທີ່: ${selectedDate!.toLocal().toString().split(' ')[0]}'),
            ),
            const SizedBox(height: 20),
            if (selectedDate != null) buildTimeSlotGrid(),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: (selectedDate != null && selectedTime != null)
                    ? confirmBooking
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: Text(widget.bookingId != null
                    ? 'ບັນທຶກແກ້ໄຂ'
                    : 'ຢືນຢັນການຈອງ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
