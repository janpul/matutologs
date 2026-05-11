import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/module_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get usersCollection => _firestore.collection('tbl_users');
  CollectionReference get modulesCollection => _firestore.collection('tbl_lessons');

  // ==================== USER OPERATIONS ====================

  /// Create a new user
  Future<void> createUser(UserModel user) async {
    try {
      await usersCollection.doc(user.userId).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc = await usersCollection.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Update user
  Future<void> updateUser(UserModel user) async {
    try {
      await usersCollection.doc(user.userId).update(user.toMap());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // ==================== MODULE OPERATIONS ====================

  /// Get all modules
  Stream<List<ModuleModel>> getAllModules() {
    return modulesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ModuleModel.fromFirestore(doc)).toList();
    });
  }

  /// Get modules by category
  Stream<List<ModuleModel>> getModulesByCategory(String category) {
    return modulesCollection
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ModuleModel.fromFirestore(doc)).toList();
    });
  }

  /// Get module by ID (using document ID)
  Future<ModuleModel?> getModuleById(String documentId) async {
    try {
      DocumentSnapshot doc = await modulesCollection.doc(documentId).get();
      
      if (doc.exists) {
        return ModuleModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get module: $e');
    }
  }

  /// Create a new module
  Future<void> createModule(ModuleModel module) async {
    try {
      await modulesCollection.add(module.toMap());
    } catch (e) {
      throw Exception('Failed to create module: $e');
    }
  }

  /// Seed default data (12 modules)
  Future<void> seedDefaultModules() async {
    try {
      QuerySnapshot existingModules = await modulesCollection.limit(1).get();
      if (existingModules.docs.isNotEmpty) {
        debugPrint('Modules already exist. Skipping seed.');
        return;
      }

      final List<ModuleModel> seedModules = [
        ModuleModel(
          lessonId: 'ss1_pdf_001',
          title: 'Short Stories 1 - PDF',
          description: 'Engaging short stories to develop reading comprehension and vocabulary skills.',
          category: 'Short Stories 1',
          contentType: 'pdf',
          mediaUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
          difficultyLevel: 'beginner',
          estimatedDuration: 15,
        ),
        ModuleModel(
          lessonId: 'ss1_video_001',
          title: 'Short Stories 1 - Video',
          description: 'Animated storytelling to bring classic tales to life.',
          category: 'Short Stories 1',
          contentType: 'video',
          mediaUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          difficultyLevel: 'beginner',
          estimatedDuration: 10,
        ),

        ModuleModel(
          lessonId: 'ss2_pdf_001',
          title: 'Short Stories 2 - PDF',
          description: 'Advanced short stories with complex narratives and themes.',
          category: 'Short Stories 2',
          contentType: 'pdf',
          mediaUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
          difficultyLevel: 'intermediate',
          estimatedDuration: 20,
        ),
        ModuleModel(
          lessonId: 'ss2_video_001',
          title: 'Short Stories 2 - Video',
          description: 'Video adaptations of beloved short stories.',
          category: 'Short Stories 2',
          contentType: 'video',
          mediaUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          difficultyLevel: 'intermediate',
          estimatedDuration: 12,
        ),

        ModuleModel(
          lessonId: 'poem_pdf_001',
          title: 'Short Poem - PDF',
          description: 'Beautiful poems to inspire creativity and emotional expression.',
          category: 'Short Poem',
          contentType: 'pdf',
          mediaUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
          difficultyLevel: 'beginner',
          estimatedDuration: 8,
        ),
        ModuleModel(
          lessonId: 'poem_video_001',
          title: 'Short Poem - Video',
          description: 'Recitations and visual interpretations of classic poems.',
          category: 'Short Poem',
          contentType: 'video',
          mediaUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          difficultyLevel: 'beginner',
          estimatedDuration: 6,
        ),

        ModuleModel(
          lessonId: 'polite_pdf_001',
          title: 'Polite Expressions - PDF',
          description: 'Learn essential polite phrases for everyday communication.',
          category: 'Polite Expressions',
          contentType: 'pdf',
          mediaUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
          difficultyLevel: 'beginner',
          estimatedDuration: 10,
        ),
        ModuleModel(
          lessonId: 'polite_video_001',
          title: 'Polite Expressions - Video',
          description: 'Video demonstrations of polite expressions in real-life scenarios.',
          category: 'Polite Expressions',
          contentType: 'video',
          mediaUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          difficultyLevel: 'beginner',
          estimatedDuration: 8,
        ),

        ModuleModel(
          lessonId: 'greet_pdf_001',
          title: 'Greetings - PDF',
          description: 'Master various greeting styles for different contexts.',
          category: 'Greetings',
          contentType: 'pdf',
          mediaUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
          difficultyLevel: 'beginner',
          estimatedDuration: 10,
        ),
        ModuleModel(
          lessonId: 'greet_video_001',
          title: 'Greetings - Video',
          description: 'Interactive video lessons on greeting etiquette.',
          category: 'Greetings',
          contentType: 'video',
          mediaUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          difficultyLevel: 'beginner',
          estimatedDuration: 7,
        ),

        ModuleModel(
          lessonId: 'leave_pdf_001',
          title: 'Leave Takings - PDF',
          description: 'Learn appropriate ways to say goodbye in various situations.',
          category: 'Leave Takings',
          contentType: 'pdf',
          mediaUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
          difficultyLevel: 'beginner',
          estimatedDuration: 10,
        ),
        ModuleModel(
          lessonId: 'leave_video_001',
          title: 'Leave Takings - Video',
          description: 'Video examples of polite farewells and leave-taking phrases.',
          category: 'Leave Takings',
          contentType: 'video',
          mediaUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
          difficultyLevel: 'beginner',
          estimatedDuration: 7,
        ),
      ];

      WriteBatch batch = _firestore.batch();
      for (var module in seedModules) {
        DocumentReference docRef = modulesCollection.doc();
        batch.set(docRef, module.toMap());
      }
      await batch.commit();

      debugPrint('Successfully seeded ${seedModules.length} modules!');
    } catch (e) {
      throw Exception('Failed to seed modules: $e');
    }
  }

  /// Get unique categories
  Future<List<String>> getCategories() async {
    try {
      QuerySnapshot snapshot = await modulesCollection.get();
      Set<String> categories = {};
      for (var doc in snapshot.docs) {
        ModuleModel module = ModuleModel.fromFirestore(doc);
        categories.add(module.category);
      }
      return categories.toList()..sort();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }
}

