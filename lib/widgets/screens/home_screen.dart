import 'package:flutter/material.dart';
import 'profile_screen.dart'; 

class HomeScreen extends StatefulWidget {
  final String username;
  final String email;
  final int initialIndex; 

  const HomeScreen({
    super.key, 
    required this.username, 
    required this.email, 
    this.initialIndex = 0, 
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex; 

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex; 
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      Center(child: Text("Welcome, ${widget.username}!")), 
      ProfileScreen(username: widget.username, email: widget.email), 
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? "Home" : "Profile"),
        backgroundColor: Colors.orange,
      ),
      body: tabs[_selectedIndex],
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
