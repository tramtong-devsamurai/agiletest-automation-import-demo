#!/usr/bin/env python3
"""Chạy test của 1 framework, luôn upload report lên AgileTest (kể cả khi test fail),
rồi trả exit code fail nếu test fail. Được gọi bởi bitbucket-pipelines.yml.

Usage: python3 bitbucket/run_and_upload.py <framework>
"""
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path.cwd()
REPORTS_DIR = ROOT / "reports"

# Mỗi framework gồm: các lệnh chạy lần lượt (dừng ở lệnh đầu tiên lỗi),
# thư mục chạy lệnh (cwd) và tên file report sinh ra.
FRAMEWORKS = {
    "behave": {
        "commands": [
            "pip install -r behave/requirements.txt",
            "behave behave/features -f json -o reports/behave-report.json",
        ],
        "cwd": ".",
        "report": "behave-report.json",
    },
    "cucumber": {
        "commands": ["yarn", "yarn cucumber-test"],
        "cwd": ".",
        "report": "cucumber-report.json",
    },
    "junit": {
        "commands": ["yarn", "yarn junit-test"],
        "cwd": ".",
        "report": "junit-report.xml",
    },
    "robot": {
        "commands": [
            "pip install -r robot/requirements.txt",
            "robot -A robot/robot.config",
        ],
        "cwd": ".",
        "report": "robot-report.xml",
    },
    "nunit": {
        "commands": [
            "dotnet restore",
            'dotnet test --logger "nunit;LogFilePath=../reports/nunit-report.xml"',
        ],
        "cwd": "nunit.test",
        "report": "nunit-report.xml",
    },
    "xunit": {
        "commands": [
            "dotnet restore",
            'dotnet test --logger "xunit;LogFilePath=../reports/xunit-report.xml"',
        ],
        "cwd": "xunit.test",
        "report": "xunit-report.xml",
    },
    "testng": {
        "commands": ["mvn test"],
        "cwd": "testng.test",
        "report": "testng-results.xml",
    },
}

# behave/cucumber map kết quả qua tag và tự tạo execution mới
# -> không hỗ trợ --test-execution-key
FRAMEWORKS_WITHOUT_EXECUTION_KEY = {"behave", "cucumber"}

REQUIRED_VARIABLES = ["BASE_URL", "BASE_AUTH_URL", "CLIENT_ID", "CLIENT_SECRET"]


def fail(message: str) -> None:
    print(f"ERROR: {message}")
    sys.exit(1)


def validate(framework: str, project_key: str, test_execution_key: str) -> None:
    if framework not in FRAMEWORKS:
        fail(f"framework không hợp lệ: {framework}")

    if not re.fullmatch(r"[A-Z][A-Z0-9]+", project_key):
        fail(f"PROJECT_KEY không hợp lệ: '{project_key}'")

    if test_execution_key and not re.fullmatch(r"[A-Z][A-Z0-9]+-[0-9]+", test_execution_key):
        fail(f"TEST_EXECUTION_KEY không hợp lệ: '{test_execution_key}'")

    for name in REQUIRED_VARIABLES:
        if not os.environ.get(name):
            fail(f"thiếu repository variable {name}")


def run_tests(framework: str) -> int:
    """Chạy test, trả về exit code. Không raise khi fail để còn upload report."""
    config = FRAMEWORKS[framework]
    for command in config["commands"]:
        print(f"$ {command}  (cwd={config['cwd']})", flush=True)
        result = subprocess.run(command, shell=True, cwd=ROOT / config["cwd"])
        if result.returncode != 0:
            return result.returncode
    return 0


def upload_report(framework: str, project_key: str, test_execution_key: str) -> int:
    """Upload report lên AgileTest bằng agiletest-cli (chạy trong Docker)."""
    report = FRAMEWORKS[framework]["report"]

    command = [
        "docker", "run", "--rm",
        "-e", f"AGILETEST_BASE_URL={os.environ['BASE_URL']}",
        "-e", f"AGILETEST_AUTH_BASE_URL={os.environ['BASE_AUTH_URL']}",
        "-e", f"AGILETEST_CLIENT_ID={os.environ['CLIENT_ID']}",
        "-e", f"AGILETEST_CLIENT_SECRET={os.environ['CLIENT_SECRET']}",
        "-v", f"{REPORTS_DIR}:/reports",
        "ghcr.io/agiletestapp/agiletest-cli:latest",
        "test-execution", "import",
        "--framework-type", framework,
        "--project-key", project_key,
    ]

    if test_execution_key:
        if framework in FRAMEWORKS_WITHOUT_EXECUTION_KEY:
            print(f"NOTICE: bỏ qua TEST_EXECUTION_KEY vì {framework} không hỗ trợ")
        else:
            command += ["--test-execution-key", test_execution_key]

    command.append(f"/reports/{report}")

    return subprocess.run(command).returncode


def main() -> None:
    if len(sys.argv) != 2:
        fail("thiếu tên framework. Usage: run_and_upload.py <framework>")

    framework = sys.argv[1]
    project_key = os.environ.get("PROJECT_KEY", "")
    test_execution_key = os.environ.get("TEST_EXECUTION_KEY", "")

    validate(framework, project_key, test_execution_key)
    REPORTS_DIR.mkdir(exist_ok=True)

    test_rc = run_tests(framework)
    print(f"Test exit code: {test_rc}")

    upload_rc = upload_report(framework, project_key, test_execution_key)
    if upload_rc != 0:
        fail("upload lên AgileTest thất bại")  # exit 1
    if test_rc != 0:
        print(f"ERROR: test của {framework} fail (report đã được upload)")
        sys.exit(test_rc)


if __name__ == "__main__":
    main()
