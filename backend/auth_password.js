const { randomBytes, scryptSync, timingSafeEqual } = require('node:crypto');
const passwordHash = password => {
  const salt = randomBytes(16).toString('hex');
  return `scrypt:${salt}:${scryptSync(password, salt, 64).toString('hex')}`;
};
const passwordCocok = (password, stored) => {
  const [algo, salt, expected] = String(stored).split(':');
  if (algo !== 'scrypt' || !salt || !expected || expected.length !== 128) return false;
  return timingSafeEqual(scryptSync(password, salt, 64), Buffer.from(expected, 'hex'));
};
module.exports = { passwordHash, passwordCocok };
