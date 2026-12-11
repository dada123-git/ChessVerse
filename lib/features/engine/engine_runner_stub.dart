import 'engine_runner.dart';

/// Plattform ohne Hintergrund-Threads: direkt in der App rechnen.
EngineRunner createRunner() => InProcessEngineRunner();
