import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class PreferencesScreen extends StatefulWidget {
  final String name;
  final String email;
  final String password;

  const PreferencesScreen({
    super.key,
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String _dietPreference = "Veg";
  bool _hasFamilyHistory = false;
  double _sleepingHours = 8.0;
  String _alcoholConsumption = "Never";
  String _smokingStatus = "Never";

  bool _isLoading = false;

  Future<void> _savePreferences() async {
    setState(() => _isLoading = true);
    try {
      // 1. Register user on backend
      await ApiService.register(widget.name, widget.email, widget.password);

      // 2. Create profile locally and update backend
      final profile = UserProfile(
        email: widget.email,
        name: widget.name,
        age: int.tryParse(_ageController.text) ?? 30,
        weight: double.tryParse(_weightController.text) ?? 70.0,
        height: double.tryParse(_heightController.text) ?? 170.0,
        dietPreference: _dietPreference,
        hasFamilyHistory: _hasFamilyHistory,
        sleepingHours: _sleepingHours,
        alcoholConsumption: _alcoholConsumption,
        smokingStatus: _smokingStatus,
      );

      await ApiService.updateProfile(profile);
      ProfileService().setProfile(profile);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Preferences', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.indigo.shade900,
              Colors.indigo.shade700,
              Colors.blue.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Personalize Your Experience',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'We use this data to tailor your diet and risk analysis',
                  style: TextStyle(
                      fontSize: 14, color: Colors.white.withOpacity(0.7)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                _buildCardSection([
                  _buildClassicField(_ageController, 'Age',
                      Icons.calendar_today, TextInputType.number),
                  const SizedBox(height: 16),
                  _buildClassicField(_weightController, 'Weight (kg)',
                      Icons.monitor_weight, TextInputType.number),
                  const SizedBox(height: 16),
                  _buildClassicField(_heightController, 'Height (cm)',
                      Icons.height, TextInputType.number),
                ]),
                const SizedBox(height: 24),
                _buildSectionTitle('Dietary & Lifestyle'),
                _buildCardSection([
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Veg',
                              style: TextStyle(color: Colors.white)),
                          value: 'Veg',
                          groupValue: _dietPreference,
                          activeColor: Colors.white,
                          onChanged: (value) =>
                              setState(() => _dietPreference = value!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Non-Veg',
                              style: TextStyle(color: Colors.white)),
                          value: 'Non-Veg',
                          groupValue: _dietPreference,
                          activeColor: Colors.white,
                          onChanged: (value) =>
                              setState(() => _dietPreference = value!),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24),
                  SwitchListTile(
                    title: const Text('Family History of Diabetes?',
                        style: TextStyle(color: Colors.white)),
                    value: _hasFamilyHistory,
                    activeColor: Colors.white,
                    onChanged: (val) => setState(() => _hasFamilyHistory = val),
                  ),
                  const Divider(color: Colors.white24),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Average Sleep: ${_sleepingHours.toInt()} hours',
                            style: const TextStyle(color: Colors.white)),
                        Slider(
                          value: _sleepingHours,
                          min: 4,
                          max: 12,
                          divisions: 8,
                          activeColor: Colors.white,
                          inactiveColor: Colors.white24,
                          onChanged: (val) =>
                              setState(() => _sleepingHours = val),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white24),
                  _buildClassicDropdown(
                      'Alcohol Consumption',
                      _alcoholConsumption,
                      ['Never', 'Occasionally', 'Regularly'], (val) {
                    setState(() => _alcoholConsumption = val!);
                  }),
                  const SizedBox(height: 16),
                  _buildClassicDropdown('Smoking Status', _smokingStatus,
                      ['Never', 'Former', 'Current'], (val) {
                    setState(() => _smokingStatus = val!);
                  }),
                ]),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _isLoading ? null : _savePreferences,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.indigo.shade900,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 10,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.indigo),
                        )
                      : const Text('Complete Onboarding',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardSection(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildClassicField(TextEditingController controller, String label,
      IconData icon, TextInputType type) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        prefixIcon: Icon(icon, color: Colors.white70),
        enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white.withOpacity(0.3))),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
      ),
    );
  }

  Widget _buildClassicDropdown(String label, String value, List<String> options,
      void Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: Colors.indigo.shade800,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white.withOpacity(0.3))),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
      ),
      items: options
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(title,
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> options,
      void Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration:
          InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: options
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }
}
