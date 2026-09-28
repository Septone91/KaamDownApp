const crypto = require("crypto");

const TOMBSTONE_SALT = process.env.TOMBSTONE_SALT || "fallback_salt_for_kaamdown";

function hashIdentifier(value, salt = TOMBSTONE_SALT) {
  return crypto
    .createHmac("sha256", salt)
    .update(value.toLowerCase().trim())
    .digest("hex");
}

function calculateRating(currentAverage, currentCount, newRating) {
  const count = currentCount || 0;
  const average = currentAverage || 0.0;
  const rating = newRating || 0;
  const newCount = count + 1;

  return {
    count: newCount,
    average: ((average * count) + rating) / newCount,
  };
}

module.exports = { hashIdentifier, calculateRating };
