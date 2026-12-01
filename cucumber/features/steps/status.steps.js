const { Given } = require("@cucumber/cucumber");
const assert = require("assert");

Given("a status step that passes", function () {
  assert.strictEqual(1 + 1, 2);
});

Given("a status step that fails an assertion", function () {
  assert.strictEqual(1 + 1, 3);
});

Given("a status step that throws an error", function () {
  throw new Error("Unexpected error");
});

Given("a status step that is skipped", function () {
  return "skipped";
});

Given("a status step that is pending", function () {
  return "pending";
});

// Two definitions match the same step text => "ambiguous"
Given("a status step that is ambiguous", function () {});
Given(/^a status step that is ambiguous$/, function () {});
