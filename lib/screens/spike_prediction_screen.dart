import 'package:flutter/material.dart';
import '../services/diet_service.dart';
import '../models/spike_prediction.dart';

class SpikePredictionScreen extends StatefulWidget {
  const SpikePredictionScreen({super.key});

  @override
  State<SpikePredictionScreen> createState() => _SpikePredictionScreenState();
}

class _SpikePredictionScreenState extends State<SpikePredictionScreen> {
  SpikePredictionResult? _result;
  bool _isLoading = false;
  final TextEditingController _giController =
      TextEditingController(text: "55.0");

  @override
  void dispose() {
    _giController.dispose();
    super.dispose();
  }

  void _getPrediction() async {
    final double userGi = double.tryParse(_giController.text) ?? 55.0;
    setState(() => _isLoading = true);
    // Simulation logic for prediction based on current logged GL
    final result =
        await DietService().predictSpike(userGi, DietService().consumedGL);
    if (!mounted) return;
    setState(() {
      _result = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spike Prediction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.show_chart, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'How will your glucose respond?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Predict potential glucose spikes based on your current glycemic load.',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: TextField(
                controller: _giController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Daily GI Level',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (_result == null)
              ElevatedButton(
                onPressed: _isLoading ? null : _getPrediction,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Predict Now'),
              )
            else
              _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _result!.spikeRisk == "High"
            ? Colors.red.shade50
            : Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: _result!.spikeRisk == "High"
                ? Colors.red.shade200
                : Colors.green.shade200),
      ),
      child: Column(
        children: [
          Text(
            'Risk Level: ${_result!.spikeRisk}',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color:
                    _result!.spikeRisk == "High" ? Colors.red : Colors.green),
          ),
          const SizedBox(height: 24),
          _buildTrendChart(),
          const SizedBox(height: 24),
          _buildPredictionRow(
              '30 min', '${_result!.predictions['30 min'] ?? 0} mg/dL'),
          _buildPredictionRow(
              '60 min', '${_result!.predictions['60 min'] ?? 0} mg/dL'),
          _buildPredictionRow(
              '90 min', '${_result!.predictions['90 min'] ?? 0} mg/dL'),
          _buildPredictionRow(
              '120 min', '${_result!.predictions['120 min'] ?? 0} mg/dL'),
          const Divider(height: 32),
          Text(
            'Advice: ${_result!.advice}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart() {
    final values = [
      (_result!.predictions['30 min'] ?? 0).toDouble(),
      (_result!.predictions['60 min'] ?? 0).toDouble(),
      (_result!.predictions['90 min'] ?? 0).toDouble(),
      (_result!.predictions['120 min'] ?? 0).toDouble(),
    ];
    final maxVal = values.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: values.map((v) {
          final height = (v / maxVal) * 80 + 20;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 30,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Text(v.toInt().toString(), style: const TextStyle(fontSize: 10)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPredictionRow(String period, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(period, style: const TextStyle(fontSize: 16)),
          Text(value,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
