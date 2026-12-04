import '../models/explore_destination.dart';

class DestinationImageData {
  static const Map<String, String> categoryImages = {
    'temple':
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=1600&q=90',
    'mountain':
        'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=1600&q=90',
    'ocean':
        'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1600&q=90',
    'waterfall':
        'https://images.unsplash.com/photo-1432405973618-c60b2d2c?auto=format&fit=crop&w=1600&q=90',
    'wildlife':
        'https://images.unsplash.com/photo-1549366021-9f761d450615?auto=format&fit=crop&w=1600&q=90',
    'photography':
        'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=1600&q=90',
    'nature':
        'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=1600&q=90',
  };

  static String imageForPrompt(String prompt) {
    final text = prompt.toLowerCase();

    if (_containsAny(text, [
      'temple',
      'spiritual',
      'pilgrimage',
      'religious',
      'holy place',
    ])) {
      return categoryImages['temple']!;
    }

    if (_containsAny(text, ['mountain', 'hill', 'hiking', 'trekking'])) {
      return categoryImages['mountain']!;
    }

    if (_containsAny(text, ['beach', 'ocean', 'sea', 'coastal'])) {
      return categoryImages['ocean']!;
    }

    if (text.contains('waterfall')) {
      return categoryImages['waterfall']!;
    }

    if (_containsAny(text, ['wildlife', 'safari', 'animals', 'forest'])) {
      return categoryImages['wildlife']!;
    }

    if (_containsAny(text, ['photography', 'photogenic', 'scenic'])) {
      return categoryImages['photography']!;
    }

    return categoryImages['nature']!;
  }

  static String imageFor(ExploreDestination destination) {
    final text = [
      destination.name,
      destination.description,
      destination.destinationType.join(' '),
      destination.attractions.join(' '),
    ].join(' ').toLowerCase();

    return imageForPrompt(text);
  }

  static bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }
}
