import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_colors.dart';
import 'module_details_screen.dart';
import 'profile_screen.dart';
import '../models/lesson_model.dart';
import '../services/lesson_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _studentName = "Loading...";
  String? _profilePictureUrl;
  StreamSubscription<DocumentSnapshot>? _userSubscription;

  final LessonService _lessonService = LessonService();

  @override
  void initState() {
    super.initState();
    _listenToUserData();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }

  void _listenToUserData() {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _userSubscription = FirebaseFirestore.instance
          .collection('tbl_users')
          .doc(currentUser.uid)
          .snapshots()
          .listen((userDoc) {
        if (userDoc.exists) {
          final data = userDoc.data();
          if (mounted) {
            setState(() {
              _studentName = data?['name'] ?? 'Student';
              _profilePictureUrl = data != null && data.containsKey('profile_picture') ? data['profile_picture'] : null;
            });
          }
        }
      }, onError: (e) {
        if (mounted) setState(() => _studentName = "Student");
      });
    } else {
      if (mounted) setState(() => _studentName = "Student");
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutQuad,
          switchOutCurve: Curves.easeInQuad,
          transitionBuilder: (Widget child, Animation<double> animation) {
                final isProfile = child.key == const ValueKey('profile_screen');
            return SlideTransition(
              position: Tween<Offset>(
                begin: isProfile ? const Offset(1.0, 0.0) : const Offset(-1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: _selectedIndex == 0 
              ? _buildModulesView() 
              : const ProfileScreen(key: ValueKey('profile_screen')),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildModulesView() {
    int crossAxisCount = MediaQuery.of(context).size.width > 600 ? 3 : 2;
    return Column(
      key: const ValueKey('modules_view'),
      children: [
        _buildCustomHeader(),
        _buildBreadcrumbs(),
          Expanded(
          child: StreamBuilder<List<Lesson>>(
            stream: _lessonService.getLessons(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("No modules found."));
              }
              final lessons = snapshot.data!;
              return GridView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 10.0),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.65,
                ),
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  return ModuleCard(
                    lesson: lesson,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBreadcrumbs() {
    return Padding(
      padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 16.0, bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.home_rounded, size: 18, color: AppColors.hintGray),
          const SizedBox(width: 8),
          const Text('Home', style: TextStyle(color: AppColors.hintGray, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.hintGray),
          const SizedBox(width: 8),
          Text('Modules', style: TextStyle(color: AppColors.primaryBlue.withValues(alpha: 0.8), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildCustomHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 32.0, right: 24.0, top: 16.0, bottom: 24.0),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome back,', style: TextStyle(color: Colors.white70, fontSize: 14)),
                Text(
                  _studentName,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white24,
            backgroundImage: _profilePictureUrl != null && _profilePictureUrl!.isNotEmpty
                ? CachedNetworkImageProvider(_profilePictureUrl!)
                : null,
            child: _profilePictureUrl == null || _profilePictureUrl!.isEmpty
                ? const Icon(Icons.person, color: Colors.white, size: 28)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5))]),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: AppColors.hintGray,
          backgroundColor: Colors.white,
          elevation: 0,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded), label: 'Modules'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

// --- INTERACTIVE MODULE CARD WIDGET ---
class ModuleCard extends StatefulWidget {
  final Lesson lesson;

  const ModuleCard({
    super.key,
    required this.lesson,
  });

  @override
  State<ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<ModuleCard> {
  bool _isHovered = false;

  void _openDetails(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => ModuleDetailsScreen(lesson: widget.lesson),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutQuart)),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isHovered = true),
      onTapUp: (_) {
        setState(() => _isHovered = false);
        _openDetails(context);
      },
      onTapCancel: () => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: _isHovered
                ? [BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.15), blurRadius: 20, spreadRadius: 2, offset: const Offset(0, 10))]
                : AppColors.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: widget.lesson.thumbnailUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: widget.lesson.thumbnailUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey[200]),
                          errorWidget: (context, url, error) => const Icon(Icons.error),
                        )
                      : Container(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          child: const Center(
                            child: Icon(Icons.menu_book_rounded, size: 40, color: AppColors.hintGray),
                          ),
                        ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.lesson.category.toUpperCase(),
                              style: const TextStyle(color: AppColors.hintGray, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.lesson.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark, height: 1.2),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.lesson.description,
                        style: TextStyle(fontSize: 11, color: AppColors.textDark.withValues(alpha: 0.6), height: 1.3),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          _buildMiniTag(Icons.timer_rounded, widget.lesson.estimatedDuration),
                          const SizedBox(width: 8),
                          _buildMiniTag(Icons.bar_chart_rounded, widget.lesson.difficultyLevel),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniTag(IconData icon, String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primaryBlue),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textDark)),
        ],
      ),
    );
  }
}