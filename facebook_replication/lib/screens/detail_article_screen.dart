import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/article_model.dart';
import '../widgets/custom_text.dart';

class DetailArticleScreen extends StatelessWidget {
  final Article article;

  const DetailArticleScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Detail'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: article.title,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 12.h),
              Placeholder(
                fallbackHeight: 150.h,
                fallbackWidth: double.infinity,
              ),
              SizedBox(height: 16.h),
              CustomText(
                text: article.body,
                fontSize: 16.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
