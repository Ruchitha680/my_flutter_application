import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../models/user.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  final String email;

  const HomeScreen({super.key, required this.username, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final ApiService api = ApiService();
  void refresh() => setState(() {});

  void _showUserForm({User? user}) {
    String name = user?.name ?? "";
    String email = user?.email ?? "";
    String ageStr = user?.age.toString() ?? "";
    String gender = user?.gender ?? "MALE";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(user == null ? "Add User" : "Update User"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: "Name"),
                  onChanged: (value) => name = value,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: "Email"),
                  onChanged: (value) => email = value,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: "Age"),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => ageStr = value,
                ),
                const SizedBox(height: 10),
                DropdownButton<String>(
                  value: gender,
                  isExpanded: true,
                  onChanged: (value) => setDialogState(() => gender = value!),
                  items: const [
                    DropdownMenuItem(value: "MALE", child: Text("MALE")),
                    DropdownMenuItem(value: "FEMALE", child: Text("FEMALE")),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final data = User(
                  name: name,
                  email: email,
                  age: int.tryParse(ageStr) ?? 0,
                  gender: gender,
                );
                if (user == null) {
                  await api.createUser(data);
                } else {
                  await api.updateUser(user.id!, data);
                }
                if (!context.mounted) return;
                Navigator.pop(context);
                refresh();
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget userList = FutureBuilder<List<User>>(
      future: api.getUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final user = snapshot.data![index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                title: Text(
                  user.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "${user.email}\nAge: ${user.age} \nGender: ${user.gender}",
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () => _showUserForm(user: user),
                      child: const Text(
                        "Edit",
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await api.deleteUser(user.id!);
                        if (!context.mounted) return;
                        refresh();
                      },
                      child: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    final List<Widget> tabs = [
      userList,
      ProfileScreen(username: widget.username, email: widget.email),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? "HomeScreen" : "ProfileScreen"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => LoginScreen()),
            );
          },
        ),
      ),
      body: tabs[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showUserForm(),
              label: const Text("Add User"),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
