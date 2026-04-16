import 'package:flutter/material.dart';

/// Food Truck Wizard Models
/// Contains all enums and data classes for the food truck booking flow

enum FoodTruckOccasionType { oneTime, recurring }

enum FoodTruckOccasionTypeSelection {
  universityOrCollege,
  healthcareFacility,
  businessParkOrCenter,
  individualBusiness,
  other,
}

enum FoodTruckWeddingAnswer { yes, no }

enum FoodTruckCuisineCategory {
  selectAll,
  asian,
  bbq,
  beverages,
  breakfast,
  burgers,
  dessert,
  healthy,
  mediterranean,
  pizza,
  sandwiches,
  tacos,
  other,
}

enum FoodTruckMealType { lunch, breakfast, dessert, dinner }

enum FoodTruckDishType { main, side, drink, dessert }

enum FoodTruckAddOnSelection { hourlyStaff, customPackage }

enum FoodTruckServiceType { catering, vending }

enum FoodTruckMenuOption {
  // Food
  pizza,
  burgers,
  sandwich,
  pasta,
  bbq,
  grilled,
  noodles,
  wraps,
  tacos,
  // Dessert
  cakes,
  pastries,
  iceCream,
  cheesecake,
  puddings,
  donuts,
  waffles,
  tiramisu,
  cookies,
  // Drinks
  softDrink,
  coffee,
  tea,
  cocktail,
  lassi,
  icedTea,
  mocktails,
}

/// Data class that holds all the state for the food truck booking wizard
class FoodTruckWizardData {
  const FoodTruckWizardData({
    this.serviceType = FoodTruckServiceType.catering,
    this.occasion = FoodTruckOccasionType.oneTime,
    this.weddingAnswer = FoodTruckWeddingAnswer.yes,
    Set<FoodTruckCuisineCategory>? selectedCuisines,
    Set<FoodTruckMealType>? selectedMeals,
    Set<FoodTruckDishType>? selectedDishes,
    Set<FoodTruckMenuOption>? selectedMenuOptions,
    this.guestCount,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.isSingleDay = false,
    this.serviceFrequency,
    this.address,
    this.city,
    this.state,
    this.zipCode,
    this.country,
    this.budgetAmount,
    this.contactName,
    this.contactEmail,
    this.phoneNumber,
    this.phoneCountryCode = '+1',
    this.consentAccepted = false,
    this.contactSubmitted = false,
    this.selectedAddOn,
    this.includeInvoices = false,
    this.includeConsultation = false,
    this.eventName,
    this.website,
    this.occasionTypeSelection,
  }) : selectedCuisines =
           selectedCuisines ?? const <FoodTruckCuisineCategory>{},
       selectedMeals = selectedMeals ?? const <FoodTruckMealType>{},
       selectedDishes = selectedDishes ?? const <FoodTruckDishType>{},
       selectedMenuOptions =
           selectedMenuOptions ?? const <FoodTruckMenuOption>{};

  final FoodTruckServiceType serviceType;
  final FoodTruckOccasionType occasion;
  final FoodTruckWeddingAnswer weddingAnswer;
  final Set<FoodTruckCuisineCategory> selectedCuisines;
  final Set<FoodTruckMealType> selectedMeals;
  final Set<FoodTruckDishType> selectedDishes;
  final Set<FoodTruckMenuOption> selectedMenuOptions;
  final String? guestCount;
  final DateTime? startDate;
  final DateTime? endDate;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final bool isSingleDay;
  final String? serviceFrequency;
  final String? address;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? country;
  final String? budgetAmount;
  final String? contactName;
  final String? contactEmail;
  final String? phoneNumber;
  final String phoneCountryCode;
  final bool consentAccepted;
  final bool contactSubmitted;
  final FoodTruckAddOnSelection? selectedAddOn;
  final bool includeInvoices;
  final bool includeConsultation;
  final String? eventName;
  final String? website;
  final FoodTruckOccasionTypeSelection? occasionTypeSelection;

  FoodTruckWizardData copyWith({
    FoodTruckServiceType? serviceType,
    FoodTruckOccasionType? occasion,
    FoodTruckWeddingAnswer? weddingAnswer,
    Set<FoodTruckCuisineCategory>? selectedCuisines,
    Set<FoodTruckMealType>? selectedMeals,
    Set<FoodTruckDishType>? selectedDishes,
    Set<FoodTruckMenuOption>? selectedMenuOptions,
    String? guestCount,
    DateTime? startDate,
    DateTime? endDate,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? isSingleDay,
    String? serviceFrequency,
    String? address,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    String? budgetAmount,
    String? contactName,
    String? contactEmail,
    String? phoneNumber,
    String? phoneCountryCode,
    bool? consentAccepted,
    bool? contactSubmitted,
    FoodTruckAddOnSelection? selectedAddOn,
    bool? includeInvoices,
    bool? includeConsultation,
    String? eventName,
    String? website,
    FoodTruckOccasionTypeSelection? occasionTypeSelection,
  }) {
    return FoodTruckWizardData(
      serviceType: serviceType ?? this.serviceType,
      occasion: occasion ?? this.occasion,
      weddingAnswer: weddingAnswer ?? this.weddingAnswer,
      selectedCuisines: selectedCuisines ?? this.selectedCuisines,
      selectedMeals: selectedMeals ?? this.selectedMeals,
      selectedDishes: selectedDishes ?? this.selectedDishes,
      selectedMenuOptions: selectedMenuOptions ?? this.selectedMenuOptions,
      guestCount: guestCount ?? this.guestCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isSingleDay: isSingleDay ?? this.isSingleDay,
      serviceFrequency: serviceFrequency ?? this.serviceFrequency,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      contactName: contactName ?? this.contactName,
      contactEmail: contactEmail ?? this.contactEmail,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
      consentAccepted: consentAccepted ?? this.consentAccepted,
      contactSubmitted: contactSubmitted ?? this.contactSubmitted,
      selectedAddOn: selectedAddOn ?? this.selectedAddOn,
      includeInvoices: includeInvoices ?? this.includeInvoices,
      includeConsultation: includeConsultation ?? this.includeConsultation,
      eventName: eventName ?? this.eventName,
      website: website ?? this.website,
      occasionTypeSelection:
          occasionTypeSelection ?? this.occasionTypeSelection,
    );
  }
}

