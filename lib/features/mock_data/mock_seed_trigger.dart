import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_data_seeder.dart';

/// Invisible trigger that runs an idempotent mock-data seeding callback once
/// after the first frame and invokes [onSeeded] when new records were created.
class MockSeedTrigger extends ConsumerStatefulWidget {
  final Future<int> Function(MockDataSeeder seeder) onSeed;
  final VoidCallback? onSeeded;

  const MockSeedTrigger({
    super.key,
    required this.onSeed,
    this.onSeeded,
  });

  @override
  ConsumerState<MockSeedTrigger> createState() => _MockSeedTriggerState();
}

class _MockSeedTriggerState extends ConsumerState<MockSeedTrigger> {
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (_triggered || !mounted) return;
    _triggered = true;
    try {
      final seeder = ref.read(mockDataSeederProvider);
      final created = await widget.onSeed(seeder);
      if (created > 0 && mounted) {
        widget.onSeeded?.call();
      }
    } catch (_) {
      // Seeding is best-effort and must never break the page.
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
