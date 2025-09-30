import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final List<Map<String, String>> items = [
    {
      'title': 'Golden Retriever',
      'imageUrl': 'https://via.placeholder.com/300x200/E53935/FFFFFF?text=Golden+Retriever',
      'description': 'Friendly and intelligent large breed dog, perfect for families.',
    },
    {
      'title': 'German Shepherd',
      'imageUrl': 'https://via.placeholder.com/300x200/E53935/FFFFFF?text=German+Shepherd',
      'description': 'Loyal and courageous working dog breed with high intelligence.',
    },
    {
      'title': 'Labrador',
      'imageUrl': 'https://via.placeholder.com/300x200/E53935/FFFFFF?text=Labrador',
      'description': 'Active and outgoing breed that gets along well with children.',
    },
    {
      'title': 'Bulldog',
      'imageUrl': 'https://via.placeholder.com/300x200/E53935/FFFFFF?text=Bulldog',
      'description': 'Calm and friendly breed, great for apartment living.',
    },
    {
      'title': 'Poodle',
      'imageUrl': 'https://via.placeholder.com/300x200/E53935/FFFFFF?text=Poodle',
      'description': 'Highly intelligent and trainable with hypoallergenic coat.',
    },
    {
      'title': 'Beagle',
      'imageUrl': 'https://via.placeholder.com/300x200/E53935/FFFFFF?text=Beagle',
      'description': 'Curious and merry breed with excellent hunting instincts.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dog Breeds'),
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
            childAspectRatio: 0.8,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/detail',
                  arguments: items[index],
                );
              },
              child: Card(
                elevation: 4,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: Color(0xFFE53935),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                          color: Colors.grey[300],
                        ),
                        child: Icon(
                          Icons.pets,
                          size: 60,
                          color: Color(0xFFE53935),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          items[index]['title']!,
                          style: TextStyle(
                            color: Color(0xFFFFEB3B),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
