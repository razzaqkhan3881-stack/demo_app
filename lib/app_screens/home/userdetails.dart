import 'package:flutter/material.dart';

class UserDetails extends StatelessWidget {
  final int id;
  final String address;
  final String city;
  final String name;
  const UserDetails({
    required this.id,
    required this.address,
    required this.city,
    required this.name,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("User Details"),centerTitle: true,),
      body: Column(
        children: [
          Row(children: [Text('UserId: $id')],),
          Row(children: [Text('Address: $address')],),
          Row(children: [Text('City: $city')],),
          Row(children: [Text('Name: $name')],),
        ],
      ),
    );
  }
}