import 'package:flutter/material.dart';
import '../services/diet_service.dart';

class LogMealScreen extends StatefulWidget {
  const LogMealScreen({super.key});

  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  final _foodController = TextEditingController();
  double _quantity = 1.0;
  bool _isLoading = false;

  void _logMeal() async {
    if (_foodController.text.isEmpty) return;

    setState(() => _isLoading = true);
    await DietService().logMeal(_foodController.text, _quantity);
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meal logged successfully!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log a Meal')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'What did you eat?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
                'Enter the food item and quantity to calculate its impact.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            TextField(
              controller: _foodController,
              decoration: const InputDecoration(
                labelText: 'Food Item (e.g., Puttu, Appam)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.fastfood),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Quantity: ', style: TextStyle(fontSize: 16)),
                Expanded(
                  child: Slider(
                    value: _quantity,
                    min: 0.5,
                    max: 5.0,
                    divisions: 9,
                    label: _quantity.toString(),
                    onChanged: (value) => setState(() => _quantity = value),
                  ),
                ),
                Text(_quantity.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _isLoading ? null : _logMeal,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Log and Analyze',
                      style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
