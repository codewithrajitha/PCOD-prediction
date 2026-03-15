import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

import 'userhome.dart';

class Symptompredictionpage extends StatefulWidget {
  @override
  _SymptompredictionpageState createState() => _SymptompredictionpageState();
}

class _SymptompredictionpageState extends State<Symptompredictionpage> {
  final _formKey = GlobalKey<FormState>();

  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final tshController = TextEditingController();
  final amhController = TextEditingController();
  final vitD3Controller = TextEditingController();
  final bmiController = TextEditingController();
  final marriageStatusController = TextEditingController();
  final abortionsController = TextEditingController();
  final hipsController = TextEditingController();
  final waistController = TextEditingController();
  final menstrualCycleDaysController = TextEditingController();

  String? bloodGroup;
  String? bg;

  String? menstrualCycle = 'Regular';
  String? pregnant = 'Yes';
  String? weightGain = 'Yes';
  String? hairGrowth = 'Yes';
  String? skinDarkening = 'Yes';
  String? hairLoss = 'Yes';
  String? pimples = 'Yes';
  String? fastFood = 'Yes';
  String? regularExercise = 'Yes';

  final List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  void _calculateBMI() {
    final height = double.tryParse(heightController.text);
    final weight = double.tryParse(weightController.text);

    if (height != null && weight != null && height > 0 && weight > 0) {
      final heightInMeters = height / 100;
      final bmi = weight / (heightInMeters * heightInMeters);
      bmiController.text = bmi.toStringAsFixed(2);
    } else {
      bmiController.clear();
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? url = prefs.getString('url');

      if (url == null) {
        Fluttertoast.showToast(msg: "URL not found in Shared Preferences.");
        return;
      }

      var request =
      http.MultipartRequest('POST', Uri.parse(url + '/myapp/symp2_api/'));

      final formData = {
        'age': ageController.text,
        'height': heightController.text,
        'weight': weightController.text,
        'tsh': tshController.text,
        'amh': amhController.text,
        'vit_d3': vitD3Controller.text,
        'blood_group': bg,
        'bmi': bmiController.text,
        'menstrual_cycle': menstrualCycle == 'Regular' ? '1' : '0',
        'marriage_status': marriageStatusController.text,
        'pregnant': pregnant == 'Yes' ? '1' : '0',
        'abortions': abortionsController.text,
        'weight_gain': weightGain == 'Yes' ? '1' : '0',
        'hair_growth': hairGrowth == 'Yes' ? '1' : '0',
        'skin_darkening': skinDarkening == 'Yes' ? '1' : '0',
        'hair_loss': hairLoss == 'Yes' ? '1' : '0',
        'pimples': pimples == 'Yes' ? '1' : '0',
        'fast_food': fastFood == 'Yes' ? '1' : '0',
        'regular_exercise': regularExercise == 'Yes' ? '1' : '0',
        'hips': hipsController.text,
        'waist': waistController.text,
        'menstrual_cycle_days': menstrualCycleDaysController.text,
      };

      formData.forEach((key, value) => print('$key: $value'));
      formData.forEach((key, value) => request.fields[key] = value.toString());

      try {
        final response = await request.send();

        if (response.statusCode == 200) {
          response.stream.bytesToString().then((value) {
            final jsonResponse = jsonDecode(value);
            final result = jsonResponse['data'] ?? 'No result received';

            Fluttertoast.showToast(msg: "Prediction complete!");
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: Row(
                    children: [
                      Icon(
                        result == "PCOD DETECTED"
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline,
                        color: result == "PCOD DETECTED"
                            ? Colors.red
                            : Colors.green,
                        size: 28,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Prediction Result',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  content: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: result == "PCOD DETECTED"
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      result,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        color: result == "PCOD DETECTED"
                            ? Colors.red
                            : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  actions: <Widget>[
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Color(0xFFDC3545),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: Text(
                        'OK',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserHomePage(),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            );
          });
        } else {
          Fluttertoast.showToast(
              msg: "Submission failed. Please try again.");
        }
      } catch (e) {
        Fluttertoast.showToast(msg: "Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Symptom Assessment',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: Color(0xFFDC3545),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Color(0xFFDC3545),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            padding: EdgeInsets.only(bottom: 20, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete Health Profile',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Fill in your details for accurate prediction',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Basic Information', Icons.person_outline),
                    _buildInfoCard([
                      buildTextField('Age', ageController, TextInputType.number, Icons.calendar_today),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: heightController,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.poppins(fontSize: 15),
                              decoration: _buildInputDecoration("Height (cm)", Icons.height),
                              onChanged: (value) => _calculateBMI(),
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Required';
                                final doubleValue = double.tryParse(value);
                                if (doubleValue == null)
                                  return 'Invalid number';
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: weightController,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.poppins(fontSize: 15),
                              decoration: _buildInputDecoration("Weight (kg)", Icons.monitor_weight_outlined),
                              onChanged: (value) => _calculateBMI(),
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Required';
                                final doubleValue = double.tryParse(value);
                                if (doubleValue == null)
                                  return 'Invalid number';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      buildTextField('BMI', bmiController, TextInputType.number, Icons.analytics_outlined),
                      buildDropdown('Blood Group', bloodGroups),
                    ]),

                    SizedBox(height: 20),
                    _buildSectionTitle('Hormone Levels', Icons.science_outlined),
                    _buildInfoCard([
                      buildTextField('TSH Level', tshController, TextInputType.number, Icons.monitor_heart_outlined),
                      buildTextField('AMH Level', amhController, TextInputType.number, Icons.favorite_border),
                      buildTextField('Vitamin D3', vitD3Controller, TextInputType.number, Icons.wb_sunny_outlined),
                    ]),

                    SizedBox(height: 20),
                    _buildSectionTitle('Menstrual Health', Icons.calendar_month_outlined),
                    _buildInfoCard([
                      buildRadioButton('Menstrual Cycle', ['Regular', 'Irregular'], (value) {
                        setState(() {
                          menstrualCycle = value;
                        });
                      }),
                      buildTextField('Cycle Duration (Days)', menstrualCycleDaysController, TextInputType.number, Icons.event_note),
                    ]),

                    SizedBox(height: 20),
                    _buildSectionTitle('Personal Details', Icons.info_outline),
                    _buildInfoCard([
                      buildTextField('Marriage Duration (Years)', marriageStatusController, TextInputType.number, Icons.favorite_outline),
                      buildRadioButton('Currently Pregnant', ['Yes', 'No'], (value) {
                        setState(() {
                          pregnant = value;
                        });
                      }),
                      buildTextField('Number of Abortions', abortionsController, TextInputType.number, Icons.medical_information_outlined),
                    ]),

                    SizedBox(height: 20),
                    _buildSectionTitle('Physical Symptoms', Icons.medical_services_outlined),
                    _buildInfoCard([
                      buildRadioButton('Weight Gain', ['Yes', 'No'], (value) {
                        setState(() {
                          weightGain = value;
                        });
                      }),
                      buildRadioButton('Excess Hair Growth', ['Yes', 'No'], (value) {
                        setState(() {
                          hairGrowth = value;
                        });
                      }),
                      buildRadioButton('Skin Darkening', ['Yes', 'No'], (value) {
                        setState(() {
                          skinDarkening = value;
                        });
                      }),
                      buildRadioButton('Hair Loss', ['Yes', 'No'], (value) {
                        setState(() {
                          hairLoss = value;
                        });
                      }),
                      buildRadioButton('Acne/Pimples', ['Yes', 'No'], (value) {
                        setState(() {
                          pimples = value;
                        });
                      }),
                    ]),

                    SizedBox(height: 20),
                    _buildSectionTitle('Body Measurements', Icons.straighten),
                    _buildInfoCard([
                      Row(
                        children: [
                          Expanded(
                            child: buildTextField('Hips (inch)', hipsController, TextInputType.number, Icons.accessibility_new),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: buildTextField('Waist (inch)', waistController, TextInputType.number, Icons.accessibility),
                          ),
                        ],
                      ),
                    ]),

                    SizedBox(height: 20),
                    _buildSectionTitle('Lifestyle', Icons.fitness_center_outlined),
                    _buildInfoCard([
                      buildRadioButton('Fast Food Consumption', ['Yes', 'No'], (value) {
                        setState(() {
                          fastFood = value;
                        });
                      }),
                      buildRadioButton('Regular Exercise', ['Yes', 'No'], (value) {
                        setState(() {
                          regularExercise = value;
                        });
                      }),
                    ]),

                    SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFDC3545), Color(0xFFC82333)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFDC3545).withOpacity(0.3),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.analytics, color: Colors.white, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Get Prediction',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFFDC3545).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFFDC3545), size: 20),
          ),
          SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children.map((child) {
          return Padding(
            padding: EdgeInsets.only(bottom: children.last == child ? 0 : 16),
            child: child,
          );
        }).toList(),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
        fontSize: 14,
        color: Colors.grey[600],
      ),
      prefixIcon: Icon(icon, color: Color(0xFFDC3545), size: 20),
      filled: true,
      fillColor: Color(0xFFF8F9FA),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFDC3545), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
      errorStyle: GoogleFonts.poppins(fontSize: 11),
    );
  }

  Widget buildTextField(String label, TextEditingController controller, TextInputType inputType, IconData icon) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      style: GoogleFonts.poppins(fontSize: 15),
      decoration: _buildInputDecoration(label, icon),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        if (inputType == TextInputType.number) {
          final doubleValue = double.tryParse(value);
          if (doubleValue == null) {
            return 'Please enter a valid number';
          }
        }
        return null;
      },
    );
  }

  Widget buildDropdown(String label, List<String> options) {
    return DropdownButtonFormField<String>(
      value: bloodGroup,
      style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
      decoration: _buildInputDecoration(label, Icons.bloodtype),
      dropdownColor: Colors.white,
      onChanged: (value) {
        setState(() {
          bloodGroup = value;
          if (value == 'A+') bg = '11';
          else if (value == 'A-') bg = '12';
          else if (value == 'B+') bg = '13';
          else if (value == 'B-') bg = '14';
          else if (value == 'O+') bg = '15';
          else if (value == 'O-') bg = '16';
          else if (value == 'AB+') bg = '17';
          else if (value == 'AB-') bg = '18';
        });
      },
      items: options.map((String option) {
        return DropdownMenuItem<String>(
          value: option,
          child: Text(option),
        );
      }).toList(),
    );
  }

  Widget buildRadioButton(String label, List<String> options, void Function(String?)? onChanged) {
    String? currentValue = label == 'Menstrual Cycle'
        ? menstrualCycle
        : label == 'Currently Pregnant'
        ? pregnant
        : label == 'Weight Gain'
        ? weightGain
        : label == 'Excess Hair Growth'
        ? hairGrowth
        : label == 'Skin Darkening'
        ? skinDarkening
        : label == 'Hair Loss'
        ? hairLoss
        : label == 'Acne/Pimples'
        ? pimples
        : label == 'Fast Food Consumption'
        ? fastFood
        : regularExercise;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: options.map((option) {
            bool isSelected = currentValue == option;
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged?.call(option),
                child: Container(
                  margin: EdgeInsets.only(right: option == options.first ? 8 : 0),
                  padding: EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? Color(0xFFDC3545).withOpacity(0.1) : Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Color(0xFFDC3545) : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Color(0xFFDC3545) : Colors.grey[400]!,
                            width: 2,
                          ),
                          color: isSelected ? Color(0xFFDC3545) : Colors.transparent,
                        ),
                        child: isSelected
                            ? Icon(Icons.check, size: 14, color: Colors.white)
                            : null,
                      ),
                      SizedBox(width: 8),
                      Text(
                        option,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? Color(0xFFDC3545) : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}