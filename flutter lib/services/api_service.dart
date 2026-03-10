import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job_model.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/jobs/';
  
  // Saqlangan elonlar (local)
  static final List<Job> _savedJobs = [];

  // Barcha elonlarni olish
  static Future<List<dynamic>> getJobs() async {
    final response = await http.get(Uri.parse('$baseUrl/jobs'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) return data;
      if (data['data'] != null) return data['data'];
      return [];
    }
    throw Exception('Failed to load jobs');
  }

  // Mening elonlarim (user_id bo'yicha)
  static Future<List<dynamic>> getMyJobs() async {
    // Haqiqiy API da user_id bilan filter qilinadi
    final response = await http.get(Uri.parse('$baseUrl/jobs?user_id=1'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) return data;
      if (data['data'] != null) return data['data'];
      return [];
    }
    throw Exception('Failed to load my jobs');
  }

  // Yangi elon yaratish
  static Future<bool> createJob(Map<String, dynamic> jobData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/jobs'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(jobData),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  // Elonni yangilash
  static Future<bool> updateJob(int id, Map<String, dynamic> jobData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/jobs/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(jobData),
    );
    return response.statusCode == 200;
  }

  // Elonni o'chirish
  static Future<bool> deleteJob(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/jobs/$id'));
    return response.statusCode == 200 || response.statusCode == 204;
  }

  // Saqlash/olib tashlash (like/yurakcha)
  static Future<void> toggleSavedJob(Job job) async {
    final index = _savedJobs.indexWhere((j) => j.id == job.id);
    if (index >= 0) {
      _savedJobs.removeAt(index);
    } else {
      _savedJobs.add(job);
    }
  }

  // Saqlangan elonlarni olish
  static List<Job> getSavedJobs() {
    return _savedJobs;
  }

  // Saqlanganmi tekshirish
  static bool isJobSaved(int id) {
    return _savedJobs.any((j) => j.id == id);
  }
}