import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


class AddPeriodEntryPage extends StatefulWidget {
  const AddPeriodEntryPage({super.key});

  @override
  State<AddPeriodEntryPage> createState() => _AddPeriodEntryPageState();
}

class _AddPeriodEntryPageState extends State<AddPeriodEntryPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _periodLengthController = TextEditingController(text: "28");
  final TextEditingController _flowIntensityController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();

  bool _isLoading = false;



  @override
  void initState() {
    super.initState();


  }

  // --------------------- Validators ---------------------
  String? validateStartDate(String? value) {
    if (value == null || value.isEmpty) return "Please select start date";
    return null;
  }

  String? validateEndDate(String? value) {
    if (value == null || value.isEmpty) return "Please select end date";
    if (_startDateController.text.isNotEmpty) {
      final start = DateTime.tryParse(_startDateController.text);
      final end = DateTime.tryParse(value);
      if (start != null && end != null && end.isBefore(start)) {
        return "End date cannot be before start date";
      }
    }
    return null;
  }

  String? validateCycleLength(String? value) {
    if (value == null || value.isEmpty) return "Enter period length";
    final num? parsed = num.tryParse(value);
    if (parsed == null || parsed <= 0) return "Enter a valid positive number";
    return null;
  }

  String? validateFlowIntensity(String? value) {
    if (value == null || value.isEmpty) return "Please enter flow intensity";
    final validValues = ['light', 'medium', 'heavy'];
    if (!validValues.contains(value.toLowerCase())) {
      return "Enter Light, Medium, or Heavy";
    }
    return null;
  }

  String? validateDetails(String? value) {
    if (value == null || value.isEmpty) return "Please enter details";
    if (value.length > 200) return "Maximum 200 characters allowed";
    return null;
  }

  // --------------------- Date Picker ---------------------
  Future<void> _selectDate(TextEditingController controller) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      controller.text = pickedDate.toIso8601String().split('T').first;
    }
  }



  // --------------------- Submit Form ---------------------
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final sh = await SharedPreferences.getInstance();
    String? baseUrl = sh.getString("url");
    String? userId = sh.getString("lid");

    if (baseUrl == null || userId == null || baseUrl.isEmpty || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server URL or user ID not configured")),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/add_period_entry/"),
        body: {
          "user_id": userId,
          "startDate": _startDateController.text,
          "endDate": _endDateController.text,
          "period_length": _periodLengthController.text,
          "flow_intensity": _flowIntensityController.text,
          "details": _detailsController.text,
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Period entry added successfully!")),
        );



        // Clear all fields
        _startDateController.clear();
        _endDateController.clear();
        _periodLengthController.text = "28";
        _flowIntensityController.clear();
        _detailsController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${data['message'] ?? 'Failed to add entry'}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Period Entry"),
        centerTitle: true,
        backgroundColor: const Color(0xFFE91E63),
      ),
      backgroundColor: const Color(0xFFFCE4EC),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Start Date
              TextFormField(
                controller: _startDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Start Date",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(_startDateController),
                  ),
                ),
                validator: validateStartDate,
              ),
              const SizedBox(height: 10),

              // End Date
              TextFormField(
                controller: _endDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "End Date",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(_endDateController),
                  ),
                ),
                validator: validateEndDate,
              ),
              const SizedBox(height: 10),

              // Cycle Length
              TextFormField(
                controller: _periodLengthController,
                decoration: const InputDecoration(labelText: "Cycle Length (days)"),
                keyboardType: TextInputType.number,
                validator: validateCycleLength,
              ),
              const SizedBox(height: 10),

              // Flow Intensity
              TextFormField(
                controller: _flowIntensityController,
                decoration: const InputDecoration(
                  labelText: "Flow Intensity (Light / Medium / Heavy)",
                ),
                validator: validateFlowIntensity,
              ),
              const SizedBox(height: 10),

              // Details
              TextFormField(
                controller: _detailsController,
                decoration: const InputDecoration(labelText: "Additional Details"),
                maxLines: 3,
                validator: validateDetails,
              ),
              const SizedBox(height: 20),

              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save & Predict"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
