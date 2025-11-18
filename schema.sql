create database airline_db;
use airline_db;

-- creating table customers
create table customers(Customer_id int primary key  not null,
customer_name varchar(20) not null,
address varchar(50),
email varchar(30) not null,
contact_number int not null
);
desc customers;

-- creating table flights
create table flights(Flight_id int primary key not null,
Name varchar(20),seats_available int not null,
origin varchar(20),
destination varchar(20),
depature_time time,
arrival_time time,
fare decimal(20,2));
desc flights;

-- creating table bookings
create table bookings(booking_id int primary key not null,
Customer_id int ,
Flight_id int,
FOREIGN KEY (Flight_id) REFERENCES flights(Flight_id) ,
seat_number varchar(10) not null,status varchar(10) check  
(status in ( "confirmed","pending","cancelled")));
desc bookings;

-- creating table seats_summary
create table seats_summary(Flight_id int unique,
FOREIGN KEY (Flight_id) REFERENCES flights(Flight_id) ,
seats_available int,
seats_booked int);
desc seats_summary;

-- create a table ticket confirmed where ticket confirmed customers data stored 

CREATE TABLE Booking_Summary (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    flight_id INT,
    seat_number varchar(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);
desc Booking_Summary;

-- create a table ticketstatus where pending and cancelled customers data stored
create table  Ticketstatus (
    customer_id INT,
    position varchar(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id));
desc Ticketstatus;

 

   






