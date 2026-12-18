import 'dart:async';

class StageLock {
  StageLock._();

  static Object? _owner;
  static void Function()? _ownerPreempt;
  static Future<void> _tail = Future<void>.value();
  static final Map<Object, Completer<void>> _pending = {};

  static Future<bool> acquire(Object owner, {required void Function() onPreempt}) async {

    _ownerPreempt?.call();
    final previousTail = _tail;
    final done = Completer<void>();
    _pending[owner] = done;
    _tail = done.future;
    _owner = owner;
    _ownerPreempt = onPreempt;

    await previousTail;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    return identical(_owner, owner);
  }

  static void release(Object owner) {
    if (identical(_owner, owner)) {
      _owner = null;
      _ownerPreempt = null;
    }
    final c = _pending.remove(owner);
    if (c != null && !c.isCompleted) c.complete();
  }
}
