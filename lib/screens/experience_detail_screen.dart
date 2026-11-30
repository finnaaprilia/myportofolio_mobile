import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  // fungsi helper untuk format tanggal
  String _formatDate(DateTime? date) {
    if (date == null) return ' - ';
    final d = date.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (experience.thumbnail.isNotEmpty) ...[
              Image.network(experience.thumbnail),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Category: ${experience.category}'),
            const SizedBox(height: 8),
            Text(experience.description),
            const SizedBox(height: 8),
            Text('Started: ${_formatDate(experience.startedAt)}'),
            const SizedBox(height: 4),
            Text(
              experience.endedAt == null
                  ? 'Ended: Ongoing'
                  : 'Ended: ${_formatDate(experience.endedAt)}',
            ),
          ],
        ),
      ),
    );
  }
}
