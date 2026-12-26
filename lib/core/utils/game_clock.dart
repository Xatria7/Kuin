/// Jam monoton yang bisa diinjeksi (agar timer game bisa dites).
abstract class GameClock {
  int get elapsedMs;
  void start();
  void stop();
  void reset();
}

class StopwatchClock implements GameClock {
  final Stopwatch _sw = Stopwatch();

  @override
  int get elapsedMs => _sw.elapsedMilliseconds;

  @override
  void start() => _sw.start();

  @override
  void stop() => _sw.stop();

  @override
  void reset() => _sw.reset();
}
