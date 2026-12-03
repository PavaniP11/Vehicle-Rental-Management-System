CREATE DATABASE IF NOT EXISTS vehicle_rental_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE vehicle_rental_db;

CREATE TABLE IF NOT EXISTS users (
  user_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(254) NOT NULL UNIQUE,
  phone VARCHAR(30),
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('customer','admin') NOT NULL DEFAULT 'customer',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vehicles (
  vehicle_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  vehicle_name VARCHAR(120) NOT NULL,
  brand VARCHAR(80) NOT NULL,
  model VARCHAR(80) NOT NULL,
  vehicle_type ENUM('car','bike','scooter') NOT NULL,
  registration_number VARCHAR(32) NOT NULL UNIQUE,
  description TEXT,
  fuel_type VARCHAR(40),
  transmission VARCHAR(40),
  seating_capacity TINYINT UNSIGNED NOT NULL DEFAULT 2,
  rent_per_day DECIMAL(10,2) NOT NULL,
  image_url VARCHAR(1000),
  availability_status ENUM('available','rented','maintenance') NOT NULL DEFAULT 'available',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_vehicle_rent CHECK (rent_per_day > 0),
  CONSTRAINT chk_vehicle_seats CHECK (seating_capacity > 0),
  INDEX idx_vehicle_filters (vehicle_type, availability_status, rent_per_day)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bookings (
  booking_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  vehicle_id BIGINT UNSIGNED NOT NULL,
  pickup_date DATE NOT NULL,
  return_date DATE NOT NULL,
  pickup_location VARCHAR(255) NOT NULL,
  total_days INT UNSIGNED NOT NULL,
  total_amount DECIMAL(10,2) NOT NULL,
  booking_status ENUM('pending','confirmed','rejected','cancelled','completed') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
  CONSTRAINT fk_bookings_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id) ON DELETE RESTRICT,
  CONSTRAINT chk_booking_dates CHECK (return_date > pickup_date),
  INDEX idx_booking_vehicle_dates (vehicle_id, booking_status, pickup_date, return_date),
  INDEX idx_booking_user (user_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
  payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_method ENUM('simulated','cash','upi') NOT NULL DEFAULT 'simulated',
  payment_status ENUM('pending','paid','failed','refunded') NOT NULL DEFAULT 'pending',
  transaction_reference VARCHAR(80) UNIQUE,
  payment_date TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE RESTRICT,
  CONSTRAINT chk_payment_amount CHECK (amount >= 0),
  INDEX idx_payment_booking (booking_id, payment_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reviews (
  review_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  vehicle_id BIGINT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  comment TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_reviews_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
  CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5),
  UNIQUE KEY uq_review_user_vehicle (user_id, vehicle_id)
) ENGINE=InnoDB;

INSERT IGNORE INTO vehicles (vehicle_name,brand,model,vehicle_type,registration_number,description,fuel_type,transmission,seating_capacity,rent_per_day,image_url,availability_status) VALUES
('Cityline Sedan','Honda','City','car','DEMO-CAR-001','A composed, comfortable sedan for city drives and longer weekends.','Petrol','Automatic',5,3200,'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=1200&q=85','available'),
('Summit SUV','Hyundai','Creta','car','DEMO-CAR-002','Room for the whole crew, with a confident ride for every road.','Diesel','Automatic',5,4500,'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=1200&q=85','available'),
('Roadster 350','Royal Enfield','Classic 350','bike','DEMO-BIKE-001','An easygoing classic built for the long way around.','Petrol','Manual',2,1400,'https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1200&q=85','available'),
('Metro Glide','TVS','Ntorq 125','scooter','DEMO-SCOOTER-001','Light, nimble and ready to make the city yours.','Petrol','Automatic',2,700,'https://images.unsplash.com/photo-1591637333184-19aa84b3e01f?auto=format&fit=crop&w=1200&q=85','available');

-- Create an administrator securely after registering a user:
-- UPDATE users SET role='admin' WHERE email='admin@example.com';
