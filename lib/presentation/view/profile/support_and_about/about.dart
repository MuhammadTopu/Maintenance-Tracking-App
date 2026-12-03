// REPLACES: your existing About screen file (same path, same imports).
// Rebuilt in the same structure as the Privacy Policy / Terms screens:
// responsive padding, max content width and screenutil sizes throughout.
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/custom_item_app_bar.dart';

/// Content will never grow wider than this, so text stays readable
/// on tablets, foldables, and desktop/web instead of stretching edge-to-edge.
const double _kMaxContentWidth = 700.0;

class About extends StatelessWidget {
  const About({super.key});

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = _responsiveHorizontalPadding(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          color: Colors.white,
          width: double.infinity,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 8.h,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _kMaxContentWidth),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.w),
                      child: CustomItemAppBar(
                        title: 'About',
                        onTap: Navigator.of(context).pop,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Divider(color: const Color(0xffE9E9EA), thickness: 1.h),
                    SizedBox(height: 16.h),

                    Text(
                      'Maintenance Genie is your all-in-one maintenance assistant for vehicles, homes, and equipment. We help you stay on top of every oil change, filter replacement, or seasonal checkup so your things last longer and perform better. From smart reminders to suggested service intervals, Maintenance Genie takes the guesswork out of upkeep.',
                      style: TextStyle(color: Colors.black54, fontSize: 16.sp),
                    ),
                    SizedBox(height: 24.h),

                    _buildSectionTitle('Why Us'),
                    SizedBox(height: 8.h),
                    _buildBulletPoint('Track all your assets in one place'),
                    _buildBulletPoint('Get reminders before things go wrong'),
                    _buildBulletPoint('Follow suggested service intervals'),
                    _buildBulletPoint(
                      'Keep a maintenance history for every task',
                    ),
                    _buildBulletPoint(
                      'Discover service providers near you',
                    ),
                    _buildBulletPoint(
                      'Learn from maintenance discussions gathered from public forums',
                    ),
                    SizedBox(height: 24.h),

                    _buildSectionTitle('Free and Premium'),
                    SizedBox(height: 8.h),
                    Text(
                      'Everyone can add assets, follow service intervals, and review their maintenance history. Premium unlocks:',
                      style: TextStyle(color: Colors.black54, fontSize: 16.sp),
                    ),
                    SizedBox(height: 8.h),
                    _buildBulletPoint(
                      'AI-generated maintenance tasks for your assets',
                    ),
                    _buildBulletPoint('Receipt attachments for your tasks'),
                    _buildBulletPoint('Service provider suggestions'),
                    _buildBulletPoint('Community forum suggestions'),
                    _buildBulletPoint('Seasonal suggestions'),
                    SizedBox(height: 24.h),

                    _buildSectionTitle('Our Mission'),
                    SizedBox(height: 8.h),
                    Text(
                      'We believe that smart maintenance saves money, time, and stress. Our goal is to make upkeep simple, organized, and accessible for everyone.',
                      style: TextStyle(color: Colors.black54, fontSize: 16.sp),
                    ),
                    SizedBox(height: 24.h),

                    _buildSectionTitle('Contact Us'),
                    SizedBox(height: 8.h),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(color: Colors.black54, fontSize: 16.sp),
                        children: const [
                          TextSpan(
                            text: 'Questions or feedback? Reach us at ',
                          ),
                          TextSpan(
                            text: 'support@biglickenterprises.com',
                            style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          TextSpan(text: '.'),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),

                    Center(
                      child: Text(
                        'Developed by Big Lick Enterprises',
                        style: TextStyle(color: Colors.black54, fontSize: 14.sp),
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Scales horizontal padding by breakpoint so content doesn't hug the
  /// edges on tablets/desktop, while staying compact on phones.
  double _responsiveHorizontalPadding(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth >= 1024) {
      return (screenWidth - _kMaxContentWidth) / 2;
    } else if (screenWidth >= 600) {
      return 32.w;
    }
    return 16.w;
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 16.sp, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}