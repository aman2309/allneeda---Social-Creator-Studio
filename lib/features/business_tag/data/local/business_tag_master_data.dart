import '../../domain/entities/business_tag.dart';
import '../models/business_tag_model.dart';

/// Canonical in-app business tags grouped by category.
class BusinessTagMasterData {
  BusinessTagMasterData._();

  static const Map<String, List<String>> _tagsByCategory = {
    'Food & Restaurants': [
      'Restaurant',
      'Cafe',
      'Fast Food',
      'Bakery',
      'Desserts',
      'Cloud Kitchen',
      'Fine Dining',
      'Catering',
      'Juice Bar',
      'Tea Shop',
    ],
    'Fashion': [
      'Clothing Store',
      'Boutique',
      'Menswear',
      'Womenswear',
      'Kids Fashion',
      'Footwear',
      'Accessories',
      'Luxury Fashion',
      'Streetwear',
      'Tailoring',
    ],
    'Beauty': [
      'Beauty Salon',
      'Barbershop',
      'Spa',
      'Nail Studio',
      'Skincare',
      'Makeup Artist',
      'Perfume Store',
      'Cosmetics',
      'Haircare',
      'Aesthetic Clinic',
    ],
    'Health': [
      'Clinic',
      'Hospital',
      'Pharmacy',
      'Dental Care',
      'Physiotherapy',
      'Mental Health',
      'Nutritionist',
      'Fitness Coaching',
      'Medical Lab',
      'Wellness Center',
    ],
    'Education': [
      'School',
      'College',
      'Tuition Center',
      'Online Courses',
      'Language Institute',
      'Skill Training',
      'Coaching Center',
      'Music School',
      'Coding Academy',
      'Exam Preparation',
    ],
    'Technology': [
      'IT Services',
      'Software Company',
      'App Development',
      'Web Development',
      'Cybersecurity',
      'Digital Agency',
      'SaaS',
      'Tech Support',
      'Computer Repair',
      'Electronics Store',
    ],
    'Real Estate': [
      'Property Dealer',
      'Real Estate Agency',
      'Property Rental',
      'Commercial Property',
      'Property Management',
      'Interior Design',
      'Construction',
      'Home Inspection',
      'Land Sales',
      'Mortgage Consultant',
    ],
    'Finance': [
      'Accounting',
      'Tax Consultant',
      'Insurance',
      'Investment Advisor',
      'Loan Services',
      'Fintech',
      'Wealth Management',
      'Bookkeeping',
      'Auditing',
      'Financial Planning',
    ],
    'Travel': [
      'Travel Agency',
      'Tour Operator',
      'Hotel',
      'Homestay',
      'Visa Services',
      'Car Rental',
      'Adventure Travel',
      'Pilgrimage Travel',
      'Cruise Booking',
      'Airport Transfer',
    ],
    'Shopping': [
      'Supermarket',
      'Grocery Store',
      'Department Store',
      'Home Decor',
      'Furniture Store',
      'Jewelry Store',
      'Gift Shop',
      'Toy Store',
      'Mobile Store',
      'Hardware Store',
    ],
    'Online Businesses': [
      'E-commerce',
      'Dropshipping',
      'Affiliate Marketing',
      'Content Creator',
      'Digital Products',
      'Online Coaching',
      'Freelance Services',
      'Subscription Box',
      'Marketplace Seller',
      'Social Commerce',
    ],
    'Sports': [
      'Gym',
      'Sports Club',
      'Personal Trainer',
      'Yoga Studio',
      'Martial Arts',
      'Sports Equipment',
      'Swimming Academy',
      'Cricket Academy',
      'Football Academy',
      'Dance Fitness',
    ],
    'Pets': [
      'Pet Store',
      'Pet Grooming',
      'Veterinary Clinic',
      'Pet Boarding',
      'Pet Training',
      'Pet Food',
      'Pet Accessories',
      'Pet Adoption',
      'Aquarium Store',
      'Exotic Pets',
    ],
    'Professional Services': [
      'Law Firm',
      'Consulting',
      'Architecture',
      'Photography',
      'Event Planning',
      'Printing Services',
      'Logistics',
      'HR Services',
      'Translation Services',
      'Security Services',
    ],
    'Event Tags': [
      'Grand Opening',
      'Sale',
      'Limited Offer',
      'New Arrival',
      'Seasonal Promotion',
      'Workshop',
      'Live Event',
      'Festival Offer',
      'Giveaway',
      'Collaboration',
    ],
    'General Business Tags': [
      'Verified Business',
      'Local Business',
      'New Business',
      'Trending',
      'Top Rated',
      'Family Friendly',
      'Women Owned',
      'Eco Friendly',
      'Premium Service',
      '24x7 Service',
    ],
  };

  static final List<BusinessTagModel> allTags = _buildAllTags();

  static final Set<String> _masterTagNames = allTags
      .map((tag) => tag.name.trim().toLowerCase())
      .toSet();

  /// Whether this tag should be sent to the API as a name string (not an id).
  static bool sendsNameToApi(BusinessTag tag) {
    if (tag.isStatic) return true;
    final name = tag.name.trim().toLowerCase();
    return name.isNotEmpty && _masterTagNames.contains(name);
  }

  static List<BusinessTagModel> _buildAllTags() {
    final tags = <BusinessTagModel>[];
    var id = 1;
    _tagsByCategory.forEach((category, names) {
      for (final name in names) {
        tags.add(
          BusinessTagModel(
            id: id++,
            name: name,
            title: category,
            category: category,
            slug: name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'),
            status: true,
            isStatic: true,
          ),
        );
      }
    });
    return List<BusinessTagModel>.unmodifiable(tags);
  }
}
