--Q1 1.1 1.2 1.3
SELECT product_name,
model_year,
list_price
FROM production.products 
WHERE model_year = '2017' OR model_year = '2018' 
AND list_price BETWEEN 500 AND 2000
AND product_name NOT LIKE '%Frame%'
ORDER BY list_price DESC
OFFSET 10 ROW FETCH NEXT 10 ROWS ONLY;
--ORDER BY is necessary because it gives highest price when DESC according to the question and ORDER BY gives order to data which helps to easily read.

--Q2
--2.1
SELECT order_id,
order_date,
required_date,
order_status
FROM sales.orders
WHERE shipped_date IS NULL AND order_status IN (1,2)
ORDER BY order_date;

--2.2
SELECT order_id, store_id, order_status
FROM sales.orders
WHERE order_status IN (1, 2) AND store_id = 1;
--A colleague can write IN and put 1 and 2 status to it so don't need write like this WHERE order_status = 1 OR order_status = 2.

--2.3
SELECT order_id,
order_date,
required_date,
order_status
FROM sales.orders
WHERE shipped_date = NULL AND order_status IN (1,2)
ORDER BY order_date; 
--It gives zero rows beacuse there is = we need to write IS NULL which check not shipped orders.

--Q3
--3.1
SELECT o.order_id,
o.order_date,
c.first_name + ' ' + c.last_name AS customer_name,
st.store_name,
stf.first_name + ' ' + stf.last_name AS staff_name
FROM sales.customers AS c
INNER JOIN sales.orders AS o
ON c.customer_id = o.customer_id
INNER JOIN sales.stores AS st
ON o.store_id = st.store_id 
INNER JOIN sales.staffs AS stf
ON st.store_id = stf.store_id
ORDER BY order_date;

--3.2
SELECT p.product_id,
p.product_name,
b.brand_name
FROM production.brands AS b
INNER JOIN production.products AS p
ON b.brand_id = p.brand_id
FULL OUTER JOIN production.stocks AS s
ON p.product_id = s.product_id;

--3.3 
--INNER JOIN returns comman column which is present in both tables but FULL OUTER JOIN removes comman rows and then return result without comman value


--Q4
--4.1
SELECT b.brand_name,
COUNT(*) AS product_count,
ROUND(AVG(p.list_price),2) AS avg_price,
MAX(p.list_price) AS max_price,
MIN(p.list_price) AS min_price 
FROM production.products AS p
INNER JOIN production.brands AS b
ON p.brand_id = b.brand_id
GROUP BY b.brand_name;

--4.2
SELECT
brand_id,
product_name,
COUNT(*) AS product_count,
AVG(list_price) AS avg_price
FROM production.products
GROUP BY brand_id,product_name
HAVING COUNT(*) >=10 AND AVG(list_price) > 1000
ORDER BY avg_price DESC;

--4.3
--HAVING needs to know what aggregate function is used to according to that the condition is applied that's why aliases is not used here 

--Q5
--5.1 5.2 5.3
SELECT st.store_name,
YEAR(o.order_date) AS order_year,
COUNT(*) AS order_count,
ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount)),2) AS net_revenue
FROM sales.orders AS o
INNER JOIN sales.stores AS st
ON o.store_id = st.store_id
INNER JOIN sales.staffs AS s
ON o.staff_id = s.staff_id
INNER JOIN sales.order_items AS oi
ON o.order_id = oi.order_id
GROUP BY st.store_name, YEAR(o.order_date)
HAVING ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount)),2) > 200000
ORDER BY store_name, order_year;

--5.4
--If we give column name in it 

--Q6
--6.1
SELECT product_name,
category_name,
list_price,
AVG(list_price) AS ctg_avg
FROM production.categories AS c
INNER JOIN production.products AS p1
ON c.category_id = p1.category_id
WHERE list_price > (
SELECT AVG(p2.list_price) AS category_average
FROM production.products p2
WHERE p2.category_id = p1.category_id
)
GROUP BY product_name,
category_name,
list_price;

--6.2
SELECT customer_id,
first_name,
last_name,
state
FROM sales.customers 
WHERE NOT EXISTS (
	SELECT 1 
	FROM sales.orders
	WHERE customer_id IS NULL
);

--6.3
SELECT customer_id,
first_name,
last_name,
state
FROM sales.customers 
WHERE customer_id NOT IN (
	SELECT customer_id
	FROM sales.orders
	WHERE customer_id IS NULL
);
--NOT IN returns null values but EXISTS checks that atleast return one row

--Q7
--7.1
CREATE VIEW sales.vw_order_line_revenue AS 
	SELECT o.order_id, 
	o.order_date,
	o.order_status,
	o.store_id, 
	st.staff_id,
	oi.product_id, 
	oi.quantity, 
	SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS line_revenue
	FROM sales.orders AS o
	INNER JOIN sales.staffs AS st
	ON o.staff_id = st.staff_id
	INNER JOIN sales.order_items AS oi
	ON o.order_id = oi.order_id
	GROUP BY  o.order_id, 
	o.order_date,
	o.order_status,
	o.store_id, 
	st.staff_id,
	oi.product_id, 
	oi.quantity,
avg_staff_revenue AS 
	SELECT SUM(line_revenue) total_revenue
	FROM sales.vw_order_line_details

SELECT * FROM sales.vw_order_line_revenue;



