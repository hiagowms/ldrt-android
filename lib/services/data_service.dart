// lib/services/data_service.dart
import 'package:flutter/services.dart';
import 'package:ldrt/models/disease.dart';
import 'dart:convert';

class DataService {
  static Future<List<Disease>> loadDiseases() async {
    final String response = await rootBundle.loadString('assets/LDRT.json');
    return diseaseFromJson(response);
  }

  static List<Disease> diseaseFromJson(String str) {
    final jsonData = json.decode(str) as List;
    return jsonData.map((item) => Disease.fromJson(item)).toList();
  }
}