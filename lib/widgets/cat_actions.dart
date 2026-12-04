import 'package:flutter/material.dart';

class CatActions extends StatelessWidget {
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final bool disabled;

  const CatActions({
    super.key,
    required this.onLike,
    required this.onDislike,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Semantics(
          identifier: 'dislike_button',
          child: IconButton(
            onPressed: disabled ? null : onDislike,
            icon: const Icon(Icons.close),
            color: Colors.grey.shade700,
            iconSize: 35,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              fixedSize: const Size(68, 68),
            ),
          ),
        ),
        const SizedBox(width: 35),
        Semantics(
          identifier: 'like_button',
          child: IconButton(
            onPressed: disabled ? null : onLike,
            icon: const Icon(Icons.favorite),
            color: Colors.white,
            iconSize: 35,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFFF647C),
              fixedSize: const Size(78, 78),
            ),
          ),
        ),
      ],
    );
  }
}
