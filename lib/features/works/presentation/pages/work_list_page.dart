import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/app_theme.dart';
import '../../domain/entities/work_entity.dart';
import '../providers/work_provider.dart';
import '../widgets/work_card.dart';
import 'work_detail_page.dart';

class WorkListPage extends ConsumerStatefulWidget {
  const WorkListPage({super.key});

  @override
  ConsumerState<WorkListPage> createState() => _WorkListPageState();
}

class _WorkListPageState extends ConsumerState<WorkListPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final List<WorkEntity> _additionalWorks = [];
  String _searchQuery = '';
  bool _isLoadingMore = false;
  bool _hasMore = true;
  Object? _loadMoreError;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final work = ref.watch(getWorksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Work Pulse')),
      body: SafeArea(
        child: work.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'Impossible de charger les emplois.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(error.toString(), textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          data: (workList) {
            final allWorks = [...workList, ..._additionalWorks];
            if (allWorks.isEmpty) {
              return const Center(child: Text('Aucune offre disponible.'));
            }

            final visibleWorks = allWorks.where(_matchesSearch).toList();
            final canLoadMore = _hasMore && allWorks.isNotEmpty;
            return Column(
              children: [
                _buildSearchBar(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      visibleWorks.length == allWorks.length
                          ? _offerCount(allWorks.length)
                          : '${_offerCount(visibleWorks.length)} sur ${_offerCount(allWorks.length)}',
                      style: const TextStyle(color: AppTheme.mutedInk),
                    ),
                  ),
                ),
                Expanded(
                  child: visibleWorks.isEmpty
                      ? _buildNoResults(canLoadMore, allWorks.length)
                      : NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification is ScrollUpdateNotification &&
                                notification.metrics.maxScrollExtent > 0 &&
                                notification.metrics.extentAfter < 240) {
                              _loadMore(allWorks.length);
                            }
                            return false;
                          },
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(0, 4, 0, 112),
                            itemCount:
                                visibleWorks.length + (canLoadMore ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i == visibleWorks.length) {
                                return _buildPaginationFooter(allWorks.length);
                              }
                              final work = visibleWorks[i];
                              return WorkCard(
                                work: work,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          WorkDetailPage(work: work),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Poste, entreprise ou mot-clé',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Effacer la recherche',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
    );
  }

  bool _matchesSearch(WorkEntity work) {
    final query = _searchQuery.trim().toLowerCase();
    return query.isEmpty ||
        work.title.toLowerCase().contains(query) ||
        work.organization.toLowerCase().contains(query) ||
        work.description.toLowerCase().contains(query) ||
        work.locations.any((value) => value.toLowerCase().contains(query));
  }

  Widget _buildNoResults(bool canLoadMore, int offset) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48, color: AppTheme.mutedInk),
            const SizedBox(height: 12),
            const Text(
              'Aucune offre ne correspond à cette recherche.',
              textAlign: TextAlign.center,
            ),
            if (canLoadMore) ...[
              const SizedBox(height: 8),
              _buildPaginationFooter(offset),
            ] else
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                child: const Text('Effacer la recherche'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaginationFooter(int offset) {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final error = _loadMoreError;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Impossible de charger la suite : $error',
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () => _loadMore(offset),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: OutlinedButton(
          onPressed: () => _loadMore(offset),
          child: const Text('Charger plus d’offres'),
        ),
      ),
    );
  }

  Future<void> _loadMore(int offset) async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final page = await ref.read(getWorksPageProvider(offset).future);
      if (!mounted) return;
      setState(() {
        _additionalWorks.addAll(page);
        _isLoadingMore = false;
        if (page.isEmpty) _hasMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      ref.invalidate(getWorksPageProvider(offset));
      setState(() {
        _isLoadingMore = false;
        _loadMoreError = error;
      });
    }
  }
}

String _offerCount(int count) => count == 1 ? '1 offre' : '$count offres';
