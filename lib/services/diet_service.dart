import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/food_model.dart';
import '../models/food_analysis.dart';
import '../models/spike_prediction.dart';
import 'api_service.dart';
import 'profile_service.dart';
import 'health_service.dart';

class DietService extends ChangeNotifier {
  static final DietService _instance = DietService._internal();
  factory DietService() => _instance;
  DietService._internal();

  bool _isLoading = false;
  DietPlan? _todaysPlan;
  String? _aiAdvice;
  final List<MealLog> _logs = [];
  double _consumedGL = 0.0;

  bool get isLoading => _isLoading;
  DietPlan? get todaysPlan => _todaysPlan;
  String? get aiAdvice => _aiAdvice;
  List<MealLog> get logs => _logs;
  double get consumedGL => _consumedGL;

  Future<void> fetchTodaysPlan() async {
    final profile = ProfileService().profile;
    final health = HealthService();

    if (profile == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final apiProfile = PatientProfile(
        patientName: profile.name,
        fastingGlucose: profile.lastFastingGlucose ?? 100.0,
        hba1c: profile.lastHbA1c ?? health.hbA1c,
        currentGlucose: health.currentGlucose,
        preference: profile.dietPreference,
      );

      final planData = await ApiService.generateMealPlan(apiProfile);
      _todaysPlan = DietPlan.fromJson(planData);
    } catch (e) {
      debugPrint("Error fetching plan: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logMeal(String foodName, double quantity) async {
    final profile = ProfileService().profile;
    if (profile == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final mealInput = MealInput(
        patientName: profile.name,
        preference: profile.dietPreference,
        meals: [FoodItem(food: foodName, quantity: quantity)],
      );

      final analysis = await ApiService.analyzeMeal(mealInput);

      final items = (analysis['foods_analyzed'] as List? ?? [])
          .map((e) => MealItem(
                food: e['matched_food'] ?? "",
                quantity: quantity.toString(),
                gi: (e['GI'] ?? 0).toDouble(),
                gl: (e['GL'] ?? 0).toDouble(),
                type: e['food_type'] ?? "Veg",
                explanation: "Logged via dashboard",
              ))
          .toList();

      final alternatives = (analysis['alternatives'] as List? ?? [])
          .map((e) => MealItem(
                food: e['food'] ?? "",
                quantity: "1 serving",
                gi: (e['GI'] ?? 0).toDouble(),
                gl: (e['GL_per_serving'] ?? 0).toDouble(),
                type: e['Veg/Non-veg'] ?? "Veg",
                explanation: "Suggested alternative",
              ))
          .toList();

      final newLog = MealLog(
        timestamp: DateTime.now(),
        items: items,
        totalGL: (analysis['total_glycemic_load'] ?? 0).toDouble(),
        riskLevel: analysis['risk_level'] ?? "Low",
        alternatives: alternatives,
      );

      _logs.add(newLog);
      _consumedGL += newLog.totalGL;

      // Sync with DailyMeal DB for AI adaptive logic
      for (var item in items) {
        await ApiService.logMealToDB(
            profile.email, "Manual", item.food, false, item.gl);
      }

      await fetchAdaptivePlan();
    } catch (e) {
      debugPrint("Error logging meal: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SpikePredictionResult?> predictSpike(
      double avgGI, double totalGL) async {
    final health = HealthService();
    final profile = ProfileService().profile;
    if (profile == null) return null;

    try {
      final spikeInput = SpikeInput(
        currentGlucose: health.currentGlucose,
        avgGI: avgGI,
        totalGL: totalGL,
        durationYears: health.yearsWithDiabetes,
        age: profile.age,
        bmi: profile.bmi,
        activityLevel: 1.2,
        medicationDose: 5.0,
        hba1c: health.hbA1c,
        bpSystolic: health.systolicBP,
        bpDiastolic: health.diastolicBP,
        cholesterol: 200.0,
        fastingGlucose: 100.0,
        timeOfDay: 1,
        familyHistory: profile.hasFamilyHistory ? 1 : 0,
        alcoholSmoking: 0,
      );

      return await ApiService.predictSpike(spikeInput);
    } catch (e) {
      debugPrint("Error predicting spike: $e");
      return null;
    }
  }

  Future<void> confirmMeal(String mealType, String food, double gl) async {
    final profile = ProfileService().profile;
    if (profile == null) return;

    try {
      await ApiService.logMealToDB(profile.email, mealType, food, true, gl);
      _consumedGL += gl;
      notifyListeners();

      // After confirming, get an updated plan/advice from AI
      await fetchAdaptivePlan();
    } catch (e) {
      debugPrint("Error confirming meal: $e");
    }
  }

  Future<void> fetchAdaptivePlan() async {
    final profile = ProfileService().profile;
    if (profile == null) return;

    try {
      final data = await ApiService.getAdaptivePlan(profile.email);
      final rawPlan = data['plan'];

      try {
        final decoded = jsonDecode(rawPlan);
        _aiAdvice = decoded['analysis'] ?? "No analysis available.";
      } catch (e) {
        // Fallback for plain text or malformed JSON
        _aiAdvice = rawPlan.toString();
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching adaptive plan: $e");
    }
  }
}
