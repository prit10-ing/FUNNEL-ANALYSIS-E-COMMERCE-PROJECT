CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    delivery_days NUMERIC,
    approval_days NUMERIC,
    delivery_delay_days NUMERIC,
    purchase_month VARCHAR(10)
);


CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(5)
);


CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INTEGER,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(10,2),
    freight_value NUMERIC(10,2),
    revenue NUMERIC(10,2)
);



CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INTEGER,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value NUMERIC(10,2)
);


CREATE TABLE reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);



CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght NUMERIC,
    product_description_lenght NUMERIC,
    product_photos_qty NUMERIC,
    product_weight_g NUMERIC,
    product_length_cm NUMERIC,
    product_height_cm NUMERIC,
    product_width_cm NUMERIC
);



-- Verify Relationships

select count(*) from customers c left join orders o 
on c.customer_id=o.customer_id
where c.customer_id is null


-- Create Foreign Keys

ALTER TABLE orders
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE payments
ADD CONSTRAINT fk_order_payment
FOREIGN KEY (order_id)
REFERENCES orders(order_id);


ALTER TABLE reviews
ADD CONSTRAINT fk_order_review
FOREIGN KEY (order_id)
REFERENCES orders(order_id);


ALTER TABLE order_items
ADD CONSTRAINT fk_order_item
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);




-- How much revenue did the platform generate?

select round(sum(revenue),2)as total_revenue
from order_items;

-- Monthly Revenue Trend

select
    date_trunc('month',o.order_purchase_timestamp) as month,
    round(sum(i.revenue),2) as revenue
from orders o
join order_items i
on o.order_id = i.order_id
group by month
order by month;


-- Top 10 States by Revenue


select c.customer_state,round(sum(i.revenue),2) as revenue
from customers c
join orders o
on c.customer_id = o.customer_id
join order_items i
on o.order_id = i.order_id
group by c.customer_state
order by revenue desc
limit 10;


-- Top 10 Customers by Revenue

select
    c.customer_unique_id,
    round(sum(i.revenue),2) as customer_revenue
from customers c
join orders o
on c.customer_id = o.customer_id
join order_items i
on o.order_id = i.order_id
group by c.customer_unique_id
order by customer_revenue desc
limit 10;


-- Repeat Customers


select count(*) as repeat_customers
from
(
    select
        c.customer_unique_id,
        count(o.order_id) as total_orders
    from customers c
    join orders o
    on c.customer_id = o.customer_id
    group by c.customer_unique_id
    having count(o.order_id) > 1
) t;



-- Top Product Categories by Sales


select
    p.product_category_name,
    count(*) as total_sales
from order_items oi
join products p
on oi.product_id = p.product_id
group by p.product_category_name
order by total_sales desc
limit 10;


-- Top Product Categories by Revenue

select
    p.product_category_name,
    round(sum(oi.revenue),2) as revenue
from order_items oi
join products p
on oi.product_id = p.product_id
group by p.product_category_name
order by revenue desc
limit 10;


-- Top Sellers by Revenue

select seller_id,
round(sum(revenue),2) as revenue
from order_items
group by seller_id
order by revenue desc
limit 10;

-- Top Sellers by Orders

select seller_id,
count(order_id) as total_orders
from order_items
group by seller_id
order by total_orders desc
limit 10;

-- Average Delivery Time

select round(avg(delivery_days),2) as avg_delivery_days
from orders;

-- Average Approval Time

select round(avg(approval_days),2) as avg_approval_days
from orders;

-- Late Delivery Rate

select round(
count(*) * 100.0 /
(select count(*)
from orders
where delivery_days is not null),2
) as late_delivery_rate
from orders
where delivery_delay_days > 0;

-- Early Delivery Rate

select round(
count(*) * 100.0 /
(select count(*)
from orders
where delivery_days is not null),2
) as early_delivery_rate
from orders
where delivery_delay_days < 0;

-- Order Status Distribution

select order_status,
count(*) as total_orders
from orders
group by order_status
order by total_orders desc;

-- Review Score Distribution

select review_score,
count(*) as total_reviews
from reviews
group by review_score
order by review_score;

-- Funnel Analysis

select count(*) as created_orders,
count(order_approved_at) as approved_orders,
count(order_delivered_carrier_date) as shipped_orders,
count(order_delivered_customer_date) as delivered_orders
from orders;






select o.order_id,
       o.order_status,
       o.order_purchase_timestamp,
       o.delivery_days,
       o.delivery_delay_days,
       c.customer_unique_id,
       c.customer_city,
       c.customer_state,
       oi.product_id,
       oi.seller_id,
       oi.price,
       oi.freight_value,
       oi.revenue,
       p.product_category_name
from orders o
join customers c
on o.customer_id = c.customer_id
join order_items oi
on o.order_id = oi.order_id
join products p
on oi.product_id = p.product_id;



select * from orders
select * from customers
select * from order_items
select * from payments
select * from reviews
select * from products