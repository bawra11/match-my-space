import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'responsive_service.dart';

final uiHelperProvider = Provider<UiHelperService>((ref) {
  final responsive = ref.read(responsiveProvider);
  return UiHelperService(responsive);
});

class UiHelperService {
  UiHelperService(this._responsive);

  final ResponsiveService _responsive;

  EdgeInsets scaledPadding(
    BuildContext context, {
    double horizontal = 16,
    double vertical = 16,
  }) {
    return EdgeInsets.symmetric(
      horizontal: _responsive.scalePadding(context, horizontal),
      vertical: _responsive.scalePadding(context, vertical),
    );
  }

  double font(BuildContext context, double size) =>
      _responsive.scaleFont(context, size);

  double height(BuildContext context, double value) =>
      _responsive.scaleHeight(context, value);

  double width(BuildContext context, double value) =>
      _responsive.scaleWidth(context, value);
}

