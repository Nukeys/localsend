import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/model/state/send/send_session_state.dart';
import 'package:localsend_app/provider/network/send_provider.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:localsend_isolates/model/session_status.dart';

void main() {
  final cedar = Device.empty.copyWith(ip: '127.0.0.1', port: 55602, fingerprint: 'cedar');
  final maple = Device.empty.copyWith(ip: '127.0.0.1', port: 55603, fingerprint: 'maple');

  SendSessionState waiting(Device target) => SendSessionState(
    sessionId: target.fingerprint,
    remoteSessionId: null,
    background: true,
    status: SessionStatus.waiting,
    target: target,
    files: const {},
    hashedFileCount: 0,
    startTime: null,
    endTime: null,
    sendingTasks: null,
    errorMessage: null,
  );

  test('a waiting recipient does not occupy another tile on the same host', () {
    final sessions = {'cedar': waiting(cedar)};
    expect(sessions.sessionForDevice(maple), isNull);
    sessions['maple'] = waiting(maple);
    expect(sessions.sessionForDevice(maple), same(sessions['maple']));
    expect(sessions.sessionForDevice(cedar), same(sessions['cedar']));
  });

  test('the same recipient keeps its session after an address change', () {
    final sessions = {'cedar': waiting(cedar)};
    expect(sessions.sessionForDevice(cedar.copyWith(ip: '192.168.1.2')), same(sessions['cedar']));
  });
}
