import { test } from "node:test";
import assert from "node:assert/strict";
import { add, subtract, multiply, divide, negate } from "../src/calc.js";

test("add", () => {
  assert.equal(add(1, 2), 3);
  assert.equal(add(-1, 1), 0);
});

test("subtract", () => {
  assert.equal(subtract(5, 3), 2);
});

test("multiply", () => {
  assert.equal(multiply(3, 4), 12);
});

test("divide", () => {
  assert.equal(divide(10, 2), 5);
  assert.throws(() => divide(1, 0), /division by zero/);
});

test("negate", () => {
  assert.equal(negate(5), -5);
  assert.equal(negate(-3), 3);
  assert.equal(negate(0), -0);
});
