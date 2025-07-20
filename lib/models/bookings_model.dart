import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final DateTime bookingStart;
  final DateTime bookingEnd;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> serviceIds;

  Booking({
    required this.id,
    required this.bookingStart,
    required this.bookingEnd,
    required this.createdAt,
    required this.updatedAt,
    required this.serviceIds,
  });

  factory Booking.fromMap(Map<String, dynamic> map, String docId) {
    return Booking(
      id: docId,
      bookingStart: (map['booking_start'] as Timestamp).toDate(),
      bookingEnd: (map['booking_end'] as Timestamp).toDate(),
      createdAt: (map['created_at'] as Timestamp).toDate(),
      updatedAt: (map['updated_at'] as Timestamp).toDate(),
      serviceIds: List<String>.from(map['serviceIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'booking_start': bookingStart,
      'booking_end': bookingEnd,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'serviceIds': serviceIds,
    };
  }
}
