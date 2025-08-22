-- Focus: Perform product sales-related insights analysis using SQL.

-- Discounting & Category Patterns
-- Q1: What is the average discount percentage by main_category?
select main_category , avg(discount_percentage) 
as Average_discount_percentage from amazon_products
group by main_category order by Average_discount_percentage desc;
-- homeimprovement received the highest avg discount while no discount was given to toy&games

-- Q2: Which category has the highest proportion of discounted products?
SELECT 
    main_category,
    COUNT(*) AS total_products,
    SUM(is_discounted) AS discounted_products,
    ROUND(SUM(is_discounted) / COUNT(*) * 100, 2) AS discount_proportion_percent
FROM 
    amazon_products
GROUP BY 
    main_category
ORDER BY 
    discount_proportion_percent DESC;
    
-- Categories like musicalinstruments, homeimprovement, car&motorbike, and health&personalcare have 100% of products discounted.
-- Major categories (computers&accessories, electronics, home&kitchen) have 96-98% discounted, indicating broad discount strategy.
-- Officeproducts shows lower discounting (58%), toys&games has no discounts (0%).

-- Q3: Are good-rated products discounted as frequently as bad-rated ones?
SELECT 
    COUNT(*) AS total_products, 
    SUM(is_discounted) AS discounted_products,
    ROUND(SUM(is_discounted) / COUNT(*) * 100, 2) AS discount_proportion
FROM amazon_products 
GROUP BY rating_bucket 
ORDER BY discount_proportion DESC;
-- proportion of discounted products in good_rated or bad_rated category is almost same.
-- rating is bad mainly due to product's quality/performance/customer support

-- Pricing & Ratings
-- Q4: What is the average actual price and discounted price for good-rated vs bad-rated products?
SELECT
rating_bucket, 
avg(actual_price) as avg_actual_price, 
avg(discounted_price) as avg_discounted_price
From amazon_products group by rating_bucket;
-- On average, good-rated products have higher actual and discounted prices than bad-rated products.
-- This suggests better-rated products may belong to premium segments or be priced higher overall.

-- Discount Efficiency
-- Q5: Which main_category offers the deepest discounts (max/min/avg)?
-- Get discount summary by category 
-- Create a stored procedure for that
DELIMITER //
CREATE PROCEDURE GetDiscountSummary()
BEGIN
    SELECT
        main_category,
        MAX(discount_percentage) AS max_discount,
        MIN(discount_percentage) AS min_discount,
        ROUND(AVG(discount_percentage), 2) AS avg_discount
    FROM
        amazon_products
    GROUP BY
        main_category;
END //
DELIMITER ;
-- calling the stored procedure
CALL GetDiscountSummary();

-- computers&accessories and electronics offer the deepest avg discounts (~54% and ~51%).
-- officeproducts has the lowest avg discount (~12%), showing limited discounting in this category.
-- categories like homeimprovement, car&motorbike, and health&personalcare have consistently high discounts (no low min values).

-- Prevents incorrect data entry i.e, cap discount to 90% if someone enters a value greater than 90%
-- create a trigger
delimiter //
CREATE TRIGGER cap_discount
BEFORE INSERT ON amazon_products
FOR EACH ROW
BEGIN
  IF NEW.discount_percentage > 90 THEN
    SET NEW.discount_percentage = 90;
  END IF;
END //
delimiter ;

-- cheking the trigger
INSERT INTO amazon_products 
(product_id, main_category, discounted_price, actual_price, discount_percentage, rating, rating_count, rating_bucket, is_discounted)
VALUES
('TEST1234', 'test_category', 100, 1000, 95, 4.0, 100, 'good_rated', 1);

SELECT product_id, discount_percentage 
FROM amazon_products 
WHERE product_id = 'TEST1234';

-- this will prevent wrong discounting.

