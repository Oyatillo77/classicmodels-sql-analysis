-- Data cleaning

ALTER TABLE customers
DROP COLUMN state;

SELECT country, salesRepEmployeeNumber 
FROM customers
WHERE salesRepEmployeeNumber IS NULL;


SELECT country, salesRepEmployeeNumber 
FROM customers 
WHERE country LIKE 'Spain' ;



-- phone number updated

UPDATE customers
SET phone = CASE
    WHEN REGEXP_REPLACE(phone, '[^0-9+]', '') LIKE '+%' 
        THEN CONCAT(LEFT(REGEXP_REPLACE(phone, '[^0-9+]', ''), 3), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9+]', ''), 4))
    WHEN LENGTH(REGEXP_REPLACE(phone, '[^0-9]', '')) = 10 AND REGEXP_REPLACE(phone, '[^0-9]', '') LIKE '0%'
        THEN CONCAT(SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 1, 2), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 3, 4), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 7))
    WHEN LENGTH(REGEXP_REPLACE(phone, '[^0-9]', '')) = 10
        THEN CONCAT(SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 1, 3), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 4, 3), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 7))
    WHEN LENGTH(REGEXP_REPLACE(phone, '[^0-9]', '')) = 9
        THEN CONCAT(SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 1, 2), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 3, 3), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 6))
    WHEN LENGTH(REGEXP_REPLACE(phone, '[^0-9]', '')) = 8
        THEN CONCAT(SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 1, 2), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 3, 2), ' ', SUBSTRING(REGEXP_REPLACE(phone, '[^0-9]', ''), 5))
    ELSE REGEXP_REPLACE(phone, '[^0-9+]', '')
END;
