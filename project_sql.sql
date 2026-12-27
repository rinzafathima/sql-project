create database boAt;
use boAt;
CREATE TABLE Customer_Details(CustomerID INT PRIMARY KEY,SignupDate VARCHAR(20),Gender VARCHAR(20),AgeBand VARCHAR(20),Segment VARCHAR(50),Tier VARCHAR(20),City VARCHAR(100),State VARCHAR(100),Region VARCHAR(50),PreferredChannel VARCHAR(100),ActivityWeight DECIMAL(15,6));
CREATE TABLE Product_Details(ProductID INT PRIMARY KEY,Brand VARCHAR(50),Category VARCHAR(100),SubCategory VARCHAR(100),ProductName VARCHAR(150),HeroFlag TINYINT,LaunchYear INT,MRP DECIMAL(12,2),CostPrice DECIMAL(12,2),PopularityWeight DECIMAL(15,12),DemandCluster VARCHAR(50));
CREATE TABLE Sales_Channel(ChannelID INT PRIMARY KEY,ChannelName VARCHAR(100),ChannelType VARCHAR(100),ChannelScope VARCHAR(50),RegionScope VARCHAR(50),BaseShare DECIMAL(10,6));
CREATE TABLE Delivery_Partner_Data (DeliveryPartnerID INT PRIMARY KEY,PartnerName VARCHAR(100),HomeCity VARCHAR(100),Region VARCHAR(50),VehicleType VARCHAR(100),Rating DECIMAL(3,2),ExperienceYears INT);
CREATE TABLE Sales_Data(SalesID INT PRIMARY KEY,OrderDate VARCHAR(20),OrderHour INT,CustomerID INT,ProductID INT,ChannelID INT,DeliveryPartnerID INT,Quantity INT,GrossMRPValue DECIMAL(15,2),DiscountPct DECIMAL(10,4),DiscountAmount DECIMAL(15,2),SellingPrice DECIMAL(15,2),NetSales DECIMAL(15,2),GSTRate DECIMAL(10,2),GSTAmount DECIMAL(15,2),COGS DECIMAL(15,2),ShippingCost DECIMAL(15,2),Profit DECIMAL(15,2),PaymentMethod VARCHAR(50),OrderStatus VARCHAR(50),CancellationReason VARCHAR(150),ReturnReason VARCHAR(150),DeliveryDays INT,CustomerTier VARCHAR(30),CustomerSegment VARCHAR(100),CityTier VARCHAR(30),ChannelType VARCHAR(50),IsFestivalPeriod TINYINT,FestivalName VARCHAR(100),IsWeekend TINYINT,ProductCategory VARCHAR(100),HeroFlag TINYINT,CONSTRAINT fk_customer FOREIGN KEY (CustomerID)REFERENCES Customer_Details(CustomerID),CONSTRAINT fk_product FOREIGN KEY (ProductID)REFERENCES Product_Details(ProductID),CONSTRAINT fk_channel FOREIGN KEY (ChannelID)REFERENCES Sales_Channel(ChannelID),CONSTRAINT fk_delivery FOREIGN KEY (DeliveryPartnerID)REFERENCES Delivery_Partner_Data(DeliveryPartnerID));
 
 #            	DATA CLEANING              
 
#CHECKING DATATYPES
desc  Customer_Details;
desc  Product_Details;
desc  Sales_Channel;
desc  Delivery_Partner_Data;
desc  Sales_Data;

# CHECKING DUPLICATES
SELECT SalesID, COUNT(*) FROM Sales_Data GROUP BY SalesID HAVING COUNT(*) > 1;
SELECT customerID, COUNT(*) FROM customer_Details GROUP BY customerID HAVING COUNT(*) > 1;
SELECT deliverypartnerID, COUNT(*) FROM delivery_partner_Data GROUP BY deliverypartnerid HAVING COUNT(*) > 1;
SELECT channelID, COUNT(*) FROM Sales_channel GROUP BY channelID HAVING COUNT(*) > 1;
SELECT productID, COUNT(*) FROM product_details GROUP BY productID HAVING COUNT(*) > 1;

#HANDLE MISSING VALUES
SELECT COUNT(*) AS Total_Records,SUM(CancellationReason IS NULL) AS Missing_Cancellation,SUM(ReturnReason IS NULL) AS Missing_Return,SUM(FestivalName IS NULL) AS Missing_Festival FROM Sales_Data;

#CHECK INVALID NUMERIC VALUES
SELECT *FROM Sales_Data WHERE Quantity <= 0 OR GrossMRPValue < 0 OR DiscountPct < 0 OR DiscountPct > 1 OR SellingPrice < 0 OR COGS < 0 OR ShippingCost < 0;

#TRIM SPACES
UPDATE Customer_Details SET Gender = TRIM(Gender),City = TRIM(City),State = TRIM(State),Region = TRIM(Region),Segment = TRIM(Segment);
UPDATE Product_Details SET Brand = TRIM(Brand),Category = TRIM(Category),ProductName = TRIM(ProductName);
UPDATE Sales_Data SET PaymentMethod = TRIM(PaymentMethod),OrderStatus = TRIM(OrderStatus),ProductCategory = TRIM(ProductCategory);

select* from Customer_Details;
select* from Delivery_Partner_Data;
select* from Product_Details;
select* from sales_channel;
select* from sales_data;
#           BUSINESS QUESTIONS
# 1--How many orders are placed each month?
SELECT YEAR(OrderDate) AS Year,MONTHNAME(OrderDate) AS Month,COUNT(*) AS Total_Orders FROM Sales_Data GROUP BY YEAR(OrderDate),MONTH(OrderDate),MONTHNAME(OrderDate) ORDER BY Year,MONTH(OrderDate);
#INSIGHT______ *IN 2023 NOVEMBER HAVE THE HIGHEST ORDER PLACEMENT WITH 53818 ORDERS AND  JUNE HAVE THE LOWEST WITH 31973 ORDERS
#              *IN 2024 OCTOBER HAVE THE HIGHEST ORDER PLACEMENT WITH 53142 ORDERS AND  JUNE HAVE THE LOWEST WITH 32232 ORDERS
#			   *SALES IS INCREASING IN YEAREND AND DECREASING IN MIDYEAR
#RECOMMENDATION *boAt should plan promotional campaigns during low-sales months and maintain sufficient stock during high-demand months.

# 2--Which products receive the highest number of orders?
SELECT p.ProductName,p.Category,COUNT(*) AS Total_Orders FROM Sales_Data s JOIN Product_Details p ON s.ProductID = p.ProductID GROUP BY p.ProductName,p.Category ORDER BY Total_Orders DESC LIMIT 10;
#INSIGHT______*AIRDOPES 141 IS THE HIGHEST ORDERED PRODUCT 
#             *TOP 2 PRODUCTS ARE TRUE WIRELESS EARBUDS
#RECOMMENDATION *increase the production of wireless earbuds and increase the quality of other products

# 3--How many orders were delivered, returned and cancelled
SELECT OrderStatus, COUNT(*) AS total_orders FROM sales_data GROUP BY OrderStatus;
#INSIGHT______ *Delivered is 913,820, Returned is 45,395 and Cancelled is 15,785. About 6% of orders are lost to returns or cancellations.
#RECOMMENDATION *Find out why orders are returned and cancelled, since fixing even a small part saves revenue.

# 4--Which categories make a loss?
SELECT ProductCategory, SUM(Profit) AS total_profit FROM sales_data WHERE OrderStatus = 'Delivered'GROUP BY ProductCategory ORDER BY total_profit desc;
#INSIGHT_____ *Soundbars (-36,70,945.31) and Projectors (-22,61,503.98) lose money. Earbuds earn the most profit (23,99,17662.07).
#RECOMMENDATION *Raise the prices or reduce the discounts on Soundbars and Projectors.

#5--Which sales channel earns the most profit?
SELECT c.ChannelName, SUM(s.NetSales) AS total_sales, SUM(s.Profit) AS total_profit FROM sales_data s JOIN sales_channel c ON c.ChannelID = s.ChannelID WHERE s.OrderStatus = 'Delivered'GROUP BY c.ChannelName ORDER BY total_profit DESC;
#Insight____ *Croma earns the most profit (11,26,06384.57) on only 42,36,86314.22 of sales. Amazon has the highest sales (116,21,59967.29) but earns just 4,81,09643.68 profit.
#Recommendation *Promote the high-profit channels (Croma, the boAt website, other stores) more, and negotiate better terms with Amazon and Flipkart.

#6--Which region has the highest sales?
SELECT cu.Region, SUM(s.NetSales) AS total_sales FROM sales_data s JOIN customer_details cu ON cu.CustomerID = s.CustomerID WHERE s.OrderStatus = 'Delivered'GROUP BY cu.Region ORDER BY total_sales DESC;
#Insight_____ *North leads (112,91,97165.03), followed by West (104,11,01313.00) and South (98,16,93058.70). East is the lowest (38,22,75888.14).
#Recommendation *Run more ads and open more partner stores in East and Central India to grow there.

#7--What are the main reasons for cancellations?
SELECT CancellationReason, COUNT(*) AS total_cancelled FROM sales_data WHERE OrderStatus = 'Cancelled'GROUP BY CancellationReason ORDER BY total_cancelled DESC;
#Insigh_____ *The top reasons are address issues (3,913), COD not confirmed (2,928) and customer unreachable (2,382). Most are operational, not customers changing their mind.
#Recommendation: Add address checks at checkout and send a confirmation message for COD orders.

#8--Do festival sales earn more profit than normal days?
SELECT IsFestivalPeriod,SUM(NetSales) AS total_sales,SUM(Profit) AS total_profit FROM sales_data WHERE OrderStatus = 'Delivered' GROUP BY IsFestivalPeriod;
#Insight____ *Festival periods (IsFestivalPeriod = 1) have 146,69,33788.92 in sales but a loss of -3,38,53802.19. Normal days (0) have 254,14,97634.40 in sales and 57,75,22913.62 profit.
#Recommendation *Reduce festival discounts (they average 50%), so festivals bring both sales and profit.

#9--Which payment method do customers use the most?
SELECT PaymentMethod, COUNT(*) AS total_orders FROM sales_data GROUP BY PaymentMethod ORDER BY total_orders DESC;
#Insight_____*UPI is the clear leader with 434,063 orders (45%). Cards are next (217,041), then COD (148,008).
#Recommendation *Offer UPI cashback offers and make sure UPI payments never fail at checkout.

#10--Which age group brings the most sales?
SELECT c.AgeBand, SUM(s.NetSales) AS total_sales FROM sales_data s JOIN customer_details c ON c.CustomerID = s.CustomerID WHERE s.OrderStatus = 'Delivered' GROUP BY c.AgeBand ORDER BY total_sales DESC;
#Insight_____ *Ages 25-34 lead with 148,88,40136.15, then 18-24 with 126,64,48260.02. Together they are about 69% of sales. Ages 45+ bring only 51,03,99875.91.
#Recommendation *Keep marketing focused on young adults (social media, influencers), and create simple products for the 45+ group.
select* from Customer_Details;
select* from Delivery_Partner_Data;
select* from Product_Details;
select* from sales_channel;
select* from sales_data;