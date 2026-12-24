CREATE DATABASE IF NOT EXISTS retail_inventory;

USE retail_inventory;

CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    product_category VARCHAR(100) NOT NULL,
    product_cost DECIMAL(10,2) NOT NULL,
    product_price DECIMAL(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(150) NOT NULL,
    store_city VARCHAR(100) NOT NULL,
    store_location VARCHAR(100) NOT NULL,
    store_open_date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS calendar (
    date DATE PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS sales (
    sale_id INT PRIMARY KEY,
    date DATE NOT NULL,
    store_id INT NOT NULL,
    product_id INT NOT NULL,
    units INT UNSIGNED NOT NULL,

    FOREIGN KEY (store_id)
        REFERENCES stores(store_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    FOREIGN KEY (date)
        REFERENCES calendar(date)
);

CREATE TABLE IF NOT EXISTS inventory (
    store_id INT NOT NULL,
    product_id INT NOT NULL,
    stock_on_hand INT UNSIGNED NOT NULL,

    PRIMARY KEY (store_id, product_id),

    FOREIGN KEY (store_id)
        REFERENCES stores(store_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

SHOW TABLES;