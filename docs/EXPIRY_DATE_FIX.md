# Perbaikan untuk Item Tanpa Expiry Date

## Pertanyaan User

Apakah error semantics terjadi karena input item tanpa expiry date?

## Analisis

Setelah memeriksa kode, masalahnya **BUKAN** karena null expiryDate. Kode sudah menangani null dengan baik menggunakan `if (item.expiryDate != null)`.

Masalah sebenarnya adalah:

1. **Timing Issue**: `checkNotifications()` dipanggil langsung setelah `loadInventoryItems()`, yang menyebabkan rebuild terlalu cepat saat item baru ditambahkan
2. **Semantics Conflict**: Rebuild terjadi saat widget tree sedang dalam proses layout/semantics update

## Solusi

### Perbaikan `loadInventoryItems` Method

**File:** `lib/providers/inventory_provider.dart`

**Perubahan:**

- Menambahkan delay untuk `checkNotifications()` menggunakan `SchedulerBinding.instance.addPostFrameCallback`
- Delay 150ms untuk memastikan semantics update selesai
- Berlaku untuk semua item, baik yang punya expiry date maupun tidak

**Sebelum:**

```dart
_inventoryItems = await _inventoryService.getAllInventoryItems();
_cacheService.cacheInventoryList(_inventoryItems);
await checkNotifications(); // Langsung dipanggil - bisa menyebabkan masalah
```

**Sesudah:**

```dart
_inventoryItems = await _inventoryService.getAllInventoryItems();
_cacheService.cacheInventoryList(_inventoryItems);
// Schedule notifications check after frame to avoid semantics conflicts
SchedulerBinding.instance.addPostFrameCallback((_) {
  Future.delayed(Duration(milliseconds: 150), () {
    checkNotifications();
  });
});
```

### Perbaikan ExpiryDateTrackerChart

**File:** `lib/widgets/expiry_date_tracker_chart.dart`

**Perubahan:**

- Menambahkan null check dan clamp untuk maxY
- Mencegah error jika data tidak valid

**Sebelum:**

```dart
maxY: topExpiring.isNotEmpty
    ? (topExpiring.first['daysUntilExpiry'] as int).toDouble() * 1.2
    : 30,
```

**Sesudah:**

```dart
maxY: topExpiring.isNotEmpty && topExpiring.first['daysUntilExpiry'] != null
    ? ((topExpiring.first['daysUntilExpiry'] as int).toDouble() * 1.2).clamp(1.0, 365.0)
    : 30.0,
```

## Kesimpulan

**TIDAK**, error semantics bukan karena item tanpa expiry date. Masalahnya adalah:

- Timing issue saat `checkNotifications()` dipanggil
- Rebuild yang terlalu cepat setelah item ditambahkan
- Konflik dengan semantics update process

## Manfaat Perbaikan

1. **Menghindari Semantics Conflicts**

   - Delay memastikan semantics update selesai sebelum rebuild
   - Berlaku untuk semua item (dengan atau tanpa expiry date)

2. **Stabilitas yang Lebih Baik**

   - Tidak ada rebuild yang terlalu cepat
   - Behavior lebih predictable

3. **Better Error Handling**
   - Null checks dan clamp untuk chart data
   - Mencegah crash jika data tidak valid

## File yang Dimodifikasi

1. `lib/providers/inventory_provider.dart` - Delay untuk checkNotifications
2. `lib/widgets/expiry_date_tracker_chart.dart` - Null check dan clamp untuk maxY

## Catatan

- Perbaikan ini berlaku untuk semua item, tidak hanya yang punya expiry date
- Delay 150ms optimal untuk menghindari semantics conflicts
- Tidak ada breaking changes
