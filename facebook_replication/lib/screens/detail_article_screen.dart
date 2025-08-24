import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/article_model.dart';
import '../widgets/custom_text.dart';
import '../services/article_service.dart';
import '../utils/loading.dart';

class XPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[600]!
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Draw diagonal lines to form X
    canvas.drawLine(
      Offset(0, 0),
      Offset(size.width, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DetailArticleScreen extends StatefulWidget {
  final Article article;

  const DetailArticleScreen({super.key, required this.article});

  @override
  _DetailArticleScreenState createState() => _DetailArticleScreenState();
}

class _DetailArticleScreenState extends State<DetailArticleScreen> {
  late TextEditingController _titleController;
  late TextEditingController _nameController;
  late TextEditingController _contentController;
  bool _isActive = true;
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.article.title);
    _nameController = TextEditingController(text: widget.article.name);
    _contentController = TextEditingController(text: widget.article.content.join("\n"));
    _isActive = widget.article.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _nameController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
      if (!_isEditMode) {
        // Reset to original values when canceling edit mode
        _titleController.text = widget.article.title;
        _nameController.text = widget.article.name;
        _contentController.text = widget.article.content.join("\n");
        _isActive = widget.article.isActive;
      }
    });
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);

    try {
      // Add 5-second delay to show loading
      await Future.delayed(const Duration(seconds: 5));

      final updatedArticle = Article(
        aid: widget.article.aid,
        name: _nameController.text.trim(),
        title: _titleController.text.trim(),
        content: _contentController.text
            .split("\n")
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        isActive: _isActive,
      );

      await ArticleService().updateArticle(widget.article.aid, {
        'title': updatedArticle.title,
        'name': updatedArticle.name,
        'content': updatedArticle.content,
        'isActive': updatedArticle.isActive,
      });

      if (mounted) {
        widget.article.setTitle = updatedArticle.title;
        widget.article.setContent = updatedArticle.content;
        widget.article.isActive = updatedArticle.isActive;

        setState(() {
          _isEditMode = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Article updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update article: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      loadingText: 'Updating article...',
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FF),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF8F9FF),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _isEditMode ? 'Edit Article' : 'Article Detail',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
          ),
          actions: [
            if (!_isEditMode)
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.black),
                onPressed: _toggleEditMode,
              ),
            if (_isEditMode)
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: _toggleEditMode,
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
               // Placeholder
            SizedBox(height: 12.h),
Placeholder(
  fallbackHeight: 150.h,
  fallbackWidth: double.infinity,
),

               // Title Field
              CustomText(
                text: 'Title',
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
              SizedBox(height: 8.h),
              if (_isEditMode)
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: CustomText(
                    text: widget.article.title.isEmpty ? 'No title' : widget.article.title,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              SizedBox(height: 16.h),

              // Author/Name Field
              CustomText(
                text: 'Author / Name',
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
              SizedBox(height: 8.h),
              if (_isEditMode)
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: CustomText(
                    text: widget.article.name.isEmpty ? 'No author' : widget.article.name,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              SizedBox(height: 16.h),

              // Content Field
              CustomText(
                text: 'Content (one item per line or comma-separated)',
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
              SizedBox(height: 8.h),
              if (_isEditMode)
                TextField(
                  controller: _contentController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: widget.article.content.isEmpty
                      ? CustomText(
                          text: 'No content',
                          fontSize: 16.sp,
                          color: Colors.grey[500],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: widget.article.content.map((item) => Padding(
                            padding: EdgeInsets.only(bottom: 4.h),
                            child: CustomText(
                              text: item,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          )).toList(),
                        ),
                ),
              SizedBox(height: 24.h),

              // Active Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: 'Active',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  Switch(
                    value: _isActive,
                    onChanged: _isEditMode
                        ? (value) {
                            setState(() {
                              _isActive = value;
                            });
                          }
                        : null,
                    activeColor: Colors.green,
                  ),
                ],
              ),
              SizedBox(height: 32.h),

              // Action Buttons (only in edit mode)
              if (_isEditMode) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveChanges,
                    icon: Icon(Icons.save, size: 18.sp),
                    label: Text(
                      'Save Changes',
                      style: TextStyle(fontSize: 16.sp),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8EAF6),
                      foregroundColor: const Color(0xFF3F51B5),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _toggleEditMode,
                    icon: Icon(Icons.close, size: 18.sp),
                    label: Text(
                      'Cancel',
                      style: TextStyle(fontSize: 16.sp),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8EAF6),
                      foregroundColor: const Color(0xFF3F51B5),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                Center(
                  child: CustomText(
                    text: 'Tip: Separate multiple content items using new lines or commas.',
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
