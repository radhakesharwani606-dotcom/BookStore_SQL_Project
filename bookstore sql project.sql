CREATE TABLE books(
	Book_ID SERIAL PRIMARY KEY,
	Title VARCHAR(100) NOT NULL,
	Author VARCHAR(100) NOT NULL,
	Genre VARCHAR(50) NOT NULL,
	Published_year INT,
	Price NUMERIC(10,2),
	Stock INT
);

SELECT * FROM books;

CREATE TABLE customers(
	Customer_ID SERIAL PRIMARY KEY,
	Name VARCHAR(100) NOT NULL,
	Email VARCHAR(100) UNIQUE,
	Phone VARCHAR(15),
	City VARCHAR(50) NOT NULL,
	Country VARCHAR(150) NOT NULL
);
SELECT * FROM customers;

CREATE TABLE orders(
	Order_ID SERIAL PRIMARY KEY,
	Customer_ID INT REFERENCES customers(Customer_ID),
	Book_ID INT REFERENCES books(Book_ID),
	Order_Date DATE,
	Quantity INT,
	Total_Amount DECIMAL(10,2)
);
SELECT * FROM orders;

COPY books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock)
FROM 'C:/Users/DELL/Desktop/SQL/BOOKS.csv'
CSV HEADER;

COPY customers(Customer_ID, Name, Email, Phone, City, Country)
FROM 'C:\Users\DELL\Desktop\SQL\CUSTOMER.csv'
CSV HEADER;

COPY orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount)
FROM 'C:\Users\DELL\Desktop\SQL\ORDERS.csv'
CSV HEADER;

SELECT * FROM books;
SELECT * FROM customers;
SELECT * FROM orders;

/*------------------
Basic SQL Queries:-
---------------------*/

--1)Retrieve all books in the fiction genre:- 
SELECT title,Author 
FROM books
WHERE Genre = 'Fiction';

--2)Find books published after the year 1950:-
SELECT title,Author 
FROM books
WHERE published_year > 1950;

--3)List all customer from Canada:-
SELECT Name
FROM customers
WHERE Country= 'canada';

--4)Show orders placed in november 2023:-
SELECT * 
FROM orders
WHERE order_date BETWEEN '2023-11-01' AND '2023-11-30';

--5)Total stocks of books available
SELECT SUM(stock) AS total_stock 
FROM books;

--6)Find details of most expensive book:-
SELECT * 
FROM books 
ORDER BY price DESC
LIMIT 1;

--7)Show all customers who ordered more than 1 quantity of books:
SELECT c.Name AS CUSTOMER_NAME,o.quantity AS ORDERED_QUANTITY
FROM customers c JOIN orders o
ON c.customer_ID =o.Customer_ID
WHERE quantity > 1;

--8)Retrieve all orders where the total amount exceeds $20:-
SELECT *
FROM orders
WHERE total_amount>20;

--9)LIst all Genre available in books table
SELECT DISTINCT Genre  AS unique_genre
FROM books;

--10)FIND the book with the lowest stock:-
SELECT *
FROM books
ORDER BY stock
LIMIT 1;

--11)Calculate the total revenue generated from all orders:-
SELECT SUM(total_amount) AS REVENUE 
FROM orders;

/*---------------------
Advance SQL Queries:- 
---------------------*/

--1)Retrieve the total number of books sold for each genre:
SELECT b.genre,SUM(o.quantity) AS Total_sold
FROM orders o JOIN books b
ON o.book_id=b.book_id
GROUP BY b.genre;

--2)Find the average price of books in the "Fantasy" genre:
SELECT   AVG(price) AS Avg_price 
FROM books
WHERE Genre='Fantasy';

--3)List customers who have placed at least 2 orders:
SELECT c.Name,o.customer_ID,COUNT(o.order_ID) AS order_count
FROM customers c JOIN orders o
ON c.customer_ID = o.customer_ID
GROUP BY o.customer_id,c.name
HAVING COUNT(o.order_ID)>=2;

--4)Find the most frequently ordered book:
SELECT book_id,COUNT(order_id) AS order_count
FROM orders
GROUP BY book_ID
ORDER BY order_count DESC
LIMIT 1;

--5)Show the top 3 most expensive books of 'Fantasy' Genre :
SELECT title,price 
FROM books
WHERE Genre = 'Fantasy'
ORDER BY price DESC
LIMIT 3;

--6)Retrieve the total quantity of books sold by each author:
SELECT b.author,SUM(o.quantity) AS ordered_quantity
FROM books b JOIN orders o
ON b.book_id=o.book_id
GROUP BY b.author;

--7)List the cities where customers who spent over $30 are located:
SELECT  c.city,o.total_amount
FROM customers c JOIN orders o
ON c.customer_id=o.customer_id
WHERE o.total_amount>30;

--8)Find the customer who spent the most on orders:
SELECT o.customer_id,c.Name,SUM(o.total_amount) AS total_spent
FROM customers c JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY o.customer_id,c.name
ORDER BY SUM(o.total_amount) DESC
LIMIT 1;

--9)Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id,b.title,b.stock,COALESCE(SUM(o.quantity),0) AS Total_ordered,
b.stock-COALESCE(SUM(o.quantity),0) AS remaining_stock
FROM books b LEFT JOIN  orders o
ON b.book_id=o.book_id
GROUP BY b.book_id,b.title,b.stock
ORDER BY b.book_id ASC;

--10)Find customers who never placed an order
SELECT c.Name,SUM(o.quantity) AS TOTAL_ORDER
FROM customers c LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.Name,c.customer_id
HAVING SUM(o.quantity)  IS NULL;

--11)Total sales by city
SELECT DISTINCT c.city,SUM(o.quantity) AS TOTAL_ORDER,SUM(o.total_amount) AS TOTAL_price
FROM customers c JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.city;

--12)Highest earning author
SELECT b.author,SUM(o.total_amount) AS total_price
FROM books b JOIN  orders o
ON b.book_id=o.book_id
GROUP BY b.author
ORDER BY SUM(o.total_amount) DESC
LIMIT 1;

--13)Average order amount per customer
SELECT c.Name,AVG(o.total_amount) AS avg_amount
FROM customers c  JOIN  orders o
ON c.customer_id = o.customer_id
GROUP BY c.Name;

--14)Find books above averager price
SELECT title,price
FROM books
WHERE price > 
(SELECT AVG(price)
FROM books);

--15)Find customers who placed order
SELECT *
FROM customers
WHERE customer_id IN 
(SELECT customer_id 
FROM orders);

--16)Most expensive book
SELECT title,price
FROM books 
WHERE price = 
(SELECT MAX(price)
FROM books);