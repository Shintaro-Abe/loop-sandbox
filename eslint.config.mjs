import js from "@eslint/js";

export default [
  {
    ignores: ["node_modules/**", ".loop/**"],
  },
  {
    ...js.configs.recommended,
    files: ["src/**/*.js", "test/**/*.js", "eslint.config.mjs"],
    languageOptions: {
      ecmaVersion: 2022,
      sourceType: "module",
      globals: {
        console: "readonly",
        process: "readonly",
      },
    },
  },
];
