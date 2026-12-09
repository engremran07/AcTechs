import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/l10n/l10n.dart';

class JobTypeSelector extends StatelessWidget {
  const JobTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final JobType value;
  final ValueChanged<JobType>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SegmentedButton<JobType>(
      segments: [
        ButtonSegment(
          value: JobType.installation,
          icon: const Icon(Icons.ac_unit_rounded),
          label: Text(l.jobTypeInstallation),
        ),
        ButtonSegment(
          value: JobType.maintenance,
          icon: const Icon(Icons.build_outlined),
          label: Text(l.jobTypeMaintenance),
        ),
      ],
      selected: {value},
      onSelectionChanged: onChanged == null
          ? null
          : (values) => onChanged!(values.first),
    );
  }
}
