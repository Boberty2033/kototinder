import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/cat.dart';

class CatCard extends StatefulWidget {
  final Cat cat;
  final VoidCallback onTap;
  final ValueChanged<bool> onSwipe;

  const CatCard({
    super.key,
    required this.cat,
    required this.onTap,
    required this.onSwipe,
  });

  @override
  State<CatCard> createState() => _CatCardState();
}

class _CatCardState extends State<CatCard> {
  double _dragDistance = 0;

  static const double _swipeThreshold = 70;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'cat_card',
      child: GestureDetector(
        onTap: widget.onTap,
        onHorizontalDragStart: (_) {
          _dragDistance = 0;
        },
        onHorizontalDragUpdate: (details) {
          _dragDistance += details.delta.dx;
        },
        onHorizontalDragEnd: (_) {
          if (_dragDistance >= _swipeThreshold) {
            widget.onSwipe(true);
          } else if (_dragDistance <= -_swipeThreshold) {
            widget.onSwipe(false);
          }

          _dragDistance = 0;
        },
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CachedNetworkImage(
                  imageUrl: widget.cat.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.cat.breed.name,
                      key: const ValueKey('cat_breed_name'),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.cat.breed.origin,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Нажми на фото, чтобы узнать больше',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
