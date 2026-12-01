from behave import given


@given("a status step that passes")
def step_passes(context):
    assert 1 + 1 == 2


@given("a status step that fails an assertion")
def step_fails(context):
    assert 1 + 1 == 3


@given("a status step that throws an error")
def step_throws(context):
    raise RuntimeError("Unexpected error")


@given("a status step that is skipped")
def step_skipped(context):
    context.scenario.skip("Skipped with scenario.skip()")
