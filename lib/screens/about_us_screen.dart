import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About Us'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          _buildTeamMember(
            name: 'Adeel Imran (Group Leader)',
            registrationNumber: 'Bsf2004868',
            email: 'bsf2004868@email.com',
            context: context,
          ),
          _buildTeamMember(
            name: 'M Asaad muneer',
            registrationNumber: 'Bsf2206487',
            email: 'bsf2206487@email.com',
            context: context,
          ),
          _buildTeamMember(
            name: 'Muhammad Mudasir Rehman',
            registrationNumber: 'Bsf2206460',
            email: 'bsf2206460@email.com',
            context: context,
          ),
          SizedBox(height: 20),
          Text(
            'University of Education Lahore, Multan Campus',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMember({
    required String name,
    required String registrationNumber,
    required String email,
    required BuildContext context,
  }) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8.0),
            Text('Registration Number: $registrationNumber'),
            SizedBox(height: 8.0),
            Row(
              children: [
                Icon(Icons.email),
                SizedBox(width: 8.0),
                Text(email),
              ],
            ),
             SizedBox(height: 8.0),
            Text(
              'A dedicated student from the University of Education, Multan Campus, contributing to the development of this application.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
