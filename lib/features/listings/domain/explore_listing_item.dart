import 'package:material_ui/material_ui.dart';

import '../../../core/utils/url_utils.dart';

/// Unified category enum representing the 4 marketplace modules on FindBookStay.
enum ExploreListingType {
  home,
  stay,
  turf,
  property,
}

/// Normalized listing summary used across the Home / Explore feed,
/// Featured carousel, and Quick-View bottom sheet.
class ExploreListingItem {
  final String id;
  final ExploreListingType type;
  final String title;
  final String description;
  final num price;
  final String? priceUnit;
  final String subTypeLabel;
  final String featuredImageUrl;
  final List<String> galleryUrls;
  final String address;
  final String area;
  final String city;
  final List<String> amenities;
  final String? contactPhone;
  final String? whatsappNumber;
  final bool isFeatured;
  final bool isVerified;
  final double? rating;
  final int? bedrooms;
  final int? bathrooms;
  final num? sizeSqFt;
  final int? maxGuests;
  final int? bedCount;
  final int? slotDurationMinutes;
  final bool? hasFloodlights;
  final DateTime? createdAt;

  const ExploreListingItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.price,
    this.priceUnit,
    required this.subTypeLabel,
    required this.featuredImageUrl,
    this.galleryUrls = const [],
    required this.address,
    required this.area,
    required this.city,
    this.amenities = const [],
    this.contactPhone,
    this.whatsappNumber,
    this.isFeatured = false,
    this.isVerified = false,
    this.rating,
    this.bedrooms,
    this.bathrooms,
    this.sizeSqFt,
    this.maxGuests,
    this.bedCount,
    this.slotDurationMinutes,
    this.hasFloodlights,
    this.createdAt,
  });

  /// Formatted "Area, City" subtitle.
  String get locationLabel {
    final parts = [
      if (area.trim().isNotEmpty) area.trim(),
      if (city.trim().isNotEmpty) city.trim(),
    ];
    if (parts.isNotEmpty) return parts.join(', ');
    return address.trim().isNotEmpty ? address.trim() : 'Bangladesh';
  }

  /// Category badge color accent.
  Color get accentColor => switch (type) {
        ExploreListingType.home => const Color(0xFF10B981),
        ExploreListingType.stay => const Color(0xFFF59E0B),
        ExploreListingType.turf => const Color(0xFF14B8A6),
        ExploreListingType.property => const Color(0xFF0EA5E9),
      };

  /// Category fallback icon when no image is available.
  IconData get categoryIcon => switch (type) {
        ExploreListingType.home => Icons.home_work_rounded,
        ExploreListingType.stay => Icons.hotel_rounded,
        ExploreListingType.turf => Icons.sports_soccer_rounded,
        ExploreListingType.property => Icons.real_estate_agent_rounded,
      };

  /// Parses raw JSON returned by `/homes`, `/stays`, `/turfs`, or `/properties`.
  factory ExploreListingItem.fromJson(
    Map<String, dynamic> json,
    ExploreListingType type,
  ) {
    final loc = json['location'] is Map<String, dynamic>
        ? json['location'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawGallery = json['images'] is List ? json['images'] as List : const [];
    final gallery = UrlUtils.resolveUrlList(rawGallery);

    final rawFeatured = json['featuredImage']?.toString();
    final featured = UrlUtils.resolveUrl(
      (rawFeatured != null && rawFeatured.trim().isNotEmpty)
          ? rawFeatured
          : (gallery.isNotEmpty ? gallery.first : ''),
    );

    final rawAmenities =
        json['amenities'] is List ? json['amenities'] as List : const [];

    final rawSubType = switch (type) {
      ExploreListingType.home => json['subCategory']?.toString() ?? 'RENTAL',
      ExploreListingType.stay => json['stayType']?.toString() ?? 'STAY',
      ExploreListingType.turf => json['sportType']?.toString() ?? 'TURF',
      ExploreListingType.property =>
        json['propertyType']?.toString() ?? 'PROPERTY',
    };

    return ExploreListingItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      type: type,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] is num)
          ? json['price'] as num
          : (num.tryParse(json['price']?.toString() ?? '') ?? 0),
      priceUnit: json['priceUnit']?.toString(),
      subTypeLabel: _humanizeEnum(rawSubType),
      featuredImageUrl: featured,
      galleryUrls: gallery,
      address: (loc['address'] ?? '').toString(),
      area: (loc['area'] ?? '').toString(),
      city: (loc['city'] ?? '').toString(),
      amenities: rawAmenities.map((e) => e.toString()).toList(),
      contactPhone: json['contactPhone']?.toString(),
      whatsappNumber: json['whatsappNumber']?.toString(),
      isFeatured: json['isFeatured'] == true,
      isVerified: json['isVerified'] == true,
      rating: _toDouble(json['averageRating'] ?? json['rating']),
      bedrooms: _toInt(json['bedrooms']),
      bathrooms: _toInt(json['bathrooms']),
      sizeSqFt: _toNum(json['sizeSqFt'] ?? json['flatSizeSqFt']),
      maxGuests: _toInt(json['maxGuests']),
      bedCount: _toInt(json['bedCount']),
      slotDurationMinutes: _toInt(json['slotDurationMinutes']),
      hasFloodlights: json['hasFloodlights'] as bool?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static num? _toNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static String _humanizeEnum(String raw) {
    final cleaned = raw.trim().replaceAll('_', ' ');
    if (cleaned.isEmpty) return '';
    return cleaned
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}
