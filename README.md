# .NET for Android `androidtest` template: `dotnet run` returns 0 when tests fail

The template's `TestInstrumentation` finishes with `Result.Ok` even when tests fail, and `dotnet run` takes its exit code from that.
So `dotnet run` returns 0 for a failing run, while `dotnet test` returns 2 for the same tests.

Issue: (link follows)

## Run it

With .NET SDK 11.0.101, workload set 11.0.101.2 (`dotnet workload install maui-android`) and a running emulator:

```bash
dotnet run -f net11.0-android
```

**Expected:** one test fails, and the exit code isn't 0.

**Actual:** one test fails, and the exit code is 0.

## What is here

- An unchanged `dotnet new androidtest` project (Microsoft.Android.Templates 37.2.65).
  Its `global.json` also pins the SDK. The template's own `Test1.cs` has one test that fails on purpose.
- `fix.patch`: finish with `Result.Canceled` when the run fails.
- `repro.sh`: the three jobs of [the workflow](.github/workflows/repro.yml).
  - `bug` passes while the bug is there.
  - `control` runs `dotnet test`, which returns 2.
  - `fix` applies the patch. `dotnet run` fails, and `dotnet test` shows the same results as before.
