import 'dart:convert';

import 'package:pelaporan_sampah/models/post.dart';
import 'package:pelaporan_sampah/services/post_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:pelaporan_sampah/screens/select_location_screen.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  String? _base64Image;
  String? _latitude;
  String? _longitude;
  String? _category;
  bool _isSubmitting = false;
  bool _isGettingLocation = false;
  bool _isGenerating = false;
  List<String> get categories {
  return [
    'Tumpukan Sampah',
    'Sampah Plastik',
    'Sampah Organik',
    'Sampah Elektronik',
    'Sampah B3',
    'Lainnya',
  ];
}

Future<void> _pickLocationFromMap() async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const SelectLocationScreen(),
    ),
  );

  if (result != null) {
    setState(() {
      _latitude = result.latitude.toString();
      _longitude = result.longitude.toString();
    });
  }
}
  //1.Fungsi pick, compress and convert Image
  Future<void> pickImageAndConvert() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
        _generateDescriptionWithAI(); // Panggil fungsi AI setelah gambar dipilih
      });
    }
  }

  //2. Fungsi Get Geo Location
  Future<void> _getLocation() async {
    setState(() {
      _isGettingLocation = true;
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Layanan lokasi dinonaktifkan.")),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever ||
            permission == LocationPermission.denied) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Izin lokasi ditolak.")));
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 10));

      setState(() {
        _latitude = position.latitude.toString();
        _longitude = position.longitude.toString();
      });
    } catch (e) {
      debugPrint('Failed to retrieve location: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal mengambil lokasi.")));
      setState(() {
        _latitude = null;
        _longitude = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  //3. Fungsi tampil pilihan kategori
  void _showCategorySelect() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ListView(
          shrinkWrap: true,
          children: categories.map((cat) {
            return ListTile(
              title: Text(cat),
              onTap: () {
                setState(() {
                  _category = cat;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        );
      },
    );
  }

  //4. Fungsi Widget tampil gambar
  Widget _buildImagePreview() {
    if (_base64Image == null) {
      return Container(
        height: 180,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: const Text('Belum ada gambar dipilih'),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.memory(
        base64Decode(_base64Image!),
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  //5. Fungsi Widget tampil lokasi
  Widget _buildLocationInfo() {
  if (_latitude == null || _longitude == null) {
    return const Text(
      'Belum memilih lokasi',
      textAlign: TextAlign.center,
    );
  }

  return Column(
    children: [
      const Icon(
        Icons.location_on,
        color: Colors.red,
        size: 35,
      ),
      const SizedBox(height: 8),
      Text(
        "Latitude : $_latitude",
        textAlign: TextAlign.center,
      ),
      Text(
        "Longitude : $_longitude",
        textAlign: TextAlign.center,
      ),
    ],
  );
}

  //6. Fungsi submit Post
  Future<void> _submitPost() async {
    if (_base64Image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih gambar terlebih dahulu.')),
      );
      return;
    }
    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori terlebih dahulu.')),
      );
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan deskripsi terlebih dahulu.')),
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
    });

    //ambil user id dan full name dari firebaseauth
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final fullName = FirebaseAuth.instance.currentUser?.displayName;
    try {
      if (_latitude == null || _longitude == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Silakan pilih lokasi pada peta terlebih dahulu',
      ),
    ),
  );
  return;
}
      PostService.addPost(
        Post(
          image: _base64Image,
          description: _descriptionController.text,
          category: _category,
          latitude: _latitude,
          longitude: _longitude,
          userId: userId,
          userFullName: fullName,
          status: "Menunggu",
        ),
      );
      if (!mounted) return;
      await sendNotificationToTopic(_descriptionController.text, fullName!);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(
  content: Text("Laporan sampah berhasil dikirim"),
));
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(
  content: Text("Laporan gagal dikirim : $e"),
));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  //7. Fungsi generate description otomatis berdasarkan gambar
  //Panggil fungsi ini setelah gambar dipilih
  Future<void> _generateDescriptionWithAI() async {
    if (_base64Image == null) return;
    setState(() => _isGenerating = true);
    try {
      const apiKey = 'AQ.Ab8RN6KYPzGDHkScpmT8vESEzkqDEoklIVtMVAOIYDmtMiEhcg';
      const url =
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$apiKey';
      final body = jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "inlineData": {"mimeType": "image/jpeg", "data": _base64Image},
              },
              {
                "text":
                    "Berdasarkan foto ini, identifikasi satu kategori utama sampah liar"
                    "dari daftar berikut: Tumpukan Sampah, Sampah Plastik, Sampah Organik, Sampah Elektronik, Sampah B3 dan Lainnya."
                    "Pilih kategori yang paling dominan atau paling mendesak untuk dilaporkan. "
                    "Buat deskripsi singkat untuk laporan sampah liar. Jelaskan kondisi sampah yang terlihat, lokasi secara umum, dan dampaknya terhadap lingkungan."
                    "Fokus pada kondisi sampah yang terlihat dan hindari spekulasi.\n\n"
                    "Format output yang diinginkan:\n"
                    "Kategori: [satu kategori yang dipilih]\n"
                    "Deskripsi: [deskripsi singkat]",
              },
            ],
          },
        ],
      });
      final headers = {'Content-Type': 'application/json'};
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      );
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final text =
            jsonResponse['candidates'][0]['content']['parts'][0]['text'];
        print("AI TEXT: $text");
        if (text != null && text.isNotEmpty) {
          final lines = text.trim().split('\n');
          String? aicategory;
          String? aidescription;
          for (var line in lines) {
            final lower = line.toLowerCase();
            if (lower.startsWith('kategori:')) {
              aicategory = line.substring(9).trim();
            } else if (lower.startsWith('deskripsi:')) {
              aidescription = line.substring(11).trim();
            }
          }
          aidescription ??= text.trim();
          setState(() {
            _category = aicategory ?? 'Tidak diketahui';
            _descriptionController.text = aidescription!;
          });
        }
      } else {
        debugPrint('Request failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('Failed to generate AI description: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> sendNotificationToTopic(String body, String senderName) async {
    final url = Uri.parse('https://cepu-cloud-if.vercel.app/send-to-topic');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "topic": "berita",
        "title": "🔔 Laporan Baru",
        "body": body,
        "senderName": senderName,
        "senderPhotoUrl":
            "https://static.vecteezy.com/system/resources/thumbnails/041/642/167/small_2x/ai-generated-portrait-of-handsome-smiling-young-man-with-folded-arms-isolated-free-png.png",
      }),
    );

    if (response.statusCode == 200) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Notofikasi berhasil dikirim")));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Notifikasi gagal dikirim")));
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      centerTitle: true,
      elevation: 0,
      title: const Text(
        "Lapor Sampah",
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.recycling,
                  size: 60,
                  color: Colors.green,
                ),
                SizedBox(height: 10),
                Text(
                  "Pelaporan Sampah Liar",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Laporkan sampah liar yang Anda temukan di sekitar lingkungan.",
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  _buildImagePreview(),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating
                          ? null
                          : pickImageAndConvert,
                      icon: const Icon(Icons.camera_alt),
                      label: Text(
                        _isGenerating
                            ? "Memproses..."
                            : "Pilih Foto Sampah",
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (!_isGenerating &&
                      _base64Image != null)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed:
                            _generateDescriptionWithAI,
                        icon: const Icon(
                          Icons.auto_awesome,
                        ),
                        label: const Text(
                          "Buat Deskripsi Otomatis",
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : _showCategorySelect,
                      icon: const Icon(Icons.category),
                      label: const Text(
                        "Pilih Jenis Sampah",
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: Text(
                      _category ??
                          "Belum memilih kategori",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller:
                        _descriptionController,
                    maxLines: 5,
                    decoration:
                        const InputDecoration(
                      labelText:
                          "Deskripsi Laporan",
                      hintText:
                          "Contoh: Terdapat tumpukan sampah plastik di pinggir jalan dekat pasar.",
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed:
                          _isSubmitting
                              ? null
                              : _pickLocationFromMap,
                      icon:
                          const Icon(Icons.map),
                      label: Text(
                        _isGettingLocation
                            ? "Mengambil Lokasi..."
                            : "Pilih Lokasi di Peta",
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: _buildLocationInfo(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed:
                  _isSubmitting
                      ? null
                      : _submitPost,
              icon: const Icon(Icons.send),
              label: Text(
                _isSubmitting
                    ? "Mengirim..."
                    : "Kirim Laporan",
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}
}
