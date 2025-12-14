import 'package:flutter/material.dart';

class AsyncStateBuilder<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? loading;
  final Widget Function(BuildContext context, Object error)? error;
  final Widget Function(BuildContext context)? empty;
  final T? initialData;

  const AsyncStateBuilder({
    Key? key,
    required this.future,
    required this.builder,
    this.loading,
    this.error,
    this.empty,
    this.initialData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      initialData: initialData,
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return loading ??
              const Center(
                child: CircularProgressIndicator(),
              );
        }

        // Error state
        if (snapshot.hasError) {
          if (error != null) {
            return error!(context, snapshot.error!);
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        // Empty state
        if (snapshot.data == null) {
          if (empty != null) {
            return empty!(context);
          }
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No data available',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // Success state - build with data
        return builder(context, snapshot.data as T);
      },
    );
  }
}

