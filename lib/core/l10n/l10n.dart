import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// True for right-to-left languages (Arabic).
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
