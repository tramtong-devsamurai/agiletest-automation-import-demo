module.exports = {
  default: {
    require: ["cucumber/features/steps/calculate.steps.js"],
    format: [
      "progress", // Progress bar in the console
      "json:reports/cucumber-report.json",
    ],
    paths: ["cucumber/features/calculate.feature"],
    formatOptions: {
      snippetInterface: "async-await", // Use async/await in generated step definitions
    },
  },
  // yarn cucumber-status-test -> npx cucumber-js --config cucumber/cucumber.config.js --profile status
  status: {
    require: ["cucumber/features/steps/status.steps.js"],
    format: ["progress", "json:reports/cucumber-status-report.json"],
    paths: ["cucumber/features/status/status.feature"],
  },
};
