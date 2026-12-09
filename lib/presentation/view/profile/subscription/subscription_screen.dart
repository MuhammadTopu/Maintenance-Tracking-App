import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/subscription/subscription_service.dart';
import '../../../../shared/common_widgets.dart';
import '../../../../shared/custom_item_app_bar.dart';
import 'paywall_screen.dart';

const Color _gold = Color(0xffFFC857);
const Color _ink = Color(0xff1D1F2C);

// ═════════════════════════════════════════════════════════════════════════════
// Screen
//
// Premium / free comes from RevenueCat only (SubscriptionService.isPremium).
// The device clock is never used to decide access.
//
//  free user             -> "Fetching plans" -> paywall. Closing the paywall
//                           (button or back press) returns to the profile
//                           menu immediately.
//  free -> bought        -> stays here and shows the premium view.
//  premium               -> premium view.
//  premium, expiry hit   -> premium view stays (access is kept) while the
//                           service asks RevenueCat again. Renewed: the
//                           countdown restarts. Entitlement gone: back to the
//                           profile menu.
// ═════════════════════════════════════════════════════════════════════════════

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  static const List<String> _premiumFeatures = [
    'Upcoming service',
    'Service Intervals',
    'Receipt Attachments',
    'Forum Suggestions',
    'Shop Suggestions',
    'Seasonal Suggestion',
  ];

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  /// The user was premium while this screen was open.
  bool _wasPremium = false;
  bool _leaving = false;

  /// Pops this screen once (back to the profile menu).
  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.of(context).pop();
      } else {
        // Another route is on top; try again on the next build.
        _leaving = false;
      }
    });
  }

  Future<void> _refresh(SubscriptionService service) async {
    try {
      await service.refreshCustomerInfo(force: true);
    } catch (e) {
      debugPrint('Subscription refresh failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<SubscriptionService>();
    final isPremium = service.isPremium;
    if (isPremium) _wasPremium = true;

    final Widget body;
    if (isPremium) {
      body = RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: () => _refresh(service),
        child: _PremiumView(
          service: service,
          features: SubscriptionScreen._premiumFeatures,
        ),
      );
    } else if (_wasPremium) {
      // RevenueCat says free now (expired and not renewed): back to profile.
      _leave();
      body = const SizedBox.shrink();
    } else {
      body = const _PaywallRedirect();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomItemAppBar(
                  title: 'Subscription',
                  onTap: Navigator.of(context).pop,
                ),
              ),
              SizedBox(height: 8.h),
              const Divider(color: Color(0xffE9E9EA), thickness: 1),
              Expanded(child: body),
              _BottomAction(service: service),
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// FREE USER: loader, then the paywall
// ═════════════════════════════════════════════════════════════════════════════

class _PaywallRedirect extends StatefulWidget {
  const _PaywallRedirect();

  @override
  State<_PaywallRedirect> createState() => _PaywallRedirectState();
}

class _PaywallRedirectState extends State<_PaywallRedirect> {
  static const Duration _settleDelay = Duration(milliseconds: 300);
  static const Duration _pollInterval = Duration(milliseconds: 100);
  static const Duration _maxWait = Duration(seconds: 10);

  /// Set when the paywall was closed without buying, so the loader disappears
  /// at once while the screen pops.
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPaywall());
  }

  /// Waits for this screen's own open animation, so the native paywall view is
  /// not created while the route is still animating.
  Future<void> _waitForRouteTransition() async {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.status == AnimationStatus.completed) {
      return;
    }

    final done = Completer<void>();
    void listener(AnimationStatus status) {
      if ((status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) &&
          !done.isCompleted) {
        done.complete();
      }
    }

    animation.addStatusListener(listener);
    try {
      await done.future;
    } finally {
      animation.removeStatusListener(listener);
    }
  }

  Future<void> _openPaywall() async {
    if (!mounted) return;
    final service = context.read<SubscriptionService>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    await _waitForRouteTransition();
    await Future<void>.delayed(_settleDelay);

    // Wait until RevenueCat has answered (so a paying user on a cold start is
    // never sent to the paywall) and the service is idle. Capped.
    final deadline = DateTime.now().add(_maxWait);
    while (mounted &&
        (service.isBusy || !service.hasResolved) &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(_pollInterval);
    }
    if (!mounted || service.isPremium) return;

    final purchased = await navigator.push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const PaywallScreen()),
    );

    if (purchased == true || service.isPremium) {
      // The screen switches to the premium view by itself.
      // messenger.showSnackBar(
      //   const SnackBar(content: Text('Welcome to Premium!')),
      // );
      return;
    }

    // Closed or back pressed without buying: leave right away.
    if (mounted) setState(() => _closing = true);
    if (navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) =>
      _closing ? const SizedBox.shrink() : const _LoaderRow(text: 'Fetching plans');
}

class _LoaderRow extends StatelessWidget {
  const _LoaderRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16.w,
            height: 16.w,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// PREMIUM USER VIEW: current plan's details + live countdown
// ═════════════════════════════════════════════════════════════════════════════

class _PremiumView extends StatelessWidget {
  const _PremiumView({required this.service, required this.features});

  final SubscriptionService service;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    final status = service.status;
    final isLifetime = service.isLifetime || status.isLifetime;
    final planType = service.activePlanType;

    final yearlyPrice =
        service.annualPackage?.storeProduct.priceString ?? '\$50';
    final monthlyPrice =
        service.monthlyPackage?.storeProduct.priceString ?? '\$5';

    // Plan identity.
    final String planName;
    String? price;
    String? period;

    if (isLifetime) {
      planName = 'Premium Lifetime';
    } else if (planType == PackageType.annual) {
      planName = 'Premium Yearly';
      price = yearlyPrice;
      period = '/year';
    } else if (planType == PackageType.monthly) {
      planName = 'Premium Monthly';
      price = monthlyPrice;
      period = '/month';
    } else {
      planName = 'Premium';
    }

    // Status pill.
    final String statusLabel;
    final Color statusColor;
    if (status.hasBillingIssue) {
      statusLabel = 'Payment issue';
      statusColor = const Color(0xffFF6B6B);
    } else if (status.isInTrial) {
      statusLabel = 'Free trial';
      statusColor = const Color(0xff5AA9FF);
    } else if (!isLifetime && !status.willRenew) {
      statusLabel = 'Auto-renew off';
      statusColor = const Color(0xffFFA94D);
    } else {
      statusLabel = 'Active';
      statusColor = const Color(0xff4ADE80);
    }

    final expiry = status.expirationDate?.toLocal();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status.hasBillingIssue) ...[
            const _BillingIssueBanner(),
            SizedBox(height: 16.h),
          ],
          _PremiumHero(
            planName: planName,
            price: price,
            period: period,
            statusLabel: statusLabel,
            statusColor: statusColor,
            isLifetime: isLifetime,
            isTrial: status.isInTrial,
            expiry: expiry,
            verifying: service.isVerifyingRenewal,
          ),
          SizedBox(height: 20.h),
          _DetailsCard(
            planName: planName,
            price: price,
            period: period,
            statusLabel: statusLabel,
            statusColor: statusColor,
            isLifetime: isLifetime,
            isTrial: status.isInTrial,
            willRenew: status.willRenew,
            expiry: expiry,
            isPromo: !status.canManageInStore && !isLifetime,
          ),
          SizedBox(height: 20.h),
          _BenefitsCard(features: features),
        ],
      ),
    );
  }
}

// ── Hero card ────────────────────────────────────────────────────────────────

class _PremiumHero extends StatelessWidget {
  const _PremiumHero({
    required this.planName,
    required this.price,
    required this.period,
    required this.statusLabel,
    required this.statusColor,
    required this.isLifetime,
    required this.isTrial,
    required this.expiry,
    required this.verifying,
  });

  final String planName;
  final String? price;
  final String? period;
  final String statusLabel;
  final Color statusColor;
  final bool isLifetime;
  final bool isTrial;
  final DateTime? expiry;

  /// The service is re-checking RevenueCat after the expiry time passed.
  final bool verifying;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryColor;
    final dark = Color.lerp(primary, const Color(0xff0B1020), 0.65)!;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [dark, primary],
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            Positioned(
              top: -50.h,
              right: -40.w,
              child: _GlowCircle(size: 160.w, alpha: 0.10),
            ),
            Positioned(
              bottom: -60.h,
              left: -40.w,
              child: _GlowCircle(size: 180.w, alpha: 0.07),
            ),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _gold.withValues(alpha: 0.18),
                          border: Border.all(
                            color: _gold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Icon(
                          Icons.workspace_premium_rounded,
                          size: 20.sp,
                          color: _gold,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'PREMIUM MEMBER',
                        style: TextStyle(
                          fontSize: 11.sp,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                          color: _gold,
                        ),
                      ),
                      const Spacer(),
                      _StatusPill(label: statusLabel, color: statusColor),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    planName,
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  if (price != null) ...[
                    SizedBox(height: 4.h),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: price,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          TextSpan(
                            text: ' $period',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 18.h),
                  Divider(color: Colors.white.withValues(alpha: 0.18)),
                  SizedBox(height: 14.h),
                  _buildFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    if (isLifetime) {
      return Row(
        children: [
          Icon(Icons.all_inclusive_rounded, color: _gold, size: 22.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'You have lifetime access. No renewal needed.',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      );
    }

    final expiry = this.expiry;
    if (expiry != null) {
      return _CountdownTimer(
        expiry: expiry,
        caption: isTrial ? 'TRIAL ENDS IN' : 'TIME REMAINING',
        verifying: verifying,
      );
    }

    return Text(
      'Premium is active.',
      style: TextStyle(
        fontSize: 13.sp,
        color: Colors.white.withValues(alpha: 0.9),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99.r),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.w,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Live countdown ───────────────────────────────────────────────────────────

/// Display only. It ticks every second from the clock and re-syncs on its own
/// if [expiry] changes (for example after a renewal). It never decides premium
/// and never refreshes anything: SubscriptionService re-checks RevenueCat when
/// the expiry time is reached, and [verifying] reflects that check.
class _CountdownTimer extends StatefulWidget {
  const _CountdownTimer({
    required this.expiry,
    required this.caption,
    required this.verifying,
  });

  final DateTime expiry;
  final String caption;
  final bool verifying;

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _computeRemaining();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant _CountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiry != widget.expiry) {
      _remaining = _computeRemaining();
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _computeRemaining() {
    final diff = widget.expiry.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  void _startTimer() {
    _timer?.cancel();
    if (_remaining == Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final remaining = _computeRemaining();
      setState(() => _remaining = remaining);
      if (remaining == Duration.zero) _timer?.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining == Duration.zero) return _buildWaiting();

    final days = _remaining.inDays;
    final hours = _remaining.inHours.remainder(24);
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.timer_outlined, size: 14.sp, color: _gold),
            SizedBox(width: 6.w),
            Text(
              widget.caption,
              style: TextStyle(
                fontSize: 11.sp,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            _TimeTile(value: days, label: 'DAYS'),
            SizedBox(width: 8.w),
            _TimeTile(value: hours, label: 'HRS'),
            SizedBox(width: 8.w),
            _TimeTile(value: minutes, label: 'MIN'),
            SizedBox(width: 8.w),
            _TimeTile(value: seconds, label: 'SEC'),
          ],
        ),
      ],
    );
  }

  /// Countdown reached zero: RevenueCat is being re-checked, or has not
  /// confirmed the renewal yet.
  Widget _buildWaiting() {
    return Row(
      children: [
        if (widget.verifying)
          SizedBox(
            width: 18.sp,
            height: 18.sp,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(_gold),
            ),
          )
        else
          Icon(Icons.hourglass_bottom_rounded, color: _gold, size: 20.sp),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            widget.verifying
                ? 'Confirming your renewal…'
                : 'Waiting for the store to confirm your renewal. '
                'Pull down to refresh.',
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.sp,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Details card ─────────────────────────────────────────────────────────────

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.planName,
    required this.price,
    required this.period,
    required this.statusLabel,
    required this.statusColor,
    required this.isLifetime,
    required this.isTrial,
    required this.willRenew,
    required this.expiry,
    required this.isPromo,
  });

  final String planName;
  final String? price;
  final String? period;
  final String statusLabel;
  final Color statusColor;
  final bool isLifetime;
  final bool isTrial;
  final bool willRenew;
  final DateTime? expiry;
  final bool isPromo;

  static final DateFormat _dateFmt = DateFormat('MMM d, yyyy');
  static final DateFormat _timeFmt = DateFormat('h:mm a');

  @override
  Widget build(BuildContext context) {
    final expiry = this.expiry;

    final rows = <_DetailRow>[
      _DetailRow(
        icon: Icons.workspace_premium_outlined,
        label: 'Plan',
        value: planName,
      ),
      if (price != null)
        _DetailRow(
          icon: Icons.payments_outlined,
          label: 'Price',
          value: '$price$period',
        ),
      _DetailRow(
        icon: Icons.verified_outlined,
        label: 'Status',
        value: statusLabel,
        valueColor: statusColor,
      ),
      if (!isLifetime && expiry != null) ...[
        _DetailRow(
          icon: Icons.event_available_outlined,
          label: isTrial
              ? 'Trial ends on'
              : willRenew
              ? 'Next renewal'
              : 'Valid until',
          value: _dateFmt.format(expiry),
        ),
        _DetailRow(
          icon: Icons.schedule_rounded,
          label: 'Time',
          value: _timeFmt.format(expiry),
        ),
        _DetailRow(
          icon: Icons.autorenew_rounded,
          label: 'Auto-renewal',
          value: willRenew ? 'On' : 'Off',
          valueColor: willRenew
              ? const Color(0xff16A34A)
              : const Color(0xffEA580C),
        ),
      ],
      if (isLifetime)
        const _DetailRow(
          icon: Icons.all_inclusive_rounded,
          label: 'Validity',
          value: 'Forever',
        ),
      if (isPromo)
        const _DetailRow(
          icon: Icons.card_giftcard_rounded,
          label: 'Access',
          value: 'Promotional',
        ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xffE9E9EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 10.h, bottom: 4.h),
            child: Text(
              'Subscription details',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              const Divider(height: 1, color: Color(0xffF0F0F2)),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(7.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 16.sp, color: AppColors.primaryColor),
          ),
          SizedBox(width: 12.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: valueColor ?? _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Benefits + billing issue ────────────────────────────────────────────────

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard({required this.features});

  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xffFFFBF0),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: _gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18.sp, color: _gold),
              SizedBox(width: 8.w),
              Text(
                'Your Premium benefits',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          for (final feature in features)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _gold,
                    ),
                    child: Icon(Icons.check, size: 12.sp, color: Colors.white),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      feature,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: const Color(0xff4A4C56),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BillingIssueBanner extends StatelessWidget {
  const _BillingIssueBanner();

  @override
  Widget build(BuildContext context) {
    const color = Colors.red;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: color, size: 20.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'There is a problem with your payment method. '
                  'Update it in the store to keep Premium.',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// Bottom button: manage for store subscribers (hidden for free, lifetime and
// promotional users)
// ═════════════════════════════════════════════════════════════════════════════

class _BottomAction extends StatelessWidget {
  const _BottomAction({required this.service});

  final SubscriptionService service;

  @override
  Widget build(BuildContext context) {
    if (!service.isPremium) return const SizedBox.shrink();
    if (service.isLifetime) return const SizedBox.shrink();
    if (!service.status.canManageInStore) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      child: PrimaryButton(
        text: 'Manage Subscription',
        onPressed:
        service.isBusy ? null : () => service.openManageSubscription(),
        child: service.isBusy
            ? SizedBox(
          height: 20.h,
          width: 20.h,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(Colors.white),
          ),
        )
            : null,
      ),
    );
  }
}