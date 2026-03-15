import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ViewPublicToilet extends StatefulWidget {
  const ViewPublicToilet({super.key});

  @override
  State<ViewPublicToilet> createState() => _ViewPublicToiletState();
}

class _ViewPublicToiletState extends State<ViewPublicToilet> {
  List<dynamic> toiletList = [];
  bool isLoading = true;

  // Your Specific Red Theme Colors
  final Color primaryRed = const Color(0xFFDC3545);
  final Color darkRed = const Color(0xFFDC3545).withOpacity(0.8);
  final Color softPink = const Color(0xFFDC3545).withOpacity(0.05);

  @override
  void initState() {
    super.initState();
    fetchToilets();
  }

  Future<void> fetchToilets() async {
    try {
      SharedPreferences pref = await SharedPreferences.getInstance();
      String? url = pref.getString('url');
      String? lid = pref.getString('lid');

      if (url == null || lid == null) throw Exception("Session expired");

      // POINTING TO THE NEARBY TOILETS VIEW
      var response = await http.post(
          Uri.parse("$url/myapp/view_nearby_toilets/"), // Ensure this matches urls.py
          body: {'ulid': lid}
      );

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);

        if (jsonData['status'] == 'ok') {
          setState(() {
            toiletList = jsonData['key'] ?? [];
            isLoading = false;
          });
        } else {
          // Handle the case where coordinates are empty on server
          _showErrorSnackBar(jsonData['message'] ?? "Error fetching data");
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      print("Error: $e");
      setState(() => isLoading = false);
    }
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: primaryRed),
    );
  }

  Future<void> openMap(String lat, String long) async {
    final String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=$lat,$long";
    final Uri url = Uri.parse(googleMapsUrl);

    await launchUrl(url, mode: LaunchMode.externalApplication);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 4,
        shadowColor: primaryRed.withOpacity(0.3),
        centerTitle: true,
        title: const Text(
          "Public Toilets",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.1),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryRed, darkRed],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryRed))
          : toiletList.isEmpty
          ? _buildEmptyState()
          : _buildToiletList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: softPink, shape: BoxShape.circle),
            child: Icon(Icons.location_off_outlined, size: 80, color: primaryRed.withOpacity(0.4)),
          ),
          const SizedBox(height: 20),
          Text(
            "No Toilets Found Nearby",
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildToiletList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: toiletList.length,
      itemBuilder: (context, index) {
        var item = toiletList[index];

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primaryRed.withOpacity(0.08),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header section with Place Name
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: softPink,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: primaryRed,
                      radius: 18,
                      child: const Icon(Icons.wc, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item['place'] ?? 'Public Toilet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: primaryRed,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryRed,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['gender'] ?? 'Unisex',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoTile(Icons.layers_outlined, "Capacity", "${item['count']} Units"),
                        _infoTile(Icons.calendar_today_outlined, "Updated", item['date'] ?? "-"),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton.icon(
                        onPressed: () => openMap(item['latitude'], item['longitude']),
                        icon: const Icon(Icons.directions_outlined, size: 20),
                        label: const Text(
                          "GET DIRECTIONS",
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryRed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
            Text(value, style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        )
      ],
    );
  }
}