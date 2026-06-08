import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pelaporan_sampah/screens/add_post_screen.dart';
import 'package:pelaporan_sampah/screens/admin_dashboard_screen.dart';
import 'package:pelaporan_sampah/screens/sign_in_screen.dart';
import 'package:pelaporan_sampah/services/post_service.dart';
import 'package:pelaporan_sampah/services/user_service.dart';
import 'package:pelaporan_sampah/widgets/post_list_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isAdmin = false;
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    loadRole();
  }

  Future<void> loadRole() async {
    isAdmin = await UserService.isAdmin();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const SignInScreen(),
      ),
      (route) => false,
    );
  }

  String generateAvatarUrl(String? fullName) {
    final formattedName =
        (fullName ?? "User").trim().replaceAll(' ', '+');

    return "https://ui-avatars.com/api/?name=$formattedName&background=2E7D32&color=FFFFFF";
  }

  List<String> get categories => [
        'Tumpukan Sampah',
        'Sampah Plastik',
        'Sampah Organik',
        'Sampah Elektronik',
        'Sampah B3',
      ];

  void _showCategoryFilter() async {
    final result = await showModalBottomSheet<String?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.layers_clear),
              title: const Text("Semua Kategori"),
              onTap: () => Navigator.pop(context, null),
            ),
            const Divider(),
            ...categories.map(
              (e) => ListTile(
                leading: const Icon(Icons.recycling),
                title: Text(e),
                onTap: () => Navigator.pop(context, e),
              ),
            ),
          ],
        );
      },
    );

    setState(() {
      selectedCategory = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentUserId = currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Pelaporan Sampah Liar",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(
                Icons.admin_panel_settings,
              ),
              tooltip: "Dashboard Admin",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const AdminDashboardScreen(),
                  ),
                );
              },
            ),

          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: "Filter",
            onPressed: _showCategoryFilter,
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Keluar",
            onPressed: signOut,
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.eco,
                  size: 60,
                  color: Colors.green,
                ),

                const SizedBox(height: 10),

                const Text(
                  "Ayo Jaga Lingkungan",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Laporkan sampah liar di sekitar Anda",
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                CircleAvatar(
                  radius: 38,
                  backgroundImage: NetworkImage(
                    generateAvatarUrl(
                      currentUser?.displayName,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  currentUser?.displayName ??
                      "Pengguna",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                if (isAdmin)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Chip(
                      avatar: Icon(
                        Icons.verified_user,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text("ADMIN"),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  color: Colors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedCategory == null
                        ? "Semua Laporan Sampah"
                        : "Kategori: $selectedCategory",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: StreamBuilder(
              stream:
                  PostService.getPostListByCategory(
                selectedCategory,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                    ),
                  );
                }

                final posts = snapshot.data ?? [];

                if (posts.isEmpty) {
                  return const Center(
                    child: Text(
                      "Belum ada laporan",
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: posts.length,
                  padding:
                      const EdgeInsets.only(
                    bottom: 100,
                  ),
                  itemBuilder: (context, index) {
                    final post = posts[index];

                    final isOwner =
                        currentUserId ==
                        post.userId;

                    return PostListItem(
                      post: post,
                      isOwner: isOwner,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddPostScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Lapor"),
      ),
    );
  }
}