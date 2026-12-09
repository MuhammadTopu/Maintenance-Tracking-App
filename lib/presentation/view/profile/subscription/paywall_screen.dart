import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../../../core/services/subscription/subscription_service.dart';

/// Full-screen RevenueCat paywall.
///
/// Pops with `true` when the user ends up premium (purchase or restore) and
/// `false` when the paywall is dismissed without buying. A system back press
/// pops with `null`, which callers should treat the same as `false`.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  bool _closed = false;
  bool _handlingSuccess = false;

  /// Pops this route at most once, even if several paywall callbacks fire
  /// (for example purchase completed followed by dismiss). A second pop would
  /// also remove the screen underneath.
  void _close(bool result) {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop(result);
  }

  /// Purchase / restore finished: refresh the entitlement first, then close.
  /// While this runs, a dismiss event from the paywall is ignored.
  Future<void> _onSuccess(
      SubscriptionService service, {
        required bool alwaysTrue,
      }) async {
    _handlingSuccess = true;
    try {
      await service.refreshCustomerInfo(force: true);
    } finally {
      _close(alwaysTrue || service.isPremium);
    }
  }

  void _onDismiss() {
    if (_handlingSuccess) return;
    _close(false);
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<SubscriptionService>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: PaywallView(
          offering: service.offering,
          displayCloseButton: false,
          onPurchaseCompleted: (customerInfo, transaction) =>
              _onSuccess(service, alwaysTrue: true),
          onRestoreCompleted: (customerInfo) =>
              _onSuccess(service, alwaysTrue: false),
          onDismiss: _onDismiss,
        ),
      ),
    );
  }
}