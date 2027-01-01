#!/usr/bin/env bash
# usage: ./repro.sh <bug|control|fix>
# Needs a running Android emulator or device. Set DEVICE to its serial if there is more than one.
set -uo pipefail
cd "$(dirname "$0")" || exit
job=${1:?usage: ./repro.sh <bug|control|fix>}
mkdir -p logs
unexpected=0

# run <name> <command>...
run() {
	log="logs/$job-$1.log"
	shift
	"$@" ${DEVICE:+--device "$DEVICE"} ${arguments[@]+"${arguments[@]}"} 2>&1 | sed $'s/\033\\[[0-9;]*m//g' > "$log"
	code=${PIPESTATUS[0]}
	echo "$* ${arguments[*]-} => exit code $code"
	grep -aE '(INSTRUMENTATION_(RESULT: (passed|failed|skipped)|CODE)|^Error: |Test run summary|^  (error|total|failed|succeeded):)' "$log"
}

dotnet_run() {
	arguments=()
	run run dotnet run -f net11.0-android
}

dotnet_test() {
	arguments=()
	run test dotnet test -f net11.0-android
}

# expect <description> <command>...
expect() {
	local description=$1
	shift
	if "$@"; then
		echo "  ok: $description"
	else
		echo "  NOT AS EXPECTED: $description"
		tail -n 80 "$log"
		unexpected=1
	fi
}

exited_with() { [ "$code" -eq "$1" ]; }
printed() { grep -aqE -- "$1" "$log"; }

expect_one_test_to_have_failed() {
	expect "the app ran the tests, and one failed" printed "INSTRUMENTATION_RESULT: failed=1"
}

expect_the_three_tests_in_dotnet_test() {
	expect "dotnet test returns 2" exited_with 2
	expect "dotnet test shows 3 tests" printed "^  total: 3"
	expect "one of them failed" printed "^  failed: 1"
	expect "one of them passed" printed "^  succeeded: 1"
	expect "one of them was skipped" printed "^  skipped: 1"
}

case $job in
	bug)
		dotnet_run
		expect_one_test_to_have_failed
		expect "the instrumentation finished with Result.Ok (-1)" printed "INSTRUMENTATION_CODE: -1"
		expect "dotnet run returns 0" exited_with 0
		;;
	control)
		dotnet_test
		expect_the_three_tests_in_dotnet_test
		;;
	fix)
		patch -p1 < fix.patch || exit 1
		dotnet_run
		expect_one_test_to_have_failed
		expect "the instrumentation finished with Result.Canceled (0)" printed "INSTRUMENTATION_CODE: 0"
		expect "dotnet run fails" exited_with 1
		dotnet_test
		expect_the_three_tests_in_dotnet_test
		patch -R -p1 < fix.patch
		;;
	*)
		echo "unknown job: $job"
		exit 64
		;;
esac

exit $unexpected
