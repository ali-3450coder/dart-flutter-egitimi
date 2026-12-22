import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_lab/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final denied = {
    'enabled': false,
    'completed': 1,
    'posted': false,
    'background': true,
    'active': false,
  };
  tearDown(() => messenger.setMockMethodCallHandler(JobApi.channel, null));

  test('permission_response_can_be_denied', () async {
    messenger.setMockMethodCallHandler(JobApi.channel, (call) async {
      expect(call.method, 'requestNotifications');
      return false;
    });
    expect(await const JobApi().requestNotifications(), isFalse);
  });

  test('schedule_stays_available_when_notifications_are_denied', () async {
    messenger.setMockMethodCallHandler(JobApi.channel, (call) async {
      if (call.method == 'snapshot') return denied;
      expect(call.method, 'schedule');
      expect(call.arguments, {'number': 2});
      return true;
    });
    expect(await const JobApi().schedule(2), isTrue);
  });

  test('snapshot_separates_completion_from_notification', () async {
    messenger.setMockMethodCallHandler(JobApi.channel, (call) async {
      expect(call.method, 'snapshot');
      return denied;
    });
    final state = await const JobApi().snapshot();
    expect(state.completed, 1);
    expect(state.background, isTrue);
    expect(state.posted, isFalse);
    expect(state.active, isFalse);
  });
}
