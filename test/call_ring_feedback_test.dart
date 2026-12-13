import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/services/rtc_peer.dart';
import 'package:touchfish_client/utils/call_feedback.dart';

void main() {
  test('an incoming call buzzes at once, then repeats a double pulse', () async {
    final pulses = <CallRingIntensity>[];
    final feedback = CallRingFeedback(
      onPulse: pulses.add,
      enabled: () => true,
      incomingInterval: const Duration(milliseconds: 60),
      doublePulseGap: const Duration(milliseconds: 10),
    );
    addTearDown(feedback.stop);

    feedback.sync(RtcCallState.incoming);
    expect(pulses, [CallRingIntensity.heavy]);

    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(pulses, contains(CallRingIntensity.medium));

    await Future<void>.delayed(const Duration(milliseconds: 70));
    expect(
      pulses.where((pulse) => pulse == CallRingIntensity.heavy).length,
      greaterThanOrEqualTo(2),
      reason: 'call should have repeated heavy pulses',
    );
  });

  test('an outgoing call only taps lightly', () async {
    final pulses = <CallRingIntensity>[];
    final feedback = CallRingFeedback(
      onPulse: pulses.add,
      enabled: () => true,
      outgoingInterval: const Duration(milliseconds: 40),
    );
    addTearDown(feedback.stop);

    feedback.sync(RtcCallState.outgoing);
    expect(pulses, [CallRingIntensity.light]);

    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(pulses.length, greaterThanOrEqualTo(2));
    expect(pulses.every((pulse) => pulse == CallRingIntensity.light), isTrue);
  });

  test('connecting and hanging up silence the feedback', () async {
    final pulses = <CallRingIntensity>[];
    final feedback = CallRingFeedback(
      onPulse: pulses.add,
      enabled: () => true,
      incomingInterval: const Duration(milliseconds: 30),
      doublePulseGap: const Duration(milliseconds: 5),
    );
    addTearDown(feedback.stop);

    feedback.sync(RtcCallState.incoming);
    await Future<void>.delayed(const Duration(milliseconds: 45));
    feedback.sync(RtcCallState.connected);

    final settled = pulses.length;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(
      pulses.length,
      settled,
      reason: 'feedback should stop vibrating once the call is connected to avoid confusing the user',
    );
  });

  test('a disabled feedback never vibrates', () async {
    final pulses = <CallRingIntensity>[];
    final feedback = CallRingFeedback(
      onPulse: pulses.add,
      enabled: () => false,
      incomingInterval: const Duration(milliseconds: 20),
    );
    addTearDown(feedback.stop);

    feedback.sync(RtcCallState.incoming);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(pulses, isEmpty);
  });
}
