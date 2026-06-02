/// Entity representing a catering event
class CateringEvent {
  const CateringEvent({
    required this.id,
    required this.eventName,
    required this.userName,
    required this.address,
    required this.numberOfGuests,
    required this.cuisinePreference,
    required this.budgetPerPerson,
    required this.eventMode,
    this.specialInstructions,
    this.minimumGuarantee,
  });

  final String id;
  final String eventName;
  final String userName;
  final String address;
  final int numberOfGuests;
  final String cuisinePreference;
  final double budgetPerPerson;
  final String eventMode;
  final String? specialInstructions;
  final double? minimumGuarantee;
}
