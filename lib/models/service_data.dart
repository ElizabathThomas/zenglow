class ServiceData {
  static const Map<String, List<String>> services = {
    'Hair Services': [
      'Haircut',
      'Hair Styling',
      'Hair Wash & Blow Dry',
      'Hair Spa',
      'Hair Coloring',
      'Hair Highlights / Balayage',
      'Hair Smoothening',
      'Hair Straightening',
      'Hair Curling',
      'Hair Fall Treatment',
      'Anti-Dandruff Treatment',
    ],
    'Facial & Skin Care Services': [
      'Basic Facial',
      'Clean-Up Facial',
      'Anti-Aging Facial',
      'Acne Treatment Facial',
      'Sensitive Skin Facial',
      'Gold / Diamond Facial',
      'Hydrating Facial',
      'Skin Brightening Treatment',
    ],
    'Spa & Relaxation Services': [
      'Full Body Spa',
      'Head Massage',
      'Foot Reflexology',
      'Body Polishing',
      'Aromatherapy',
      'Stress Relief Therapy',
    ],
    'Grooming Services': [
      'Beard Trim',
      'Beard Styling',
      'Shaving',
      'Eyebrow Shaping',
      'Upper Lip / Face Threading',
      'Nose & Ear Grooming',
    ],
    'Makeup & Styling Services': [
      'Party Makeup',
      'Bridal Makeup',
      'Engagement Makeup',
      'Photoshoot Makeup',
      'Hairstyling for Events',
      'Saree Draping',
    ],
    'Nail & Hand Care Services': [
      'Manicure',
      'Pedicure',
      'Gel Nails',
      'Nail Art',
      'Nail Extension',
    ],
    'Special & Premium Services': [
      'Express Services (15–20 mins)',
      'Organic / Herbal Treatments',
      'Customized Service Packages',
      'Subscription-Based Salon Care',
      'Pre-Service Digital Consultation',
      'Wellness Therapy Programs',
    ],
  };

  static const Map<String, double> prices = {
    // Hair
    'Haircut': 500,
    'Hair Styling': 800,
    'Hair Wash & Blow Dry': 1200,
    'Hair Spa': 2500,
    'Hair Coloring': 3000,
    'Hair Highlights / Balayage': 4500,
    'Hair Smoothening': 5000,
    'Hair Straightening': 6000,
    'Hair Curling': 1500,
    'Hair Fall Treatment': 2000,
    'Anti-Dandruff Treatment': 1800,
    // Facial
    'Basic Facial': 1500,
    'Clean-Up Facial': 1200,
    'Anti-Aging Facial': 3000,
    'Acne Treatment Facial': 2500,
    'Sensitive Skin Facial': 2800,
    'Gold / Diamond Facial': 4000,
    'Hydrating Facial': 2200,
    'Skin Brightening Treatment': 3500,
    // Spa
    'Full Body Spa': 4500,
    'Head Massage': 800,
    'Foot Reflexology': 1200,
    'Body Polishing': 3500,
    'Aromatherapy': 4000,
    'Stress Relief Therapy': 3000,
    // Grooming
    'Beard Trim': 300,
    'Beard Styling': 500,
    'Shaving': 400,
    'Eyebrow Shaping': 200,
    'Upper Lip / Face Threading': 150,
    'Nose & Ear Grooming': 250,
    // Makeup
    'Party Makeup': 5000,
    'Bridal Makeup': 15000,
    'Engagement Makeup': 10000,
    'Photoshoot Makeup': 8000,
    'Hairstyling for Events': 3000,
    'Saree Draping': 2000,
    // Nail
    'Manicure': 1000,
    'Pedicure': 1200,
    'Gel Nails': 1800,
    'Nail Art': 1500,
    'Nail Extension': 2500,
    // Special
    'Express Services (15–20 mins)': 800,
    'Organic / Herbal Treatments': 2500,
    'Customized Service Packages': 5000,
    'Subscription-Based Salon Care': 10000,
    'Pre-Service Digital Consultation': 500,
    'Wellness Therapy Programs': 6000,
  };

  static const Map<String, int> serviceDurations = {
    // Hair Services
    'Hair Styling': 45,
    'Hair Wash & Blow Dry': 40,
    'Hair Spa': 60,
    'Hair Coloring': 120, // 2 hours
    'Hair Highlights / Balayage': 180, // 3 hours
    'Hair Smoothening': 210, // 3.5 hours
    'Hair Straightening': 240, // 4 hours
    'Hair Curling': 60,
    'Hair Fall Treatment': 60,
    'Anti-Dandruff Treatment': 45,

    // Facial & Skin Care
    'Basic Facial': 60,
    'Clean-Up Facial': 45,
    'Anti-Aging Facial': 75,
    'Acne Treatment Facial': 60,
    'Sensitive Skin Facial': 60,
    'Gold / Diamond Facial': 75,
    'Hydrating Facial': 60,
    'Skin Brightening Treatment': 60,

    // Spa & Relaxation
    'Full Body Spa': 90,
    'Head Massage': 30,
    'Foot Reflexology': 45,
    'Body Polishing': 75,
    'Aromatherapy': 60,
    'Stress Relief Therapy': 90,

    // Grooming
    'Beard Trim': 20,
    'Beard Styling': 30,
    'Shaving': 20,
    'Eyebrow Shaping': 15,
    'Upper Lip / Face Threading': 20,
    'Nose & Ear Grooming': 15,

    // Makeup & Styling
    'Party Makeup': 60,
    'Bridal Makeup': 180, // 3 hours
    'Engagement Makeup': 120, // 2 hours
    'Photoshoot Makeup': 90,
    'Hairstyling for Events': 60,
    'Saree Draping': 30,

    // Nail & Hand Care
    'Manicure': 45,
    'Pedicure': 60,
    'Gel Nails': 75,
    'Nail Art': 60,
    'Nail Extension': 120, // 2 hours
    // Special & Premium
    'Express Services (15–20 mins)': 20,
    'Organic / Herbal Treatments': 90,
    'Customized Service Packages': 120,
    'Subscription-Based Salon Care': 60, // Default base
    'Pre-Service Digital Consultation': 15,
    'Wellness Therapy Programs': 120,
  };

  static double getPrice(String subService) {
    return prices[subService] ?? 1000.0;
  }

  static int getDuration(String subService) {
    return serviceDurations[subService] ?? 60; // Default 60 mins
  }
}
