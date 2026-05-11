import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lesson_model.dart';
import '../models/lesson_content_model.dart';

class LessonService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Lesson>> getLessons() {
    return _firestore
        .collection('tbl_lessons')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Lesson.fromFirestore(doc)).toList());
  }

  Stream<List<LessonContent>> getLessonContents(String lessonId) {
    return _firestore
        .collection('tbl_lessons')
        .doc(lessonId)
        .collection('tbl_lesson_contents')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => LessonContent.fromFirestore(doc)).toList());
  }
}
