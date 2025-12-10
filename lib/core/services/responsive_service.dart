import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final responsiveProvider = Provider<ResponsiveService>((ref) {
  return ResponsiveService();
});

class ResponsiveService {
  // Base design size (iPhone 14-ish)
  static const double _baseWidth = 390;
  static const double _baseHeight = 844;

  double scaleWidth(BuildContext context, double value) {
    final width = MediaQuery.sizeOf(context).width;
    return value * (width / _baseWidth);
  }

  double scaleHeight(BuildContext context, double value) {
    final height = MediaQuery.sizeOf(context).height;
    return value * (height / _baseHeight);
  }

  double scalePadding(BuildContext context, double value) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    return value * (shortest / _baseWidth);
  }

  double scaleFont(BuildContext context, double size) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final deviceScale =
        (MediaQuery.sizeOf(context).width + MediaQuery.sizeOf(context).height) /
            (_baseWidth + _baseHeight);
    return size * deviceScale * scale;
  }
}

