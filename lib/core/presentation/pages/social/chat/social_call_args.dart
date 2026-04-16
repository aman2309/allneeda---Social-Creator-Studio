class SocialCallPageArgs {
  const SocialCallPageArgs({
    required this.contactName,
    this.phoneNumber,
    this.avatarAsset,
    this.backgroundAsset,
  });

  final String contactName;
  final String? phoneNumber;
  final String? avatarAsset;
  final String? backgroundAsset;
}

