import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/designer.dart';

final matchProvider = Provider<List<Designer>>((ref) {
  return _demoDesigners;
});

final designerByIdProvider =
    Provider.family<Designer?, String>((ref, id) {
  return _demoDesigners.firstWhere(
    (d) => d.id == id,
    orElse: () => _demoDesigners.first,
  );
});

const _demoDesigners = [
  Designer(
    id: '1',
    name: 'Ava Sharma',
    imageUrl:
        'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=900&q=60',
    tags: ['Modern', 'Minimal', '3D Renders'],
    rating: 4.8,
    bio: 'Mumbai-based designer specializing in clean, contemporary spaces.',
    city: 'Mumbai',
  ),
  Designer(
    id: '2',
    name: 'Ryan Kapoor',
    imageUrl:
        'https://images.unsplash.com/photo-1521791136064-7986c2920216?auto=format&fit=crop&w=900&q=60',
    tags: ['Luxury', 'Classic', 'Villas'],
    rating: 4.7,
    bio: 'Luxury villa expert with turnkey project experience.',
    city: 'Bengaluru',
  ),
  Designer(
    id: '3',
    name: 'Meera Nair',
    imageUrl:
        'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=900&q=60',
    tags: ['Boho', 'Eclectic', 'Sustainable'],
    rating: 4.9,
    bio: 'Bohemian, sustainable interiors with artisanal craftsmanship.',
    city: 'Goa',
  ),
];

