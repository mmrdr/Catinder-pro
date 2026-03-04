import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cat_tinder/domain/models/cat.dart';
import 'package:cat_tinder/presentation/breed/breed_detail_page.dart';
import 'package:cat_tinder/presentation/widgets/likes_count_widget.dart';
import 'package:cat_tinder/presentation/swipe/swipe_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:provider/provider.dart';

class SwipePage extends StatefulWidget {
  const SwipePage({super.key});

  @override
  State<SwipePage> createState() => _SwipePageState();
}

class _SwipePageState extends State<SwipePage> {
  final CardSwiperController _controller = CardSwiperController();
  StreamSubscription? _errorSubscription;

  @override
  void initState() {
    _errorSubscription = context.read<SwipeViewModel>().errorStream.listen((
      errorMessage,
    ) {
      if (!mounted) return;
      _showErrorAlert(context, errorMessage);
    });
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _errorSubscription?.cancel();
    super.dispose();
  }

  void _showErrorAlert(BuildContext context, String message) {
    showAdaptiveDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SwipeViewModel>();
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department, color: Colors.deepOrange[400]),
            const SizedBox(width: 4),
            const Text(
              'CatTinder',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(child: LikesCounterBadge()),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: viewModel.isLoading && viewModel.cache.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : viewModel.cache.isEmpty
                      ? _buildEmptyState(viewModel)
                      : _buildCardStack(viewModel),
            ),
            if (viewModel.cache.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: _buildActionButtons(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardStack(SwipeViewModel viewModel) {
    return CardSwiper(
      controller: _controller,
      cardsCount: viewModel.cache.length,
      numberOfCardsDisplayed: 3,
      backCardOffset: const Offset(0, 40),
      padding: const EdgeInsets.all(16.0),
      onEnd: () => viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : null,
      onSwipe: (previousIndex, currentIndex, direction) {
        final isLike = direction == CardSwiperDirection.right;
        context.read<SwipeViewModel>().onSwipe(previousIndex, isLike: isLike);
        return true;
      },
      cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
        return _SwipeCard(cat: viewModel.cache[index]);
      },
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ActionButton(
          icon: Icons.close,
          color: Colors.redAccent,
          size: 60,
          onTap: () => _controller.swipe(CardSwiperDirection.left),
        ),
        const SizedBox(width: 30),
        _ActionButton(
          icon: Icons.favorite,
          color: Colors.greenAccent[700] ?? Colors.green,
          size: 70,
          iconSize: 36,
          onTap: () => _controller.swipe(CardSwiperDirection.right),
        ),
      ],
    );
  }

  Widget _buildEmptyState(SwipeViewModel vm) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pets, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            vm.isError ? 'Download error :(' : 'No more cats!',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: vm.retry,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: const StadiumBorder(),
            ),
            child: const Text('I want more cats!'),
          ),
        ],
      ),
    );
  }
}

class _SwipeCard extends StatelessWidget {
  final Cat cat;

  const _SwipeCard({required this.cat});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (cat.breeds.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BreedDetailPage(
                breed: cat.breeds.first,
                customImageUrl: cat.imageUrl,
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(100),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: cat.imageUrl,
                fit: BoxFit.cover,
                memCacheHeight: 600,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: Icon(Icons.image, color: Colors.grey),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Center(child: Icon(Icons.broken_image)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 160,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withAlpha(200),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 30,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.breedName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (cat.temperament != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        cat.temperament ?? '',
                        style: TextStyle(
                          color: Colors.white.withAlpha(230),
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;
  final double iconSize;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.size = 60,
    this.iconSize = 30,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(130),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: iconSize),
      ),
    );
  }
}
