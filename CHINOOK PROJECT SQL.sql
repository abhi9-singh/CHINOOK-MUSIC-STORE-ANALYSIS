use chinook;
--- SOLUTION TO OBJECTIVE Q1
Select album_id, title, artist_id from album where album_id is null or title is null or artist_id is null;
Select album_id, title, artist_id, count(*) from album group by album_id, title, artist_id having count(*) > 1;

Select artist_id, name from artist where artist_id is null or name is null; 
Select artist_id, name, count(*) from artist group by artist_id, name having count(*)>1;

Select customer_id, first_name, last_name, company, address, city, state, country, postal_code, phone, fax, email, support_rep_id from customer
where customer_id is null or first_name is null or last_name is null or company is null or address is null or city is null or
state is null or country is null or postal_code is null or phone is null or fax or email or support_rep_id is null;
Select customer_id, first_name, last_name, company, address, city, state, country, postal_code, phone, fax, email, support_rep_id, count(*) from customer
group by customer_id, first_name, last_name, company, address, city, state, country, postal_code, phone, fax, email, support_rep_id having count(*)>1;

Select employee_id, last_name, first_name, title, reports_to, birthdate, hire_date, address, city, state, country, postal_code, phone, fax, email
from employee where employee_id is null or last_name is null or first_name is null or title is null or reports_to is null or birthdate is null or
hire_date is null or address is null or city is null or state is null or country is null or postal_code is null or phone is null or fax is null or 
email is null;
Select employee_id, last_name, first_name, title, reports_to, birthdate, hire_date, address, city, state, country, postal_code, phone, fax, email, count(*)
from employee group by employee_id, last_name, first_name, title, reports_to, birthdate, hire_date, address, city, state, country, postal_code, phone, fax, email
having count(*) > 1;

Select genre_id, name from genre where genre_id is null or name is null;
Select genre_id, name, count(*) from genre group by genre_id, name having count(*) > 1;

Select invoice_id, customer_id, invoice_date, billing_address, billing_city, billing_state, billing_country, billing_postal_code, total
from invoice where invoice_id is null or customer_id is null or invoice_date is null or billing_address is null or billing_city is null or
billing_state is null or billing_country is null or billing_postal_code is null or total is null;
Select invoice_id, customer_id, invoice_date, billing_address, billing_city, billing_state, billing_country, billing_postal_code, total, count(*)
from invoice group by invoice_id, customer_id, invoice_date, billing_address, billing_city, billing_state, billing_country, billing_postal_code, total
having count(*) > 1;

Select invoice_line_id, invoice_id, track_id, unit_price, quantity from invoice_line
where invoice_line_id is null or invoice_id is null or track_id is null or unit_price is null or quantity is null;
Select invoice_line_id, invoice_id, track_id, unit_price, quantity, count(*) from invoice_line
group by invoice_line_id, invoice_id, track_id, unit_price, quantity having count(*) > 1;

Select media_type_id, name from media_type where media_type_id is null or name is null;
Select media_type_id, name, count(*) from media_type  group by media_type_id, name having count(*) > 1;

Select playlist_id, name from playlist where playlist_id is null or name is null;
Select playlist_id, name, count(*) from playlist group by playlist_id, name having count(*) > 1;

Select playlist_id, track_id from playlist_track where playlist_id is null or track_id is null;
Select playlist_id, track_id, count(*) from playlist_track group by playlist_id, track_id having count(*) > 1;

Select track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price from track
where track_id is null or name is null or album_id is null or media_type_id is null or genre_id is null or composer is null or
milliseconds is null or bytes is null or unit_price is null;
Select track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price, count(*) from track
group by track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price having count(*) > 1;

--- SOLUTION TO OBJECTIVE Q2:
Select tr.name as Track_Name, a.name as Artist_Name, g.name as Genre_Name, sum(quantity) as Total_Qty_Sold from track tr
join album al on tr.album_id = al.album_id
join genre g on tr.genre_id = g.genre_id
join artist a on al.artist_id = a.artist_id
join invoice_line il on tr.track_id = il.track_id
join invoice i on il.invoice_id = i.invoice_id
join customer c on i.customer_id = c.customer_id
where c.country= "USA"
group by Track_Name, Artist_Name, Genre_Name
order by  Total_Qty_Sold desc limit 10;

--- SOLUTION TO OBJECTIVE Q3
Select country, count(*) as Num_of_Customers from customer group by country order by Num_of_Customers desc;

--- SOLUTION TO OBJECTIVE Q4:
Select billing_country as Country, billing_state as State, billing_city as City, count(invoice_id) as Total_Invoices, 
sum(total) as Total_Revenue from Invoice 
group by Country, State, City order by Total_Revenue desc, Total_Invoices desc;

--- SOLUTION TO OBJECTIVE Q5:
with Total_Rev as(Select billing_country as Country, c.customer_id, concat(c.first_name, " " ,c.last_name) as Customer_Name, sum(total) as Total_Revenue,
dense_rank() over(partition by billing_country order by sum(total) desc) as Customer_Rank
from invoice i 
join customer c on i.customer_id = c.customer_id
group by billing_country, c.customer_id, concat(c.first_name, " " ,c.last_name))
Select * from Total_Rev where Customer_Rank <=5;

--- SOLUTION TO OBJECTIVE Q6:
with TopCust as(Select c.customer_id, concat(c.first_name, " " ,c.last_name) as Customer_Name, 
tr.name as track_name, sum(quantity) as  Total_Qty_Sold,
row_number() over(partition by customer_id order by sum(quantity) desc) as Sale_Rank 
from invoice_line il
join track tr on il.track_id = tr.track_id  
join invoice i on il.invoice_id = i.invoice_id
join customer c on i.customer_id = c.customer_id
group by c.customer_id, concat(c.first_name, " " ,c.last_name), tr.name)
Select customer_id, Customer_Name, track_name, Total_Qty_Sold from TopCust where Sale_Rank = 1;

--- SOLUTION TO OBJECTIVE Q7
with PurchFreq as ( 
select  c.customer_id, c.first_name, c.last_name,  
count(i.invoice_id) as total_purchases,  
min(date(i.invoice_date)) as first_purchase_date,  
max(date(i.invoice_date)) as latest_purchase_date, 
round( 
datediff(max(date(i.invoice_date)),min(date(i.invoice_date))) / 
coalesce(count(i.invoice_id)-1, 0), 0) as purchase_freq
from customer c  
join invoice i on c.customer_id = i.customer_id 
group by 1,2,3 
) 
Select * from PurchFreq
order by purchase_freq, total_purchases desc; 


--- SOLUTION TO OBJECTIVE Q8
with MaxInvoice as (
select max(invoice_date) as max_date from invoice
),
LastPurchase as (
select customer_id, max(invoice_date) as last_purchase_date
from invoice
group by customer_id
),
ChurnedCustomers as (
select count(customer_id) as churned_customers
from LastPurchase, MaxInvoice
where last_purchase_date < date_sub(MaxInvoice.max_date, interval 6 month)
),
TotalCustomers as (
select count(customer_id) as total_customers from customer
)
select
(c.churned_customers * 100.0 / t.total_customers) as churn_rate
from ChurnedCustomers c
cross join TotalCustomers t;



--- SOLUTION TO OBJECTIVE Q9
with GenreSales as (
Select g.genre_id,g.name as genre_name,
sum(il.unit_price * il.quantity) as total_sales
from invoice i
join invoice_line il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
join genre g on t.genre_id = g.genre_id
join customer c on i.customer_id = c.customer_id
where c.country = 'USA'
group by  g.genre_id, g.name
),
TotalSales as (
select sum(total_sales) as overall_sales from GenreSales
)
Select gs.genre_name, gs.total_sales,
round((gs.total_sales / ts.overall_sales) * 100,2) as sales_percentage
from GenreSales gs
cross join TotalSales ts
order by gs.total_sales desc;

with ArtistSales as (
Select ar.artist_id, ar.name as artist_name,
sum(il.unit_price * il.quantity) as total_sales
from invoice i
join invoice_line il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
join album al on t.album_id = al.album_id
join artist ar on al.artist_id = ar.artist_id
join customer c on i.customer_id = c.customer_id
where c.country = 'USA'
group by ar.artist_id, ar.name
)
select artist_name, total_sales
from ArtistSales
order by total_sales desc
limit 3;

--- SOLUTION TO OBJECTIVE Q10
Select  c.customer_id, concat(c.first_name, ' ', c.last_name) as customer_name, 
count(distinct g.genre_id) as genre_count 
from customer c 
join invoice i on c.customer_id = i.customer_id 
join invoice_line il on i.invoice_id = il.invoice_id 
join track t on il.track_id = t.track_id 
join genre g on t.genre_id = g.genre_id 
group by c.customer_id, concat(c.first_name, ' ', c.last_name) 
having count(distinct g.genre_id) >= 3 
order by genre_count desc;

--- SOLUTION TO OBJECTIVE Q11
with GenreSales as (
  select g.name as genre, sum(il.unit_price * il.quantity) as total_sales
  from invoice i
  join invoice_line il on i.invoice_id = il.invoice_id
  join track t on il.track_id = t.track_id
  join genre g on t.genre_id = g.genre_id
  where i.billing_country = 'USA'
  group by g.name
)
select genre, total_sales,
rank() over (order by total_sales desc) as sales_rank
from GenreSales
order by total_sales desc;

--- SOLUTION TO OBJECTIVE Q12
with LastPurchase as (
Select customer_id, max(invoice_date) as last_purchase_date
from invoice
group by customer_id
)
select c.customer_id, concat(c.first_name," ",c.last_name) as customer_name, lp.last_purchase_date
from customer c
join LastPurchase lp on c.customer_id = lp.customer_id
where lp.last_purchase_date < date_sub((select max(invoice_date) from invoice), interval 3 month)
Order by customer_id asc;


--- SOLUTION TO SUBJECTIVE Q1
Select a.title as album_name, g.name as genre_name,
sum(il.quantity*il.unit_price) as total_sales
from invoice_line il
join track t on il.track_id = t.track_id
join album a on t.album_id = a.album_id
join genre g on t.genre_id = g.genre_id
join invoice i on il.invoice_id = i.invoice_id
where i.billing_country = "USA"
group by album_name, genre_name
order by total_sales desc limit 3;

--- SOLUTION TO SUBJECTIVE Q2
with GenreSales as (
select i.billing_country as country, g.name as genre_name, 
SUM(il.quantity) as total_qty_sold
from invoice_line il
join track t ON il.track_id = t.track_id
join genre g ON t.genre_id = g.genre_id
join invoice i ON il.invoice_id = i.invoice_id
where i.billing_country != 'USA'
group by i.billing_country, g.name
),
GenreRank as(
Select GenreSales.*, 
rank() over(partition by country order by total_qty_sold desc) as genre_rank
from GenreSales)
Select * from GenreRank where genre_rank = 1;


--- SOLUTION TO SUBJECTIVE Q3
with CustType as (
Select customer_id, min(invoice_date) AS first_purchase_date,
max(invoice_date) AS last_purchase_date,
case
when min(invoice_date) >= date_sub((Select max(invoice_date) from invoice), interval 6 month)
then 'New Customer'
else 'Old Customer'
end as customer_type
from invoice
group by customer_id
),
PurchaseStats as (
Select i.customer_id, count(i.invoice_id) as total_purchases,
sum(i.total) as total_spent, avg(i.total) as avg_order_value,
count(il.track_id) / count(i.invoice_id) as avg_basket_size
from invoice i
join invoice_line il on i.invoice_id = il.invoice_id
group by i.customer_id
)
Select ct.customer_type, round(avg(ps.total_purchases), 2) as avg_purchases,
round(avg(ps.total_spent), 2) as avg_spent,
round(avg(ps.avg_order_value), 2) as avg_order_value,
round(avg(ps.avg_basket_size), 2) as avg_basket_size
from CustType ct
join PurchaseStats ps on ct.customer_id = ps.customer_id
group by ct.customer_type;

--- SOLUTION TO SUBJECTIVE Q4
--- Frequently bought/purchased Genre Pairs
with GenrePairs as (
Select t1.genre_id as genre_1,t2.genre_id AS genre_2,
count(*) as frequency
from invoice_line il1
join invoice_line il2
on il1.invoice_id = il2.invoice_id
and il1.track_id != il2.track_id
join track t1 on il1.track_id = t1.track_id
join track t2 on il2.track_id = t2.track_id
where t1.genre_id < t2.genre_id 
group by t1.genre_id, t2.genre_id
),
-- Frequently purchased artist pairs
ArtistPairs as (
Select al1.artist_id as artist_1,al2.artist_id as artist_2,
count(*) as frequency
from invoice_line il1
join invoice_line il2
on il1.invoice_id = il2.invoice_id
and il1.track_id != il2.track_id
join track t1 on il1.track_id = t1.track_id
join track t2 on il2.track_id = t2.track_id
join album al1 on t1.album_id = al1.album_id
join album al2 on t2.album_id = al2.album_id
where al1.artist_id < al2.artist_id
group by al1.artist_id, al2.artist_id
),
--  Frequently purchased album pairs
AlbumPairs as (
Select t1.album_id as album_1,t2.album_id as album_2,
count(*) as frequency
from invoice_line il1
join invoice_line il2
on il1.invoice_id = il2.invoice_id
and il1.track_id != il2.track_id
join track t1 on il1.track_id = t1.track_id
join track t2 on il2.track_id = t2.track_id
where t1.album_id < t2.album_id
group by t1.album_id, t2.album_id
)
-- Final selection of data by combining final tables
Select * from (
Select 'Genre' as category, concat(g1.name,", ", g2.name)
 as purchase_pairs, gp.frequency
from GenrePairs gp
join genre g1 on gp.genre_1 = g1.genre_id
join genre g2 on gp.genre_2 = g2.genre_id
order by gp.frequency desc
limit 5
) as GenreFinal
union all 
Select * from (
Select 'Artist' as category,concat(a1.name ,", ",a2.name) as purchase_pairs,
ap.frequency
from ArtistPairs ap
join artist a1 on ap.artist_1 = a1.artist_id
join artist a2 on ap.artist_2 = a2.artist_id
order by ap.frequency desc limit 5
) as ArtistFinal
union all
Select * from (
Select 'Album' as category,concat(al1.title,", ", al2.title) as purchase_pairs,
ap.frequency
from AlbumPairs ap
join album al1 on ap.album_1 = al1.album_id
join album al2 on ap.album_2 = al2.album_id
order by ap.frequency desc limit 5
) as AlbumFinal;

--- SOLUTION TO SUBJECTIVE Q5:
--- Find out last purchase date for each customer
with CustPurchHist as (
Select c.customer_id,c.country,count(i.invoice_id) AS total_qty_purchased,sum(i.total) as total_spent,max(i.invoice_date) as last_purchase_date
from customer c
join invoice i on c.customer_id = i.customer_id
group by c.customer_id, c.country
),

-- Identify customers who have not purchased in the last 6 months from the latest invoice date
ChurnedCustomers as (
Select country, count(customer_id) as churned_customers
from CustPurchHist
where last_purchase_date < date_sub((Select max(invoice_date) from invoice), interval 6 month)
group by country
)
-- Aggregating final results obtained above
Select cph.country, count(cph.customer_id) as total_customers,
sum(cph.total_qty_purchased) as total_transactions,
round(avg(cph.total_spent), 2) as avg_spending_per_customer,
coalesce(cc.churned_customers, 0) as churned_customers,
round((coalesce(cc.churned_customers, 0) / NULLIF(count(cph.customer_id), 0)) * 100, 2) as churn_rate_percentage
from CustPurchHist cph
left join ChurnedCustomers cc on cph.country = cc.country
group by cph.country, cc.churned_customers
order by churn_rate_percentage desc;


--- SOLUTION TO SUBJECTIVE Q6:
-- Determine each customer's total purchases, total amount spent, and last purchase date
with CustPurchDetails as (
Select c.customer_id, c.country,
count(i.invoice_id) as total_purchases, sum(i.total) as total_spent,
max(i.invoice_date) as last_purchase_date
from customer c
join invoice i on c.customer_id = i.customer_id
group by c.customer_id, c.country
),
-- Categorize customers into high-risk, medium-risk, and low-risk based on purchase activity
ChurnRisk AS (
Select customer_id, country, total_purchases, total_spent,
last_purchase_date,
Case
when last_purchase_date < date_sub((Select max(invoice_date) from invoice), interval 6 month)
then 'High Risk'  -- No purchase in the last 6 months
when total_purchases <= 3 OR total_spent < 50
then 'Medium Risk' -- Low purchase frequency or spending
else 'Low Risk'  -- Regular customers
end as risk_category
from CustPurchDetails
)
-- Finally aggregate Risk distribution by country
Select country,
sum(case when risk_category = 'High Risk' then 1 else 0 end) as high_risk_customers,
sum(case when risk_category = 'Medium Risk' then 1 else 0 end) as medium_risk_customers,
sum(case when risk_category = 'Low Risk' then 1 else 0 end) as low_risk_customers,
count(customer_id) as total_customers,
round((sum(case when risk_category = 'High Risk' then 1 else 0 end) / count(customer_id)) * 100, 2) as high_risk_percentage
from ChurnRisk
group by country
order by high_risk_percentage desc;

--- Solution to Subjective Q7:
with CustPurchHistory as (
Select 
c.customer_id,
c.country,
count(i.invoice_id) as total_purchases,
sum(i.total) as total_spent,
min(i.invoice_date) as first_purchase_date,
max(i.invoice_date) as last_purchase_date
from customer c
join invoice i 
on c.customer_id = i.customer_id
group by c.customer_id, c.country
),

ChurnedCustomers as (
Select country,
count(customer_id) as churned_customers
from CustPurchHistory
where last_purchase_date < date_sub((Select max(invoice_date) from invoice), interval 6 month)
group by country
),

LifetimeValue AS (
select 
cph.country,
count(cph.customer_id) as total_customers,
round(sum(cph.total_spent) / count(cph.customer_id), 2) as avg_revenue_per_customer,
coalesce(cc.churned_customers, 0) as churned_customers,
round((count(cph.customer_id) - coalesce(cc.churned_customers, 0)) / count(cph.customer_id), 2) as retention_rate,
case 
when ((count(cph.customer_id) - coalesce(cc.churned_customers, 0)) / count(cph.customer_id)) < 1
then 1 / (1 - ((count(cph.customer_id) - coalesce(cc.churned_customers, 0)) / count(cph.customer_id)))
else 10
end as estimated_customer_lifetime
from CustPurchHistory cph
left join ChurnedCustomers cc 
on cph.country = cc.country
group by cph.country, cc.churned_customers
)

Select 
country,total_customers,
avg_revenue_per_customer, churned_customers,
retention_rate, estimated_customer_lifetime,
round(avg_revenue_per_customer * estimated_customer_lifetime, 2) as predicted_LifetimeValue
from LifetimeValue
order by predicted_LifetimeValue desc;

--- Solution to Subjective Q10:
Alter table Album
add column ReleaseYear Int;
Desc Album;

--- Solution to Subjective Q11:
Select c.country,
count(distinct c.customer_id) as total_customers, 
round(avg(totals.total_amount), 2) as avg_amount_spent_per_customer, 
round(avg(totals.total_tracks), 2) as avg_tracks_purchased_per_customer
from customer c
left join (
Select i.customer_id, SUM(i.total) as total_amount,
sum(il.quantity) as total_tracks
from invoice i
join invoice_line il on i.invoice_id = il.invoice_id
group by i.customer_id
) as totals on c.customer_id = totals.customer_id
group by c.country
order by total_customers desc;














































