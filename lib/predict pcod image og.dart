// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class PcodImagePredictionPage extends StatefulWidget {
//   const PcodImagePredictionPage({super.key});
//
//   @override
//   State<PcodImagePredictionPage> createState() => _PcodImagePredictionPageState();
// }
//
// class _PcodImagePredictionPageState extends State<PcodImagePredictionPage> {
//   File? _imageFile;
//   String? _predictionResult;
//   bool _isLoading = false;
//   List<dynamic> _doctors = [];
//   bool _loadingDoctors = false;
//   final ImagePicker _picker = ImagePicker();
//
//   Future<void> _pickImage() async {
//     final XFile? pickedFile =
//     await _picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       final file = File(pickedFile.path);
//       final fileSize = await file.length();
//       const maxFileSize = 5 * 1024 * 1024;
//       const allowedExtensions = ['jpg', 'jpeg', 'png'];
//
//       final extension = pickedFile.path.split('.').last.toLowerCase();
//       if (!allowedExtensions.contains(extension)) {
//         setState(() {
//           _predictionResult =
//           'Please upload a valid image file (JPG, JPEG, or PNG).';
//         });
//         return;
//       }
//       if (fileSize > maxFileSize) {
//         setState(() {
//           _predictionResult = 'Image file is too large (max 5MB).';
//         });
//         return;
//       }
//
//       setState(() {
//         _imageFile = file;
//         _predictionResult = null;
//         _doctors = []; // Clear previous doctors
//       });
//     }
//   }
//
//   Future<void> _fetchDoctors() async {
//     setState(() {
//       _loadingDoctors = true;
//     });
//
//     try {
//       final sh = await SharedPreferences.getInstance();
//       String baseUrl = sh.getString("url") ?? "";
//       Uri url = Uri.parse("$baseUrl/myapp/get_gynecologists/");
//
//       print('Fetching doctors from: $url'); // Debug
//
//       var response = await http.get(url);
//       print('Response status: ${response.statusCode}'); // Debug
//       print('Response body: ${response.body}'); // Debug
//
//       if (response.statusCode == 200) {
//         final jsonData = json.decode(response.body);
//         print('Parsed JSON: $jsonData'); // Debug
//
//         if (jsonData['status'] == 'success') {
//           setState(() {
//             _doctors = jsonData['doctors'] ?? [];
//           });
//           print('Number of doctors found: ${_doctors.length}'); // Debug
//
//           // Debug: Print each doctor's data
//           for (var i = 0; i < _doctors.length; i++) {
//             print('Doctor $i: ${_doctors[i]}');
//           }
//         } else {
//           print('API returned error: ${jsonData['message']}'); // Debug
//         }
//       } else {
//         print('HTTP Error: ${response.statusCode}'); // Debug
//       }
//     } catch (e) {
//       print('Error fetching doctors: $e');
//     } finally {
//       setState(() {
//         _loadingDoctors = false;
//       });
//     }
//   }
//
//   Widget _buildDoctorCard(Map<String, dynamic> doctor) {
//     return FutureBuilder<String>(
//       future: SharedPreferences.getInstance().then((prefs) => prefs.getString("url") ?? ""),
//       builder: (context, snapshot) {
//         final baseUrl = snapshot.data ?? "";
//
//         // Debug the doctor data
//         print('Building card for doctor: ${doctor['name']}');
//         print('Doctor image path: ${doctor['image']}');
//         print('Full image URL: $baseUrl${doctor['image']}');
//
//         return Container(
//           margin: const EdgeInsets.only(bottom: 12),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.2),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//             border: Border.all(color: Colors.grey.shade200),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Doctor Image
//                 Container(
//                   width: 60,
//                   height: 60,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     color: Colors.grey.shade200,
//                   ),
//                   child: doctor['image'] != null &&
//                       doctor['image'].toString().isNotEmpty &&
//                       doctor['image'] != 'null'
//                       ? ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: Image.network(
//                       '$baseUrl${doctor['image']}',
//                       fit: BoxFit.cover,
//                       loadingBuilder: (context, child, loadingProgress) {
//                         if (loadingProgress == null) return child;
//                         return Center(
//                           child: CircularProgressIndicator(
//                             value: loadingProgress.expectedTotalBytes != null
//                                 ? loadingProgress.cumulativeBytesLoaded /
//                                 loadingProgress.expectedTotalBytes!
//                                 : null,
//                           ),
//                         );
//                       },
//                       errorBuilder: (context, error, stackTrace) {
//                         print('Image load error: $error');
//                         return Icon(
//                           Icons.person,
//                           color: Colors.grey.shade400,
//                           size: 30,
//                         );
//                       },
//                     ),
//                   )
//                       : Icon(
//                     Icons.person,
//                     color: Colors.grey.shade400,
//                     size: 30,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 // Doctor Details
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         doctor['name']?.toString() ?? 'Unknown Doctor',
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         doctor['specialization']?.toString() ?? 'Gynecologist',
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         '${doctor['department']?.toString() ?? ''} • ${doctor['experience']?.toString() ?? ''} years exp',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey.shade500,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         '${doctor['gender']?.toString() ?? ''} • ${doctor['age']?.toString() ?? ''} years',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey.shade500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Future<void> _uploadImage() async {
//     if (_imageFile == null) {
//       setState(() {
//         _predictionResult = 'Please select an image to upload.';
//       });
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//       _predictionResult = null;
//       _doctors = []; // Clear previous doctors
//     });
//
//     try {
//       final sh = await SharedPreferences.getInstance();
//       String baseUrl = sh.getString("url") ?? "";
//       Uri url = Uri.parse("$baseUrl/myapp/Pcod_image_prediction/");
//
//       var request = http.MultipartRequest('POST', url);
//       request.files
//           .add(await http.MultipartFile.fromPath('file', _imageFile!.path));
//
//       var response = await request.send();
//       final responseData = await response.stream.bytesToString();
//       final jsonData = json.decode(responseData);
//       print('Prediction Response: $responseData');
//
//       setState(() {
//         if (response.statusCode == 200 && jsonData['status'] == 'ok') {
//           _predictionResult = jsonData['res'] == 'infected' ? 'Infected' : 'Not Infected';
//
//           // If infected, fetch gynecologists
//           if (_predictionResult == 'Infected') {
//             _fetchDoctors();
//           }
//         } else {
//           String rawMessage = jsonData['message'] ??
//               'An error occurred while processing the image. Please try again.';
//
//           if (rawMessage.startsWith('Prediction failed: ')) {
//             rawMessage = rawMessage.substring('Prediction failed: '.length);
//           }
//
//           RegExp pathPattern = RegExp(
//               r'.*[\/\\]media[\/\\][^:]*\.(jpg|jpeg|png):\s*',
//               caseSensitive: false);
//           String cleanMessage = rawMessage.replaceAll(pathPattern, '').trim();
//
//           _predictionResult = cleanMessage.isEmpty
//               ? 'An error occurred while processing the image. Please try again.'
//               : cleanMessage;
//         }
//       });
//     } catch (e) {
//       setState(() {
//         _predictionResult =
//         'Failed to connect to the server. Please check your internet connection.';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFFAFAFA),
//       appBar: AppBar(
//         title: const Text(
//           'PCOD Prediction',
//           style: TextStyle(
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: const Color(0xFFDC3545),
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // Hero Section
//             Container(
//               width: double.infinity,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFFDC3545), Color(0xFFE74C3C)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
//               child: Column(
//                 children: [
//                   Container(
//                     width: 80,
//                     height: 80,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.image_search,
//                       size: 48,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'AI Powered Analysis',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Upload an image for instant PCOD prediction',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Main Content
//             Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   // Image Upload Card
//                   GestureDetector(
//                     onTap: _isLoading ? null : _pickImage,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(
//                           color: const Color(0xFFDC3545).withOpacity(0.3),
//                           width: 2,
//                           style: BorderStyle.solid,
//                         ),
//                         color: _imageFile == null
//                             ? const Color(0xFFDC3545).withOpacity(0.08)
//                             : Colors.transparent,
//                       ),
//                       child: _imageFile != null
//                           ? ClipRRect(
//                         borderRadius: BorderRadius.circular(12),
//                         child: Image.file(
//                           _imageFile!,
//                           height: 280,
//                           fit: BoxFit.cover,
//                         ),
//                       )
//                           : Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const SizedBox(height: 40),
//                           Container(
//                             width: 70,
//                             height: 70,
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFDC3545)
//                                   .withOpacity(0.15),
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(
//                               Icons.cloud_upload_outlined,
//                               size: 36,
//                               color: Color(0xFFDC3545),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           const Text(
//                             'Tap to select an image',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'JPG, JPEG, or PNG (Max 5MB)',
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: Colors.grey.shade600,
//                             ),
//                           ),
//                           const SizedBox(height: 40),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Upload Button
//                   SizedBox(
//                     width: double.infinity,
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: (_isLoading || _imageFile == null)
//                           ? null
//                           : _uploadImage,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFDC3545),
//                         disabledBackgroundColor: Colors.grey.shade300,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 2,
//                       ),
//                       child: _isLoading
//                           ? const SizedBox(
//                         height: 24,
//                         width: 24,
//                         child: CircularProgressIndicator(
//                           color: Colors.white,
//                           strokeWidth: 2.5,
//                         ),
//                       )
//                           : const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.upload, size: 20),
//                           SizedBox(width: 8),
//                           Text(
//                             'Upload & Predict',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Prediction Result Card
//                   if (_predictionResult != null)
//                     Column(
//                       children: [
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(14),
//                             border: Border.all(
//                               color: _predictionResult!.startsWith('Infected') ||
//                                   _predictionResult!.startsWith('Not Infected')
//                                   ? Colors.green.withOpacity(0.3)
//                                   : Colors.red.withOpacity(0.3),
//                               width: 1.5,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: (_predictionResult!.startsWith('Infected') ||
//                                     _predictionResult!.startsWith('Not Infected')
//                                     ? Colors.green
//                                     : Colors.red)
//                                     .withOpacity(0.1),
//                                 blurRadius: 8,
//                                 offset: const Offset(0, 2),
//                               ),
//                             ],
//                           ),
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Container(
//                                     width: 50,
//                                     height: 50,
//                                     decoration: BoxDecoration(
//                                       color: (_predictionResult!
//                                           .startsWith('Infected') ||
//                                           _predictionResult!
//                                               .startsWith('Not Infected')
//                                           ? Colors.green
//                                           : Colors.red)
//                                           .withOpacity(0.15),
//                                       shape: BoxShape.circle,
//                                     ),
//                                     child: Icon(
//                                       _predictionResult!.startsWith('Infected') ||
//                                           _predictionResult!
//                                               .startsWith('Not Infected')
//                                           ? Icons.check_circle
//                                           : Icons.error_outline,
//                                       color: _predictionResult!
//                                           .startsWith('Infected') ||
//                                           _predictionResult!
//                                               .startsWith('Not Infected')
//                                           ? Colors.green
//                                           : Colors.red,
//                                       size: 28,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 14),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           _predictionResult!.startsWith('Infected') ||
//                                               _predictionResult!
//                                                   .startsWith('Not Infected')
//                                               ? 'Prediction Result'
//                                               : 'Error',
//                                           style: TextStyle(
//                                             fontSize: 13,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.grey.shade600,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           _predictionResult!.startsWith('Infected') ||
//                                               _predictionResult!
//                                                   .startsWith('Not Infected')
//                                               ? _predictionResult!
//                                               : _predictionResult!,
//                                           style: TextStyle(
//                                             fontSize: 18,
//                                             fontWeight: FontWeight.bold,
//                                             color: _predictionResult!
//                                                 .startsWith('Infected') ||
//                                                 _predictionResult!
//                                                     .startsWith('Not Infected')
//                                                 ? Colors.green
//                                                 : Colors.red,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               if (_imageFile != null &&
//                                   (_predictionResult!.startsWith('Infected') ||
//                                       _predictionResult!.startsWith('Not Infected')))
//                                 Column(
//                                   children: [
//                                     const SizedBox(height: 14),
//                                     Divider(
//                                       color: Colors.grey.shade200,
//                                       height: 1,
//                                     ),
//                                     const SizedBox(height: 14),
//                                     ClipRRect(
//                                       borderRadius: BorderRadius.circular(8),
//                                       child: Image.file(
//                                         _imageFile!,
//                                         width: double.infinity,
//                                         height: 180,
//                                         fit: BoxFit.cover,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                       ],
//                     ),
//
//                   // Doctors Suggestions (Only show if infected)
//                   if (_predictionResult == 'Infected')
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 16),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 8),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 Icons.medical_services,
//                                 color: Color(0xFFDC3545),
//                                 size: 20,
//                               ),
//                               const SizedBox(width: 8),
//                               const Text(
//                                 'Recommended Gynecologists',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.black87,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           'Based on your prediction result, we recommend consulting with these specialists:',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//
//                         if (_loadingDoctors)
//                           const Center(
//                             child: CircularProgressIndicator(
//                               color: Color(0xFFDC3545),
//                             ),
//                           )
//                         else if (_doctors.isEmpty)
//                           Container(
//                             padding: const EdgeInsets.all(20),
//                             decoration: BoxDecoration(
//                               color: Colors.grey.shade50,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: Colors.grey.shade200),
//                             ),
//                             child: const Column(
//                               children: [
//                                 Icon(
//                                   Icons.medical_services,
//                                   size: 48,
//                                   color: Colors.grey,
//                                 ),
//                                 SizedBox(height: 8),
//                                 Text(
//                                   'No gynecologists available at the moment',
//                                   style: TextStyle(
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                         else
//                           Column(
//                             children: _doctors.map((doctor) => _buildDoctorCard(doctor)).toList(),
//                           ),
//                       ],
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//

















import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:pcod_detection/viewschedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PcodImagePredictionPage extends StatefulWidget {
  const PcodImagePredictionPage({super.key});

  @override
  State<PcodImagePredictionPage> createState() =>
      _PcodImagePredictionPageState();
}

class _PcodImagePredictionPageState extends State<PcodImagePredictionPage> {
  File? _imageFile;
  String? _predictionResult;
  bool _isLoading = false;
  List<dynamic> _doctors = [];
  bool _loadingDoctors = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final file = File(pickedFile.path);
      final fileSize = await file.length();
      const maxFileSize = 5 * 1024 * 1024;
      const allowedExtensions = ['jpg', 'jpeg', 'png'];

      final extension = pickedFile.path.split('.').last.toLowerCase();
      if (!allowedExtensions.contains(extension)) {
        setState(() {
          _predictionResult =
          'Please upload a valid image file (JPG, JPEG, or PNG).';
        });
        return;
      }
      if (fileSize > maxFileSize) {
        setState(() {
          _predictionResult = 'Image file is too large (max 5MB).';
        });
        return;
      }

      setState(() {
        _imageFile = file;
        _predictionResult = null;
        _doctors = [];
      });
    }
  }

  Future<void> _fetchDoctors() async {
    setState(() {
      _loadingDoctors = true;
    });

    try {
      final sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString("url") ?? "";
      Uri url = Uri.parse("$baseUrl/myapp/get_gynecologists/");

      var response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 'success') {

          setState(() {
            _doctors = jsonData['doctors'] ?? [];
          });
        }
      }
    } catch (e) {
      print('Error fetching doctors: $e');
    } finally {
      setState(() {
        _loadingDoctors = false;
      });
    }
  }

  Widget _buildDoctorCard(Map<String, dynamic> doctor) {
    return FutureBuilder<String>(
      future: SharedPreferences.getInstance()
          .then((prefs) => prefs.getString("url") ?? ""),
      builder: (context, snapshot) {
        final baseUrl = snapshot.data ?? "";

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade200,
                  ),
                  child: doctor['image'] != null &&
                      doctor['image'].toString().isNotEmpty &&
                      doctor['image'] != 'null'
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      '$baseUrl${doctor['image']}',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person,
                          color: Colors.grey.shade400,
                          size: 30,
                        );
                      },
                    ),
                  )
                      : Icon(
                    Icons.person,
                    color: Colors.grey.shade400,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor['name']?.toString() ?? 'Unknown Doctor',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor['specialization']?.toString() ?? 'Gynecologist',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${doctor['department']?.toString() ?? ''} • ${doctor['experience']?.toString() ?? ''} years exp',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${doctor['gender']?.toString() ?? ''} • ${doctor['age']?.toString() ?? ''} years',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      ElevatedButton(onPressed: (){
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DoctorSchedulePage(
                              doctorId: doctor['id'],
                              baseUrl: baseUrl!,
                              doctorName: doctor['name'],
                            ),
                          ),
                        );
                      }, child: Text('View Schedule'))
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _uploadImage() async {
    if (_imageFile == null) {
      setState(() {
        _predictionResult = 'Please select an image to upload.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _predictionResult = null;
      _doctors = [];
    });

    try {
      final sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString("url") ?? "";
      Uri url = Uri.parse("$baseUrl/myapp/Pcod_image_prediction/");

      var request = http.MultipartRequest('POST', url);
      request.files.add(
          await http.MultipartFile.fromPath('file', _imageFile!.path));

      var response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonData = json.decode(responseData);

      setState(() {
        if (response.statusCode == 200 && jsonData['status'] == 'ok') {
          _predictionResult = jsonData['res'];

          if (_predictionResult == 'Infected') {
            _fetchDoctors();
          }
        } else {
          _predictionResult = jsonData['message'] ??
              'An error occurred while processing the image.';
        }
      });
    } catch (e) {
      setState(() {
        _predictionResult =
        'Failed to connect to the server. Please check your internet connection.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          'PCOD Prediction',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFFDC3545),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFDC3545), Color(0xFFE74C3C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding:
              const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.image_search,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'AI Powered Analysis',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload a uterus ultrasound image for PCOD prediction',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isLoading ? null : _pickImage,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                          const Color(0xFFDC3545).withOpacity(0.3),
                          width: 2,
                        ),
                        color: _imageFile == null
                            ? const Color(0xFFDC3545).withOpacity(0.08)
                            : Colors.transparent,
                      ),
                      child: _imageFile != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _imageFile!,
                          height: 280,
                          fit: BoxFit.cover,
                        ),
                      )
                          : Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC3545)
                                  .withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.cloud_upload_outlined,
                              size: 36,
                              color: Color(0xFFDC3545),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Tap to select an image',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'JPG, JPEG, or PNG (Max 5MB)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed:
                      (_isLoading || _imageFile == null)
                          ? null
                          : _uploadImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        const Color(0xFFDC3545),
                        disabledBackgroundColor:
                        Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                          : const Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Upload & Predict',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                              FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_predictionResult != null)
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(14),
                            border: Border.all(
                              color: (_predictionResult ==
                                  'Infected' ||
                                  _predictionResult ==
                                      'Not Infected')
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.red.withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (_predictionResult ==
                                    'Infected' ||
                                    _predictionResult ==
                                        'Not Infected'
                                    ? Colors.green
                                    : Colors.red)
                                    .withOpacity(0.1),
                                blurRadius: 8,
                                offset:
                                const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding:
                          const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration:
                                    BoxDecoration(
                                      color: (_predictionResult ==
                                          'Infected' ||
                                          _predictionResult ==
                                              'Not Infected'
                                          ? Colors.green
                                          : Colors.red)
                                          .withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      (_predictionResult ==
                                          'Infected' ||
                                          _predictionResult ==
                                              'Not Infected')
                                          ? Icons.check_circle
                                          : Icons.error_outline,
                                      color: (_predictionResult ==
                                          'Infected' ||
                                          _predictionResult ==
                                              'Not Infected')
                                          ? Colors.green
                                          : Colors.red,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (_predictionResult ==
                                              'Infected' ||
                                              _predictionResult ==
                                                  'Not Infected')
                                              ? 'Prediction Result'
                                              : 'Error',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight:
                                            FontWeight.bold,
                                            color: Colors
                                                .grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _predictionResult!,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight:
                                            FontWeight.bold,
                                            color: (_predictionResult ==
                                                'Infected' ||
                                                _predictionResult ==
                                                    'Not Infected')
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (_imageFile != null &&
                                  (_predictionResult ==
                                      'Infected' ||
                                      _predictionResult ==
                                          'Not Infected'))
                                Column(
                                  children: [
                                    const SizedBox(height: 14),
                                    Divider(
                                      color:
                                      Colors.grey.shade200,
                                      height: 1,
                                    ),
                                    const SizedBox(height: 14),
                                    ClipRRect(
                                      borderRadius:
                                      BorderRadius.circular(8),
                                      child: Image.file(
                                        _imageFile!,
                                        width:
                                        double.infinity,
                                        height: 180,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  if (_predictionResult == 'Infected')
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.medical_services,
                                color: Color(0xFFDC3545),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Recommended Gynecologists',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Based on your prediction result, we recommend consulting with these specialists:',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_loadingDoctors)
                          const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFDC3545),
                            ),
                          )
                        else if (_doctors.isEmpty)
                          Container(
                            padding:
                            const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius:
                              BorderRadius.circular(12),
                              border: Border.all(
                                  color:
                                  Colors.grey.shade200),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.medical_services,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No gynecologists available at the moment',
                                  style: TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Column(
                            children: _doctors
                                .map((doctor) =>
                                _buildDoctorCard(doctor))
                                .toList(),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
