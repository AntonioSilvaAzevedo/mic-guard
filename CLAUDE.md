# mic-guard

- Behaviour and decisions: `SPEC.md`. Work breakdown: `.scratch/mic-guard/issues/`.
- Run tests with `scripts/test.sh` and the comment check with `scripts/check-comments.sh`. The pre-commit hook in `.githooks/` runs both; enable it with `git config core.hooksPath .githooks`.
- Run `scripts/smoke.sh` after any change to `Sources/mic-guard` and before asking the user for a manual test. It drives a real input change through CoreAudio.
- Use `scripts/recorder.swift` to see raw CoreAudio events (devices added or removed, default input and output, alive state) when behaviour on real hardware is unclear.
- `blueutil` disconnects and reconnects Bluetooth devices for reconnection tests, once the host app has Bluetooth access in Privacy & Security.
- Keep the process alive with `RunLoop.main.run()`. `dispatchMain()` runs main-queue blocks off the main thread and breaks `@MainActor` code.
