import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pelaporan_sampah/models/post.dart';
import 'package:pelaporan_sampah/screens/detail_screen.dart';
import 'package:pelaporan_sampah/services/post_service.dart';
import 'package:pelaporan_sampah/services/user_service.dart';
import 'package:share_plus/share_plus.dart';

class PostListItem extends StatefulWidget {
  final Post post;
  final bool isOwner;

  const PostListItem({
    super.key,
    required this.post,
    required this.isOwner,
  });

  @override
  State<PostListItem> createState() => _PostListItemState();
}

class _PostListItemState extends State<PostListItem> {
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    isAdmin = await UserService.isAdmin();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _deletePost(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Laporan"),
        content: const Text(
          "Apakah Anda yakin ingin menghapus laporan ini?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              "Hapus",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await PostService.deletePost(widget.post);
    }
  }

  Future<void> _changeStatus() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Ubah Status Laporan"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.hourglass_empty),
                title: const Text("Menunggu"),
                onTap: () {
                  Navigator.pop(context, "Menunggu");
                },
              ),
              ListTile(
                leading: const Icon(Icons.sync),
                title: const Text("Diproses"),
                onTap: () {
                  Navigator.pop(context, "Diproses");
                },
              ),
              ListTile(
                leading: const Icon(Icons.check_circle),
                title: const Text("Selesai"),
                onTap: () {
                  Navigator.pop(context, "Selesai");
                },
              ),
            ],
          ),
        );
      },
    );

    if (result != null) {
      await PostService.updateStatus(
        widget.post.id!,
        result,
      );
    }
  }

  void _sharePost() {
    final text =
        '''
LAPORAN SAMPAH LIAR

Kategori : ${widget.post.category ?? "-"}

Status : ${widget.post.status ?? "Menunggu"}

Deskripsi :
${widget.post.description ?? ""}

Pelapor :
${widget.post.userFullName ?? ""}
''';

    SharePlus.instance.share(
      ShareParams(text: text),
    );
  }

  Color getStatusColor() {
    switch (widget.post.status) {
      case "Diproses":
        return Colors.orange;
      case "Selesai":
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  IconData getStatusIcon() {
    switch (widget.post.status) {
      case "Diproses":
        return Icons.sync;
      case "Selesai":
        return Icons.check_circle;
      default:
        return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailScreen(
                post: widget.post,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(12),
                child: widget.post.image != null
                    ? Image.memory(
                        base64Decode(
                          widget.post.image!,
                        ),
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 90,
                        height: 90,
                        color: Colors.grey.shade300,
                        child: const Icon(
                          Icons.image_not_supported,
                        ),
                      ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.category ??
                          "Tanpa Kategori",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: getStatusColor()
                            .withOpacity(0.15),
                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                      child: Row(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            getStatusIcon(),
                            size: 14,
                            color:
                                getStatusColor(),
                          ),
                          const SizedBox(
                              width: 4),
                          Text(
                            widget.post.status ??
                                "Menunggu",
                            style: TextStyle(
                              color:
                                  getStatusColor(),
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      widget.post.description ??
                          "",
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Pelapor: ${widget.post.userFullName ?? '-'}",
                      style: TextStyle(
                        color:
                            Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.share,
                          ),
                          onPressed: _sharePost,
                        ),

                        if (isAdmin)
                          IconButton(
                            icon: const Icon(
                              Icons.edit_note,
                              color: Colors.blue,
                            ),
                            tooltip:
                                "Ubah Status",
                            onPressed:
                                _changeStatus,
                          ),

                        if (widget.isOwner ||
                            isAdmin)
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () =>
                                _deletePost(
                                    context),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}