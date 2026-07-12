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
 * 2つの数を除算する。0除算はエラー。
 * @param {number} a
 * @param {number} b
 * @returns {number}
 */
export function divide(a, b) {
  if (b === 0) {
    throw new Error("division by zero");
  }
  return a / b;
}

/**
 * 数値の符号を反転して返す。
 * @param {number} a
 * @returns {number}
 */
export function negate(a) {
  return -a;
}
