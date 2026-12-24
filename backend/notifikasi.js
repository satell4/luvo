const express = require('express');
const db = require('./database');

const router = express.Router();

function buat(userId, judul, pesan, tipe, pesananId) {
  if (!userId) return;
  db.prepare(`INSERT INTO notifikasi
    (user_id, judul, pesan, tipe, pesanan_id, dibuat_pada)
    VALUES (?, ?, ?, ?, ?, ?)`)
    .run(userId, judul, pesan, tipe, pesananId, new Date().toISOString());
}

function untukSemuaMitra(judul, pesan, tipe, pesananId) {
  for (const { id } of db.prepare("SELECT id FROM users WHERE role = 'merchant'").all()) {
    buat(id, judul, pesan, tipe, pesananId);
  }
}

function idValid(value) {
  const id = Number(value);
  return Number.isSafeInteger(id) && id > 0 ? id : null;
}

router.get('/', (req, res) => {
  const userId = req.user.id;
  const daftar = db.prepare(`SELECT id, user_id AS userId, judul, pesan, tipe,
    pesanan_id AS pesananId, dibaca, dibuat_pada AS waktu
    FROM notifikasi WHERE user_id = ? ORDER BY id DESC`).all(userId);
  res.json(daftar.map(item => ({ ...item, dibaca: Boolean(item.dibaca) })));
});

router.patch('/dibaca-semua', (req, res) => {
  const userId = req.user.id;
  db.prepare('UPDATE notifikasi SET dibaca = 1 WHERE user_id = ?').run(userId);
  res.json({ berhasil: true });
});

router.patch('/:id/dibaca', (req, res) => {
  const id = idValid(req.params.id);
  const userId = req.user.id;
  if (!id) return res.status(400).json({ pesan: 'ID tidak valid' });
  const hasil = db.prepare('UPDATE notifikasi SET dibaca = 1 WHERE id = ? AND user_id = ?')
    .run(id, userId);
  if (!hasil.changes) return res.status(404).json({ pesan: 'Notifikasi tidak ditemukan' });
  res.json({ berhasil: true });
});

module.exports = { router, buat, untukSemuaMitra };
