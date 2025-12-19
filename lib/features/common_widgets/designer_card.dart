import 'package:flutter/material.dart';

import '../matches/models/designer.dart';
import 'smart_button.dart';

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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(designer.name, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded,
                              color: theme.colorScheme.secondary,
                              size: 20),
                          const SizedBox(width: 4),
                          Text(designer.rating.toStringAsFixed(1)),
                        ],
                      ),
                      Text(designer.city,
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: theme.colorScheme.outline),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: designer.tags
                        .map((tag) => Chip(
                              label: Text(tag),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              backgroundColor: theme.colorScheme.secondaryContainer,
                              labelStyle: TextStyle(color: theme.colorScheme.onSecondaryContainer),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    designer.bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SmartButton(
                          variant: SmartButtonVariant.outlined,
                          onPressed: onSeeMore,
                          child: const Text('See More'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SmartButton(
                          variant: SmartButtonVariant.filled,
                          onPressed: onContact,
                          child: const Text('Contact Now'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

