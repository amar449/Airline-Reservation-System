use airline_db;
set sql_safe_updates = 0;
-- views
select * from Customers;
select * from flights;
delete from bookings;
select * from seats_summary;
select * from Booking_Summary;
select * from ticketstatus;
-- 
select * from bookings where Flight_id = 1045;
select * from bookings where Customer_id = 40;
select seats_available from fligts where flight_id = 1023;
-- flight search
select * from flights where flight_id = ?;

select seat_number from booking where customer_id= ?;
select * from bookings where status = "cancelled";
select count(status) from bookings where status ="pending"; -- confirmed, pending and cancelled..
-- flights availablity
select * from flights where seats_available>0;







