import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/app_theme.dart';
import '../../domain/entities/work_entity.dart';

class WorkDetailPage extends StatelessWidget {
  const WorkDetailPage({super.key, required this.work});

  final WorkEntity work;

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

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de l’offre')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppTheme.brandYellow.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: work.organizationLogo?.isNotEmpty == true
                    ? Image.network(
                        work.organizationLogo!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.business_outlined,
                          size: 36,
                          color: AppTheme.ink,
                        ),
                      )
                    : const Icon(
                        Icons.business_outlined,
                        size: 36,
                        color: AppTheme.ink,
                      ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              work.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              work.organization,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.mutedInk, fontSize: 17),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      label: 'Lieu',
                      value: work.locations.isEmpty
                          ? 'Non précisé'
                          : work.locations.join(' · '),
                    ),
                    if (work.employmentTypes.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _DetailRow(
                        icon: Icons.work_outline_rounded,
                        label: 'Type de contrat',
                        value: work.employmentTypes
                            .map(
                              (type) => type.replaceAll('_', ' ').toLowerCase(),
                            )
                            .join(', '),
                      ),
                    ],
                    if (salary != null) ...[
                      const SizedBox(height: 16),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Salaire',
                        value: salary,
                      ),
                    ],
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Publiée le',
                      value: DateFormat('dd/MM/yyyy').format(work.datePosted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Description du poste',
              style: TextStyle(
                color: AppTheme.ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              work.description.trim().isEmpty
                  ? 'Aucune description disponible.'
                  : work.description.trim(),
              style: const TextStyle(
                color: AppTheme.mutedInk,
                fontSize: 14,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.mutedInk),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppTheme.mutedInk, fontSize: 12),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
