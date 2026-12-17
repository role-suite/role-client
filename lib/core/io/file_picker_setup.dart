import 'dart:io';

import 'package:file_picker/file_picker.dart';

bool _macosEntitlementChecksSkipped = false;

/// file_picker (>= 9.2.2) refuses to open its macOS open/save panels unless
/// the running process carries `com.apple.security.files.user-selected.*`.
/// Unsigned/unsandboxed macOS builds — including the published unsigned zip and
/// local builds without a Developer ID — have no code-signing entitlements, so
/// import/export failed with `ENTITLEMENT_NOT_FOUND` /
/// `ENTITLEMENT_REQUIRED_WRITE` before the dialog could even open.
///
/// The check is only a plugin-side guard: sandboxed builds are still enforced
/// by Powerbox/the OS sandbox, while unsandboxed builds can use the native
/// panels directly. Bypass it once per process on macOS.
Future<void> ensureFilePickerCanOpenDialogs() async {
  if (!Platform.isMacOS || _macosEntitlementChecksSkipped) return;
  await FilePicker.skipEntitlementsChecks();
  _macosEntitlementChecksSkipped = true;
}
