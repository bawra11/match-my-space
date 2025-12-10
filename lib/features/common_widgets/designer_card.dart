import 'package:flutter/material.dart';

import '../matches/models/designer.dart';

class DesignerCard extends StatelessWidget {
  const DesignerCard({
    super.key,
    required this.designer,
    this.onSeeMore,
    this.onContact,
  });

  final Designer designer;
  final VoidCallback? onSeeMore;
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.network(
              designer.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: Icon(Icons.image)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(designer.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star_rounded,
                        color: theme.colorScheme.secondary),
                    const SizedBox(width: 4),
                    Text(designer.rating.toStringAsFixed(1)),
                    const Spacer(),
                    Text(designer.city,
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: theme.colorScheme.outline)),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: designer.tags
                      .map((tag) => Chip(
                            label: Text(tag),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  designer.bio,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: onSeeMore,
                      child: const Text('See More'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: onContact,
                      child: const Text('Contact Now'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

