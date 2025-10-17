-- 🧹 Step 1: Drop existing table (if it exists) to start fresh
DROP TABLE IF EXISTS zepto;

-- 🏗️ Step 2: Create the Zepto table to store product-level details
CREATE TABLE zepto (
    sku_id SERIAL PRIMARY KEY,               -- Unique identifier for each SKU (auto-generated)
    category VARCHAR(120),                   -- Product category (e.g., Snacks, Dairy)
    name VARCHAR(150) NOT NULL,              -- Product name
    mrp NUMERIC(8,2),                        -- Maximum Retail Price in ₹
    discountPercent NUMERIC(5,2),            -- Discount percentage applied
    availableQuantity INTEGER,               -- Quantity currently available in stock
    discountedSellingPrice NUMERIC(8,2),     -- Final price after discount
    weightInGms INTEGER,                     -- Weight of the product in grams
    outOfStock BOOLEAN,                      -- TRUE if product is unavailable
    quantity INTEGER                         -- Total quantity sold or ordered
);

-- 🔍 Step 3: Data Exploration

-- 3.1️⃣ Count total number of records (rows) in the table
SELECT COUNT(*) FROM zepto;

-- 3.2️⃣ Display a small sample of the data to understand structure
SELECT * FROM zepto
LIMIT 10;

-- 3.3️⃣ Check for any missing (NULL) values across key columns
SELECT * FROM zepto
WHERE name IS NULL
   OR category IS NULL
   OR mrp IS NULL
   OR discountPercent IS NULL
   OR discountedSellingPrice IS NULL
   OR weightInGms IS NULL
   OR availableQuantity IS NULL
   OR outOfStock IS NULL
   OR quantity IS NULL;

-- 3.4️⃣ View all unique product categories available in the dataset
SELECT DISTINCT category
FROM zepto
ORDER BY category;

-- 3.5️⃣ Compare how many products are in stock vs out of stock
SELECT outOfStock, COUNT(sku_id) AS product_count
FROM zepto
GROUP BY outOfStock;

-- 3.6️⃣ Identify products listed multiple times (duplicate product names)
SELECT name, COUNT(sku_id) AS "Number of SKUs"
FROM zepto
GROUP BY name
HAVING COUNT(sku_id) > 1
ORDER BY COUNT(sku_id) DESC;

-- 🧼 Step 4: Data Cleaning

-- 4.1️⃣ Check for any products with invalid (zero) prices
SELECT * FROM zepto
WHERE mrp = 0 OR discountedSellingPrice = 0;

-- 4.2️⃣ Remove rows where MRP is zero (invalid data)
DELETE FROM zepto
WHERE mrp = 0;

-- 4.3️⃣ Convert paise to rupees if prices were stored in smaller units
UPDATE zepto
SET mrp = mrp / 100.0,
    discountedSellingPrice = discountedSellingPrice / 100.0;

-- Verify the price conversion
SELECT mrp, discountedSellingPrice FROM zepto;

-- 📊 Step 5: Data Analysis and Business Insights

-- Q1️⃣: Top 10 products giving the best discount (value for money)
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;

-- Q2️⃣: Identify premium (high MRP) products that are currently out of stock
SELECT DISTINCT name, mrp
FROM zepto
WHERE outOfStock = TRUE AND mrp > 300
ORDER BY mrp DESC;

-- Q3️⃣: Estimate potential revenue per category based on available stock
SELECT category,
       SUM(discountedSellingPrice * availableQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue DESC;

-- Q4️⃣: Find luxury products (MRP > ₹500) that have very small discounts (<10%)
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp > 500 AND discountPercent < 10
ORDER BY mrp DESC, discountPercent DESC;

-- Q5️⃣: Identify top 5 categories offering the highest average discounts
SELECT category,
       ROUND(AVG(discountPercent), 2) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC
LIMIT 5;

-- Q6️⃣: Compute price per gram to compare products on a value basis
SELECT DISTINCT name, weightInGms, discountedSellingPrice,
       ROUND(discountedSellingPrice / weightInGms, 2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram ASC;

-- Q7️⃣: Categorize products based on weight range
SELECT DISTINCT name, weightInGms,
       CASE
           WHEN weightInGms < 1000 THEN 'Low'
           WHEN weightInGms < 5000 THEN 'Medium'
           ELSE 'Bulk'
       END AS weight_category
FROM zepto;

-- Q8️⃣: Calculate total inventory weight per category (stock volume insight)
SELECT category,
       SUM(weightInGms * availableQuantity) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight DESC;