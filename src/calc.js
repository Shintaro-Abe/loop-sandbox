/**
 * 引数が number 型でない場合に TypeError を投げる。
 * @param {*} a
 * @param {*} b
 */
function assertNumbers(a, b) {
  if (typeof a !== "number" || typeof b !== "number") {
    throw new TypeError("引数は数値である必要があります");
  }
}

/**
 * 2つの数を加算する。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 * @throws {TypeError} a または b が number 型でない場合
 */
export function add(a, b) {
  assertNumbers(a, b);
  return a + b;
}

/**
 * 2つの数を減算する。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 * @throws {TypeError} a または b が number 型でない場合
 */
export function subtract(a, b) {
  assertNumbers(a, b);
  return a - b;
}

/**
 * 2つの数を乗算する。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 * @throws {TypeError} a または b が number 型でない場合
 */
export function multiply(a, b) {
  assertNumbers(a, b);
  return a * b;
}

/**
 * 2つの数を除算する。0除算はエラー。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 * @throws {TypeError} a または b が number 型でない場合
 */
export function divide(a, b) {
  assertNumbers(a, b);
  if (b === 0) {
    throw new Error("division by zero");
  }
  return a / b;
}
