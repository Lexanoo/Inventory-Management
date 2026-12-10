const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const app = express();
const PORT = process.env.PORT || 4000;
const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key-change-in-production';

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Database setup
const dbPath = path.join(__dirname, 'inventory.db');
const db = new sqlite3.Database(dbPath);

// Initialize database
db.serialize(() => {
  // Users table
  db.run(`CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    name TEXT NOT NULL,
    created_at TEXT NOT NULL
  )`);

  // Products table
  db.run(`CREATE TABLE IF NOT EXISTS products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT,
    category TEXT,
    price REAL NOT NULL,
    current_stock INTEGER NOT NULL,
    min_stock_level INTEGER DEFAULT 10,
    barcode TEXT,
    qr_code TEXT,
    image_url TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
  )`);

  // Transactions table
  db.run(`CREATE TABLE IF NOT EXISTS transactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL,
    product_name TEXT NOT NULL,
    type TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    total_amount REAL NOT NULL,
    notes TEXT,
    created_at TEXT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products (id)
  )`);

  // Suppliers table
  db.run(`CREATE TABLE IF NOT EXISTS suppliers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    address TEXT,
    contact_person TEXT,
    auto_reorder_enabled INTEGER DEFAULT 0,
    reorder_threshold INTEGER,
    created_at TEXT NOT NULL
  )`);

  // Product-Supplier mapping
  db.run(`CREATE TABLE IF NOT EXISTS product_suppliers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL,
    supplier_id INTEGER NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products (id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
  )`);

  // Create default admin user
  db.get('SELECT * FROM users WHERE email = ?', ['admin@inventory.com'], (err, row) => {
    if (!row) {
      const hashedPassword = bcrypt.hashSync('admin123', 10);
      db.run(
        'INSERT INTO users (email, password, name, created_at) VALUES (?, ?, ?, ?)',
        ['admin@inventory.com', hashedPassword, 'Admin User', new Date().toISOString()]
      );
    }
  });
});

// JWT Authentication Middleware
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid or expired token' });
    }
    req.user = user;
    next();
  });
};

// Auth Routes
app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;

  db.get('SELECT * FROM users WHERE email = ?', [email], (err, user) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }

    if (!user || !bcrypt.compareSync(password, user.password)) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = jwt.sign(
      { id: user.id, email: user.email },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
      },
    });
  });
});

app.post('/api/auth/signup', (req, res) => {
  const { email, password, name } = req.body;

  db.get('SELECT * FROM users WHERE email = ?', [email], (err, existingUser) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }

    if (existingUser) {
      return res.status(400).json({ error: 'User already exists' });
    }

    const hashedPassword = bcrypt.hashSync(password, 10);

    db.run(
      'INSERT INTO users (email, password, name, created_at) VALUES (?, ?, ?, ?)',
      [email, hashedPassword, name, new Date().toISOString()],
      function (err) {
        if (err) {
          return res.status(500).json({ error: 'Failed to create user' });
        }

        const token = jwt.sign(
          { id: this.lastID, email },
          JWT_SECRET,
          { expiresIn: '7d' }
        );

        res.status(201).json({
          token,
          user: {
            id: this.lastID,
            email,
            name,
          },
        });
      }
    );
  });
});

// Product Routes
app.get('/api/products', authenticateToken, (req, res) => {
  db.all('SELECT * FROM products ORDER BY name', (err, products) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(products);
  });
});

app.get('/api/products/:id', authenticateToken, (req, res) => {
  db.get('SELECT * FROM products WHERE id = ?', [req.params.id], (err, product) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }
    if (!product) {
      return res.status(404).json({ error: 'Product not found' });
    }
    res.json(product);
  });
});

app.get('/api/products/barcode/:barcode', authenticateToken, (req, res) => {
  db.get('SELECT * FROM products WHERE barcode = ?', [req.params.barcode], (err, product) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }
    if (!product) {
      return res.status(404).json({ error: 'Product not found' });
    }
    res.json(product);
  });
});

app.post('/api/products', authenticateToken, (req, res) => {
  const { name, description, category, price, currentStock, minStockLevel, barcode, qrCode, imageUrl } = req.body;

  db.run(
    'INSERT INTO products (name, description, category, price, current_stock, min_stock_level, barcode, qr_code, image_url, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [name, description || '', category || 'General', price, currentStock, minStockLevel || 10, barcode || null, qrCode || null, imageUrl || null, new Date().toISOString(), new Date().toISOString()],
    function (err) {
      if (err) {
        return res.status(500).json({ error: 'Failed to create product' });
      }
      res.status(201).json({ id: this.lastID, message: 'Product created successfully' });
    }
  );
});

app.put('/api/products/:id', authenticateToken, (req, res) => {
  const { name, description, category, price, currentStock, minStockLevel, barcode, qrCode, imageUrl } = req.body;

  db.run(
    'UPDATE products SET name = ?, description = ?, category = ?, price = ?, current_stock = ?, min_stock_level = ?, barcode = ?, qr_code = ?, image_url = ?, updated_at = ? WHERE id = ?',
    [name, description || '', category || 'General', price, currentStock, minStockLevel || 10, barcode || null, qrCode || null, imageUrl || null, new Date().toISOString(), req.params.id],
    function (err) {
      if (err) {
        return res.status(500).json({ error: 'Failed to update product' });
      }
      if (this.changes === 0) {
        return res.status(404).json({ error: 'Product not found' });
      }
      res.json({ message: 'Product updated successfully' });
    }
  );
});

app.delete('/api/products/:id', authenticateToken, (req, res) => {
  db.run('DELETE FROM products WHERE id = ?', [req.params.id], function (err) {
    if (err) {
      return res.status(500).json({ error: 'Failed to delete product' });
    }
    if (this.changes === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }
    res.json({ message: 'Product deleted successfully' });
  });
});

// Transaction Routes
app.get('/api/transactions', authenticateToken, (req, res) => {
  const { productId, type, startDate, endDate } = req.query;
  let query = 'SELECT * FROM transactions WHERE 1=1';
  const params = [];

  if (productId) {
    query += ' AND product_id = ?';
    params.push(productId);
  }
  if (type) {
    query += ' AND type = ?';
    params.push(type);
  }
  if (startDate) {
    query += ' AND created_at >= ?';
    params.push(startDate);
  }
  if (endDate) {
    query += ' AND created_at <= ?';
    params.push(endDate);
  }

  query += ' ORDER BY created_at DESC';

  db.all(query, params, (err, transactions) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(transactions);
  });
});

app.post('/api/transactions', authenticateToken, (req, res) => {
  const { productId, productName, type, quantity, unitPrice, totalAmount, notes } = req.body;

  // Get current stock
  db.get('SELECT current_stock FROM products WHERE id = ?', [productId], (err, product) => {
    if (err || !product) {
      return res.status(404).json({ error: 'Product not found' });
    }

    // Calculate new stock
    let newStock = product.current_stock;
    if (type === 'sale' || type === 'adjustment') {
      newStock -= quantity;
    } else if (type === 'purchase') {
      newStock += quantity;
    }

    // Update product stock
    db.run(
      'UPDATE products SET current_stock = ?, updated_at = ? WHERE id = ?',
      [newStock, new Date().toISOString(), productId],
      (err) => {
        if (err) {
          return res.status(500).json({ error: 'Failed to update stock' });
        }

        // Create transaction
        db.run(
          'INSERT INTO transactions (product_id, product_name, type, quantity, unit_price, total_amount, notes, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [productId, productName, type, quantity, unitPrice, totalAmount, notes || null, new Date().toISOString()],
          function (err) {
            if (err) {
              return res.status(500).json({ error: 'Failed to create transaction' });
            }
            res.status(201).json({ id: this.lastID, message: 'Transaction created successfully' });
          }
        );
      }
    );
  });
});

// Supplier Routes
app.get('/api/suppliers', authenticateToken, (req, res) => {
  db.all('SELECT * FROM suppliers ORDER BY name', (err, suppliers) => {
    if (err) {
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(suppliers);
  });
});

app.post('/api/suppliers', authenticateToken, (req, res) => {
  const { name, email, phone, address, contactPerson, autoReorderEnabled, reorderThreshold } = req.body;

  db.run(
    'INSERT INTO suppliers (name, email, phone, address, contact_person, auto_reorder_enabled, reorder_threshold, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [name, email, phone, address || '', contactPerson || null, autoReorderEnabled ? 1 : 0, reorderThreshold || null, new Date().toISOString()],
    function (err) {
      if (err) {
        return res.status(500).json({ error: 'Failed to create supplier' });
      }
      res.status(201).json({ id: this.lastID, message: 'Supplier created successfully' });
    }
  );
});

app.put('/api/suppliers/:id', authenticateToken, (req, res) => {
  const { name, email, phone, address, contactPerson, autoReorderEnabled, reorderThreshold } = req.body;

  db.run(
    'UPDATE suppliers SET name = ?, email = ?, phone = ?, address = ?, contact_person = ?, auto_reorder_enabled = ?, reorder_threshold = ? WHERE id = ?',
    [name, email, phone, address || '', contactPerson || null, autoReorderEnabled ? 1 : 0, reorderThreshold || null, req.params.id],
    function (err) {
      if (err) {
        return res.status(500).json({ error: 'Failed to update supplier' });
      }
      if (this.changes === 0) {
        return res.status(404).json({ error: 'Supplier not found' });
      }
      res.json({ message: 'Supplier updated successfully' });
    }
  );
});

app.delete('/api/suppliers/:id', authenticateToken, (req, res) => {
  db.run('DELETE FROM suppliers WHERE id = ?', [req.params.id], function (err) {
    if (err) {
      return res.status(500).json({ error: 'Failed to delete supplier' });
    }
    if (this.changes === 0) {
      return res.status(404).json({ error: 'Supplier not found' });
    }
    res.json({ message: 'Supplier deleted successfully' });
  });
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'Inventory Management API is running' });
});

// Start server
app.listen(PORT, () => {
  console.log(`Inventory Management API server running on port ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/api/health`);
});

// Graceful shutdown
process.on('SIGINT', () => {
  db.close((err) => {
    if (err) {
      console.error(err.message);
    }
    console.log('Database connection closed.');
    process.exit(0);
  });
});

