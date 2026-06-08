import 'package:pelaporan_sampah/models/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

//install depenencies flutter_map dan latlong2
class MapDetailScreen extends StatefulWidget {
  final Post post;
  const MapDetailScreen({super.key, required this.post});

  @override
  State<MapDetailScreen> createState() => _MapDetailScreenState();
}

class _MapDetailScreenState extends State<MapDetailScreen> {
  @override
Widget build(BuildContext context) {
  final lat = double.tryParse(widget.post.latitude ?? '');
  final lng = double.tryParse(widget.post.longitude ?? '');

  final hasLocation = lat != null && lng != null;

  final point =
      hasLocation ? LatLng(lat, lng) : const LatLng(0, 0);

  return Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: Text(
        widget.post.category ?? "Lokasi Sampah",
      ),
    ),
    body: hasLocation
        ? Stack(
            children: [

              FlutterMap(
                options: MapOptions(
                  initialCenter: point,
                  initialZoom: 17,
                ),
                children: [

                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName:
                        'com.example.pelaporan_sampah',
                  ),

                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 80,
                        height: 80,
                        child: const Icon(
                          Icons.delete_forever,
                          color: Colors.red,
                          size: 60,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min,
                      children: [

                        const Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.red,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Lokasi Laporan",
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        Text(
                          "Latitude : $lat",
                          textAlign:
                              TextAlign.center,
                        ),

                        Text(
                          "Longitude : $lng",
                          textAlign:
                              TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
        : const Center(
            child: Text(
              "Lokasi tidak tersedia",
            ),
          ),
  );
}
}
