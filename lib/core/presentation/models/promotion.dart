import 'package:equatable/equatable.dart';

/// Presentation-level model representing a promotion being shown in the UI.
class Promotion extends Equatable {
  const Promotion({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.address,
    required this.rating,
    required this.ratingCount,
    required this.originalPrice,
    required this.salePrice,
    required this.fromPrice,
    required this.promoPrice,
    required this.endsText,
    required this.offerDetails,
    required this.badgeLabel,
    required this.imageAsset,
    required this.description,
    required this.termsAndConditions,
  });

  final String id;
  final String title;
  final String subtitle;
  final String address;
  final double rating;
  final int ratingCount;
  final String originalPrice;
  final String salePrice;
  final String fromPrice;
  final String promoPrice;
  final String endsText;
  final String offerDetails;
  final String badgeLabel;
  final String imageAsset;
  final String description;
  final String termsAndConditions;

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        address,
        rating,
        ratingCount,
        originalPrice,
        salePrice,
        fromPrice,
        promoPrice,
        endsText,
        offerDetails,
        badgeLabel,
        imageAsset,
        description,
        termsAndConditions,
      ];
}


