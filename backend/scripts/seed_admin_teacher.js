const bcrypt = require('bcryptjs');

const { pool } = require('../config/database');

const defaultUsers = [
    {
        id: 'admin-001',
        email: 'admin@languageapp.com',
        password: 'admin123',
        displayName: 'Admin',
        role: 'admin'
    },
    {
        id: 'teacher-001',
        email: 'teacher@languageapp.com',
        password: 'teacher123',
        displayName: 'Nguyen Van A',
        role: 'teacher'
    }
];

const ensureUser = async (user) => {
    const { id, email, password, displayName, role } = user;
    const passwordHash = await bcrypt.hash(password, 10);

    const [existing] = await pool.query(
        'SELECT id FROM users WHERE email = ? OR id = ? LIMIT 1',
        [email, id]
    );

    let userId = id;
    if (existing.length > 0) {
        userId = existing[0].id;
        await pool.query(
            `UPDATE users
       SET email = ?, password_hash = ?, display_name = ?, role = ?, is_locked = FALSE
       WHERE id = ?`,
            [email, passwordHash, displayName, role, userId]
        );
        console.log(`Updated ${role} user: ${email} (id: ${userId})`);
    } else {
        await pool.query(
            `INSERT INTO users (id, email, password_hash, display_name, role)
       VALUES (?, ?, ?, ?, ?)`,
            [id, email, passwordHash, displayName, role]
        );
        console.log(`Created ${role} user: ${email} (id: ${id})`);
    }

    await pool.query(
        'INSERT IGNORE INTO user_settings (user_id) VALUES (?)',
        [userId]
    );
    await pool.query(
        'INSERT IGNORE INTO user_progress (user_id) VALUES (?)',
        [userId]
    );
};

const main = async () => {
    try {
        for (const user of defaultUsers) {
            await ensureUser(user);
        }
        console.log('Seed admin/teacher completed.');
    } catch (error) {
        console.error('Seed admin/teacher failed:', error.message);
        process.exitCode = 1;
    } finally {
        await pool.end();
    }
};

main();
