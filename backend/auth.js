const { randomBytes, createHash } = require('node:crypto');
const db = require('./database');

const hash = value => createHash('sha256').update(value).digest('hex');
const { passwordHash, passwordCocok } = require('./auth_password');

function buatSesi(userId) {
  const token = randomBytes(32).toString('hex');
  db.prepare('INSERT INTO sesi (token_hash, user_id, kedaluwarsa) VALUES (?, ?, ?)')
    .run(hash(token), userId, new Date(Date.now() + 7 * 86400000).toISOString());
  return token;
}

function wajibLogin(req, res, next) {
  const token = /^Bearer ([a-f0-9]{64})$/.exec(req.get('authorization') || '')?.[1];
  const user = token && db.prepare(`SELECT u.* FROM sesi s JOIN users u ON u.id = s.user_id
    WHERE s.token_hash = ? AND s.kedaluwarsa > ?`).get(hash(token), new Date().toISOString());
  if (!user) return res.status(401).json({ pesan: 'Silakan login kembali' });
  req.user = user;
  next();
}

const wajibRole = role => (req, res, next) => req.user.role === role
  ? next() : res.status(403).json({ pesan: 'Akses tidak diizinkan' });

module.exports = { passwordHash, passwordCocok, buatSesi, wajibLogin, wajibRole, hash };
