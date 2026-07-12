import { test } from "node:test";
import assert from "node:assert/strict";
import { add, subtract, multiply, divide } from "../src/calc.js";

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
  assert.throws(
    () => divide(1, 0),
    (err) =>
      err instanceof RangeError && err.message === "0で割ることはできません。",
  );
});
