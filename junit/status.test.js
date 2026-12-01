// Test cases covering the JUnit XML statuses imported by AgileTest:
// https://docs.devsamurai.com/agiletest/junit-xml-report
//
// jest-junit mapping:
//   passed        -> <testcase> with no child tag        => Passed
//   test.skip     -> <testcase><skipped/></testcase>     => Skipped
//   test.todo     -> <testcase/> (no child tag)          => Passed on AgileTest
//   failed        -> <testcase><failure .../></testcase> => Failed
//   thrown error  -> <testcase><failure .../></testcase> => Failed
//
// The failing cases are intentionally red, so they only run when
// JUNIT_STATUS_INCLUDE_FAILURES=true (see `yarn junit-status-test`),
// keeping the default `junit-test` run green.
//
// Statuses Jest cannot produce (blocked, retest, query, todo, multiple tags
// priority) are covered by the handwritten fixture:
// junit/fixtures/junit-status-report.xml

const includeFailures = process.env.JUNIT_STATUS_INCLUDE_FAILURES === "true";
const failing = includeFailures ? test : test.skip;

describe("JUnit status", () => {
  test("status passed - no child tag", () => {
    expect(1 + 1).toBe(2);
  });

  test.skip("status skipped - test.skip", () => {
    expect(true).toBe(false);
  });

  test.todo("status skipped - test.todo");

  failing("status failed - assertion error", () => {
    expect(1 + 1).toBe(3);
  });

  failing("status failed - thrown error", () => {
    throw new Error("Unexpected error");
  });
});
