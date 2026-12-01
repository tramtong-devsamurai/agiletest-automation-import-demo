# Scenarios covering the Cucumber JSON statuses imported by AgileTest:
# https://docs.devsamurai.com/agiletest/cucumber-behave-json-report
#
# NOTE: Cucumber reports must carry an issue key tag (@V5-xxx) that matches an
# EXISTING test in AgileTest. Replace the placeholder keys below with real ones.
#
# Failed / pending / undefined / ambiguous scenarios are intentionally not green,
# so this feature only runs via `yarn cucumber-status-test`.
Feature: Cucumber status

  @V5-201
  Scenario: Status passed
    Given a status step that passes

  @V5-202
  Scenario: Status failed - assertion error
    Given a status step that fails an assertion

  @V5-203
  Scenario: Status failed - thrown error
    Given a status step that throws an error

  @V5-204
  Scenario: Status skipped - step returns skipped
    Given a status step that is skipped

  @V5-205
  Scenario: Status pending
    Given a status step that is pending

  @V5-206
  Scenario: Status undefined - step has no definition
    Given a status step that has no definition

  @V5-207
  Scenario: Status ambiguous - multiple matching definitions
    Given a status step that is ambiguous
