// Test cases covering the NUnit result statuses imported by AgileTest.
//
// NUnit 3 mapping (test-case result / label):
//   passed         -> result="Passed"
//   Assert.Ignore  -> result="Skipped" label="Ignored"
//   [Ignore]       -> result="Skipped" label="Ignored"
//   [Explicit]     -> result="Skipped" label="Explicit" (not run unless selected)
//   Inconclusive   -> result="Inconclusive"
//   Assert.Warn    -> result="Warning"
//   assertion fail -> result="Failed" label="" (<failure>)
//   thrown error   -> result="Failed" label="Error" (<failure>)
//
// The failing cases are intentionally red, so they only run when
// NUNIT_STATUS_INCLUDE_FAILURES=true (see `yarn nunit-status-test`),
// keeping the default `nunit-test` run green.
//
// Handwritten fixture with every status: nunit.test/fixtures/nunit-status-report.xml

namespace StatusTests
{
    [TestFixture]
    public class NUnitStatusTests
    {
        private static void RequireFailures()
        {
            if (Environment.GetEnvironmentVariable("NUNIT_STATUS_INCLUDE_FAILURES") != "true")
            {
                Assert.Ignore("Set NUNIT_STATUS_INCLUDE_FAILURES=true to run failing cases");
            }
        }

        [Test]
        public void Status_Passed()
        {
            Assert.That(1 + 1, Is.EqualTo(2));
        }

        [Test]
        public void Status_Skipped_AssertIgnore()
        {
            Assert.Ignore("Skipped with Assert.Ignore");
        }

        [Test]
        [Ignore("Skipped with Ignore attribute")]
        public void Status_Skipped_IgnoreAttribute()
        {
            Assert.Fail("Should never run");
        }

        [Test]
        [Explicit("Skipped because explicit")]
        public void Status_Skipped_Explicit()
        {
            Assert.Fail("Should never run");
        }

        [Test]
        public void Status_Inconclusive()
        {
            Assert.Inconclusive("Inconclusive result");
        }

        [Test]
        public void Status_Warning()
        {
            Assert.Warn("Warning result");
        }

        [Test]
        public void Status_Failed_AssertionError()
        {
            RequireFailures();
            Assert.That(1 + 1, Is.EqualTo(3));
        }

        [Test]
        public void Status_Failed_ThrownError()
        {
            RequireFailures();
            throw new InvalidOperationException("Unexpected error");
        }
    }
}
