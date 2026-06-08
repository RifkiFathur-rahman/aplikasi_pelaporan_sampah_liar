import 'package:flutter/material.dart';
import 'package:pelaporan_sampah/models/post.dart';
import 'package:pelaporan_sampah/services/post_service.dart';

class ManagePostsScreen extends StatelessWidget {
  const ManagePostsScreen({super.key});

  Future<void> changeStatus(
    BuildContext context,
    Post post,
    String status,
  ) async {
    post.status = status;

    await PostService.updatPost(post);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Status diubah menjadi $status",
        ),
      ),
    );
  }

  Color statusColor(String? status) {
    switch (status) {
      case "Diproses":
        return Colors.orange;
      case "Selesai":
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Laporan"),
      ),
      body: StreamBuilder<List<Post>>(
        stream: PostService.getPostList(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final posts = snapshot.data!;

          if (posts.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada laporan",
              ),
            );
          }

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [

                      ListTile(
                        title: Text(
                          post.category ?? "-",
                        ),

                        subtitle: Text(
                          post.description ?? "-",
                        ),
                      ),

                      Row(
                        children: [

                          Chip(
                            backgroundColor:
                                statusColor(post.status),
                            label: Text(
                              post.status ??
                                  "Menunggu",
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const Spacer(),

                          PopupMenuButton<String>(
                            onSelected: (value) {
                              changeStatus(
                                context,
                                post,
                                value,
                              );
                            },
                            itemBuilder: (_) => const [

                              PopupMenuItem(
                                value: "Menunggu",
                                child: Text("Menunggu"),
                              ),

                              PopupMenuItem(
                                value: "Diproses",
                                child: Text("Diproses"),
                              ),

                              PopupMenuItem(
                                value: "Selesai",
                                child: Text("Selesai"),
                              ),
                            ],
                            child: const Icon(
                              Icons.edit,
                            ),
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () async {
                              await PostService.deletePost(
                                post,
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
          );
        },
      ),
    );
  }
}