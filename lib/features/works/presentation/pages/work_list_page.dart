import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/work_provider.dart';
import '../widgets/work_card.dart';
import 'work_detail_page.dart';

class WorkListPage extends ConsumerWidget {
  const WorkListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final work = ref.watch(getWorksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("Work Pulse")),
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
            if (workList.isEmpty) {
              return const Center(child: Text('Aucune vidéo disponible.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 112),
              itemCount: workList.length,
              itemBuilder: (context, i) {
                final work = workList[i];
                return WorkCard(
                  work: work,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkDetailPage(work: work),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
