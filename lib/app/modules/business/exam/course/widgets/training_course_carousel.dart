import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';
import 'training_course_card.dart';

/// 培训课程轮播图
class TrainingCourseCarousel extends StatefulWidget {

  const TrainingCourseCarousel({
    required this.courses, required this.onCourseTap, super.key,
  });
  final List<TrainingCourse> courses;
  final Function(TrainingCourse) onCourseTap;

  @override
  State<TrainingCourseCarousel> createState() => _TrainingCourseCarouselState();
}

class _TrainingCourseCarouselState extends State<TrainingCourseCarousel> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    if (widget.courses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.spacingMedium),
          child: Text(
            '暂无培训课程',
            style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
          ),
        ),
      );
    }

    return Stack(
      children: [
        // 轮播图
        CarouselSlider.builder(
          carouselController: _carouselController,
          itemCount: widget.courses.length,
          itemBuilder: (context, index, realIndex) {
            final course = widget.courses[index];
            return TrainingCourseCard(
              course: course,
              onTap: () => widget.onCourseTap(course),
            );
          },
          options: CarouselOptions(
            aspectRatio: 16 / 9,
            viewportFraction: 1.0,
            autoPlay: widget.courses.length > 1,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: false,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        ),

        // 指示器 - 叠加在卡片上
        if (widget.courses.length > 1)
          Positioned(
            bottom: AppConstants.spacingSmall,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: widget.courses.asMap().entries.map((entry) {
                return GestureDetector(
                  onTap: () => _carouselController.animateToPage(entry.key),
                  child: Container(
                    width: _currentIndex == entry.key ? 20.0 : 8.0,
                    height: 8.0,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.0),
                      color: _currentIndex == entry.key
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
