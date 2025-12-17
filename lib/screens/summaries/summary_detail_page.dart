import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SummaryDetailPage extends StatelessWidget {
  final String title;
  final String content;
  final String date;
  final String type;

  const SummaryDetailPage({
    super.key,
    required this.title,
    required this.content,
    required this.date,
    required this.type,
  });

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: content));
    Fluttertoast.showToast(
      msg: 'Copied to clipboard ✅',
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
    );
  }

  void _downloadSummary(BuildContext context) {
    Share.share(
      '$title\n\nDate: $date\nType: $type\n\n$content',
      subject: 'Summary: $title',
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    final gradient = const LinearGradient(
      colors: [
        Color(0xFF0F172A), // slate-900
        Color(0xFFF43F5E), // rose-500
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          title.length > 30 ? '${title.substring(0, 30)}...' : title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF5F7), // very light rose tint (mostly white)
              Color(0xFFFFE9EC), // slightly deeper at the bottom
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Spacer for appbar
              SizedBox(height: kToolbarHeight * 0.5),

              // Content Card
              Expanded(
                child:
                    Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header with metadata
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        date,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      const Icon(
                                        Icons.category,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          type,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Title
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                    height: 1.3,
                                  ),
                                  textAlign: TextAlign.left,
                                ),

                                const SizedBox(height: 20),

                                // Divider
                                Container(
                                  height: 1,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.grey.shade300,
                                        Colors.grey.shade100,
                                        Colors.grey.shade300,
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Content
                                Text(
                                  content,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.7,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),

                                // Bottom spacing for FABs
                                const SizedBox(height: 80),
                              ],
                            ),
                          ),
                        )
                        .animate()
                        .fade(duration: 600.ms)
                        .scale(
                          begin: const Offset(0.96, 0.96),
                          curve: Curves.easeOutCubic,
                        ),
              ),
            ],
          ),
        ),
      ),

      // Floating Action Buttons
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        width: screenWidth,
        child:
            Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Copy Button
                    Flexible(
                      child: FloatingActionButton.extended(
                        heroTag: 'copy',
                        backgroundColor: const Color(0xFF0F172A),
                        onPressed: () => _copyToClipboard(context),
                        label: const Text(
                          'Copy Text',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        icon: const Icon(
                          Icons.content_copy_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Download Button
                    Flexible(
                      child: FloatingActionButton.extended(
                        heroTag: 'download',
                        backgroundColor: const Color(0xFFF43F5E),
                        onPressed: () => _downloadSummary(context),
                        label: const Text(
                          'Share',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        icon: const Icon(
                          Icons.share_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                )
                .animate()
                .fade(duration: 500.ms)
                .slideY(begin: 0.8, curve: Curves.easeOutCubic),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
