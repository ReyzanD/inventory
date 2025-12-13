import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Helper untuk setState yang aman, menghindari konflik dengan layout process
class SafeStateHelper {
  /// Schedule setState setelah frame selesai untuk menghindari konflik dengan layout
  ///
  /// Menggunakan extension method pattern untuk menghindari masalah dengan setState access
  static void safeSetState<T extends State>(T state, VoidCallback fn) {
    if (!state.mounted) return;

    // Jika sedang dalam build phase, schedule setelah frame
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.transientCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (state.mounted) {
          // Use the state's setState method
          (state as dynamic).setState(fn);
        }
      });
    } else {
      // Jika tidak dalam build phase, langsung setState
      (state as dynamic).setState(fn);
    }
  }

  /// Schedule callback setelah frame selesai
  static void scheduleAfterFrame(VoidCallback callback) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      callback();
    });
  }

  /// Check jika safe untuk melakukan setState
  static bool canSetState() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    return phase != SchedulerPhase.transientCallbacks &&
        phase != SchedulerPhase.midFrameMicrotasks;
  }
}
