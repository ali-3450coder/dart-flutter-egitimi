import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_lab/debounced_save.dart';
import 'package:time_lab/lease.dart';

import 'controlled_writer.dart';

void main() {
  test('async: saat okumak timer ilerletmez; timer Future bitirmez', () {
    fakeAsync((time) {
      var current = DateTime.utc(2030);
      final lease = Lease(
        current.add(const Duration(seconds: 1)),
        now: () => current,
      );
      final writer = ControlledWriter();
      final saver = DebouncedSave(writer.call);
      final observed = <String>[];
      saver.addListener(() => observed.add(saver.status));
      try {
        saver.submit('çay');
        current = current.add(const Duration(seconds: 1));
        expect(lease.valid, isFalse);
        expect(writer.values, isEmpty);
        time.elapse(const Duration(milliseconds: 299));
        expect(saver.status, 'waiting');
        time.elapse(const Duration(milliseconds: 1));
        expect(writer.values, ['çay']);
        expect(saver.status, 'saving');
        time.elapse(const Duration(days: 1));
        expect(saver.status, 'saving');
        writer.pending.single.complete();
        time.flushMicrotasks();
        expect(observed, ['waiting', 'saving', 'saved']);
        // Timer sanal zamanı manuel enjekte current değerini değiştirmez.
        expect(current, DateTime.utc(2030).add(const Duration(seconds: 1)));
      } finally {
        saver.dispose();
      }
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('async: debounce önceki timerı iptal eder', () {
    fakeAsync((time) {
      final writer = ControlledWriter();
      final saver = DebouncedSave(writer.call);
      try {
        saver.submit('eski');
        time.elapse(const Duration(milliseconds: 200));
        saver.submit('yeni');
        time.elapse(const Duration(milliseconds: 299));
        expect(writer.values, isEmpty);
        time.elapse(const Duration(milliseconds: 1));
        expect(writer.values, ['yeni']);
        writer.pending.single.complete();
        time.flushMicrotasks();
        expect(saver.status, 'saved');
      } finally {
        saver.dispose();
      }
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('risk: eski sonuç yeni isteği ezmez; hata kontrollü tamamlanır', () {
    fakeAsync((time) {
      final writer = ControlledWriter();
      final saver = DebouncedSave(writer.call);
      try {
        saver.submit('ilk');
        time.elapse(const Duration(milliseconds: 300));
        saver.submit('son');
        writer.pending.first.complete();
        time.flushMicrotasks();
        expect(saver.status, 'waiting');
        time.elapse(const Duration(milliseconds: 300));
        writer.pending.last.completeError(StateError('fixture_failure'));
        time.flushMicrotasks();
        expect(saver.status, 'error');
      } finally {
        saver.dispose();
      }
    });
  });

  test('risk: dispose timerı iptal eder ve uçuşta bildirim üretmez', () {
    fakeAsync((time) {
      final writer = ControlledWriter();
      final saver = DebouncedSave(writer.call);
      saver.submit('iptal');
      saver.dispose();
      time.elapse(const Duration(seconds: 1));
      expect(writer.values, isEmpty);
      expect(time.pendingTimers, isEmpty);
      expect(() => saver.submit('yasak'), throwsStateError);

      final active = DebouncedSave(writer.call);
      var notices = 0;
      active.addListener(() => notices++);
      active.submit('uçuşta');
      time.elapse(const Duration(milliseconds: 300));
      expect(notices, 2);
      active.dispose();
      writer.pending.single.complete();
      time.flushMicrotasks();
      expect(notices, 2);
    });
  });

  test('async: microtask timerdan bağımsız boşaltılır', () {
    fakeAsync((time) {
      var done = false;
      scheduleMicrotask(() => done = true);
      expect(done, isFalse);
      time.flushMicrotasks();
      expect(done, isTrue);
      expect(time.elapsed, Duration.zero);
    });
  });
}
