import 'package:flutter/material.dart';
import 'package:maintenance_genie/core/helper/logger.dart';
import 'package:maintenance_genie/shared/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openExternalLink(Uri uri) async {
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) _showFailure();
  } catch (e) {
    Log.error('Could not open $uri: $e');
    _showFailure();
  }
}

void _showFailure() => AppToast.showToast(
  'Could not open the link. Please try again.',
  backgroundColor: Colors.red,
);