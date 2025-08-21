USE unbound3d_platform;

-- Insert system settings
INSERT INTO system_settings (setting_key, setting_value, description) VALUES
('site_name', 'Unbound3D', 'Website name'),
('contact_email', 'info@unbound3d.com', 'Contact email address'),
('default_shipping_cost', '15.00', 'Default shipping cost'),
('tax_rate', '0.08', 'Tax rate percentage'),
('quote_validity_days', '30', 'Number of days quotes remain valid');

-- Insert admin user (password: admin123)
INSERT INTO users (email, password_hash, first_name, last_name, user_type, is_verified) VALUES
('admin@unbound3d.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj6hsxq5S/kS', 'Admin', 'User', 'admin', TRUE);

-- Insert sample farm operator (password: farm123)
INSERT INTO users (email, password_hash, first_name, last_name, user_type, is_verified) VALUES
('farm@unbound3d.com', '$2b$12$8Ry9YIIyt9oR0nVXhtMa5eF4T3.WrAeOeHIpq46Lv2koQvMQkKBYu', 'Farm', 'Operator', 'farm_operator', TRUE);

-- Insert sample client users (password: client123)
INSERT INTO users (email, password_hash, first_name, last_name, phone, is_verified) VALUES
('john.doe@example.com', '$2b$12$9Ry8YIIyt9oR0nVXhtMa5eF4T3.WrAeOeHIpq46Lv2koQvMQkKBYu', 'John', 'Doe', '+1234567890', TRUE),
('jane.smith@example.com', '$2b$12$9Ry8YIIyt9oR0nVXhtMa5eF4T3.WrAeOeHIpq46Lv2koQvMQkKBYu', 'Jane', 'Smith', '+1234567891', TRUE),
('mike.johnson@example.com', '$2b$12$9Ry8YIIyt9oR0nVXhtMa5eF4T3.WrAeOeHIpq46Lv2koQvMQkKBYu', 'Mike', 'Johnson', '+1234567892', TRUE);

-- Insert farm operator details
INSERT INTO farm_operators (user_id, farm_name, location, capacity, specialties) VALUES
(2, 'TechPrint Farm', 'San Francisco, CA', 10, '["PLA", "ABS", "PETG", "Prototyping", "Small Parts"]');

-- Insert sample products
INSERT INTO products (name, description, price, category, image_url, stock_quantity) VALUES
('Custom Phone Case', 'Personalized phone case with your design', 25.99, 'Accessories', '/assets/sample-preview.png', 50),
('Miniature Figurine', 'Custom 3D printed figurine from your photo', 45.00, 'Collectibles', '/assets/sample-preview.png', 25),
('Architectural Model', 'Scale model of buildings and structures', 150.00, 'Professional', '/assets/sample-preview.png', 10),
('Replacement Parts', 'Custom replacement parts for various devices', 35.00, 'Parts', '/assets/sample-preview.png', 30),
('Jewelry Prototype', 'High-detail jewelry prototyping service', 75.00, 'Jewelry', '/assets/sample-preview.png', 15),
('Educational Models', 'Scientific and educational 3D models', 40.00, 'Education', '/assets/sample-preview.png', 20);

-- Insert sample projects (some with order statuses)
INSERT INTO projects (user_id, project_name, description, material, color, quantity, status, estimated_cost, amount) VALUES
(3, 'Custom Drone Frame', 'Lightweight drone frame for racing quadcopter', 'PLA', 'Black', 1, 'paid', 85.00, 85.00),
(4, 'Prototype Enclosure', 'Electronic device enclosure prototype', 'ABS', 'White', 2, 'printing', 120.00, 120.00),
(5, 'Miniature Chess Set', 'Complete chess set with custom pieces', 'PLA', 'Mixed', 1, 'completed', 95.00, 95.00),
(3, 'Phone Stand', 'Adjustable phone stand for desk', 'PETG', 'Blue', 3, 'shipped', 45.00, 45.00),
(4, 'Custom Keycaps', '3D printed mechanical keyboard keycaps', 'PLA', 'Red', 10, 'delivered', 75.00, 75.00),
(5, 'Garden Tool Handle', 'Ergonomic replacement handle for garden tools', 'PETG', 'Green', 2, 'paid', 35.00, 35.00);

-- Insert sample quotes
INSERT INTO quotes (project_id, user_id, quoted_price, estimated_delivery_days, quote_details, status, valid_until, created_by) VALUES
(2, 4, 120.00, 7, 'High-quality ABS print with smooth finish. Includes post-processing.', 'pending', DATE_ADD(CURDATE(), INTERVAL 30 DAY), 1),
(1, 3, 85.00, 5, 'Lightweight PLA frame optimized for strength and weight.', 'accepted', DATE_ADD(CURDATE(), INTERVAL 30 DAY), 1);

-- Insert sample orders
INSERT INTO orders (user_id, project_id, product_id, order_type, quantity, unit_price, total_amount, status, payment_status) VALUES
(3, 4, NULL, 'custom_project', 3, 15.00, 45.00, 'delivered', 'paid'),
(4, NULL, 1, 'product', 1, 25.99, 25.99, 'processing', 'paid'),
(5, NULL, 2, 'product', 2, 45.00, 90.00, 'confirmed', 'paid');

-- Insert project assignments
INSERT INTO project_assignments (project_id, farm_operator_id, status) VALUES
(3, 1, 'in_progress'),
(4, 1, 'completed');

-- Insert sample notifications
INSERT INTO notifications (user_id, title, message, type) VALUES
(3, 'Quote Ready', 'Your quote for Custom Drone Frame is ready for review.', 'info'),
(4, 'Order Confirmed', 'Your order #1002 has been confirmed and is being processed.', 'success'),
(5, 'Project Complete', 'Your Miniature Chess Set has been completed and shipped.', 'success'),
(3, 'Payment Received', 'Payment for your Phone Stand project has been received.', 'success');

-- Insert sample cart items
INSERT INTO cart_items (user_id, product_id, quantity) VALUES
(3, 3, 1),
(4, 5, 2);

-- Creating users table for storing user information with custom user_id format (e.g., UB2025C1)
CREATE TABLE IF NOT EXISTS users (
    user_id VARCHAR(20) PRIMARY KEY, -- e.g., UB2025C1
    name VARCHAR(255) NOT NULL,
    designation VARCHAR(255),
    company VARCHAR(100),
    location VARCHAR(255),
    purpose ENUM('personal', 'industry') NOT NULL,
    mobile VARCHAR(20),
    email VARCHAR(255) NOT NULL,
    password VARCHAR(255) NOT NULL,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE INDEX idx_email (email),
    INDEX idx_purpose (purpose)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating id_counters table for tracking client, project, quote, and order counters
CREATE TABLE IF NOT EXISTS id_counters (
    counter_type ENUM('client', 'project', 'quote', 'order') NOT NULL,
    year CHAR(4) NOT NULL, -- e.g., '2025'
    user_id VARCHAR(20) , -- NULL for client counter, otherwise links to users.user_id
    counter INT DEFAULT 0,
    PRIMARY KEY (counter_type, year, user_id(20)),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating otp_codes table for email verification OTPs
CREATE TABLE IF NOT EXISTS otp_codes (
    otp_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    otp_code VARCHAR(6) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    is_used BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_email_otp (email, otp_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating projects table for storing project details with custom project_id (e.g., UB2025C1P1)
CREATE TABLE IF NOT EXISTS projects (
    project_id VARCHAR(30) PRIMARY KEY, -- e.g., UB2025C1P1
    user_id VARCHAR(20) NOT NULL,
    project_name VARCHAR(255) NOT NULL,
    description TEXT,
    purpose ENUM('personal', 'industry') NOT NULL,
    consultation BOOLEAN DEFAULT FALSE,
    print_type ENUM('FDM', 'SLA', 'SLS'),
    material VARCHAR(100),
    color VARCHAR(50),
    infill_percentage INT DEFAULT 20,
    post_processing JSON,
    dimensions JSON,
    volume DECIMAL(10,3),
    status ENUM('uploaded', 'quoted', 'approved', 'printing', 'completed', 'delivered') DEFAULT 'uploaded',
    quote_price DECIMAL(10,2),
    quote_valid_until DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id_status (user_id, status),
    INDEX idx_project_name (project_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating project_files table for storing uploaded file details
CREATE TABLE IF NOT EXISTS project_files (
    id INT AUTO_INCREMENT PRIMARY KEY,
    project_id VARCHAR(30) NOT NULL,
    filename VARCHAR(255) NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    file_size BIGINT NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    print_type ENUM('FDM', 'SLA', 'SLS'),
    material VARCHAR(100),
    color VARCHAR(50),
    infill_percentage INT DEFAULT 20 CHECK (infill_percentage BETWEEN 0 AND 100),
    post_processing JSON,
    is_configured BOOLEAN DEFAULT FALSE,
    dimensions JSON,
    volume DECIMAL(10,3),
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(project_id) ON DELETE CASCADE,
    INDEX idx_project_id (project_id),
    INDEX idx_filename (filename)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating quotes table for storing quote details with custom quote_id (e.g., UB2025C1Q1)
CREATE TABLE IF NOT EXISTS quotes (
    quote_id VARCHAR(30) PRIMARY KEY, -- e.g., UB2025C1Q1
    project_id VARCHAR(30) NOT NULL,
    user_id VARCHAR(20) NOT NULL,
    purpose ENUM('functional', 'ideal') NOT NULL,
    no_of_files INT NOT NULL,
    consultation BOOLEAN DEFAULT FALSE,
    description TEXT,
    date_uploaded TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'sent', 'accepted', 'rejected') DEFAULT 'sent',
    total_price DECIMAL(10,2) NOT NULL,
    breakdown JSON,
    notes TEXT,
    valid_until DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(project_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_project_id_status (project_id, status),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating orders table for storing order details with custom order_id (e.g., UB2025C1OR1)
CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(30) PRIMARY KEY, -- e.g., UB2025C1OR1
    project_id VARCHAR(30),
    user_id VARCHAR(20) NOT NULL,
    order_number VARCHAR(50) NOT NULL,
    order_type ENUM('project', 'product') DEFAULT 'project',
    total_amount DECIMAL(10,2) NOT NULL,
    payment_status ENUM('pending', 'completed', 'failed') DEFAULT 'pending',
    order_status ENUM('pending', 'approved', 'printing', 'completed', 'shipped', 'delivered') DEFAULT 'pending',
    assigned_farm_id INT,
    printer_id INT,
    invoice_number VARCHAR(50),
    shipping_address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (project_id) REFERENCES projects(project_id) ON DELETE SET NULL,
    UNIQUE INDEX idx_order_number (order_number),
    INDEX idx_user_id_status (user_id, order_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating products table for storing product catalog
CREATE TABLE IF NOT EXISTS products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    category ENUM('printer', 'filament', 'accessory') NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT DEFAULT 0,
    specifications JSON,
    images JSON,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating cart table for storing user cart items
CREATE TABLE IF NOT EXISTS cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(20) NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1 CHECK (quantity > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    UNIQUE INDEX idx_user_product (user_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating print_farms table for storing print farm details
CREATE TABLE IF NOT EXISTS print_farms (
    farm_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_id VARCHAR(20) NOT NULL,
    farm_name VARCHAR(255) NOT NULL,
    location VARCHAR(255) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_owner_id (owner_id),
    INDEX idx_farm_name (farm_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating printers table for storing printer details
CREATE TABLE IF NOT EXISTS printers (
    printer_id INT AUTO_INCREMENT PRIMARY KEY,
    farm_id INT NOT NULL,
    printer_name VARCHAR(255) NOT NULL,
    printer_model VARCHAR(255) NOT NULL,
    print_technology ENUM('FDM', 'SLA', 'SLS') NOT NULL,
    build_volume VARCHAR(100),
    supported_materials JSON,
    status ENUM('idle', 'printing', 'maintenance', 'offline') DEFAULT 'idle',
    current_job_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (farm_id) REFERENCES print_farms(farm_id) ON DELETE CASCADE,
    INDEX idx_farm_id (farm_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creating print_jobs table for storing print job details
CREATE TABLE IF NOT EXISTS print_jobs (
    job_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(30) NOT NULL,
    printer_id INT NOT NULL,
    job_status ENUM('queued', 'printing', 'paused', 'completed', 'failed') DEFAULT 'queued',
    progress_percentage INT DEFAULT 0 CHECK (progress_percentage BETWEEN 0 AND 100),
    current_layer INT DEFAULT 0,
    total_layers INT DEFAULT 0,
    estimated_time_remaining INT,
    temperature_data JSON,
    started_at TIMESTAMP NULL,
    completed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (printer_id) REFERENCES printers(printer_id) ON DELETE CASCADE,
    INDEX idx_order_id (order_id),
    INDEX idx_printer_id_status (printer_id, job_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
