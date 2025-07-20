import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_salon_booking_system/screens/admin/addservices_screen.dart';
import 'package:final_salon_booking_system/screens/admin/customer_manage_Screen.dart';
import 'package:final_salon_booking_system/screens/admin/employee_manage_screen.dart';
import 'package:final_salon_booking_system/screens/admin/manage_bookings_screen.dart';
import 'package:final_salon_booking_system/screens/admin/manage_service_screen.dart';
import 'package:final_salon_booking_system/screens/admin/reports_screen.dart';
import 'package:final_salon_booking_system/screens/admin/settings_screen.dart';
import 'package:final_salon_booking_system/screens/home/home_screen.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ກະດານຄວບຄຸມ"),
        backgroundColor: Colors.blueGrey,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "ຍິນດີຕ້ອນຮັບ, ແອັດມິນ!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FutureBuilder<QuerySnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('users')
                      .where('role', isEqualTo: 'customer')
                      .get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildStatCard("ລູກຄ້າ", "...", Icons.people, Colors.blue);
                    }
                    if (snapshot.hasError) {
                      return _buildStatCard("ລູກຄ້າ", "Error", Icons.people, Colors.red);
                    }
                    final count = snapshot.data?.docs.length ?? 0;
                    return _buildStatCard("ລູກຄ້າ", count.toString(), Icons.people, Colors.blue);
                  },
                ),
                FutureBuilder<QuerySnapshot>(
                  future: FirebaseFirestore.instance.collection('bookings').get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildStatCard("ການຈອງ", "...", Icons.book, Colors.green);
                    }
                    if (snapshot.hasError) {
                      return _buildStatCard("ການຈອງ", "Error", Icons.book, Colors.red);
                    }
                    final count = snapshot.data?.docs.length ?? 0;
                    return _buildStatCard("ການຈອງ", count.toString(), Icons.book, Colors.green);
                  },
                ),
                FutureBuilder<QuerySnapshot>(
                  future: FirebaseFirestore.instance.collection('bookings').get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildStatCard("ລາຍຮັບ", "...", Icons.attach_money, Colors.orange);
                    }
                    if (snapshot.hasError) {
                      return _buildStatCard("ລາຍຮັບ", "Error", Icons.attach_money, Colors.red);
                    }
                    final bookings = snapshot.data?.docs ?? [];
                    int totalRevenue = 0;
                    for (var doc in bookings) {
                      final data = doc.data() as Map<String, dynamic>;
                      final price = data['totalPrice'];
                      if (price is int) {
                        totalRevenue += price;
                      } else if (price is String) {
                        totalRevenue += int.tryParse(price) ?? 0;
                      }
                    }
                    return _buildStatCard("ລາຍຮັບ", "₭${totalRevenue.toString()}", Icons.attach_money, Colors.orange);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _buildMenuCard("ຈັດການລູກຄ້າ", Icons.person, Colors.blue, () {
                    Navigator.push(context, 
                      MaterialPageRoute(builder: (context) => CustomerManagementScreen()));
                  }),
                  _buildMenuCard("ຈັດການພະນັກງານ", Icons.group, Colors.red, () {
                    Navigator.push(context, 
                      MaterialPageRoute(builder: (context) => EmployeeManagementScreen()));
                  }),
                  _buildMenuCard("ຈັດການບໍລິການ", Icons.design_services, Colors.purple, () {
                    Navigator.push(context,
                      MaterialPageRoute(builder: (context)=> ManagerServiceScreen()));
                  }),
                  _buildMenuCard("ຈັດການການຈອງ", Icons.event, Colors.green, () {
                    Navigator.push(context,
                      MaterialPageRoute(builder: (context)=> AllBookingsScreen()));
                  }),
                  _buildMenuCard("ການຕັ້ງຄ່າ", Icons.settings, Colors.grey, () {
                    Navigator.push(context, 
                      MaterialPageRoute(builder: (context) => SettingsScreen()));
                  }),
                  _buildMenuCard("ລາຍງານ", Icons.bar_chart, Colors.orange, () {
                    Navigator.push(context, 
                      MaterialPageRoute(builder: (context) => ReportsScreen()));
                  }),
                  _buildMenuCard("ເພີ່ມບໍລິການ", Icons.design_services, Colors.orange, () {
                    Navigator.push(context,
                      MaterialPageRoute(builder: (context)=> AddServiceScreen()));
                  }),
                  _buildMenuCard("ຫນ້າຫລັກ", Icons.home, Colors.orange, () {
                    Navigator.push(context,
                      MaterialPageRoute(builder: (context)=> HomeScreen()));
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
