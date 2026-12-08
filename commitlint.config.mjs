export default {
  extends: ["@commitlint/config-conventional"],
  plugins: [
    {
      rules: {
        "subject-starts-lowercase": ({ subject }) => [
          /^\p{Ll}/u.test(subject ?? ""),
          "subject must start with a lowercase letter",
        ],
        "subject-trailing-punctuation": ({ subject }) => [
          !/[.!?,;:]$/.test(subject ?? ""),
          "subject must not end with sentence punctuation",
        ],
      },
    },
  ],
  rules: {
    "body-leading-blank": [2, "always"],
    "body-max-line-length": [2, "always", 72],
    "footer-leading-blank": [2, "always"],
    "header-max-length": [1, "always", 50],
    "subject-case": [0],
    "subject-full-stop": [0],
    "subject-starts-lowercase": [2, "always"],
    "subject-trailing-punctuation": [2, "always"],
    "type-enum": [
      2,
      "always",
      ["feat", "fix", "docs", "style", "refactor", "test", "chore", "build", "perf"],
    ],
  },
};
