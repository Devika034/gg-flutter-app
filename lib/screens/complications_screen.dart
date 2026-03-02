import 'dart:io';
import '../services/profile_service.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/api_service.dart';
import '../models/risk_prediction.dart';

class ComplicationsScreen extends StatefulWidget {
  const ComplicationsScreen({super.key});

  @override
  State<ComplicationsScreen> createState() => _ComplicationsScreenState();
}

class _ComplicationsScreenState extends State<ComplicationsScreen> {
  RiskPredictionResult? _result;
  bool _isLoading = false;

  void _pickAndAnalyze() async {
    FilePickerResult? pickResult = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);

    if (pickResult != null) {
      setState(() => _isLoading = true);
      try {
        final file = File(pickResult.files.single.path!);
        final result = await ApiService.analyzeDiabeticRisk(
            file, ProfileService().profile?.email ?? "guest@example.com");
        setState(() => _result = result);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error analyzing report: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Complications Risk',
            style: TextStyle(color: Colors.white)),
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
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.biotech_rounded,
                      size: 64, color: Colors.white),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Diabetic Complications Assessment',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Upload your medical report (PDF) to assess long-term risks for Neuropathy, Retinopathy, and Nephropathy.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.7), fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                if (_result == null)
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _pickAndAnalyze,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Upload Medical Report',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 18),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.indigo.shade900,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 10),
                  )
                else
                  _buildRiskResults(),
                if (_isLoading) ...[
                  const SizedBox(height: 32),
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 16),
                  const Text('Analyzing report with AI...',
                      style: TextStyle(color: Colors.white70)),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRiskResults() {
    return Column(
      children: [
        _buildRiskCard(
            'Neuropathy',
            _result!.riskProbabilities['Neuropathy (5 years)'] ?? 0.0,
            _result!.riskProbabilities['Neuropathy (10 years)'] ?? 0.0),
        const SizedBox(height: 16),
        _buildRiskCard(
            'Retinopathy',
            _result!.riskProbabilities['Retinopathy (5 years)'] ?? 0.0,
            _result!.riskProbabilities['Retinopathy (10 years)'] ?? 0.0),
        const SizedBox(height: 16),
        _buildRiskCard(
            'Nephropathy',
            _result!.riskProbabilities['Nephropathy (5 years)'] ?? 0.0,
            _result!.riskProbabilities['Nephropathy (10 years)'] ?? 0.0),
        const SizedBox(height: 32),
        const SizedBox(height: 32),
        const Text('Extracted Report Text:',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _result!.extractedReportText,
            style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
          ),
        ),
      ],
    );
  }

  Widget _buildRiskCard(String title, double risk5, double risk10) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Icon(Icons.warning_amber_rounded,
                  color: risk10 > 0.5 ? Colors.redAccent : Colors.orangeAccent,
                  size: 24),
            ],
          ),
          const SizedBox(height: 16),
          _buildRiskBar('5 Year Likelihood', risk5),
          const SizedBox(height: 12),
          _buildRiskBar('10 Year Likelihood', risk10),
        ],
      ),
    );
  }

  Widget _buildRiskBar(String label, double value) {
    Color barColor = value < 0.3
        ? Colors.greenAccent
        : (value < 0.6 ? Colors.orangeAccent : Colors.redAccent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: Colors.white70)),
            Text('${(value * 100).toInt()}%',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: barColor)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
              value: value,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.05),
              color: barColor),
        ),
      ],
    );
  }
}
