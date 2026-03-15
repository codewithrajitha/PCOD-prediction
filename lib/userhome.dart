import 'package:flutter/material.dart';

import 'package:pcod_detection/aichat.dart';
import 'package:pcod_detection/changepassword.dart';
import 'package:pcod_detection/login.dart';
import 'package:pcod_detection/predict%20pcod%20image%20og.dart';
import 'package:pcod_detection/symptom%20based%20prediction%20pcod.dart';
import 'package:pcod_detection/view_diet.dart';
import 'package:pcod_detection/view_hygiene.dart';
import 'package:pcod_detection/view_my_feedback.dart';
import 'package:pcod_detection/view_period_entry.dart';
import 'package:pcod_detection/view_public_toilet.dart';
import 'package:pcod_detection/viewdangerarea.dart';
import 'package:pcod_detection/viewdoctors.dart';
import 'package:pcod_detection/viewmybookings.dart';
import 'package:pcod_detection/viewsafearea.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'add_period_entry.dart';



// Period Entry Model
class PeriodEntry {
  final int id;
  final DateTime startDate;
  final DateTime endDate;
  final int periodLength;
  final String flowIntensity;
  final String details;
  final DateTime? nextPeriodDate;

  PeriodEntry({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.periodLength,
    required this.flowIntensity,
    required this.details,
    this.nextPeriodDate,
  });

  factory PeriodEntry.fromJson(Map<String, dynamic> json) {
    return PeriodEntry(
      id: json['id'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      periodLength: json['period_length'],
      flowIntensity: json['flow_intensity'],
      details: json['details'],
      nextPeriodDate: json['next_period_date'] != null
          ? DateTime.parse(json['next_period_date'])
          : null,
    );
  }
}

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  _UserHomePageState createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage>
    with SingleTickerProviderStateMixin {
  double _shakeThreshold = 20.0;
  bool _isSending = false;
  StreamSubscription? _accelerometerSubscription;
  Timer? _countdownTimer;
  int _countdown = 5;
  bool _showCountdown = false;
  Position? _currentPosition;
  String _baseUrl = '';
  String _userId = '';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Notification related variables

  List<PeriodEntry> _periodEntries = [];
  Timer? _dailyCheckTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();

    _loadBaseUrl();
    _checkLocationPermission();

    // Start daily notification check
    _dailyCheckTimer = Timer.periodic(const Duration(hours: 24), (timer) {
      _checkDailyForNotifications();
    });
  }



  Future<void> _loadBaseUrl() async {
    final sh = await SharedPreferences.getInstance();
    setState(() {
      _baseUrl = sh.getString('url') ?? '';
      _userId = sh.getString('lid') ?? '';
    });

    // Load period data after base URL is loaded
    if (_baseUrl.isNotEmpty && _userId.isNotEmpty) {
      await _loadPeriodData();
    }
  }

  Future<void> _loadPeriodData() async {
    try {
      if (_baseUrl.isEmpty || _userId.isEmpty) {
        return;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/myapp/view_periods/?user_id=$_userId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _periodEntries = (data['periods'] as List)
                .map((item) => PeriodEntry.fromJson(item))
                .toList();
          });

        }
      }
    } catch (e) {
      print('Error loading period data: $e');
    }
  }

  void _checkDailyForNotifications() {
    final now = DateTime.now();

    for (final entry in _periodEntries) {
      if (entry.nextPeriodDate != null) {
        final twoDaysBefore = entry.nextPeriodDate!.subtract(const Duration(days: 2));

        // Check if today is the notification day
        if (now.year == twoDaysBefore.year &&
            now.month == twoDaysBefore.month &&
            now.day == twoDaysBefore.day) {

        }
      }
    }
  }


  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied')),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Location permissions are permanently denied')),
        );
      }
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  //
  // void _startCountdown() {
  //   _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
  //     setState(() {
  //       _countdown--;
  //     });
  //     if (_countdown <= 0) {
  //       timer.cancel();
  //       _sendSOS();
  //     }
  //   });
  //
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return StatefulBuilder(
  //         builder: (context, setDialogState) {
  //           return AlertDialog(
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(20),
  //             ),
  //             title: Row(
  //               children: [
  //                 Container(
  //                   padding: const EdgeInsets.all(8),
  //                   decoration: BoxDecoration(
  //                     color: Colors.red.withOpacity(0.1),
  //                     shape: BoxShape.circle,
  //                   ),
  //                   child: const Icon(
  //                     Icons.warning_rounded,
  //                     color: Colors.red,
  //                     size: 28,
  //                   ),
  //                 ),
  //                 const SizedBox(width: 12),
  //                 const Text(
  //                   'Emergency SOS',
  //                   style: TextStyle(
  //                     color: Colors.red,
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 20,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             content: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 const SizedBox(height: 10),
  //                 Container(
  //                   padding: const EdgeInsets.all(20),
  //                   decoration: BoxDecoration(
  //                     color: Colors.red.withOpacity(0.05),
  //                     shape: BoxShape.circle,
  //                   ),
  //                   child: Text(
  //                     '$_countdown',
  //                     style: const TextStyle(
  //                       fontSize: 48,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.red,
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 20),
  //                 const Text(
  //                   'Sending SOS alert',
  //                   style: TextStyle(
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.w500,
  //                     color: Colors.black87,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 24),
  //                 SizedBox(
  //                   width: double.infinity,
  //                   child: ElevatedButton(
  //                     onPressed: () {
  //                       _cancelSOS();
  //                       Navigator.of(context).pop();
  //                     },
  //                     style: ElevatedButton.styleFrom(
  //                       backgroundColor: Colors.orange,
  //                       foregroundColor: Colors.white,
  //                       padding: const EdgeInsets.symmetric(vertical: 14),
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(12),
  //                       ),
  //                       elevation: 0,
  //                     ),
  //                     child: const Text(
  //                       'Cancel SOS',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
  //
  // void _cancelSOS() {
  //   setState(() {
  //     _showCountdown = false;
  //     _countdownTimer?.cancel();
  //     _countdownTimer = null;
  //   });
  // }

  // Future<void> _sendSOS(
  //     {String message = 'Help! I am in an emergency situation!'}) async {
  //   setState(() {
  //     _isSending = true;
  //     _showCountdown = false;
  //   });
  //
  //   _countdownTimer?.cancel();
  //   _countdownTimer = null;
  //
  //   try {
  //     await _checkLocationPermission();
  //     if (_currentPosition == null) {
  //       throw Exception(
  //           'Unable to get current location. Location access required.');
  //     }
  //     if (_baseUrl.isEmpty) {
  //       throw Exception('API base URL not configured. Please check settings.');
  //     }
  //     if (_userId.isEmpty) {
  //       throw Exception('User ID is missing. Please log in.');
  //     }
  //
  //     final response = await http
  //         .post(
  //       Uri.parse('$_baseUrl/myapp/send_sos/'),
  //       body: {
  //         'latitude': _currentPosition!.latitude.toString(),
  //         'longitude': _currentPosition!.longitude.toString(),
  //         'message': message,
  //         'user_id': _userId,
  //       },
  //     )
  //         .timeout(const Duration(seconds: 15));
  //
  //     if (response.statusCode == 200) {
  //       if (mounted) {
  //         Navigator.of(context, rootNavigator: true).pop();
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(content: Text('SOS sent successfully!')),
  //         );
  //       }
  //     } else {
  //       if (mounted) {
  //         Navigator.of(context, rootNavigator: true).pop();
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //               content:
  //               Text('Failed to send SOS: Status ${response.statusCode}')),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       Navigator.of(context, rootNavigator: true).pop();
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Error sending SOS: ${e.toString()}')),
  //       );
  //     }
  //   } finally {
  //     setState(() {
  //       _isSending = false;
  //     });
  //   }
  // }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    _countdownTimer?.cancel();
    _dailyCheckTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (builder)=>UserHomePage()));
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              automaticallyImplyLeading: false,
              expandedHeight: 200,
              floating: false,
              pinned: true,
              backgroundColor: const Color(0xFFDC3545),
              elevation: 0,
              title: const Text(
                "PCOD Care",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              centerTitle: false,
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: false,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFDC3545),
                        const Color(0xFFDC3545).withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: const Text(
                              "Welcome Back",
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Text(
                              "Keep track of your health journey",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.95),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child:
                    const Icon(Icons.water_drop, color: Colors.white, size: 20),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ViewHygienePage(),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child:
                    const Icon(Icons.security, color: Colors.white, size: 20),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChangePasswordPage(),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.logout, color: Colors.white, size: 20),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Features",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF212529),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildFeatureGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                "Track",
                Icons.calendar_today_rounded,
                const Color(0xFF007BFF),
                    () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddPeriodEntryPage(),
                    ),
                  );

                  // Reload period data and update notifications when returning
                  if (result == true) {
                    await _loadPeriodData();
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                "View Track",
                Icons.visibility_rounded,
                const Color(0xFF6610F2),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ViewPeriodsPage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                "View Diet",
                Icons.health_and_safety,
                const Color(0xFF28A745),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ViewDiet(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                "View Toilets",
                Icons.bathroom,
                const Color(0xFFDC3545),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ViewPublicToilet(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                "Doctors",
                Icons.medical_services_rounded,
                const Color(0xFF007BFF),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ViewDoctorsPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                "Bookings",
                Icons.event_note_rounded,
                const Color(0xFF6F42C1),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ViewBookingsPage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                "Ratings",
                Icons.star_rounded,
                const Color(0xFFFFC107),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ViewFeedbackPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                "Chatbot",
                Icons.chat_bubble_rounded,
                const Color(0xFF17A2B8),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChatPage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                "Image",
                Icons.image_rounded,
                const Color(0xFFE83E8C),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PcodImagePredictionPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                "Symptom",
                Icons.health_and_safety_rounded,
                const Color(0xFFD63384),
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Symptompredictionpage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),const SizedBox(height: 16),

      ],
    );
  }

  Widget _buildFeatureCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              color.withOpacity(0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: color.withOpacity(0.1),
            highlightColor: color.withOpacity(0.05),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withOpacity(0.15),
                          color.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212529),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}