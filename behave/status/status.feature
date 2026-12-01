# Scenarios covering the Behave JSON statuses imported by AgileTest:
# https://docs.devsamurai.com/agiletest/cucumber-behave-json-report
#
# NOTE: Behave reports must carry an issue key tag (@V5-xxx) that matches an
# EXISTING test in AgileTest. Replace the placeholder keys below with real ones.
#
# Failed / undefined scenarios are intentionally not green, so run this via
# `yarn behave-status-test`.
Feature: Behave status

  @V5-211
  Scenario: Status passed
    Given a status step that passes

  @V5-212
  Scenario: Status failed - assertion error
    Given a status step that fails an assertion

  @V5-213
  Scenario: Status failed - thrown error
    Given a status step that throws an error

  @V5-214
  Scenario: Status skipped - scenario.skip()
    Given a status step that is skipped

  @V5-215
  Scenario: Status undefined - step has no definition
    Given a status step that has no definition
