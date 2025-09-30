import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Information')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cattle Classifier App', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('This app helps identify and classify cattle and buffalo breeds using image recognition technology.'),
            SizedBox(height: 16),
            Text('Supported Features:'),
            Text('• Image Upload\n• Breed Classification\n• Confidence Scoring\n• Detailed Analysis'),
          ],
        ),
      ),
    );
  }
}
