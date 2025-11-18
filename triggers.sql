-- trigger to update the seats availability and update the fare based on the seats
DELIMITER $$

CREATE TRIGGER after_booking_confirmed
after INSERT ON bookings
FOR EACH ROW
BEGIN
  IF NEW.status = 'confirmed' THEN

    UPDATE flights
    SET seats_available = seats_available - 1
    WHERE flight_id = NEW.flight_id;
    SET @booked_count = (
      SELECT COUNT(Flight_id) 
      FROM bookings 
      WHERE Flight_id = new.Flight_id and
       status = 'confirmed');
      SET @seats_left = (
      SELECT seats_available 
      FROM flights 
      WHERE flight_id = NEW.flight_id
    );  
	IF @seats_left <= 10 THEN
      UPDATE flights
      SET fare = fare * 2
      WHERE flight_id = NEW.flight_id;
    END IF;


    
    INSERT INTO seats_summary (flight_id, seats_available,seats_booked)
    VALUES (NEW.flight_id, 
           @seats_left,@booked_count )
    ON DUPLICATE KEY UPDATE 
      seats_available = VALUES(seats_available),
      seats_booked = VALUES(seats_booked);

  END IF;
END$$

DELIMITER ;
--  it separates the confirmed tickets and cancelled tickets and add them in tables
DELIMITER $$

CREATE TRIGGER booking_status
before INSERT ON Bookings
FOR EACH ROW
BEGIN

    IF NEW.status = 'confirmed' THEN
        INSERT INTO TicketConfirmed (customer_id, flight_id, seat_number)
        VALUES (NEW.customer_id, NEW.flight_id, NEW.seat_number);
    

    ELSEIF new.status IN ('pending', 'cancelled') THEN
        if new.status ='pending' then
           set new.status = 'cancelled';
        end if;   
		
           
        INSERT INTO Ticketstatus (customer_id, position)
        VALUES (NEW.customer_id, NEW.status);
    END IF;
END$$
drop trigger booking_status;