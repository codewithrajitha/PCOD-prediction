// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:url_launcher/url_launcher.dart';
//
// class ViewDiet extends StatefulWidget {
//   const ViewDiet({super.key});
//
//   @override
//   State<ViewDiet> createState() => _ViewDietState();
// }
//
// class _ViewDietState extends State<ViewDiet> {
//   List<dynamic> dietList = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchDiet();
//   }
//
//   Future<void> fetchDiet() async {
//     try {
//       SharedPreferences pref = await SharedPreferences.getInstance();
//       String? url = pref.getString('url');
//       String? lid = pref.getString('lid');
//
//       if (url == null || lid == null) {
//         throw Exception("Missing server URL or user ID");
//       }
//
//       var response = await http.post(
//         Uri.parse("$url/myapp/view_diet/"),
//         body: {'lid': lid},
//       );
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       var jsonData = json.decode(response.body);
//
//       setState(() {
//         dietList = jsonData['key'] ?? [];
//         isLoading = false;
//       });
//     } catch (e) {
//       print("Error fetching diet: $e");
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to load diet plans: $e")),
//         );
//       }
//       setState(() => isLoading = false);
//     }
//   }
//
//   Future<void> openDietPlan(String relativePath) async {
//     try {
//       SharedPreferences pref = await SharedPreferences.getInstance();
//       String? baseUrl = pref.getString('url');
//
//       if (baseUrl == null || baseUrl.isEmpty) {
//         throw Exception("Base image URL not found in preferences");
//       }
//
//       // Construct full remote URL
//       final fullUrl = Uri.parse(baseUrl).resolve(relativePath).toString();
//       print("Opening URL: $fullUrl");
//
//       final uri = Uri.parse(fullUrl);
//
//       final success = await launchUrl(
//         uri,
//         mode: LaunchMode.externalApplication,
//       );
//     } catch (e) {
//       print("Open error: $e");
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to open diet plan: $e")),
//         );
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("View Diet Plan"),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : dietList.isEmpty
//           ? const Center(child: Text("No Diet Plan Available"))
//           : ListView.builder(
//         itemCount: dietList.length,
//         itemBuilder: (context, index) {
//           var item = dietList[index];
//           final dietPlanPath = item['diet_plan']?.toString();
//
//           return Card(
//             margin: const EdgeInsets.all(10),
//             child: Padding(
//               padding: const EdgeInsets.all(15),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Dietitian: ${item['name'] ?? 'Unknown'}",
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text("Work: ${item['works'] ?? '—'}"),
//                   const SizedBox(height: 12),
//                   ElevatedButton(
//                     onPressed: dietPlanPath != null && dietPlanPath.isNotEmpty
//                         ? () => openDietPlan(dietPlanPath)
//                         : null,
//                     child: const Text("Open Diet Plan"),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }








import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ViewDiet extends StatefulWidget {
  const ViewDiet({super.key});

  @override
  State<ViewDiet> createState() => _ViewDietState();
}

class _ViewDietState extends State<ViewDiet> {
  List<dynamic> dietList = [];
  bool isLoading = true;

  // Your Specific Red Theme Colors
  final Color primaryRed = const Color(0xFFDC3545);
  final Color darkRed = const Color(0xFFDC3545).withOpacity(0.8);
  final Color softPink = const Color(0xFFDC3545).withOpacity(0.05);

  @override
  void initState() {
    super.initState();
    fetchDiet();
  }

  Future<void> openDietPlan(String relativePath) async {
    try {
      SharedPreferences pref = await SharedPreferences.getInstance();
      String? baseUrl = pref.getString('url');

      if (baseUrl == null || baseUrl.isEmpty) {
        throw Exception("Base image URL not found in preferences");
      }

      // Construct full remote URL
      final fullUrl = Uri.parse(baseUrl).resolve(relativePath).toString();
      print("Opening URL: $fullUrl");

      final uri = Uri.parse(fullUrl);

      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      print("Open error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to open diet plan: $e")),
        );
      }
    }
  }


  Future<void> fetchDiet() async {
    try {
      SharedPreferences pref = await SharedPreferences.getInstance();
      String? url = pref.getString('url');
      String? lid = pref.getString('lid');

      if (url == null || lid == null) {
        throw Exception("Missing server URL or user ID");
      }

      var response = await http.post(
        Uri.parse("$url/myapp/view_diet/"),
        body: {'lid': lid},
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      var jsonData = json.decode(response.body);

      setState(() {
        dietList = jsonData['key'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching diet: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load diet plans: $e")),
        );
      }
      setState(() => isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Slightly off-white for contrast
      appBar: AppBar(
        elevation: 4,
        shadowColor: primaryRed.withOpacity(0.3),
        centerTitle: true,
        title: const Text(
          "My Diet Plans",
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
          : dietList.isEmpty
          ? _buildEmptyState()
          : _buildDietList(),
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
            child: Icon(Icons.no_food_outlined, size: 80, color: primaryRed.withOpacity(0.4)),
          ),
          const SizedBox(height: 20),
          Text(
            "No Diet Plan Available",
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildDietList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: dietList.length,
      itemBuilder: (context, index) {
        var item = dietList[index];
        final dietPlanPath = item['diet_plan']?.toString();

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
              // Header section with the Dietitian's Name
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
                      child: const Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item['name'] ?? 'Specialist Dietitian',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: primaryRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Work/Description Row
                    Row(
                      children: [
                        Icon(Icons.description_outlined, size: 18, color: Colors.grey[600]),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Focus: ${item['works'] ?? 'Nutrition Management'}",
                            style: TextStyle(color: Colors.grey[800], fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: dietPlanPath != null && dietPlanPath.isNotEmpty
                            ? () => openDietPlan(dietPlanPath)
                            : null,
                        icon: const Icon(Icons.picture_as_pdf, size: 20),
                        label: const Text(
                          "OPEN DIET PLAN",
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryRed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          disabledBackgroundColor: Colors.grey[300],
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
}