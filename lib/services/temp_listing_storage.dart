import 'dart:convert';

class TempListingStorage {
  static final TempListingStorage _instance = TempListingStorage._internal();
  factory TempListingStorage() => _instance;
  TempListingStorage._internal();

  final Map<String, Map<String, dynamic>> _tempListings = {};
  
  String storeTempListing(String listingType, Map<String, dynamic> listingData) {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}_${listingType}';
    _tempListings[tempId] = {
      'listingType': listingType,
      'data': listingData,
      'createdAt': DateTime.now().toIso8601String(),
    };
    print('TempListingStorage: Stored temporary listing with ID: $tempId');
    print('TempListingStorage: Current temp listings count: ${_tempListings.length}');
    return tempId;
  }

  /// Retrieve temporary listing data
  Map<String, dynamic>? getTempListing(String tempId) {
    final listing = _tempListings[tempId];
    if (listing != null) {
      print('TempListingStorage: Retrieved temporary listing with ID: $tempId');
    } else {
      print('TempListingStorage: Temporary listing not found with ID: $tempId');
    }
    return listing;
  }

  /// Remove temporary listing data after successful payment or failure
  void removeTempListing(String tempId) {
    final removed = _tempListings.remove(tempId);
    if (removed != null) {
      print('TempListingStorage: Removed temporary listing with ID: $tempId');
    } else {
      print('TempListingStorage: No temporary listing found to remove with ID: $tempId');
    }
    print('TempListingStorage: Current temp listings count: ${_tempListings.length}');
  }

  /// Get all temporary listings (for cleanup purposes)
  Map<String, Map<String, dynamic>> getAllTempListings() {
    return Map.from(_tempListings);
  }

  /// Clean up old temporary listings (older than 1 hour)
  void cleanupOldListings() {
    final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
    final initialCount = _tempListings.length;
    _tempListings.removeWhere((key, value) {
      final createdAt = DateTime.parse(value['createdAt']);
      return createdAt.isBefore(oneHourAgo);
    });
    final removedCount = initialCount - _tempListings.length;
    if (removedCount > 0) {
      print('TempListingStorage: Cleaned up $removedCount old temporary listings');
    }
  }
} 