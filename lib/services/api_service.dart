import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_analysis.dart';
import '../models/spike_prediction.dart';
import '../models/risk_prediction.dart';
import '../models/disease_tracker.dart';
import '../models/user_profile.dart';

class ApiService {
  // Unified Backend URL
  static const String baseUrl = "http://localhost:8005";

  static Future<String> testConnection() async {
    final response = await http.get(Uri.parse("$baseUrl/"));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception("Backend not reachable");
    }
  }

  // === Auth & Profile ===
  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module3/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final error =
          jsonDecode(response.body)['detail'] ?? "Registration failed";
      throw Exception(error);
    }
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module3/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body)['detail'] ?? "Login failed";
      throw Exception(error);
    }
  }

  static Future<void> updateProfile(UserProfile profile) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module3/update-profile"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(profile.toJson()..addAll({'email': profile.email})),
    );
    if (response.statusCode != 200) {
      throw Exception("Failed to update profile");
    }
  }

  // === Module 1: Food Analysis & Recommendation ===
  static Future<Map<String, dynamic>> analyzeMeal(MealInput input) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module1/analyze-consumed-meal/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(input.toJson()),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to analyze meal");
    }
  }

  static Future<Map<String, dynamic>> generateMealPlan(
      PatientProfile profile) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module1/generate-meal-plan/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(profile.toJson()),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to generate meal plan");
    }
  }

  // === Module 2: Spike Prediction ===
  static Future<SpikePredictionResult> predictSpike(SpikeInput input) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module2/predict-spike/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(input.toJson()),
    );
    if (response.statusCode == 200) {
      return SpikePredictionResult.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to predict spike");
    }
  }

  // === Module 3: Diabetic Risk Prediction & OCR ===
  static Future<Map<String, dynamic>> extractMedicalData(File file) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/module3/extract-medical-data"),
    );
    request.files.add(await http.MultipartFile.fromPath('report', file.path));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to extract medical data");
    }
  }

  static Future<RiskPredictionResult> analyzeDiabeticRisk(
      File reportFile, String email) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/module3/analyze-diabetic-risk/"),
    );
    request.fields['email'] = email;
    request.files
        .add(await http.MultipartFile.fromPath('report', reportFile.path));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return RiskPredictionResult.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to analyze diabetic risk");
    }
  }

  // === Module 4: Disease Progress Tracker ===
  static Future<Map<String, dynamic>> getQuestions(String disease) async {
    final response =
        await http.get(Uri.parse("$baseUrl/module4/questions/$disease"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to fetch questions");
    }
  }

  static Future<DiseaseResult> analyzeTracker(
      String patientId, String disease, AnswerSet answers) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module4/analyze/$patientId/$disease"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(answers.toJson()),
    );
    if (response.statusCode == 200) {
      return DiseaseResult.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to analyze tracker data");
    }
  }

  // === AI Adaptive Diet ===
  static Future<void> logMealToDB(String email, String mealType,
      String foodName, bool asPrescribed, double glValue) async {
    final response = await http.post(
      Uri.parse("$baseUrl/module3/log-meal"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "meal_type": mealType,
        "food_name": foodName,
        "is_as_prescribed": asPrescribed,
        "gl_value": glValue,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception("Failed to log meal to DB");
    }
  }

  static Future<Map<String, dynamic>> getAdaptivePlan(String email) async {
    final response = await http.get(Uri.parse("$baseUrl/adaptive-plan/$email"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to fetch adaptive plan");
    }
  }
}
