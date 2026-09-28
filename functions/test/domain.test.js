const { test } = require("node:test");
const assert = require("node:assert/strict");
const { calculateRating, hashIdentifier } = require("../domain");

const TEST_SALT = "unit-test-salt";

test("hashIdentifier normalizes case and surrounding whitespace", () => {
  assert.equal(
    hashIdentifier("  User@Example.com  ", TEST_SALT),
    hashIdentifier("user@example.com", TEST_SALT),
  );
});

test("hashIdentifier returns a deterministic SHA-256 HMAC", () => {
  assert.equal(
    hashIdentifier("user@example.com", TEST_SALT),
    "861b7b36eb3e441babb730811bd6dd276c0f6b5cdcc38390254ec9e3b91d03bc",
  );
});

test("calculateRating adds a rating to an existing average", () => {
  assert.deepEqual(calculateRating(4, 2, 2), { count: 3, average: 10 / 3 });
});

test("calculateRating initializes an empty rating from zero values", () => {
  assert.deepEqual(calculateRating(0, 0, 5), { count: 1, average: 5 });
});

test("calculateRating preserves existing zero-default behavior", () => {
  assert.deepEqual(calculateRating(undefined, undefined, undefined), {
    count: 1,
    average: 0,
  });
});
