import '../../domain/entities/catering_event.dart';

/// Model for catering event data from API
class CateringEventModel extends CateringEvent {
  const CateringEventModel({
    required super.id,
    required super.eventName,
    required super.userName,
    required super.address,
    required super.numberOfGuests,
    required super.cuisinePreference,
    required super.budgetPerPerson,
    required super.eventMode,
    super.specialInstructions,
    super.minimumGuarantee,
  });

  factory CateringEventModel.fromJson(Map<String, dynamic> json) {
    return CateringEventModel(
      id: json['_id'] as String? ?? '',
      eventName: json['EventName'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      address: json['address'] as String? ?? '',
      numberOfGuests: json['NumberOfGuests'] as int? ?? 0,
      cuisinePreference: json['CuisinePreference'] as String? ?? '',
      budgetPerPerson: (json['BudgetPerPerson'] as num?)?.toDouble() ?? 0.0,
      eventMode: json['EventMode'] as String? ?? '',
      specialInstructions: json['SpecialInstructions'] as String?,
      minimumGuarantee: (json['minimumGuarante'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'EventName': eventName,
      'userName': userName,
      'address': address,
      'NumberOfGuests': numberOfGuests,
      'CuisinePreference': cuisinePreference,
      'BudgetPerPerson': budgetPerPerson,
      'EventMode': eventMode,
      if (specialInstructions != null)
        'SpecialInstructions': specialInstructions,
      if (minimumGuarantee != null) 'minimumGuarante': minimumGuarantee,
    };
  }

  CateringEvent toEntity() {
    return CateringEvent(
      id: id,
      eventName: eventName,
      userName: userName,
      address: address,
      numberOfGuests: numberOfGuests,
      cuisinePreference: cuisinePreference,
      budgetPerPerson: budgetPerPerson,
      eventMode: eventMode,
      specialInstructions: specialInstructions,
      minimumGuarantee: minimumGuarantee,
    );
  }
}
