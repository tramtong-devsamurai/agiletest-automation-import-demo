#!/usr/bin/env bash
# Chạy test 1 framework, luôn upload report lên AgileTest (kể cả khi test fail),
# rồi trả exit code fail nếu test fail. Dùng bởi bitbucket-pipelines.yml
# Usage: bitbucket/run-and-upload.sh <framework>
set -uo pipefail

FRAMEWORK="${1:?thiếu tên framework}"
TEST_EXECUTION_KEY="${TEST_EXECUTION_KEY:-}"
ROOT="$(pwd)"

# ---- Validate ----
[[ "$FRAMEWORK" =~ ^(behave|cucumber|junit|robot|nunit|xunit|testng)$ ]] || { echo "ERROR: framework không hợp lệ: $FRAMEWORK"; exit 1; }
[[ "${PROJECT_KEY:-}" =~ ^[A-Z][A-Z0-9]+$ ]] || { echo "ERROR: PROJECT_KEY không hợp lệ: '${PROJECT_KEY:-}'"; exit 1; }
if [ -n "$TEST_EXECUTION_KEY" ]; then
  [[ "$TEST_EXECUTION_KEY" =~ ^[A-Z][A-Z0-9]+-[0-9]+$ ]] || { echo "ERROR: TEST_EXECUTION_KEY không hợp lệ: '$TEST_EXECUTION_KEY'"; exit 1; }
fi
for v in BASE_URL BASE_AUTH_URL CLIENT_ID CLIENT_SECRET; do
  [ -n "${!v:-}" ] || { echo "ERROR: thiếu repository variable $v"; exit 1; }
done

mkdir -p reports

# ---- Run tests (không dừng khi fail để còn upload report) ----
case "$FRAMEWORK" in
  behave)   pip install -r behave/requirements.txt && behave behave/features -f json -o reports/behave-report.json ; F=behave-report.json ;;
  cucumber) yarn && yarn cucumber-test ; F=cucumber-report.json ;;
  junit)    yarn && yarn junit-test ; F=junit-report.xml ;;
  robot)    pip install -r robot/requirements.txt && robot -A robot/robot.config ; F=robot-report.xml ;;
  nunit)    (cd nunit.test && dotnet restore && dotnet test --logger "nunit;LogFilePath=../reports/nunit-report.xml") ; F=nunit-report.xml ;;
  xunit)    (cd xunit.test && dotnet restore && dotnet test --logger "xunit;LogFilePath=../reports/xunit-report.xml") ; F=xunit-report.xml ;;
  testng)   (cd testng.test && mvn test) ; F=testng-results.xml ;;
esac
TEST_RC=$?
echo "Test exit code: $TEST_RC"

# ---- Upload to AgileTest ----
EXTRA=()
# behave/cucumber map kết quả qua tag và tự tạo execution mới -> không hỗ trợ --test-execution-key
if [ -n "$TEST_EXECUTION_KEY" ]; then
  if [[ "$FRAMEWORK" =~ ^(behave|cucumber)$ ]]; then
    echo "NOTICE: bỏ qua TEST_EXECUTION_KEY vì $FRAMEWORK không hỗ trợ"
  else
    EXTRA+=(--test-execution-key "$TEST_EXECUTION_KEY")
  fi
fi

docker run --rm \
  -e AGILETEST_BASE_URL="$BASE_URL" \
  -e AGILETEST_AUTH_BASE_URL="$BASE_AUTH_URL" \
  -e AGILETEST_CLIENT_ID="$CLIENT_ID" \
  -e AGILETEST_CLIENT_SECRET="$CLIENT_SECRET" \
  -v "$ROOT/reports:/reports" \
  ghcr.io/agiletestapp/agiletest-cli:latest \
  test-execution import --framework-type "$FRAMEWORK" \
  --project-key "$PROJECT_KEY" "${EXTRA[@]}" \
  "/reports/$F"
UPLOAD_RC=$?

[ "$UPLOAD_RC" -eq 0 ] || { echo "ERROR: upload lên AgileTest thất bại"; exit "$UPLOAD_RC"; }
[ "$TEST_RC" -eq 0 ] || { echo "ERROR: test của $FRAMEWORK fail (report đã được upload)"; exit "$TEST_RC"; }
