import 'package:flutter/material.dart';

class ReviewsProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _myReviews = [
    {
      'id': 1,
      'productName': 'Premium Dashboard UI',
      'productImage': 'https://picsum.photos/100/100?random=1',
      'rating': 5,
      'comment':
          'Excellent UI kit! Very clean code and easy to customize. saved me a lot of time.',
      'date': '10 Dec 2024',
    },
    {
      'id': 2,
      'productName': 'Mobile App Icons Pack',
      'productImage': 'https://picsum.photos/100/100?random=3',
      'rating': 4,
      'comment':
          'Great icons, but I wish there were more file formats available.',
      'date': '05 Dec 2024',
    },
    {
      'id': 3,
      'productName': 'Illustration Bundle',
      'productImage': 'https://picsum.photos/100/100?random=5',
      'rating': 5,
      'comment':
          'These illustrations are beautiful! They fit perfectly with my project style.',
      'date': '01 Dec 2024',
    },
  ];

  List<Map<String, dynamic>> get reviews => _myReviews;
  int get reviewCount => _myReviews.length;
}




