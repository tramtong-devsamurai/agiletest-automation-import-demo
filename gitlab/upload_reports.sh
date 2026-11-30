#!/bin/sh
# Upload report của 7 framework lên AgileTest bằng agiletest-cli (chạy trong Docker).
# Được gọi bởi job "upload" trong .gitlab-ci.yml. Report nằm trong thư mục ./reports.
#
# Dùng "docker create + docker cp" thay cho "docker run -v" vì job chạy với Docker-in-Docker:
# Docker daemon nằm ở container khác nên không mount được thư mục của job.

CLI_IMAGE="ghcr.io/agiletestapp/agiletest-cli:latest"
failed=0

# upload <framework> <tên file report>
upload() {
  framework="$1"
  report="$2"

  if [ ! -f "reports/$report" ]; then
    echo "ERROR: không thấy reports/$report (test $framework không tạo ra report)"
    failed=1
    return
  fi

  # behave/cucumber map kết quả qua tag và tự tạo execution mới -> không hỗ trợ --test-execution-key
  execution_key_args=""
  if [ -n "$TEST_EXECUTION_KEY" ]; then
    case "$framework" in
      behave|cucumber) echo "NOTICE: bỏ qua TEST_EXECUTION_KEY vì $framework không hỗ trợ" ;;
      *) execution_key_args="--test-execution-key $TEST_EXECUTION_KEY" ;;
    esac
  fi

  echo "==> Upload $framework: $report"
  container=$(docker create \
    -e AGILETEST_BASE_URL="$BASE_URL" \
    -e AGILETEST_AUTH_BASE_URL="$BASE_AUTH_URL" \
    -e AGILETEST_CLIENT_ID="$CLIENT_ID" \
    -e AGILETEST_CLIENT_SECRET="$CLIENT_SECRET" \
    "$CLI_IMAGE" \
    test-execution import \
    --framework-type "$framework" \
    --project-key "$PROJECT_KEY" \
    $execution_key_args \
    "/reports/$report")
  docker cp reports/. "$container:/reports"
  docker start -a "$container" || failed=1
  docker rm "$container" > /dev/null
}

upload behave   behave-report.json
upload cucumber cucumber-report.json
upload junit    junit-report.xml
upload robot    robot-report.xml
upload nunit    nunit-report.xml
upload xunit    xunit-report.xml
upload testng   testng-results.xml

[ "$failed" -eq 0 ] || { echo "ERROR: có framework upload thất bại"; exit 1; }
