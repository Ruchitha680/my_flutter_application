import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  final String url = "http://localhost:4003/users";

  Future<List<User>> getUsers() async {
    final result = await http.get(Uri.parse(url));
    if (result.statusCode == 200) {
      List data = json.decode(result.body);
      return data.map((user) => User.fromJson(user)).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }

  Future<void> createUser(User user) async {
    if (user.name.trim().isEmpty) {
      throw Exception("Name should not be empty");
    }
    if (!user.email.contains('@')) {
      throw Exception("Email must contain @ symbol");
    }
    if (user.age <= 0) {
      throw Exception("Age must be greater than 0");
    }
    final result = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(user.toJson()),
    );
    if (result.statusCode != 201) {
      throw Exception("Server failed to create user");
    }
  }

  Future<void> updateUser(int id, User user) async {
    if (user.name.trim().isEmpty) {
      throw Exception("Name should not be empty");
    }
    if (!user.email.contains('@')) {
      throw Exception("Email must contain @ symbol");
    }
    if (user.age <= 0) {
      throw Exception("Age must be greater than 0");
    }
    final result = await http.put(
      Uri.parse('$url/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(user.toJson()),
    );
    if (result.statusCode != 200) {
      throw Exception("Failed to update user on server");
    }
  }
  Future<void> deleteUser(int id) async {
    final result = await http.delete(Uri.parse('$url/$id'));
    if (result.statusCode != 200) {
      throw Exception("Could not delete user from server");
    }
  }
}
