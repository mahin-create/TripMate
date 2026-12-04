import '../models/inspiration_destination.dart';

class InspirationData {
  static const featured = InspirationDestination(
    name: 'Discover the beauty of Ooty',
    location: 'Tamil Nadu, India',
    description:
        'Escape into misty mountains, peaceful lakes and breathtaking landscapes.',
    image:
        'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=1200',
    category: 'Mountains',
    tag: "EDITOR'S PICK",
  );

  static const destinations = [
    InspirationDestination(
      name: 'Munnar',
      location: 'Kerala, India',
      description: 'Tea gardens and mist-covered mountains.',
      image:
          'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
      category: 'Nature',
      tag: 'PEACEFUL ESCAPE',
    ),
    InspirationDestination(
      name: 'Goa',
      location: 'Goa, India',
      description: 'Golden beaches and unforgettable sunsets.',
      image:
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
      category: 'Beach',
      tag: 'BEACH ESCAPE',
    ),
    InspirationDestination(
      name: 'Manali',
      location: 'Himachal Pradesh, India',
      description: 'Mountain adventures and spectacular valleys.',
      image:
          'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800',
      category: 'Adventure',
      tag: 'ADVENTURE',
    ),
    InspirationDestination(
      name: 'Jaipur',
      location: 'Rajasthan, India',
      description: 'Royal palaces and vibrant cultural experiences.',
      image:
          'https://images.unsplash.com/photo-1599661046827-dacff0c0f09a?w=800',
      category: 'Culture',
      tag: 'CULTURAL JOURNEY',
    ),
  ];

  static const moods = [
    'Beach escapes',
    'Mountain retreats',
    'Adventure',
    'Romantic',
    'Nature',
    'Culture',
  ];
}
