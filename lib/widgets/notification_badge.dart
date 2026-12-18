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
      children: [
        child,
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.appColors.danger,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: readableOn(context.appColors.danger),
                width: 2,
              ),
            ),
            constraints: BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              count > 9 ? '9+' : '$count',
              style: TextStyle(
                color: readableOn(context.appColors.danger),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
