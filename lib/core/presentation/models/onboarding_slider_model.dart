/// Model for onboarding slider from API
class OnboardingSliderModel {
  const OnboardingSliderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.status,
    this.sliderId,
  });

  final String id;
  final String title;
  final String description;
  final String image;
  final bool status;
  final int? sliderId;

  factory OnboardingSliderModel.fromJson(Map<String, dynamic> json) {
    return OnboardingSliderModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: json['image'] as String? ?? '',
      status: json['Status'] as bool? ?? true,
      sliderId: json['slider_id'] as int?,
    );
  }
}
