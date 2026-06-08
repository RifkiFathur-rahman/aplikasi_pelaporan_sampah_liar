import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pelaporan_sampah/screens/manage_posts_screen.dart';
import 'package:pelaporan_sampah/screens/manage_users_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Stream<int> countCollection(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<int> countPostByStatus(String status) {
    return FirebaseFirestore.instance
        .collection('posts')
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Widget buildStatCard({
    required String title,
    required IconData icon,
    required Stream<int> stream,
    required Color color,
  }) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final total = snapshot.data ?? 0;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 38,
                color: color,
              ),
              const SizedBox(height: 10),
              Text(
                total.toString(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Admin"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    size: 70,
                    color: Colors.green,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Dashboard Administrator",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Kelola laporan sampah dan pengguna aplikasi",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                buildStatCard(
                  title: "Total Laporan",
                  icon: Icons.assignment,
                  color: Colors.green,
                  stream: countCollection('posts'),
                ),

                buildStatCard(
                  title: "Total User",
                  icon: Icons.people,
                  color: Colors.blue,
                  stream: countCollection('users'),
                ),

                buildStatCard(
                  title: "Menunggu",
                  icon: Icons.hourglass_empty,
                  color: Colors.orange,
                  stream: countPostByStatus("Menunggu"),
                ),

                buildStatCard(
                  title: "Diproses",
                  icon: Icons.sync,
                  color: Colors.purple,
                  stream: countPostByStatus("Diproses"),
                ),

                buildStatCard(
                  title: "Selesai",
                  icon: Icons.check_circle,
                  color: Colors.green,
                  stream: countPostByStatus("Selesai"),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(
                    Icons.assignment,
                    color: Colors.white,
                  ),
                ),
                title: const Text(
                  "Kelola Laporan",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  "Ubah status dan hapus laporan",
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ManagePostsScreen(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            Card(
  elevation: 3,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  ),
  child: ListTile(
    leading: const CircleAvatar(
      backgroundColor: Colors.blue,
      child: Icon(
        Icons.people,
        color: Colors.white,
      ),
    ),
    title: const Text(
      "Kelola Pengguna",
      style: TextStyle(
        fontWeight: FontWeight.bold,
      ),
    ),
    subtitle: const Text(
      "Lihat dan ubah role pengguna",
    ),
    trailing: const Icon(
      Icons.arrow_forward_ios,
    ),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ManageUsersScreen(),
        ),
      );
    },
  ),
),
          ],
        ),
      ),
    );
  }
}