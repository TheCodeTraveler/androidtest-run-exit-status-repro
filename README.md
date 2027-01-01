# .NET for Android: `dotnet run` returns 0 when tests fail

In a project from the `androidtest` template, `dotnet run` returns 0 when tests fail. `dotnet test` returns 2 for the same tests.
The app reports the number of failed tests, but `dotnet run` doesn't look at it.

Issue: https://github.com/dotnet/android/issues/14366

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
- `repro.sh`: the four jobs of [the workflow](.github/workflows/repro.yml).
  - `bug` passes while the bug is there.
  - `control` runs `dotnet test`, which returns 2.
  - `workaround` applies `workaround.patch`: the project finishes with `Result.Canceled` when the run fails.
  - `fix` builds `Microsoft.Android.Run` from dotnet/android with `fix.patch` and uses it with the unchanged project.
    `dotnet run` fails, and `dotnet test` shows the same results as before.
