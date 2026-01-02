// Author: Gamze Erkan
// API Service - Handles HTTP requests to the backend server
// CRUD operations for all database tables

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/models.dart';

class ApiService {
  // ==================== UNIVERSITIES ====================
  Future<List<University>> getUniversities() async {
    final response = await http.get(Uri.parse(ApiConfig.universities));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => University.fromJson(json)).toList();
    }
    throw Exception('Failed to load universities');
  }

  Future<University> createUniversity(String name) async {
    final response = await http.post(
      Uri.parse(ApiConfig.universities),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'university_name': name}),
    );
    if (response.statusCode == 200) {
      return University.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create university');
  }

  Future<void> updateUniversity(int id, String name) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.universities}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'university_name': name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update university');
    }
  }

  Future<void> deleteUniversity(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.universities}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete university');
    }
  }

  // ==================== INSTITUTES ====================
  Future<List<Institute>> getInstitutes() async {
    final response = await http.get(Uri.parse(ApiConfig.institutes));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Institute.fromJson(json)).toList();
    }
    throw Exception('Failed to load institutes');
  }

  Future<Institute> createInstitute(String name, int universityId) async {
    final response = await http.post(
      Uri.parse(ApiConfig.institutes),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'institute_name': name, 'university_id': universityId}),
    );
    if (response.statusCode == 200) {
      return Institute.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create institute');
  }

  Future<void> updateInstitute(int id, String name, int universityId) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.institutes}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'institute_name': name, 'university_id': universityId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update institute');
    }
  }

  Future<void> deleteInstitute(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.institutes}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete institute');
    }
  }

  // ==================== PERSONS ====================
  Future<List<Person>> getPersons() async {
    final response = await http.get(Uri.parse(ApiConfig.persons));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Person.fromJson(json)).toList();
    }
    throw Exception('Failed to load persons');
  }

  Future<Person> createPerson(String firstName, String lastName) async {
    final response = await http.post(
      Uri.parse(ApiConfig.persons),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'first_name': firstName, 'last_name': lastName}),
    );
    if (response.statusCode == 200) {
      return Person.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create person');
  }

  Future<void> updatePerson(int id, String firstName, String lastName) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.persons}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'first_name': firstName, 'last_name': lastName}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update person');
    }
  }

  Future<void> deletePerson(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.persons}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete person');
    }
  }

  // ==================== LANGUAGES ====================
  Future<List<Language>> getLanguages() async {
    final response = await http.get(Uri.parse(ApiConfig.languages));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Language.fromJson(json)).toList();
    }
    throw Exception('Failed to load languages');
  }

  Future<Language> createLanguage(String name) async {
    final response = await http.post(
      Uri.parse(ApiConfig.languages),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'language_name': name}),
    );
    if (response.statusCode == 200) {
      return Language.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create language');
  }

  Future<void> updateLanguage(int id, String name) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.languages}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'language_name': name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update language');
    }
  }

  Future<void> deleteLanguage(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.languages}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete language');
    }
  }

  // ==================== KEYWORDS ====================
  Future<List<Keyword>> getKeywords() async {
    final response = await http.get(Uri.parse(ApiConfig.keywords));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Keyword.fromJson(json)).toList();
    }
    throw Exception('Failed to load keywords');
  }

  Future<Keyword> createKeyword(String text) async {
    final response = await http.post(
      Uri.parse(ApiConfig.keywords),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'keyword_text': text}),
    );
    if (response.statusCode == 200) {
      return Keyword.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create keyword');
  }

  Future<void> updateKeyword(int id, String text) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.keywords}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'keyword_text': text}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update keyword');
    }
  }

  Future<void> deleteKeyword(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.keywords}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete keyword');
    }
  }

  // ==================== SUBJECTS ====================
  Future<List<SubjectTopic>> getSubjects() async {
    final response = await http.get(Uri.parse(ApiConfig.subjects));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => SubjectTopic.fromJson(json)).toList();
    }
    throw Exception('Failed to load subjects');
  }

  Future<SubjectTopic> createSubject(String name) async {
    final response = await http.post(
      Uri.parse(ApiConfig.subjects),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'topic_name': name}),
    );
    if (response.statusCode == 200) {
      return SubjectTopic.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create subject');
  }

  Future<void> updateSubject(int id, String name) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.subjects}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'topic_name': name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update subject');
    }
  }

  Future<void> deleteSubject(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.subjects}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete subject');
    }
  }

  // ==================== THESES ====================
  Future<List<Thesis>> getTheses() async {
    final response = await http.get(Uri.parse(ApiConfig.theses));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Thesis.fromJson(json)).toList();
    }
    throw Exception('Failed to load theses');
  }

  Future<Thesis> getThesis(int id) async {
    final response = await http.get(Uri.parse('${ApiConfig.theses}/$id'));
    if (response.statusCode == 200) {
      return Thesis.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load thesis');
  }

  Future<List<Thesis>> searchTheses(Map<String, dynamic> filters) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.theses}/search'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(filters),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Thesis.fromJson(json)).toList();
    }
    throw Exception('Failed to search theses');
  }

  Future<int> createThesis(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(ApiConfig.theses),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['thesis_no'] as int;
    }
    throw Exception('Failed to create thesis');
  }

  Future<void> updateThesis(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.theses}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update thesis');
    }
  }

  Future<void> deleteThesis(int id) async {
    final response = await http.delete(Uri.parse('${ApiConfig.theses}/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete thesis');
    }
  }
}
