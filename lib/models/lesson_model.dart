import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  final String id;
  final String title;
  final String description;
  final String difficultyLevel;
  final String estimatedDuration;
  final String category;
  final Timestamp createdAt;
  final String thumbnailUrl;
  final String longDescription;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.difficultyLevel,
    required this.estimatedDuration,
    required this.category,
    required this.createdAt,
    this.thumbnailUrl = '',
    this.longDescription = '',
  });

  factory Lesson.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Lesson(
      id: doc.id,
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      difficultyLevel: data['difficulty_level']?.toString() ?? '',
      estimatedDuration: data['estimated_duration']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      createdAt: data['created_at'] ?? Timestamp.now(),
      thumbnailUrl: data['thumbnail_url']?.toString() ?? '',
      longDescription: data['long_description']?.toString() ?? data['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'difficulty_level': difficultyLevel,
      'estimated_duration': estimatedDuration,
      'category': category,
      'created_at': createdAt,
      'thumbnail_url': thumbnailUrl,
      'long_description': longDescription,
    };
  }
}
