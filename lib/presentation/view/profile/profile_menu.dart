import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maintenance_genie/presentation/view_models/user_provider.dart';
import 'package:provider/provider.dart';

import '../../../app/routes/route_names.dart';
import '../../../core/constants/api_end_points.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_links.dart';
import '../../../core/di/di_configs.dart';
import '../../../core/helper/external_link.dart';
import '../../../core/services/role/role_service.dart';
import '../../../domain/repository/support_mail_repository.dart';
import '../../../shared/custom_app_bar.dart';
import 'dialog/account_dialogs.dart';
import 'dialog/logout_dialog.dart';

class ProfileMenu extends StatefulWidget {
  const ProfileMenu({super.key});

  @override
  State<ProfileMenu> createState() => _ProfileMenuState();
}

class _ProfileMenuState extends State<ProfileMenu> {
  @override
  Widget build(BuildContext context) {
    final getMeProvider = context.watch<UserProvider>();
    final isPremium = context.select<RoleService, bool>(
      (role) => role.isPremium,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                CustomAppBar(),
                SizedBox(height: 20),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(90.r),
                      child: Container(
                        height: 100.h,
                        width: 100.w,
                        decoration: BoxDecoration(shape: BoxShape.circle),
                        child: Image.network(
                          ApiEndPoints.imagePath(
                            getMeProvider.userResponse?.data.avatar ?? '',
                          ),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 100.h,
                              width: 100.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xffF6F8FA),
                                border: Border.all(color: Color(0xffE9E9EA)),
                              ),
                              child: Image.asset(
                                'assets/icons/user.png',
                                height: 60.w,
                                width: 60.w,
                                color: Colors.grey.shade800,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (isPremium)
                      Positioned(
                        right: 4.w,
                        top: 4.w,
                        child: SizedBox(
                          height: 20.w,
                          width: 20.w,
                          child: CircleAvatar(
                            backgroundColor: AppColors.primaryColor,
                            child: Image.asset(
                              'assets/icons/crown.png',
                              height: 12.w,
                              width: 12.w,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8.h),
                FutureBuilder<String?>(
                  future: getMeProvider.getUserName(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      );
                    } else if (snapshot.hasError) {
                      return Text(
                        'Error loading username',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      );
                    } else {
                      return Text(
                        snapshot.data ?? 'Unknown',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      );
                    }
                  },
                ),
                // FutureBuilder for Email
                FutureBuilder<String?>(
                  future: getMeProvider.getUserEmail(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      );
                    } else if (snapshot.hasError) {
                      return Text(
                        'Error loading email',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    } else {
                      return Text(
                        snapshot.data ?? 'Unknown',
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 40,
                  color: Color(0xffEEF5F9),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const Text(
                    'General Settings',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Column(
                  children: [
                    ListTile(
                      leading: Image.asset("assets/icons/edit.png", scale: 2.5),
                      title: Text('Edit Profile'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, RouteName.editProfile);
                      },
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/security.png",
                        scale: 2.5,
                      ),
                      title: Text('Security'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, RouteName.security);
                      },
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  height: 40,
                  color: Color(0xffEEF5F9),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const Text(
                    'Subscriptions',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                ListTile(
                  leading: Image.asset(
                    "assets/icons/subscription.png",
                    scale: 2.5,
                  ),
                  title: Text('Subscription'),
                  trailing: Image.asset(
                    "assets/icons/arrow_right.png",
                    scale: 1.9,
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, RouteName.subscriptionScreen);
                  },
                ),
                Container(
                  width: double.infinity,
                  height: 40,
                  color: Color(0xffEEF5F9),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const Text(
                    'Support and About',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Column(
                  children: [
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/about.png",
                        scale: 2.5,
                      ),
                      title: Text('About'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, RouteName.about);
                      },
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/privacy_policy.png",
                        scale: 2.5,
                      ),
                      title: Text('Privacy Policy'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () => openExternalLink(AppLinks.privacyPolicy),
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/terms_and_condition.png",
                        scale: 2.5,
                      ),
                      title: Text('Terms and Conditions'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () =>
                          openExternalLink(AppLinks.termsAndConditions),
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/support.png",
                        scale: 2.5,
                      ),
                      title: Text('Support'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, RouteName.support);
                      },
                    ),
                    Container(
                      width: double.infinity,
                      height: 40,
                      color: Color(0xffEEF5F9),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: const Text(
                        'More Options',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/triangle-exclamation.png",
                        scale: 4,
                        color: Colors.grey.shade700,
                      ),
                      title: Text('Report an Issue'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () => showReportIssueDialog(
                        context,
                        getIt<SupportMailRepository>(),
                      ),
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/trash.png",
                        scale: 4,
                        color: Colors.grey.shade700,
                      ),
                      title: Text('Delete Account'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () => showDeleteAccountDialog(
                        context,
                        getIt<SupportMailRepository>(),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      height: 40,
                      color: Color(0xffEEF5F9),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: const Text(
                        'Logout',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Image.asset(
                        "assets/icons/logout.png",
                        scale: 2.5,
                        color: Colors.grey.shade700,
                      ),
                      title: Text('Logout'),
                      trailing: Image.asset(
                        "assets/icons/arrow_right.png",
                        scale: 1.9,
                      ),
                      onTap: () => showLogoutDialog(context),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
                SizedBox(height: 70.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
