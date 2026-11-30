import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/app_theme.dart';
import '../../domain/entities/work_entity.dart';

class WorkCard extends StatelessWidget {
  const WorkCard({super.key, required this.work, required this.onTap});

  final WorkEntity work;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final salaryMin = work.salaryMinValue;
    final salaryMax = work.salaryMaxValue;
    final salary = salaryMin == null && salaryMax == null
        ? null
        : [
            if (salaryMin != null)
              NumberFormat.decimalPattern('fr_FR').format(salaryMin),
            if (salaryMin != null && salaryMax != null) '–',
            if (salaryMax != null)
              NumberFormat.decimalPattern('fr_FR').format(salaryMax),
            if (work.salaryCurrency?.isNotEmpty ?? false) work.salaryCurrency!,
          ].join(' ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.brandYellow.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: work.organizationLogo?.isNotEmpty == true
                        ? Image.network(
                            work.organizationLogo!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.business_outlined,
                              color: AppTheme.ink,
                            ),
                          )
                        : const Icon(
                            Icons.business_outlined,
                            color: AppTheme.ink,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          work.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          work.organization,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.mutedInk,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('dd/MM/yyyy').format(work.datePosted),
                    style: const TextStyle(
                      color: AppTheme.mutedInk,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppTheme.mutedInk,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      work.locations.isEmpty
                          ? 'Lieu non précisé'
                          : work.locations.join(' · '),
                      style: const TextStyle(
                        color: AppTheme.mutedInk,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              if (work.employmentTypes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: work.employmentTypes.map((type) {
                    final label = switch (type) {
                      'FULL_TIME' => 'Temps plein',
                      'PART_TIME' => 'Temps partiel',
                      'CONTRACTOR' => 'Contractuel',
                      'TEMPORARY' => 'Temporaire',
                      'INTERN' => 'Stage',
                      _ => type.replaceAll('_', ' ').toLowerCase(),
                    };
                    return Chip(
                      label: Text(label),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppTheme.pageBackground,
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),
              ],
              if (salary != null) ...[
                const SizedBox(height: 12),
                Text(
                  salary,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (work.description.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  work.description.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.mutedInk,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
