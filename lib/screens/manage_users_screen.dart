import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

  Future<void> changeRole(
    BuildContext context,
    String uid,
    String role,
  ) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({
      'role': role,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Role diubah menjadi $role",
        ),
      ),
    );
  }

  Color roleColor(String role) {
    return role == 'admin'
        ? Colors.red
        : Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Pengguna"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final users = snapshot.data!.docs;

          if (users.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada pengguna",
              ),
            );
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user =
                  users[index].data() as Map<String, dynamic>;

              final uid = users[index].id;

              final fullName =
                  user['fullName'] ?? '-';

              final email =
                  user['email'] ?? '-';

              final role =
                  user['role'] ?? 'user';

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        roleColor(role),
                    child: Icon(
                      role == 'admin'
                          ? Icons.admin_panel_settings
                          : Icons.person,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(fullName),
                  subtitle: Text(email),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      changeRole(
                        context,
                        uid,
                        value,
                      );
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'user',
                        child: Text(
                          'Jadikan User',
                        ),
                      ),
                      PopupMenuItem(
                        value: 'admin',
                        child: Text(
                          'Jadikan Admin',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}