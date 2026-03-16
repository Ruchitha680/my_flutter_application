import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  final String url = "http://localhost:4003/users";

  Future<List<User>> getUsers() async {
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      return data.map((user) => User.fromJson(user)).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }

  Future<void> createUser(User user) async {
    await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(user.toJson()),
    );
  }

  Future<void> updateUser(int id, User user) async {
    await http.put(
      Uri.parse('$url/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(user.toJson()),
    );
  }

  Future<void> deleteUser(int id) async {
    await http.delete(Uri.parse('$url/$id'));
  }
}
