import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Map<String, Map<String, dynamic>> usersMap = {};
  Map<String, int> servicePrices = {};

  @override
  void initState() {
    super.initState();
    _loadUsersAndServices();
  }

  Future<void> _loadUsersAndServices() async {
    final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
    final Map<String, Map<String, dynamic>> loadedUsers = {};
    for (var doc in usersSnapshot.docs) {
      loadedUsers[doc.id] = doc.data();
    }

    final servicesSnapshot = await FirebaseFirestore.instance.collection('services').get();
    final Map<String, int> loadedPrices = {};
    for (var doc in servicesSnapshot.docs) {
      final data = doc.data();
      loadedPrices[data['id']] = data['price'] ?? 0;
    }

    setState(() {
      usersMap = loadedUsers;
      servicePrices = loadedPrices;
    });
  }

  Future<List<Map<String, dynamic>>> _getCustomerReport() async {
    final customers = usersMap.entries.where((e) => e.value['role'] == 'customer');
    return customers.map((e) => {
      'name': e.value['name'] ?? '-',
      'phone': e.value['phone'] ?? '-',
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _getAllBookingsReport() async {
    final bookingsSnapshot = await FirebaseFirestore.instance.collection('bookings').get();
    int totalRevenue = 0;
    int totalBookings = bookingsSnapshot.docs.length;
    final now = DateTime.now();

    int dailyRevenue = 0;
    int monthlyRevenue = 0;

    for (var doc in bookingsSnapshot.docs) {
      final data = doc.data();
      final timestamp = (data['booking_start'] as Timestamp).toDate();

      final List<dynamic> serviceIds = data['serviceIds'] ?? [];
      int totalPrice = 0;
      for (var sid in serviceIds) {
        totalPrice += servicePrices[sid] ?? 0;
      }
      totalRevenue += totalPrice;

      if (timestamp.year == now.year && timestamp.month == now.month) {
        monthlyRevenue += totalPrice;
      }
      if (timestamp.year == now.year && timestamp.month == now.month && timestamp.day == now.day) {
        dailyRevenue += totalPrice;
      }
    }

    return [
      {
        'totalBookings': totalBookings,
        'totalRevenue': totalRevenue,
        'dailyRevenue': dailyRevenue,
        'monthlyRevenue': monthlyRevenue,
      }
    ];
  }

  Future<List<Map<String, dynamic>>> _getDetailedBookingsReport() async {
    final bookingsSnapshot = await FirebaseFirestore.instance.collection('bookings').get();
    final List<Map<String, dynamic>> report = [];

    for (var doc in bookingsSnapshot.docs) {
      final data = doc.data();
      final userId = data['userId'] ?? '';
      final user = usersMap[userId];
      final serviceIds = data['serviceIds'] ?? [];
      final serviceCount = (serviceIds as List).length;
      int totalPrice = 0;
      for (var sid in serviceIds) {
        totalPrice += servicePrices[sid] ?? 0;
      }

      report.add({
        'userName': user?['name'] ?? '-',
        'userPhone': user?['phone'] ?? '-',
        'serviceCount': serviceCount,
        'bookingDate': (data['booking_start'] as Timestamp).toDate(),
        'totalPrice': totalPrice,
      });
    }

    return report;
  }

  Future<List<Map<String, dynamic>>> _getEmployeeReport() async {
    final users = usersMap.entries.where((e) => e.value['role'] == 'employee');
    final List<Map<String, dynamic>> report = [];

    for (var entry in users) {
      final data = entry.value;
      report.add({
        'name': data['name'] ?? '-',
        'phone': data['phone'] ?? '-',
      });
    }

    return report;
  }

  void _printInvoice(Map<String, dynamic> data) {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('ໃບບິນ', style: pw.TextStyle(fontSize: 24)),
            pw.SizedBox(height: 20),
            pw.Text('ຊື່ລູກຄ້າ: ${data['userName']}'),
            pw.Text('ເບີໂທ: ${data['userPhone']}'),
            pw.Text('ຈຳນວນບໍລິການ: ${data['serviceCount']} ລາຍການ'),
            pw.Text('ວັນທີ: ${DateFormat('dd/MM/yyyy HH:mm').format(data['bookingDate'])}'),
            pw.Text('ລາຄາລວມ: ${NumberFormat('#,###').format(data['totalPrice'])} ₭'),
          ],
        ),
      ),
    );
    Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ລາຍງານ'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'ລູກຄ້າ'),
              Tab(text: 'ຈອງທັງໝົດ'),
              Tab(text: 'ລາຍລະອຽດ'),
              Tab(text: 'ພະນັກງານ'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCustomerReport(),
            _buildAllBookingsReport(),
            _buildDetailedBookingsReport(),
            _buildEmployeeReport(),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerReport() {
    return FutureBuilder(
      future: _getCustomerReport(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, i) => ListTile(
            title: Text('${data[i]['name']}'),
            subtitle: Text('ເບີໂທ: ${data[i]['phone']}'),
          ),
        );
      },
    );
  }

  Widget _buildAllBookingsReport() {
    return FutureBuilder(
      future: _getAllBookingsReport(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.first;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: const Text('ຈຳນວນການຈອງ'),
              trailing: Text('${data['totalBookings']} ຄັ້ງ', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
         
            ListTile(
              title: const Text('ລາຍຮັບລາຍວັນ'),
              trailing: Text('${NumberFormat('#,###').format(data['dailyRevenue'])} ₭', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              title: const Text('ລາຍຮັບລາຍເດືອນ'),
              trailing: Text('${NumberFormat('#,###').format(data['monthlyRevenue'])} ₭', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailedBookingsReport() {
    return FutureBuilder(
      future: _getDetailedBookingsReport(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, i) {
            final item = data[i];
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text('${item['userName']} (${item['userPhone']})'),
                subtitle: Text('ຈອງ ${item['serviceCount']} ລາຍການ\nວັນທີ ${DateFormat('dd/MM/yyyy HH:mm').format(item['bookingDate'])}\nລາຄາລວມ: ${NumberFormat('#,###').format(item['totalPrice'])} ₭'),
                trailing: IconButton(
                  icon: const Icon(Icons.print),
                  onPressed: () => _printInvoice(item),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmployeeReport() {
    return FutureBuilder(
      future: _getEmployeeReport(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, i) => ListTile(
            title: Text('${data[i]['name']}'),
            subtitle: Text('ເບີໂທ: ${data[i]['phone']}'),
          ),
        );
      },
    );
  }
}


