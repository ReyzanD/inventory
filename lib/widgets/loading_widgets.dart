import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../themes/app_colors.dart';

class LoadingIndicator extends StatelessWidget {
  final String? message;

  const LoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      height: 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              context.appColors.accent,
            ),
          ),
          SizedBox(height: 16),
          Text(
            message ?? localizations?.loading ?? 'Loading...',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(Object error, StackTrace stackTrace)? onError;

  const ErrorBoundary({super.key, required this.child, this.onError});

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      final localizations = AppLocalizations.of(context);
      return Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: context.appColors.danger,
            ),
            SizedBox(height: 16),
            Text(
              localizations?.somethingWentWrong ?? 'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.appColors.danger,
              ),
            ),
            SizedBox(height: 8),
            Text(
              _error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(color: context.appColors.muted),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _error = null;
                });
              },
              child: Text(localizations?.tryAgain ?? 'Try Again'),
            ),
          ],
        ),
      );
    }

    return widget.child;
  }

  void debugDidCatchError(Object error, StackTrace stack) {
    setState(() {
      _error = error;
    });
  }
}
