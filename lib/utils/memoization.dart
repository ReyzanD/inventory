/// Utility untuk memoization (caching hasil komputasi yang mahal)
/// Berguna untuk menghindari perhitungan berulang dengan input yang sama
class Memoization {
  /// Cache untuk menyimpan hasil komputasi
  static final Map<String, _CacheEntry> _cache = {};
  
  /// Durasi default untuk cache expiry (5 menit)
  static const Duration defaultExpiry = Duration(minutes: 5);

  /// Memoize hasil function dengan key tertentu
  /// 
  /// Contoh penggunaan:
  /// ```dart
  /// final result = Memoization.memoize(
  ///   'expensive_computation_${input}',
  ///   () => expensiveComputation(input),
  ///   expiry: Duration(minutes: 10),
  /// );
  /// ```
  static T memoize<T>(
    String key,
    T Function() compute, {
    Duration? expiry,
  }) {
    final entry = _cache[key];
    final now = DateTime.now();
    
    // Jika cache masih valid, return cached value
    if (entry != null && entry.isValid(expiry ?? defaultExpiry, now)) {
      return entry.value as T;
    }
    
    // Compute new value
    final value = compute();
    
    // Store in cache
    _cache[key] = _CacheEntry(value, now);
    
    return value;
  }

  /// Memoize async function
  static Future<T> memoizeAsync<T>(
    String key,
    Future<T> Function() compute, {
    Duration? expiry,
  }) async {
    final entry = _cache[key];
    final now = DateTime.now();
    
    // Jika cache masih valid, return cached value
    if (entry != null && entry.isValid(expiry ?? defaultExpiry, now)) {
      return entry.value as T;
    }
    
    // Compute new value
    final value = await compute();
    
    // Store in cache
    _cache[key] = _CacheEntry(value, now);
    
    return value;
  }

  /// Invalidate cache untuk key tertentu
  static void invalidate(String key) {
    _cache.remove(key);
  }

  /// Invalidate semua cache
  static void clear() {
    _cache.clear();
  }

  /// Clean expired entries
  static void cleanExpired({Duration? expiry}) {
    final now = DateTime.now();
    final expiryDuration = expiry ?? defaultExpiry;
    final keysToRemove = <String>[];
    
    _cache.forEach((key, entry) {
      if (!entry.isValid(expiryDuration, now)) {
        keysToRemove.add(key);
      }
    });
    
    for (final key in keysToRemove) {
      _cache.remove(key);
    }
  }

  /// Get cache statistics
  static Map<String, dynamic> getStats() {
    return {
      'totalEntries': _cache.length,
      'keys': _cache.keys.toList(),
    };
  }
}

/// Internal class untuk menyimpan cache entry
class _CacheEntry {
  final dynamic value;
  final DateTime timestamp;

  _CacheEntry(this.value, this.timestamp);

  bool isValid(Duration expiry, DateTime now) {
    return now.difference(timestamp) < expiry;
  }
}

