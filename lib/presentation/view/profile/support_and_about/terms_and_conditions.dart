import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../core/services/storage/terms_storage_service.dart';
import '../../../../shared/common_widgets.dart';
import '../../../../shared/custom_item_app_bar.dart';

/// Content will never grow wider than this, so text stays readable
/// on tablets, foldables, and desktop/web instead of stretching edge-to-edge.
const double _kMaxContentWidth = 700.0;

class TermsAndConditions extends StatefulWidget {
  const TermsAndConditions({super.key});

  @override
  State<TermsAndConditions> createState() => _TermsAndConditionsState();
}

class _TermsAndConditionsState extends State<TermsAndConditions> {
  bool _isSaving = false;

  Future<void> _onAccept() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    // Route chosen on the splash screen (login or signup).
    final args = ModalRoute.of(context)?.settings.arguments;
    final String nextRoute = args is String ? args : RouteName.login;

    try {
      await TermsStorageService.setAccepted();
    } catch (_) {
      // Even if saving fails, let the user continue.
    }

    if (!mounted) return;
    // Replace the terms screen so Back from login/signup returns to splash.
    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = _responsiveHorizontalPadding(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ---------- Scrollable content ----------
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 8.h,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                    const BoxConstraints(maxWidth: _kMaxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8.w),
                          child: CustomItemAppBar(
                            title: 'Terms and Conditions',
                            onTap: Navigator.of(context).pop,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Divider(
                            color: const Color(0xffE9E9EA), thickness: 1.h),
                        SizedBox(height: 16.h),

                        _buildParagraph('Effective Date: December 1, 2026'),
                        _buildParagraph(
                            'These Terms and Conditions ("Terms") govern your access to and use of the Maintenance Genie mobile application ("App") and related services operated by Big Lick Enterprises, LLC, a Virginia limited liability company ("Company," "we," "our," or "us").'),
                        _buildParagraph(
                            'By creating an account or using the App, you agree to be bound by these Terms. If you do not agree to these Terms, you must discontinue use of the App.'),
                        SizedBox(height: 16.h),

                        // 1
                        _buildSectionTitle('1. Eligibility'),
                        _buildParagraph(
                            'You must be at least 13 years of age to use the App.'),
                        _buildParagraph(
                            'If you are under the age of legal majority in your jurisdiction, you may use the App only with permission from your parent or legal guardian.'),
                        _buildParagraph(
                            'Where applicable law requires a higher minimum age or additional authorization, you must satisfy those requirements before using the App.'),
                        _buildParagraph(
                            'A parent or legal guardian authorizing a minor\'s use of the App must review these Terms and our Privacy Policy and provide any consent required by applicable law.'),
                        _buildParagraph(
                            'By using the App, you represent that you satisfy the applicable eligibility requirements.'),
                        _buildParagraph(
                            'Paid subscriptions may only be purchased by individuals legally authorized to enter into the applicable transaction or through an authorized parent or legal guardian.'),
                        SizedBox(height: 16.h),

                        // 2
                        _buildSectionTitle('2. User Accounts'),
                        _buildParagraph(
                            'To access applicable features of the App, you must create an account using accurate and complete information.'),
                        _buildParagraph('You are responsible for:'),
                        _buildBulletPoint(
                            'Maintaining accurate account information.'),
                        _buildBulletPoint('Protecting your account credentials.'),
                        _buildBulletPoint(
                            'Maintaining the confidentiality of your login information.'),
                        _buildBulletPoint(
                            'Activities occurring under your account, to the extent permitted by applicable law.'),
                        _buildBulletPoint(
                            'Promptly notifying us of suspected unauthorized access or security breaches.'),
                        _buildParagraph(
                            'We reserve the right to suspend or terminate accounts associated with fraudulent information, unauthorized activity, or violations of these Terms.'),
                        SizedBox(height: 16.h),

                        // 3
                        _buildSectionTitle('3. Subscriptions and Payments'),
                        _buildSubTitle('A. Subscription Plans'),
                        _buildParagraph(
                            'Maintenance Genie offers paid monthly and annual subscription plans that provide access to designated premium features and services.'),
                        _buildParagraph(
                            'Applicable pricing, billing periods, available features, trial periods, and subscription conditions will be displayed before purchase.'),
                        _buildParagraph(
                            'Subscription availability and pricing may vary depending on your country, currency, applicable taxes, and purchasing platform.'),
                        _buildSubTitle('B. Payment Processing'),
                        _buildParagraph(
                            'Payments and subscription transactions are processed through the Apple App Store, Google Play Store, or other authorized payment providers.'),
                        _buildParagraph(
                            'Purchases made through third-party platforms are also subject to the applicable platform\'s payment and subscription terms.'),
                        _buildSubTitle('C. Automatic Renewal'),
                        _buildParagraph(
                            'Monthly and annual subscriptions automatically renew for the applicable subscription period unless canceled before renewal in accordance with the purchasing platform\'s requirements.'),
                        _buildParagraph(
                            'The applicable subscription charge will be processed through your authorized payment method.'),
                        _buildSubTitle('D. Cancellation'),
                        _buildParagraph(
                            'You may manage or cancel your subscription through the subscription settings of the platform through which it was purchased.'),
                        _buildParagraph(
                            'Unless otherwise required by applicable law or platform policy, cancellation generally prevents future renewal and does not immediately terminate access to the subscription period already purchased.'),
                        _buildParagraph(
                            'Deleting your Maintenance Genie account or uninstalling the App does not necessarily cancel your subscription.'),
                        _buildSubTitle('E. Refunds'),
                        _buildParagraph(
                            'Refund requests for purchases made through Apple, Google, or another third-party payment provider are subject to that provider\'s refund procedures and applicable consumer protection laws.'),
                        _buildParagraph(
                            'The Company does not ordinarily issue direct refunds for transactions processed exclusively through third-party purchasing platforms.'),
                        _buildParagraph(
                            'Nothing in these Terms limits any mandatory cancellation, refund, or withdrawal rights available under applicable law.'),
                        _buildSubTitle('F. Pricing and Feature Changes'),
                        _buildParagraph(
                            'We reserve the right to modify subscription prices, available features, and subscription offerings.'),
                        _buildParagraph(
                            'Changes will be communicated in accordance with applicable law and platform requirements.'),
                        _buildParagraph(
                            'Where required, users will be notified or asked to approve subscription pricing changes before they become effective.'),
                        SizedBox(height: 16.h),

                        // 4
                        _buildSectionTitle('4. Data Collection and Privacy'),
                        _buildParagraph(
                            'We collect and process information necessary to provide and maintain the App, including account information, asset details, home and property addresses, maintenance records, photographs, receipts, subscription information, and applicable technical information.'),
                        _buildParagraph(
                            'Information is used to provide maintenance tracking, reminders, subscription management, artificial intelligence-assisted services, customer support, and related application functionality.'),
                        _buildParagraph(
                            'Our Privacy Policy explains how personal information is collected, processed, shared, retained, and protected.'),
                        _buildParagraph(
                            'Your use of the App is subject to our Privacy Policy.'),
                        SizedBox(height: 16.h),

                        // 5
                        _buildSectionTitle(
                            '5. Artificial Intelligence Features and Consent'),
                        _buildSubTitle('A. AI-Assisted Recommendations'),
                        _buildParagraph(
                            'Maintenance Genie uses artificial intelligence services provided by OpenAI to generate or assist with maintenance recommendations, schedules, suggestions, and other informational content.'),
                        _buildParagraph(
                            'AI-generated information may be incomplete, inaccurate, outdated, or unsuitable for a particular vehicle, home, appliance, equipment item, or circumstance.'),
                        _buildParagraph(
                            'The Company does not guarantee the accuracy, completeness, reliability, or suitability of AI-generated information.'),
                        _buildSubTitle('B. User Consent'),
                        _buildParagraph(
                            'Certain AI-powered features require relevant user information to be transmitted to OpenAI.'),
                        _buildParagraph(
                            'Such information may include home or property addresses, asset characteristics, maintenance details, and other information reasonably necessary to provide the requested AI functionality.'),
                        _buildParagraph(
                            'Before personal information is transmitted to OpenAI, we will request explicit user permission.'),
                        _buildParagraph(
                            'Users may decline or withdraw consent, although doing so may limit access to applicable AI-powered features.'),
                        _buildParagraph(
                            'Additional information concerning AI processing and withdrawal of consent is provided in our Privacy Policy.'),
                        _buildSubTitle('C. Independent Verification'),
                        _buildParagraph(
                            'Users are responsible for independently evaluating and verifying AI-generated information before relying upon it.'),
                        _buildParagraph(
                            'AI-generated recommendations should be compared with applicable manufacturer instructions, owner\'s manuals, service bulletins, professional guidance, and legally required safety standards.'),
                        _buildParagraph(
                            'Users should not rely exclusively on AI-generated content when making decisions involving safety, repairs, maintenance, equipment operation, or potential property damage.'),
                        SizedBox(height: 16.h),

                        // 6
                        _buildSectionTitle(
                            '6. Maintenance Information and Safety'),
                        _buildParagraph(
                            'Maintenance Genie is an informational and organizational tool intended to assist users in tracking and managing maintenance activities.'),
                        _buildParagraph(
                            'The App does not provide professional mechanical, engineering, electrical, plumbing, construction, automotive, or other licensed professional services.'),
                        _buildParagraph(
                            'Maintenance schedules, reminders, recommendations, and estimated service intervals may be based on user-entered information, general industry practices, automated processing, or third-party information.'),
                        _buildParagraph(
                            'Actual maintenance requirements may vary based on:'),
                        _buildBulletPoint('Manufacturer specifications.'),
                        _buildBulletPoint('Equipment condition and age.'),
                        _buildBulletPoint('Environmental conditions.'),
                        _buildBulletPoint(
                            'Operating conditions and frequency of use.'),
                        _buildBulletPoint(
                            'Previous maintenance and repair history.'),
                        _buildBulletPoint(
                            'Applicable recalls, service bulletins, and safety requirements.'),
                        _buildParagraph(
                            'Users remain responsible for determining appropriate maintenance requirements and ensuring that vehicles, homes, appliances, equipment, and other assets are properly maintained and operated.'),
                        _buildParagraph(
                            'The absence of a maintenance reminder or recommendation does not establish that maintenance or repair is unnecessary.'),
                        _buildParagraph(
                            'Users should not disregard manufacturer warnings, safety notices, recalls, inspection requirements, or professional recommendations based on information provided by the App.'),
                        _buildParagraph(
                            'The App is not an emergency monitoring, diagnostic, or safety alert system.'),
                        SizedBox(height: 16.h),

                        // 7
                        _buildSectionTitle('7. Suggested Service Providers'),
                        _buildParagraph(
                            'The App may identify, display, or recommend third-party service providers, including automotive repair facilities, contractors, maintenance professionals, and other businesses.'),
                        _buildParagraph(
                            'These suggestions are provided for informational convenience.'),
                        _buildParagraph(
                            'Unless expressly stated otherwise, inclusion in the App does not establish that the Company endorses, certifies, licenses, insures, guarantees, or has independently verified a service provider.'),
                        _buildParagraph(
                            'Third-party service providers are independent businesses and are not agents, employees, or representatives of Big Lick Enterprises, LLC solely by reason of being displayed or suggested within the App.'),
                        _buildParagraph(
                            'Users are responsible for independently evaluating service providers, including their qualifications, licensing, insurance, reputation, pricing, availability, and suitability.'),
                        _buildParagraph(
                            'Any agreement for services is entered into directly between the user and the applicable service provider.'),
                        _buildParagraph(
                            'To the extent permitted by applicable law, the Company is not responsible for the acts, omissions, workmanship, pricing, availability, representations, or performance of independent service providers.'),
                        SizedBox(height: 16.h),

                        // 8
                        _buildSectionTitle(
                            '8. Third-Party Forum Content and External Resources'),
                        _buildParagraph(
                            'Maintenance Genie may display publicly available discussions, articles, maintenance-related information, excerpts, links, or other content originating from external forums and third-party websites.'),
                        _buildParagraph(
                            'Such content is made available for informational purposes and may reflect the opinions or experiences of independent individuals or organizations.'),
                        _buildParagraph(
                            'Maintenance Genie does not operate these external forums, and the display of such content does not constitute Company endorsement.'),
                        _buildParagraph(
                            'Third-party information may be inaccurate, outdated, incomplete, or inappropriate for a particular maintenance situation.'),
                        _buildParagraph(
                            'Users are responsible for independently verifying information obtained from external forums before relying upon it.'),
                        _buildParagraph(
                            'All third-party content remains subject to the intellectual property rights of its respective owners and any applicable third-party terms and conditions.'),
                        _buildParagraph(
                            'The Company does not claim ownership of third-party forum content merely because that content is displayed or referenced within the App.'),
                        _buildParagraph(
                            'External websites and services may have separate privacy policies, terms of use, and data collection practices.'),
                        SizedBox(height: 16.h),

                        // 9
                        _buildSectionTitle('9. Acceptable Use'),
                        _buildParagraph(
                            'You agree to use the App lawfully and responsibly.'),
                        _buildParagraph('You agree not to:'),
                        _buildBulletPoint(
                            'Use the App for fraudulent, unlawful, abusive, or harmful purposes.'),
                        _buildBulletPoint(
                            'Provide intentionally false, misleading, or fraudulent information.'),
                        _buildBulletPoint(
                            'Upload content that infringes intellectual property, privacy, or other legal rights.'),
                        _buildBulletPoint(
                            'Upload malicious software or otherwise interfere with application functionality.'),
                        _buildBulletPoint(
                            'Attempt to gain unauthorized access to accounts, systems, databases, or application infrastructure.'),
                        _buildBulletPoint(
                            'Reverse-engineer, decompile, or attempt to extract proprietary application components, except where permitted by applicable law.'),
                        _buildBulletPoint(
                            'Circumvent subscription controls, authentication procedures, or security measures.'),
                        _buildBulletPoint(
                            'Misuse AI-powered features or attempt to use them for unlawful or harmful activities.'),
                        _buildBulletPoint(
                            'Collect or extract information from the App through unauthorized automated means.'),
                        _buildBulletPoint(
                            'Distribute or commercially exploit proprietary application content without authorization.'),
                        _buildParagraph(
                            'The Company reserves the right to investigate suspected violations and take reasonable action to protect the App, its users, and associated services.'),
                        SizedBox(height: 16.h),

                        // 10
                        _buildSectionTitle(
                            '10. Intellectual Property and User Content'),
                        _buildSubTitle('A. Company-Owned Intellectual Property'),
                        _buildParagraph(
                            'The App and its proprietary software, design, branding, trademarks, graphics, interfaces, features, documentation, and Company-created content are owned by or licensed to Big Lick Enterprises, LLC and are protected by applicable intellectual property laws.'),
                        _buildParagraph(
                            'Subject to these Terms, users receive a limited, non-exclusive, non-transferable, revocable license to use the App for personal, non-commercial purposes.'),
                        _buildParagraph(
                            'No ownership interest in the App or its proprietary intellectual property is transferred to users.'),
                        _buildSubTitle('B. User-Owned Content'),
                        _buildParagraph(
                            'Users retain their applicable ownership rights in content they upload or create, including:'),
                        _buildBulletPoint('Photographs and profile pictures.'),
                        _buildBulletPoint('Receipts, invoices, and documents.'),
                        _buildBulletPoint('Maintenance records and notes.'),
                        _buildBulletPoint(
                            'Vehicle, home, appliance, and equipment records.'),
                        _buildBulletPoint('Other information supplied by users.'),
                        _buildParagraph(
                            'By submitting content to the App, you grant the Company a limited, non-exclusive, worldwide, royalty-free license to store, reproduce, process, transmit, display, and otherwise use that content solely as reasonably necessary to provide, maintain, secure, and support the App and its requested functionality.'),
                        _buildParagraph(
                            'This license includes authorized processing by third-party service providers, subject to our Privacy Policy and applicable consent requirements.'),
                        _buildParagraph(
                            'The license does not transfer ownership of user content to the Company or authorize unrelated commercial exploitation of that content.'),
                        _buildParagraph(
                            'The license ends when the applicable content is deleted, except to the extent continued processing or retention is permitted or required by law or reasonably necessary to complete backup removal, resolve disputes, or enforce existing rights.'),
                        _buildParagraph(
                            'Users represent that they have the necessary rights and permissions to upload or submit their content.'),
                        _buildSubTitle('C. Third-Party Intellectual Property'),
                        _buildParagraph(
                            'Content, trademarks, logos, information, and materials originating from external forums, manufacturers, service providers, and other third parties remain the property of their respective owners or licensors.'),
                        _buildParagraph(
                            'Nothing in these Terms transfers ownership of such third-party materials to the Company or the user.'),
                        _buildSubTitle('D. AI-Generated Content'),
                        _buildParagraph(
                            'AI-generated content may be subject to applicable laws and third-party service terms.'),
                        _buildParagraph(
                            'The Company does not guarantee that AI-generated content is unique, exclusively owned, or eligible for intellectual property protection.'),
                        SizedBox(height: 16.h),

                        // 11
                        _buildSectionTitle('11. Account Deletion'),
                        _buildParagraph(
                            'Users may request permanent deletion of their Maintenance Genie account and associated personal information.'),
                        _buildParagraph('Account deletion may be initiated:'),
                        _buildBulletPoint(
                            'Through the account deletion option available within the App.'),
                        _buildBulletPoint(
                            'By emailing support@biglickenterprises.com.'),
                        _buildParagraph(
                            'We may require reasonable identity verification before completing a deletion request.'),
                        _buildParagraph(
                            'Verified deletion requests will be processed within 30 days, subject to lawful retention exceptions described in our Privacy Policy.'),
                        _buildParagraph(
                            'Account deletion may result in permanent loss of:'),
                        _buildBulletPoint('Account access.'),
                        _buildBulletPoint(
                            'Maintenance records and service history.'),
                        _buildBulletPoint(
                            'Vehicle, home, equipment, and other asset information.'),
                        _buildBulletPoint(
                            'Uploaded photographs, receipts, and documents.'),
                        _buildBulletPoint(
                            'Saved preferences, maintenance schedules, and reminders.'),
                        _buildParagraph(
                            'Users should preserve copies of any information they wish to retain before requesting deletion.'),
                        _buildParagraph(
                            'Deleting an account does not necessarily cancel subscriptions purchased through third-party platforms. Users remain responsible for managing those subscriptions through the applicable purchasing platform.'),
                        SizedBox(height: 16.h),

                        // 12
                        _buildSectionTitle('12. Suspension and Termination'),
                        _buildParagraph(
                            'We may suspend, restrict, or terminate access to the App where reasonably necessary due to:'),
                        _buildBulletPoint('Violations of these Terms.'),
                        _buildBulletPoint('Fraudulent or unlawful activity.'),
                        _buildBulletPoint(
                            'Unauthorized access or security concerns.'),
                        _buildBulletPoint(
                            'Conduct harmful to the Company, users, or third parties.'),
                        _buildBulletPoint(
                            'Applicable legal or regulatory requirements.'),
                        _buildParagraph(
                            'Where appropriate and required by law, we will provide notice of suspension or termination.'),
                        _buildParagraph(
                            'Upon termination, your license to use the App ends.'),
                        _buildParagraph(
                            'Provisions concerning intellectual property, limitations of liability, applicable disclaimers, dispute resolution, and other obligations intended to survive termination will remain effective as permitted by applicable law.'),
                        SizedBox(height: 16.h),

                        // 13
                        _buildSectionTitle('13. Disclaimer of Warranties'),
                        _buildParagraph(
                            'To the fullest extent permitted by applicable law, the App and associated services are provided on an "as is" and "as available" basis.'),
                        _buildParagraph(
                            'The Company disclaims implied warranties to the extent legally permitted, including warranties of merchantability, fitness for a particular purpose, and non-infringement.'),
                        _buildParagraph('We do not warrant that:'),
                        _buildBulletPoint(
                            'The App will operate without interruption or errors.'),
                        _buildBulletPoint(
                            'Maintenance reminders or notifications will always be delivered.'),
                        _buildBulletPoint(
                            'Stored information will always be available or recoverable.'),
                        _buildBulletPoint(
                            'AI-generated recommendations will be accurate or complete.'),
                        _buildBulletPoint(
                            'Third-party content or service provider information will be reliable.'),
                        _buildBulletPoint(
                            'The App will meet every user\'s particular requirements.'),
                        _buildParagraph(
                            'Maintenance Genie is not a substitute for professional inspections, manufacturer instructions, qualified repair services, or independent judgment.'),
                        _buildParagraph(
                            'Nothing in this section excludes warranties or consumer guarantees that cannot lawfully be excluded.'),
                        SizedBox(height: 16.h),

                        // 14
                        _buildSectionTitle('14. Limitation of Liability'),
                        _buildParagraph(
                            'To the fullest extent permitted by applicable law, Big Lick Enterprises, LLC shall not be liable for indirect, incidental, special, consequential, exemplary, or punitive damages arising from use of or inability to use the App.'),
                        _buildParagraph(
                            'Such damages may include loss of data, revenue, profits, business opportunities, or other consequential losses.'),
                        _buildParagraph(
                            'To the extent permitted by applicable law, the foregoing limitations also apply to claims arising from:'),
                        _buildBulletPoint(
                            'Reliance on AI-generated recommendations.'),
                        _buildBulletPoint(
                            'Inaccurate or incomplete maintenance information.'),
                        _buildBulletPoint(
                            'Missed or delayed maintenance reminders.'),
                        _buildBulletPoint(
                            'Third-party forum content or external resources.'),
                        _buildBulletPoint(
                            'Acts or omissions of independent service providers.'),
                        _buildBulletPoint(
                            'Application interruptions, technical failures, or unavailable features.'),
                        _buildBulletPoint(
                            'User reliance on information without appropriate independent verification.'),
                        _buildParagraph(
                            'To the fullest extent permitted by law, the Company\'s aggregate liability arising from or relating to the App shall not exceed the amount paid by the user to the Company for the App\'s services during the 12 months preceding the event giving rise to the claim.'),
                        _buildParagraph(
                            'Nothing in these Terms excludes or limits liability for fraud, intentional misconduct, death or personal injury caused by negligence, or any other liability that cannot lawfully be excluded or limited.'),
                        _buildParagraph(
                            'Mandatory consumer protection rights remain unaffected.'),
                        SizedBox(height: 16.h),

                        // 15
                        _buildSectionTitle('15. Third-Party Platform Terms'),
                        _buildParagraph(
                            'Use of the App may also be subject to applicable Apple App Store, Google Play Store, and device-related terms.'),
                        _buildParagraph(
                            'These Terms constitute an agreement between the user and Big Lick Enterprises, LLC, rather than between the user and Apple or Google.'),
                        _buildParagraph(
                            'Applicable platform-specific license requirements, consumer rights, purchase terms, and refund policies remain effective.'),
                        _buildParagraph(
                            'Where applicable, users must comply with the terms of third-party services accessed through or in connection with the App.'),
                        SizedBox(height: 16.h),

                        // 16
                        _buildSectionTitle(
                            '16. Governing Law and Dispute Resolution'),
                        _buildParagraph(
                            'These Terms are governed by the laws of the Commonwealth of Virginia, United States, without regard to its conflict of law principles.'),
                        _buildParagraph(
                            'Subject to mandatory applicable laws and consumer protections, disputes arising from these Terms or use of the App shall be resolved in the appropriate state or federal courts located within Virginia.'),
                        _buildParagraph(
                            'Nothing in these Terms deprives consumers of mandatory legal protections or access to courts available under the laws of their jurisdiction.'),
                        SizedBox(height: 16.h),

                        // 17
                        _buildSectionTitle('17. Severability and Waiver'),
                        _buildParagraph(
                            'If any provision of these Terms is determined to be invalid, unlawful, or unenforceable, the remaining provisions shall continue in effect to the extent permitted by applicable law.'),
                        _buildParagraph(
                            'Failure by the Company to enforce a provision of these Terms does not constitute a permanent waiver of its right to enforce that provision.'),
                        SizedBox(height: 16.h),

                        // 18
                        _buildSectionTitle('18. Changes to These Terms'),
                        _buildParagraph(
                            'We may revise these Terms periodically to reflect changes in application functionality, business operations, legal requirements, or third-party services.'),
                        _buildParagraph(
                            'Updated Terms will be made available within the App or on our website, together with the revised effective date.'),
                        _buildParagraph(
                            'Where required by applicable law, we will provide reasonable notice of material changes or obtain additional acceptance before such changes take effect.'),
                        _buildParagraph(
                            'Continued use of the App following the effective date of updated Terms constitutes acceptance to the extent permitted by applicable law.'),
                        SizedBox(height: 16.h),

                        // 19
                        _buildSectionTitle('19. Contact Us'),
                        _buildParagraph(
                            'For questions, concerns, or requests regarding these Terms, please contact:'),
                        Text(
                          'Big Lick Enterprises, LLC',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                                color: Colors.black54, fontSize: 16.sp),
                            children: const [
                              TextSpan(text: 'Email: '),
                              TextSpan(
                                text: 'support@biglickenterprises.com',
                                style: TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Mailing Address:',
                          style:
                          TextStyle(color: Colors.black54, fontSize: 16.sp),
                        ),
                        Text(
                          '2008 Bremp Road, Suite 110\nRichmond, VA 23226\nUnited States',
                          style:
                          TextStyle(color: Colors.black54, fontSize: 16.sp),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ---------- Always-visible bottom button ----------
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 12.h,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xffE9E9EA), width: 1),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints:
                  const BoxConstraints(maxWidth: _kMaxContentWidth),
                  child: PrimaryButton(
                    text: 'Accept Terms and Conditions',
                    onPressed: _onAccept,
                  ),
                ),
              ),
            ),
          ],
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
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildSubTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 6.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17.sp,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        text,
        style: TextStyle(color: Colors.black54, fontSize: 16.sp),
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
                color: Colors.black54),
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