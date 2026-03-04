import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cat_tinder/domain/models/breed.dart';
import 'package:cat_tinder/presentation/breed/breed_detail_page.dart';
import 'package:cat_tinder/presentation/breed/breed_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BreedListPage extends StatefulWidget {
  const BreedListPage({super.key});

  @override
  State<BreedListPage> createState() => _BreedListPageState();
}

class _BreedListPageState extends State<BreedListPage> {
  StreamSubscription? _errorSubscription;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BreedViewModel>().loadFirstPage();
    });

    _errorSubscription = context.read<BreedViewModel>().errorStream.listen((
      errorMessage,
    ) {
      if (!mounted) return;
      _showErrorAlert(context, errorMessage);
    });
  }

  @override
  void dispose() {
    _errorSubscription?.cancel();
    _searchController.dispose();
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
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<BreedViewModel>().loadNextPage();
            },
            child: const Text(
              'Repeat',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BreedViewModel>();
    final items = viewModel.items;
    final isLoading = viewModel.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: _isSearchActive
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.black, fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Search breed...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                onChanged: (value) => viewModel.onSearchChanged(value),
              )
            : const Text("Cats' breeds",
                style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSearchActive ? Icons.close : Icons.search,
              color: Colors.black,
            ),
            onPressed: () {
              setState(() {
                if (_isSearchActive) {
                  _isSearchActive = false;
                  _searchController.clear();
                  viewModel.onSearchChanged('');
                } else {
                  _isSearchActive = true;
                }
              });
            },
          ),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (!viewModel.isSearching &&
              scrollInfo.metrics.axis == Axis.vertical &&
              !isLoading &&
              scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 200) {
            context.read<BreedViewModel>().loadNextPage();
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: () async {
            if (_isSearchActive) {
              _searchController.clear();
              setState(() => _isSearchActive = false);
            }
            await context.read<BreedViewModel>().loadFirstPage();
          },
          child: items.isEmpty && isLoading
              ? const Center(child: CircularProgressIndicator.adaptive())
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length +
                      (!viewModel.isSearching && isLoading && items.isNotEmpty
                          ? 1
                          : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    if (index == items.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                      );
                    }

                    final breed = items[index];
                    return _BreedCard(breed: breed);
                  },
                ),
        ),
      ),
    );
  }
}

class _BreedCard extends StatelessWidget {
  final Breed breed;

  const _BreedCard({required this.breed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BreedDetailPage(breed: breed),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 200,
              width: double.infinity,
              child: CachedNetworkImage(
                imageUrl: breed.imageURL ?? '',
                fit: BoxFit.cover,
                memCacheHeight: 600,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: Center(
                    child:
                        Icon(Icons.image, color: Colors.grey[400], size: 40),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  decoration:
                      BoxDecoration(color: Colors.deepPurple.shade50),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.pets,
                        size: 48,
                        color: Colors.deepPurple.shade200,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No photo',
                        style: TextStyle(
                          color: Colors.deepPurple.shade300,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                fadeInDuration: const Duration(milliseconds: 300),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    breed.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    breed.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                  if (breed.temperament.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: breed.temperament
                          .split(',')
                          .take(3)
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.withAlpha(50),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                t.trim(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
