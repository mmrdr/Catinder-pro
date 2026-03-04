import 'package:cat_tinder/domain/models/favorite_cat.dart';
import 'package:cat_tinder/domain/repositories/i_favorites_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LikesCounterBadge extends StatelessWidget {
  const LikesCounterBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<IFavoritesRepository>();

    return ValueListenableBuilder<Box<FavoriteCat>>(
      valueListenable: repo.listenable,
      builder: (context, box, _) {
        final count = box.length;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: Container(
            key: ValueKey<int>(count),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.redAccent.withAlpha(100),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: Colors.redAccent.withAlpha(155)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
