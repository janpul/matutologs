import 'package:cloud_firestore/cloud_firestore.dart';

class LessonContent {
  final String id;
  final String contentType;
  final String mediaUrl;
  final int order;
  final String title;

  LessonContent({
    required this.id,
    required this.contentType,
    required this.mediaUrl,
    required this.order,
    required this.title,
  });

  factory LessonContent.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return LessonContent(
      id: doc.id,
      contentType: data['content_type']?.toString() ?? '',
      mediaUrl: data['media_url']?.toString() ?? '',
      order: data['order'] is num
          ? (data['order'] as num).toInt()
          : int.tryParse(data['order']?.toString() ?? '0') ?? 0,
      title: data['title']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'content_type': contentType,
      'media_url': mediaUrl,
      'order': order,
      'title': title,
    };
  }
}
