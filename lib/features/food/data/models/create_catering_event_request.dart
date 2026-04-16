/// Request model for creating a catering event
class CreateCateringEventRequest {
  const CreateCateringEventRequest({
    required this.cateringEventtypeId,
    required this.eventName,
    required this.userName,
    required this.address,
    required this.dateTime,
    required this.deliveryDate,
    required this.deliveryTime,
    required this.numberOfGuests,
    required this.cuisinePreference,
    required this.budgetPerPerson,
    this.specialInstructions,
    required this.eventMode,
    required this.receive,
    this.website,
    this.occasion,
    this.cuisineSelection,
    this.days,
    this.city,
    this.state,
    this.zip,
    this.country,
    this.minimumGuarante,
    this.mobile,
    this.email,
    this.isAgree,
  });

  final int cateringEventtypeId;
  final String eventName;
  final String userName;
  final String address;
  final String dateTime; // ISO 8601 format
  final String deliveryDate; // YYYY-MM-DD
  final String deliveryTime; // HH:mm
  final int numberOfGuests;
  final String cuisinePreference;
  final double budgetPerPerson;
  final String? specialInstructions;
  final String eventMode;
  final String receive;
  final String? website;
  final List<Map<String, dynamic>>? occasion;
  final List<Map<String, dynamic>>? cuisineSelection;
  final List<Map<String, dynamic>>? days;
  final int? city;
  final int? state;
  final String? zip;
  final int? country;
  final double? minimumGuarante;
  final String? mobile;
  final String? email;
  final bool? isAgree;

  Map<String, dynamic> toJson() {
    return {
      'Catering_Eventtype_id': cateringEventtypeId,
      'EventName': eventName,
      'userName': userName,
      'address': address,
      'DateTime': dateTime,
      'DeliveryDate': deliveryDate,
      'DeliveryTime': deliveryTime,
      'NumberOfGuests': numberOfGuests,
      'CuisinePreference': cuisinePreference,
      'BudgetPerPerson': budgetPerPerson,
      if (specialInstructions != null)
        'SpecialInstructions': specialInstructions,
      'EventMode': eventMode,
      'Receive': receive,
      if (website != null) 'website': website,
      if (occasion != null) 'Occasion': occasion,
      if (cuisineSelection != null) 'CuisineSelection': cuisineSelection,
      if (days != null) 'Days': days,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (zip != null) 'zip': zip,
      if (country != null) 'country': country,
      if (minimumGuarante != null) 'minimumGuarante': minimumGuarante,
      if (mobile != null) 'mobile': mobile,
      if (email != null) 'Email': email,
      if (isAgree != null) 'IsAgree': isAgree,
    };
  }
}

