select * from supply_chain; 

SELECT column_name
FROM information_schema.columns
WHERE table_name = 'supply_chain'
ORDER BY ordinal_position;

-- What are the overall sales, profit, orders and quantity?
select 
   round(sum(sales)::numeric,2)as total_sales,
   round(sum(order_profit_per_order)::numeric,2)as total_profit,
   count(distinct order_id) as total_orders,
   sum(order_item_quantity)as total_qunatity 
from supply_chain;

-- How did sales and profit change across different years?
select extract(year from order_date_dateorders)as year,
   round(sum(sales)::numeric,2)as total_sales,
   round(sum(order_profit_per_order)::numeric,2)as total_profit
from supply_chain
group by year
order by year;

-- Which product categories generate the highest sales, profit and quantity sold?
select category_name,
   round(sum(sales)::numeric,2)as total_Sales,
   round(sum(order_profit_per_order)::numeric,2)as total_profit,
   sum(order_item_quantity)as total_quantity 
from supply_chain
group by category_name
order by total_sales desc;

-- Which customer segment generates the highest sales, profit and number of orders?
select customer_segment,
   round(sum(sales)::numeric,2)as total_sales,
   round(sum(order_profit_per_order)::numeric,2)as total_profit,
   count(distinct order_id) as total_orders 
from supply_chain 
group by customer_segment
order by total_sales desc;

-- What percentage of orders are at risk of late delivery?
select 
  count(distinct case 
  when late_delivery_risk=1 then order_id end)as late_delivery_orders, 
  count(distinct order_id)as total_orders, 
  round(count(distinct case
  when late_delivery_risk =1 then order_id end)*100.0/nullif(count(distinct order_id),0),2) as late_risk_percentage 
from supply_chain;

-- Which shipping mode has the highest percentage of orders at risk of late delivery?
select shipping_mode,
  count(distinct order_id)as total_orders,
  count(distinct case 
  when late_delivery_risk=1 then order_id end)as late_risk_order,
  round(count(distinct case 
  when late_delivery_risk=1 then order_id end)*100/nullif(count(distinct order_id),0),2)as late_risk_percentage
from supply_chain 
group by shipping_mode 
order by late_risk_percentage desc;

-- What percentage of orders were shipped later than their scheduled shipping time?
select count(distinct
   case when days_for_shipping_real>days_for_shipment_scheduled then order_id end)as delayed_orders,
   count(distinct order_id)as total_orders,
   round(count(distinct case
   when days_for_shipping_real>days_for_shipment_scheduled then order_id end)*100/nullif(count(distinct order_id),0),2)
   as delayed_order_percentage
from supply_chain;   

-- Which product categories generated high sales but comparatively low profit?
with category_performance as(
     select category_name,
	 sum(sales)as total_sales,
	 sum(order_profit_per_order)as total_profit
	 from supply_chain
	 group by category_name)
	
select category_name,
       round(total_sales::numeric,2)as total_sales,
	   round(total_profit::numeric,2)as total_profit,
	   round(
	   (total_profit * 100.0/nullif(total_sales,0))::numeric,2) as profit_margin_percentage
from category_performance
order by total_sales desc;
	   
-- How does the discount rate affect sales and profit?
select case
     when order_item_discount_rate <=0.10 then '0-10%'
	 when order_item_discount_rate <=0.20 then '10-20%'
	 when order_item_discount_rate <=0.30 then '20-30%'
	 else '30%+'
	 end as discount_range,
	 round(sum(sales)::numeric,2)as total_Sales,
	 round(sum(order_profit_per_order)::numeric,2)as total_profit,
	 count(*) as total_order_items,
	 round(avg(order_item_discount_rate)::numeric*100,2)as avg_discount_percentage
from supply_chain
group by discount_range
order by min(order_item_discount_rate);

-- Which products generated the highest sales and how profitable were they?
select product_name,
   round(sum(sales)::numeric,2)as total_sales,
   round(sum(order_profit_per_order)::numeric,2)as total_profit,
   sum(order_item_quantity)as total_quantity_sold
from supply_chain
group by product_name
order by total_sales desc limit 10;

-- How many customers placed multiple orders, and what percentage of customers are repeat customers?
select count(*)as repeat_customers,
   round(count(*)*100.0/(select count(distinct customer_id)from supply_chain),2)
   as repeat_customer_percentage
from ( 
    select customer_id
	from supply_chain
	group by customer_id
	having count(distinct order_id)>1) as customer_orders;

-- ====================
-- Key Findings
-- ====================
-- 1. Total sales were $36.78 million, with a reported profit of $3.97 million.
-- 2. Fishing was the top-selling category, and Field & Stream Sportsman 16 Gun Fire Safe was the top product.
-- 3. Consumer customers generated the highest sales. 56.98% of customers placed repeat orders.
-- 4. 57% of orders were delayed, and First Class had the highest late delivery risk (95%).
-- 5. Lower discounts (0–10%) generated the highest sales and profit. Strength Training had a very low profit margin (0.61%).

-- ==========================
-- Business Recommendations
-- ==========================
-- 1. Improve First Class delivery performance and reduce shipping delays.
-- 2. Focus on popular products and keep enough stock available.
-- 3. Offer loyalty rewards to encourage repeat purchases.
-- 4. Use discounts carefully to maintain profit.
-- 5. Review the pricing and costs of low-profit categories like Strength Training.
