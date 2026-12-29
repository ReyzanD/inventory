import 'package:flutter/material.dart';
import '../themes/app_colors.dart';

class NotificationBadge extends StatelessWidget {
  final int count;
  final Widget child;
  final bool showBadge;

  const NotificationBadge({
    super.key,
    required this.count,
    required this.child,
    this.showBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!showBadge || count <= 0) {
      return child;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -6,
          top: -6,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: context.appColors.danger,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: readableOn(context.appColors.danger),
                width: 1.5,
              ),
            ),
            constraints: BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              count > 9 ? '9+' : '$count',
              style: TextStyle(
                color: readableOn(context.appColors.danger),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                height: 1.0,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
