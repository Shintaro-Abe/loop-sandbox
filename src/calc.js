/**
 * 2つの数を加算する。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 */
export function add(a, b) {
  return a + b;
}

/**
 * 2つの数を減算する。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 */
export function subtract(a, b) {
  return a - b;
}

/**
 * 2つの数を乗算する。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 */
export function multiply(a, b) {
  return a * b;
}

/**
 * 2つの数を除算する。0除算時は RangeError（メッセージ「0で割ることはできません。」）を投げる。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 * @throws {RangeError} b が 0 の場合
 */
export function divide(a, b) {
  if (b === 0) {
    throw new RangeError("0で割ることはできません。");
  }
  return a / b;
}
