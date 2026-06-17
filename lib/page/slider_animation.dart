import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../generated/assets.dart';
import '../widget/distance_progress_bar.dart';

class SliderAnimationPage extends StatefulWidget {
  const SliderAnimationPage({super.key});

  @override
  State<SliderAnimationPage> createState() => _SliderAnimationPageState();
}

class _SliderAnimationPageState extends State<SliderAnimationPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.greenAccent,
      appBar: AppBar(title: Text('滑块动画')),
      body: Container(
        clipBehavior: Clip.none,
        height: 400.h,
        margin: EdgeInsets.symmetric(horizontal: 36.w),
        child: Column(
          children: [
            SizedBox(height: 100.h),
            DistanceProgressBar(
              key: ValueKey<int>(0),
              backgroundColor: Color(0xffC78B4F),
              circleIcon: Assets.imagesIcProgressHandle,
              section: 9,
              width: 450.w,
              showValue: true,
              initValue: 0,
              minValue: 0,
              maxValue: 100,
              onDistance: (val) {},
            ),
          ],
        ),
      ),
    );
  }
}
