import 'dart:convert';

import 'package:demo_app/app_screens/home/userdetails.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OnlineAPIScreen extends StatefulWidget {
  const OnlineAPIScreen({super.key});

  @override
  State<OnlineAPIScreen> createState() => _OnlineAPIScreenState();
}

class _OnlineAPIScreenState extends State<OnlineAPIScreen> {
  List<Map<String, dynamic>> userslist = [];
  List<Map<String, dynamic>> postslist = [];
  bool isUsers = false;
  bool isPosts = false;

  Future<List<Map<String, dynamic>>> fetchUsers() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load users (${response.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(response.body) as List);
  }

  Future<List<Map<String, dynamic>>> fetchPosts() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/posts'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load posts (${response.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(response.body) as List);
  }

  Future<void> showUsers() async {
    try {
      final users = await fetchUsers();
      if (!mounted) return;
      setState(() {
        userslist = users;
        isUsers = true;
        isPosts = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to load users: $error')));
    }
  }

  Future<void> showPosts() async {
    try {
      final posts = await fetchPosts();
      if (!mounted) return;
      setState(() {
        postslist = posts;
        isPosts = true;
        isUsers = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to load posts: $error')));
    }
  }

  Widget buildUserCard(Map<String, dynamic> user) {
    final address = user['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;
    final company = user['company'] as Map<String, dynamic>;

    return GestureDetector(
      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserDetails(
              id: user['id'] as int,
              address: address['street'] as String,
              city: address['city'] as String,
              name: user['name'] as String,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user['name'] as String,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('@${user['username']}'),
              const Divider(height: 24),
              Text('Email: ${user['email']}'),
              Text('Phone: ${user['phone']}'),
              Text('Website: ${user['website']}'),
              const SizedBox(height: 12),
              Text(
                'Address: ${address['street']}, ${address['suite']}, '
                '${address['city']}, ${address['zipcode']}',
              ),
              Text('Coordinates: ${geo['lat']}, ${geo['lng']}'),
              const SizedBox(height: 12),
              Text('Company: ${company['name']}'),
              Text('Catchphrase: ${company['catchPhrase']}'),
              Text('Business: ${company['bs']}'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Consumption')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ElevatedButton(
              onPressed: showUsers,
              child: const Text('All Users'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: showPosts, child: const Text('All Post')),
            if (isUsers)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: userslist.length,
                itemBuilder: (context, index) =>
                    buildUserCard(userslist[index]),
                  
              )
            else if (isPosts)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: postslist.length,
                itemBuilder: (context, index) => ListTile(
                  title: Text(postslist[index]['title'] as String),
                  subtitle: Text(postslist[index]['body'] as String),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
