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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void refresh() => setState(() {});

  void _showUserForm({User? user}) {
    String name = user?.name ?? "";
    String email = user?.email ?? "";
    String ageStr = user?.age.toString() ?? "";
    String gender = user?.gender ?? "MALE";
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(user == null ? "Add User" : "Update User"),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(labelText: "Name"),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? "Name is required"
                        : null,
                    onSaved: (value) => name = value?.trim() ?? "",
                  ),
                  TextFormField(
                    initialValue: email,
                    decoration: const InputDecoration(labelText: "Email"),
                    validator: (value) =>
                        (value == null || !value.contains('@'))
                        ? "Enter a valid email"
                        : null,
                    onSaved: (value) => email = value?.trim() ?? "",
                  ),
                  TextFormField(
                    initialValue: ageStr,
                    decoration: const InputDecoration(labelText: "Age"),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        (value == null || (int.tryParse(value) ?? 0) <= 0)
                        ? "Age must be positive"
                        : null,
                    onSaved: (value) => ageStr = value ?? "",
                  ),
                  const SizedBox(height: 10),
                  DropdownButton<String>(
                    value: gender,
                    isExpanded: true,
                    onChanged: isSaving
                        ? null
                        : (value) => setDialogState(() => gender = value!),
                    items: const [
                      DropdownMenuItem(value: "MALE", child: Text("MALE")),
                      DropdownMenuItem(value: "FEMALE", child: Text("FEMALE")),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        if (user != null) {
                          bool noUpdateChanges =
                              name == user.name &&
                              email == user.email &&
                              (int.tryParse(ageStr) ?? 0) == user.age &&
                              gender == user.gender;
                          if (noUpdateChanges) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "No changes done. Please update at least one field.",
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                        }
                        setDialogState(() => isSaving = true);
                        try {
                          final data = User(
                            name: name,
                            email: email,
                            age: int.tryParse(ageStr) ?? 0,
                            gender: gender,
                          );
                          if (user == null) {
                            await api.createUser(data);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("User added successfully"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            await api.updateUser(user.id!, data);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("User updated successfully"),
                                backgroundColor: Colors.blue,
                              ),
                            );
                          }
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          refresh();
                        } catch (error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(error.toString()),
                              backgroundColor: Colors.red,
                            ),
                          );
                        } finally {
                          if (context.mounted) {
                            setDialogState(() => isSaving = false);
                          }
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Save"),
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
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: "georgia",
                  ),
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
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (confirmContext) => AlertDialog(
                            title: const Text("Confirm Delete"),
                            content: Text(
                              "Are you sure you want to delete ${user.name}?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(confirmContext),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(confirmContext);
                                  try {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Deleting the user"),
                                        duration: Duration(milliseconds: 100),
                                      ),
                                    );
                                    await api.deleteUser(user.id!);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "User deleted successfully",
                                        ),
                                        backgroundColor: Colors.blue,
                                      ),
                                    );
                                    refresh();
                                  } catch (error) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(error.toString()),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? "HomeScreen" : "ProfileScreen"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          ),
        ),
      ),
      body: [
        userList,
        ProfileScreen(username: widget.username, email: widget.email),
      ][_selectedIndex],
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
