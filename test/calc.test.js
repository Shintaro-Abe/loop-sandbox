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
  assert.throws(() => divide(1, 0), /division by zero/);
});

// 型検証テスト用: 意図的に不正な型を渡すため any にキャスト
const anyAdd = /** @type {any} */ (add);
const anySubtract = /** @type {any} */ (subtract);
const anyMultiply = /** @type {any} */ (multiply);
const anyDivide = /** @type {any} */ (divide);

test("add throws TypeError on non-number arguments", () => {
  assert.throws(() => anyAdd("1", 2), {
    name: "TypeError",
    message: "引数は数値である必要があります",
  });
  assert.throws(() => anyAdd(1, null), TypeError);
});

test("subtract throws TypeError on non-number arguments", () => {
  assert.throws(() => anySubtract("5", 3), {
    name: "TypeError",
    message: "引数は数値である必要があります",
  });
  assert.throws(() => anySubtract(5, undefined), TypeError);
});

test("multiply throws TypeError on non-number arguments", () => {
  assert.throws(() => anyMultiply("3", 4), {
    name: "TypeError",
    message: "引数は数値である必要があります",
  });
  assert.throws(() => anyMultiply(3, {}), TypeError);
});

test("divide throws TypeError on non-number arguments", () => {
  assert.throws(() => anyDivide("10", 2), {
    name: "TypeError",
    message: "引数は数値である必要があります",
  });
  assert.throws(() => anyDivide(10, []), TypeError);
});

test("NaN is accepted as a number", () => {
  assert.ok(Number.isNaN(add(NaN, 1)));
  assert.ok(Number.isNaN(subtract(NaN, 1)));
  assert.ok(Number.isNaN(multiply(NaN, 1)));
  assert.ok(Number.isNaN(divide(NaN, 1)));
});
