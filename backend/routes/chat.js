const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { body, param, validationResult, query } = require('express-validator');

const { pool } = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// ==================== LIST TEACHERS ====================
router.get(
  '/teachers',
  authenticateToken,
  async (req, res) => {
    try {
      const [teachers] = await pool.query(
        `SELECT id, display_name, photo_url, primary_language
         FROM users
         WHERE role = 'teacher' AND is_locked = FALSE
         ORDER BY display_name ASC`
      );

      res.json({
        success: true,
        data: teachers.map((t) => ({
          id: t.id,
          displayName: t.display_name,
          photoUrl: t.photo_url,
          primaryLanguage: t.primary_language
        }))
      });
    } catch (error) {
      console.error('List teachers error:', error);
      res.status(500).json({
        success: false,
        message: 'Failed to list teachers',
        error: error.message
      });
    }
  }
);

// ==================== CHAT CONTACTS ====================
router.get('/contacts', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const role = req.user.role || 'student';
    const requestedRole = (req.query.role || '').toString();

    let targetRole = 'teacher';
    if (role === 'teacher' || role === 'admin') {
      targetRole = requestedRole === 'teacher' ? 'teacher' : 'student';
    } else if (requestedRole && requestedRole !== 'teacher') {
      return res.status(403).json({
        success: false,
        message: 'Students can only chat with teachers'
      });
    }

    const [contacts] = await pool.query(
      `SELECT u.id AS id,
              u.display_name AS displayName,
              u.photo_url AS photoUrl,
              last_msg.content AS lastMessage,
              last_msg.created_at AS lastMessageAt,
              last_msg.sender_id AS lastSenderId,
              last_msg.receiver_id AS lastReceiverId,
              (
                SELECT COUNT(*)
                FROM chat_messages cm2
                WHERE cm2.receiver_id = ?
                  AND cm2.sender_id = u.id
                  AND cm2.is_read = FALSE
              ) AS unreadCount
       FROM users u
       LEFT JOIN chat_messages last_msg ON last_msg.id = (
         SELECT cm.id
         FROM chat_messages cm
         WHERE (cm.sender_id = ? AND cm.receiver_id = u.id)
            OR (cm.sender_id = u.id AND cm.receiver_id = ?)
         ORDER BY cm.created_at DESC
         LIMIT 1
       )
       WHERE u.role = ? AND u.is_locked = FALSE
       ORDER BY last_msg.created_at DESC, u.display_name ASC`,
      [userId, userId, userId, targetRole]
    );

    res.json({
      success: true,
      data: contacts.map((c) => ({
        id: c.id,
        displayName: c.displayName,
        photoUrl: c.photoUrl,
        lastMessage: c.lastMessage,
        lastMessageAt: c.lastMessageAt,
        lastSenderId: c.lastSenderId,
        lastReceiverId: c.lastReceiverId,
        unreadCount: Number(c.unreadCount || 0)
      }))
    });
  } catch (error) {
    console.error('List contacts error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to list chat contacts',
      error: error.message
    });
  }
});

// ==================== GET MESSAGES ====================
router.get(
  '/messages/:partnerId',
  authenticateToken,
  [
    param('partnerId').isString().notEmpty(),
    query('limit').optional().isInt({ min: 1, max: 200 })
  ],
  async (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Validation failed',
          errors: errors.array()
        });
      }

      const userId = req.user.id;
      const partnerId = req.params.partnerId;
      const limit = Number(req.query.limit) || 50;

      const [users] = await pool.query(
        'SELECT id, role, is_locked FROM users WHERE id = ?',
        [partnerId]
      );

      if (users.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      if (users[0].is_locked) {
        return res.status(403).json({
          success: false,
          message: 'User is locked'
        });
      }

      const [messages] = await pool.query(
        `SELECT id, sender_id, receiver_id, content, type, media_url, is_read, created_at
         FROM chat_messages
         WHERE (sender_id = ? AND receiver_id = ?)
            OR (sender_id = ? AND receiver_id = ?)
         ORDER BY created_at DESC
         LIMIT ?`,
        [userId, partnerId, partnerId, userId, limit]
      );

      await pool.query(
        `UPDATE chat_messages
         SET is_read = TRUE
         WHERE receiver_id = ?
           AND sender_id = ?
           AND is_read = FALSE`,
        [userId, partnerId]
      );

      res.json({
        success: true,
        data: messages
          .map((m) => ({
            id: m.id,
            senderId: m.sender_id,
            receiverId: m.receiver_id,
            content: m.content,
            type: m.type,
            mediaUrl: m.media_url,
            isRead: !!m.is_read,
            createdAt: m.created_at
          }))
          .reverse()
      });
    } catch (error) {
      console.error('Get messages error:', error);
      res.status(500).json({
        success: false,
        message: 'Failed to load messages',
        error: error.message
      });
    }
  }
);

// ==================== SEND MESSAGE ====================
router.post(
  '/messages',
  authenticateToken,
  [
    body('receiverId').isString().notEmpty(),
    body('content').optional().isString(),
    body('type').optional().isIn(['text', 'audio', 'image']),
    body('mediaUrl').optional().isString()
  ],
  async (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Validation failed',
          errors: errors.array()
        });
      }

      const senderId = req.user.id;
      const receiverId = req.body.receiverId;
      const type = req.body.type || 'text';
      const content = (req.body.content || '').trim();
      const mediaUrl = req.body.mediaUrl || null;

      if (senderId === receiverId) {
        return res.status(400).json({
          success: false,
          message: 'Cannot send message to yourself'
        });
      }

      if (type === 'text' && content.length === 0) {
        return res.status(400).json({
          success: false,
          message: 'Message content is required'
        });
      }

      const [receiver] = await pool.query(
        'SELECT id, role, is_locked FROM users WHERE id = ?',
        [receiverId]
      );

      if (receiver.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Receiver not found'
        });
      }

      if (receiver[0].is_locked) {
        return res.status(403).json({
          success: false,
          message: 'Receiver is locked'
        });
      }

      const senderRole = req.user.role || 'student';
      const receiverRole = receiver[0].role;
      const isTeacherConversation =
        ['teacher', 'admin'].includes(senderRole) ||
        ['teacher', 'admin'].includes(receiverRole);

      if (!isTeacherConversation) {
        return res.status(403).json({
          success: false,
          message: 'Chat is only available with teachers'
        });
      }

      const messageId = uuidv4();
      await pool.query(
        `INSERT INTO chat_messages
         (id, sender_id, receiver_id, content, type, media_url)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [messageId, senderId, receiverId, content, type, mediaUrl]
      );

      res.status(201).json({
        success: true,
        message: 'Message sent',
        data: {
          id: messageId,
          senderId,
          receiverId,
          content,
          type,
          mediaUrl,
          isRead: false,
          createdAt: new Date().toISOString()
        }
      });
    } catch (error) {
      console.error('Send message error:', error);
      res.status(500).json({
        success: false,
        message: 'Failed to send message',
        error: error.message
      });
    }
  }
);

// ==================== MARK READ ====================
router.post(
  '/messages/:partnerId/read',
  authenticateToken,
  [param('partnerId').isString().notEmpty()],
  async (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Validation failed',
          errors: errors.array()
        });
      }

      const userId = req.user.id;
      const partnerId = req.params.partnerId;

      await pool.query(
        `UPDATE chat_messages
         SET is_read = TRUE
         WHERE receiver_id = ?
           AND sender_id = ?
           AND is_read = FALSE`,
        [userId, partnerId]
      );

      res.json({
        success: true,
        message: 'Messages marked as read'
      });
    } catch (error) {
      console.error('Mark read error:', error);
      res.status(500).json({
        success: false,
        message: 'Failed to update read status',
        error: error.message
      });
    }
  }
);

module.exports = router;
