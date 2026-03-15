import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:math';

class EmergencySOSPage extends StatefulWidget {
  const EmergencySOSPage({Key? key}) : super(key: key);

  @override
  _EmergencySOSPageState createState() => _EmergencySOSPageState();
}

class _EmergencySOSPageState extends State<EmergencySOSPage> {
  // A threshold to detect a significant shake. Adjust based on testing.
  // Standard gravity (g) is ~9.8 m/s^2. A value of 20.0 is about 2g.
  double _shakeThreshold = 20.0;
  bool _isSending = false;
  StreamSubscription? _accelerometerSubscription;
  Timer? _countdownTimer;
  int _countdown = 5; // 5-second countdown before sending SOS
  bool _showCountdown = false;
  Position? _currentPosition;
  String _baseUrl = '';
  String _userId = '';

  @override
  void initState() {
    super.initState();
    _loadBaseUrl();
    _checkLocationPermission(); // Initial location check
    _startShakeDetection(); // Start listening for shakes
  }

  /// Loads the API base URL and User ID from SharedPreferences.
  Future<void> _loadBaseUrl() async {
    final sh = await SharedPreferences.getInstance();
    setState(() {
      _baseUrl = sh.getString('url') ?? ''; // Fallback to empty string
      _userId = sh.getString('lid') ?? ''; // Fallback to empty string
    });
  }

  /// Checks and requests location permissions, and attempts to get current position.
  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location services are disabled')),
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
            SnackBar(content: Text('Location permissions are denied')),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location permissions are permanently denied')),
        );
      }
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10), // Add a timeout for robustness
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

  /// Starts listening to accelerometer events for shake detection.
  void _startShakeDetection() {
    _accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      // Calculate the magnitude of the acceleration vector (G-force approximation)
      double gForce = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

      // Trigger countdown if a shake is detected and no action is currently in progress
      if (gForce > _shakeThreshold && !_isSending && !_showCountdown) {
        // Vibrate (optional) or provide visual/haptic feedback here

        setState(() {
          _showCountdown = true;
          _countdown = 5;
        });
        _startCountdown();
      }
    });
  }

  /// Starts the 5-second countdown timer.
  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _countdown--;
      });

      if (_countdown <= 0) {
        timer.cancel();
        _sendSOS(); // Automatically send SOS after countdown
      }
    });
  }

  /// Cancels the ongoing SOS countdown.
  void _cancelSOS() {
    setState(() {
      _showCountdown = false;
      _countdownTimer?.cancel();
      _countdownTimer = null; // Clear the timer reference
    });
  }

  /// Sends the SOS alert to the server.
  Future<void> _sendSOS({String message = 'Help! I am in an emergency situation!'}) async {
    setState(() {
      _isSending = true;
      _showCountdown = false; // Hide countdown immediately
    });

    try {
      // Re-check location permission and get latest location before sending
      await _checkLocationPermission();

      if (_currentPosition == null) {
        throw Exception('Unable to get current location. Location access required.');
      }
      if (_baseUrl.isEmpty) {
        throw Exception('API base URL not configured. Please check settings.');
      }
      if (_userId.isEmpty) {
        throw Exception('User ID is missing. Please log in.');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/myapp/send_sos/'),
        body: {
          'latitude': _currentPosition!.latitude.toString(),
          'longitude': _currentPosition!.longitude.toString(),
          'message': message,
          'user_id': _userId,
        },
      ).timeout(const Duration(seconds: 15)); // Add a request timeout

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('SOS sent successfully!')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to send SOS: Status ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending SOS: ${e.toString()}')),
        );
      }
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  /// Manually starts the countdown when the button is pressed.
  void _triggerManualSOS() {
    if (!_isSending && !_showCountdown) {
      setState(() {
        _showCountdown = true;
        _countdown = 5;
      });
      _startCountdown();
    }
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency SOS'),
        backgroundColor: Colors.red,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Shake device or press button to trigger SOS countdown.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              if (_currentPosition != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.lightBlue.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Location: Lat ${_currentPosition!.latitude.toStringAsFixed(4)}, Lon ${_currentPosition!.longitude.toStringAsFixed(4)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              const SizedBox(height: 30),

              // SOS Button
              ElevatedButton(
                onPressed: _isSending || _showCountdown ? null : _triggerManualSOS,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 70), // Large button
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35),
                  ),
                  textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  elevation: 5,
                ),
                child: const Text('Send SOS Now'),
              ),
              const SizedBox(height: 40),

              // Countdown Display
              if (_showCountdown)
                Column(
                  children: [
                    Text(
                      'Sending in $_countdown',
                      style: TextStyle(fontSize: 48, color: Colors.red.shade900, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      'seconds',
                      style: TextStyle(fontSize: 20, color: Colors.red),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _cancelSOS,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                      child: const Text('Cancel SOS', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),

              // Sending Indicator
              if (_isSending)
                const Column(
                  children: [
                    CircularProgressIndicator(color: Colors.red),
                    SizedBox(height: 10),
                    Text('Sending SOS...', style: TextStyle(fontSize: 18)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

