import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/data_model.dart';

class DataRepository {
  Future<ApiResponse> loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/data.json');
      final data = await json.decode(response);
      return ApiResponse.fromJson(data);
    } catch (e) {
      print('Error loading data: $e');
      rethrow;
    }
  }
}
