import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matutologs/core/app_colors.dart';
import 'package:matutologs/models/lesson_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/services.dart';
import '../models/lesson_content_model.dart';
import '../services/lesson_service.dart';

class ModuleDetailsScreen extends StatefulWidget {
  final Lesson lesson;

  const ModuleDetailsScreen({super.key, required this.lesson});

  @override
  State<ModuleDetailsScreen> createState() => _ModuleDetailsScreenState();
}

class _ModuleDetailsScreenState extends State<ModuleDetailsScreen> {
  final LessonService _lessonService = LessonService();

  void _openPDF(BuildContext context, String url, String title) {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF not available.')),
      );
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => Scaffold(
          appBar: AppBar(
            title: Text(title),
            backgroundColor: AppColors.backgroundLight,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.textDark),
            titleTextStyle: GoogleFonts.outfit(color: AppColors.textDark, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          body: SfPdfViewer.network(url),
        ),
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

  void _openVideo(BuildContext context, String url) {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video not available.')),
      );
      return;
    }

    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      barrierDismissible: true,
      barrierLabel: 'Video Modal',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: VideoPlayerModal(videoUrl: url),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: ScaleTransition(scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation), child: child));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280.0,
            pinned: true,
            backgroundColor: AppColors.primaryBlue,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.lesson.title,
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              centerTitle: true,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  widget.lesson.thumbnailUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: widget.lesson.thumbnailUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey[200]),
                          errorWidget: (context, url, error) => const Icon(Icons.error),
                        )
                      : Container(color: AppColors.primaryBlue, child: const Center(child: Icon(Icons.image, size: 80, color: Colors.white30))),
                    DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.lesson.category.toUpperCase(),
                          style: const TextStyle(color: AppColors.primaryBlue, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _buildMetaTag(Icons.bar_chart_rounded, widget.lesson.difficultyLevel),
                      const SizedBox(width: 12),
                      _buildMetaTag(Icons.timer_rounded, widget.lesson.estimatedDuration),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    widget.lesson.title,
                    style: GoogleFonts.outfit(color: AppColors.textDark, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1),
                  ),
                  const SizedBox(height: 16),

                  if (widget.lesson.longDescription.isNotEmpty)
                    Text(
                      widget.lesson.longDescription.replaceAll(r'\n', '\n'),
                      style: TextStyle(color: AppColors.textDark.withValues(alpha: 0.75), fontSize: 15, height: 1.6, fontWeight: FontWeight.w400),
                    )
                  else
                    Text(
                      widget.lesson.description.replaceAll(r'\n', '\n'),
                      style: TextStyle(color: AppColors.textDark.withValues(alpha: 0.75), fontSize: 15, height: 1.6, fontWeight: FontWeight.w400),
                    ),

                  const SizedBox(height: 24),
                  const Divider(color: AppColors.hintGray, thickness: 0.6),
                  const SizedBox(height: 16),

                  Text(
                    'Module Contents',
                    style: GoogleFonts.outfit(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // Subcollection List
          StreamBuilder<List<LessonContent>>(
            stream: _lessonService.getLessonContents(widget.lesson.id),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return SliverToBoxAdapter(
                  child: Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red))),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
                );
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                    child: Center(
                      child: Text(
                        "No content available for this module yet.",
                        style: TextStyle(color: AppColors.hintGray.withValues(alpha: 0.8), fontSize: 14),
                      ),
                    ),
                  ),
                );
              }

              final contents = snapshot.data!;
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final content = contents[index];
                      final isPdf = content.contentType.toLowerCase() == 'pdf';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: InkWell(
                          onTap: () {
                            if (isPdf) {
                              _openPDF(context, content.mediaUrl, content.title.isNotEmpty ? content.title : widget.lesson.title);
                            } else {
                              _openVideo(context, content.mediaUrl);
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.hintGray.withValues(alpha: 0.1), width: 1.0),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 15, offset: const Offset(0, 5))],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.1), width: 1.0),
                                  ),
                                  child: Icon(
                                    isPdf ? Icons.picture_as_pdf_rounded : Icons.play_circle_fill_rounded,
                                    color: AppColors.primaryBlue,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        content.title.isNotEmpty ? content.title : (isPdf ? 'Document' : 'Video Lesson'),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isPdf ? 'Read and Review' : 'Watch and Learn',
                                        style: const TextStyle(fontSize: 13, color: AppColors.hintGray, fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: AppColors.hintGray, size: 20),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: contents.length,
                  ),
                ),
              );
            },
          ),

          // Extra bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildMetaTag(IconData icon, String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryBlue),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: AppColors.primaryBlue, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class VideoPlayerModal extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerModal({super.key, required this.videoUrl});

  @override
  State<VideoPlayerModal> createState() => _VideoPlayerModalState();
}

class _VideoPlayerModalState extends State<VideoPlayerModal> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    await _videoPlayerController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      fullScreenByDefault: false,
      deviceOrientationsOnEnterFullScreen: [
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
      ],
      deviceOrientationsAfterFullScreen: [
        DeviceOrientation.portraitUp,
      ],
    );
    setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized = _chewieController != null && _chewieController!.videoPlayerController.value.isInitialized;

    return Container(
      width: MediaQuery.of(context).size.width * 0.95,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.hardEdge,
      child: isInitialized
          ? AspectRatio(
              aspectRatio: _videoPlayerController.value.aspectRatio,
              child: Chewie(controller: _chewieController!),
            )
          : const SizedBox(
              height: 250,
              child: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
