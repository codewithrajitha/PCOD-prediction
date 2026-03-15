import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';

void main() {
  runApp(const MyIpApp());
}

class MyIpApp extends StatelessWidget {
  const MyIpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PCOD Care Setup',
      theme: ThemeData(
        primaryColor: const Color(0xFFDC3545),
        useMaterial3: true,
      ),
      home: const IpPage(),
    );
  }
}

class IpPage extends StatefulWidget {
  const IpPage({super.key});

  @override
  State<IpPage> createState() => _IpPageState();
}

class _IpPageState extends State<IpPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _ipController = TextEditingController();
  bool _isValid = false;
  String _status = '';
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    _loadSavedIp();
    _ipController.addListener(() {
      final valid = _validateIp(_ipController.text) == null;
      if (_isValid != valid) setState(() => _isValid = valid);
    });
  }

  Future<void> _loadSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString('url') ?? '';
    if (savedIp.isNotEmpty) {
      _ipController.text = savedIp
          .replaceFirst('http://', '')
          .replaceFirst('https://', '');
      setState(() => _status = 'Previous connection found');
    }
  }

  String? _validateIp(String? value) {
    if (value == null || value.isEmpty) return 'IP/Host required';
    final ip = value;
    final ipRegex = RegExp(
        r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)(:[0-9]{1,5})?$');
    final hostRegex =
    RegExp(r'^([a-zA-Z0-9-]+\.)*[a-zA-Z0-9-]+(:[0-9]{1,5})?$');
    final localhostRegex = RegExp(r'^localhost(:[0-9]{1,5})?$');

    if (!ipRegex.hasMatch(ip) &&
        !hostRegex.hasMatch(ip) &&
        !localhostRegex.hasMatch(ip)) {
      return 'Enter valid IP/Host/localhost';
    }
    return null;
  }

  Future<void> _connect() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isConnecting = true;
      _status = 'Connecting...';
    });

    final prefs = await SharedPreferences.getInstance();
    String ip = _ipController.text;
    print(ip);
    print('========================');
    print('========================');
    print('========================');
    if (!ip.startsWith('http')) ip = 'http://$ip:8000';
    await prefs.setString('url', ip);

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isConnecting = false;
      _status = 'Connected to $ip';
    });

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (builder)=>IpPage()));
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Hero Section
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFDC3545), Color(0xFFE74C3C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.storage,
                        size: 56,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Server Configuration',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Connect to PCOD Care Server',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),

              // Setup Form Section
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDC3545).withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Message
                        if (_status.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _isConnecting
                                  ? const Color(0xFFFFC107).withOpacity(0.15)
                                  : _status.contains('Connected')
                                  ? Colors.green.withOpacity(0.15)
                                  : const Color(0xFFDC3545)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _isConnecting
                                    ? const Color(0xFFFFC107).withOpacity(0.3)
                                    : _status.contains('Connected')
                                    ? Colors.green.withOpacity(0.3)
                                    : const Color(0xFFDC3545)
                                    .withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isConnecting
                                      ? Icons.hourglass_empty
                                      : _status.contains('Connected')
                                      ? Icons.check_circle
                                      : Icons.info,
                                  color: _isConnecting
                                      ? const Color(0xFFFFC107)
                                      : _status.contains('Connected')
                                      ? Colors.green
                                      : const Color(0xFFDC3545),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _status,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: _isConnecting
                                          ? const Color(0xFFFFC107)
                                          : _status.contains('Connected')
                                          ? Colors.green
                                          : const Color(0xFFDC3545),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (_status.isNotEmpty) const SizedBox(height: 20),

                        // Title
                        const Text(
                          'Server Address',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter your server IP address, hostname, or localhost',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Input Field
                        TextFormField(
                          controller: _ipController,
                          decoration: InputDecoration(
                            labelText: 'Server Address',
                            hintText: 'IP / Host / localhost:8000',
                            labelStyle: const TextStyle(
                              color: Color(0xFFDC3545),
                            ),
                            prefixIcon: const Icon(
                              Icons.dns,
                              color: Color(0xFFDC3545),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFDC3545),
                                width: 2,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 2,
                              ),
                            ),
                          ),
                          validator: _validateIp,
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 12),

                        // Help Text
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC3545).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.help_outline,
                                    size: 16,
                                    color: Color(0xFFDC3545),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Valid Format Examples',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFDC3545),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '• IP Address: 192.168.1.100\n'
                                    '• IP with Port: 192.168.1.100:8000\n'
                                    '• Hostname: example.com\n'
                                    '• Localhost: localhost:8000',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Connect Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isConnecting ? null : _connect,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC3545),
                              disabledBackgroundColor: Colors.grey.shade300,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: _isConnecting
                                ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                                : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cloud_upload, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Connect to Server',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Footer
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Ensure your server is running and accessible',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }
}