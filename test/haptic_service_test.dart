import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/core/services/haptic_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(HapticService.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <String>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('light() invokes the "light" native method', () async {
    await HapticService().light();
    expect(calls, ['light']);
  });

  test('success() invokes the "success" native method', () async {
    await HapticService().success();
    expect(calls, ['success']);
  });

  test('error() invokes the "error" native method', () async {
    await HapticService().error();
    expect(calls, ['error']);
  });

  test('swallows MissingPluginException when no native handler', () async {
    messenger.setMockMethodCallHandler(channel, null);
    // Must NOT throw even though nothing handles the channel.
    await HapticService().light();
  });
}
