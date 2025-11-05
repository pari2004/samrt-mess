-- Smart Mess Feedback & Menu Optimization System
-- Database Schema Design

-- Users and Authentication
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    user_type VARCHAR(20) NOT NULL CHECK (user_type IN ('student', 'admin', 'manager')),
    hostel_id INTEGER,
    room_number VARCHAR(10),
    dietary_restrictions TEXT[],
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Hostels/Institutions
CREATE TABLE hostels (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address TEXT,
    capacity INTEGER,
    mess_manager_id INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Food Items and Ingredients
CREATE TABLE food_items (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT,
    calories_per_100g DECIMAL(6,2),
    protein_per_100g DECIMAL(5,2),
    carbs_per_100g DECIMAL(5,2),
    fat_per_100g DECIMAL(5,2),
    fiber_per_100g DECIMAL(5,2),
    sodium_per_100g DECIMAL(6,2),
    is_vegetarian BOOLEAN DEFAULT TRUE,
    is_vegan BOOLEAN DEFAULT FALSE,
    allergens TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Meals and Menu Planning
CREATE TABLE meals (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    meal_type VARCHAR(20) NOT NULL CHECK (meal_type IN ('breakfast', 'lunch', 'dinner', 'snack')),
    description TEXT,
    preparation_time INTEGER, -- in minutes
    cost_per_serving DECIMAL(6,2),
    difficulty_level INTEGER CHECK (difficulty_level BETWEEN 1 AND 5),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Meal Ingredients (Many-to-Many relationship)
CREATE TABLE meal_ingredients (
    id SERIAL PRIMARY KEY,
    meal_id INTEGER REFERENCES meals(id) ON DELETE CASCADE,
    food_item_id INTEGER REFERENCES food_items(id),
    quantity_grams DECIMAL(6,2) NOT NULL,
    is_optional BOOLEAN DEFAULT FALSE
);

-- Weekly Menu Planning
CREATE TABLE menu_plans (
    id SERIAL PRIMARY KEY,
    hostel_id INTEGER REFERENCES hostels(id),
    week_start_date DATE NOT NULL,
    week_end_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'draft' CHECK (status IN ('draft', 'approved', 'active', 'completed')),
    created_by INTEGER REFERENCES users(id),
    approved_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Daily Menu Items
CREATE TABLE menu_items (
    id SERIAL PRIMARY KEY,
    menu_plan_id INTEGER REFERENCES menu_plans(id) ON DELETE CASCADE,
    meal_id INTEGER REFERENCES meals(id),
    meal_date DATE NOT NULL,
    meal_type VARCHAR(20) NOT NULL,
    estimated_servings INTEGER,
    actual_servings INTEGER,
    cost_per_serving DECIMAL(6,2)
);

-- Student Feedback
CREATE TABLE feedback (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    menu_item_id INTEGER REFERENCES menu_items(id),
    overall_rating INTEGER CHECK (overall_rating BETWEEN 1 AND 5),
    taste_rating INTEGER CHECK (taste_rating BETWEEN 1 AND 5),
    quantity_rating INTEGER CHECK (quantity_rating BETWEEN 1 AND 5),
    presentation_rating INTEGER CHECK (presentation_rating BETWEEN 1 AND 5),
    comments TEXT,
    sentiment_score DECIMAL(3,2), -- -1 to 1, calculated by AI
    is_anonymous BOOLEAN DEFAULT FALSE,
    feedback_date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Feedback Photos
CREATE TABLE feedback_photos (
    id SERIAL PRIMARY KEY,
    feedback_id INTEGER REFERENCES feedback(id) ON DELETE CASCADE,
    photo_url VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Purchase Records and Inventory
CREATE TABLE suppliers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    address TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE purchase_orders (
    id SERIAL PRIMARY KEY,
    hostel_id INTEGER REFERENCES hostels(id),
    supplier_id INTEGER REFERENCES suppliers(id),
    order_date DATE NOT NULL,
    delivery_date DATE,
    total_amount DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'delivered', 'cancelled')),
    created_by INTEGER REFERENCES users(id)
);

CREATE TABLE purchase_items (
    id SERIAL PRIMARY KEY,
    purchase_order_id INTEGER REFERENCES purchase_orders(id) ON DELETE CASCADE,
    food_item_id INTEGER REFERENCES food_items(id),
    quantity_kg DECIMAL(8,2) NOT NULL,
    unit_price DECIMAL(8,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL
);

-- Inventory Tracking
CREATE TABLE inventory (
    id SERIAL PRIMARY KEY,
    hostel_id INTEGER REFERENCES hostels(id),
    food_item_id INTEGER REFERENCES food_items(id),
    current_stock_kg DECIMAL(8,2) NOT NULL DEFAULT 0,
    minimum_threshold_kg DECIMAL(8,2) DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(hostel_id, food_item_id)
);

-- Waste Tracking
CREATE TABLE waste_records (
    id SERIAL PRIMARY KEY,
    hostel_id INTEGER REFERENCES hostels(id),
    menu_item_id INTEGER REFERENCES menu_items(id),
    waste_date DATE NOT NULL,
    estimated_waste_kg DECIMAL(6,2),
    actual_waste_kg DECIMAL(6,2),
    waste_reason VARCHAR(100),
    cost_impact DECIMAL(8,2),
    recorded_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- AI Analysis Results
CREATE TABLE sentiment_analysis (
    id SERIAL PRIMARY KEY,
    feedback_id INTEGER REFERENCES feedback(id) ON DELETE CASCADE,
    sentiment_score DECIMAL(3,2) NOT NULL, -- -1 to 1
    confidence_score DECIMAL(3,2) NOT NULL, -- 0 to 1
    key_phrases TEXT[],
    emotion_tags TEXT[],
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Menu Optimization Recommendations
CREATE TABLE menu_recommendations (
    id SERIAL PRIMARY KEY,
    hostel_id INTEGER REFERENCES hostels(id),
    recommendation_date DATE NOT NULL,
    meal_type VARCHAR(20) NOT NULL,
    recommended_meal_id INTEGER REFERENCES meals(id),
    confidence_score DECIMAL(3,2),
    reasoning TEXT,
    nutritional_score DECIMAL(5,2),
    predicted_satisfaction DECIMAL(3,2),
    estimated_cost DECIMAL(6,2),
    is_implemented BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for Performance
CREATE INDEX idx_feedback_user_date ON feedback(user_id, feedback_date);
CREATE INDEX idx_feedback_menu_item ON feedback(menu_item_id);
CREATE INDEX idx_menu_items_date_type ON menu_items(meal_date, meal_type);
CREATE INDEX idx_inventory_hostel_item ON inventory(hostel_id, food_item_id);
CREATE INDEX idx_sentiment_feedback ON sentiment_analysis(feedback_id);

-- Add foreign key constraints
ALTER TABLE users ADD CONSTRAINT fk_users_hostel FOREIGN KEY (hostel_id) REFERENCES hostels(id);
ALTER TABLE hostels ADD CONSTRAINT fk_hostels_manager FOREIGN KEY (mess_manager_id) REFERENCES users(id);
