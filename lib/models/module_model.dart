import 'package:cloud_firestore/cloud_firestore.dart';

class ModuleModel {
  final String lessonId;
  final String title;
  final String description;
  final String category;
  final String contentType;
  final String mediaUrl;
  final String difficultyLevel;
  final int estimatedDuration;

  ModuleModel({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.category,
    required this.contentType,
    required this.mediaUrl,
    required this.difficultyLevel,
    required this.estimatedDuration,
  });

  factory ModuleModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ModuleModel(
      lessonId: data['lessonId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      contentType: data['contentType'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      difficultyLevel: data['difficultyLevel'] ?? '',
      estimatedDuration: data['estimatedDuration'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lessonId': lessonId,
      'title': title,
      'description': description,
      'category': category,
      'contentType': contentType,
      'mediaUrl': mediaUrl,
      'difficultyLevel': difficultyLevel,
      'estimatedDuration': estimatedDuration,
    };
  }
}

