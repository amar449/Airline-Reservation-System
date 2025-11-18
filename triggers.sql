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
        INSERT INTO Booking_Summary (customer_id, flight_id, seat_number)
        VALUES (NEW.customer_id, NEW.flight_id, NEW.seat_number);
    

    ELSEIF new.status IN ('pending', 'cancelled') THEN
-- additionally  you want to add conditionl statement like         
           -- if new.status ='pending' then
           -- set new.status = 'cancelled';
           -- end if;   
           -- it can update the bookings table column status = pendings to cancelled 
		
           
        INSERT INTO Ticketstatus (customer_id, position)
        VALUES (NEW.customer_id, NEW.status);
    END IF;
END$$
DELIMITER ;
drop trigger booking_status;
-- updating booking status if confirmed changes to cancelled like that
DELIMITER $$

CREATE TRIGGER booking_update
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
    -- If status changes to CONFIRMED
    IF NEW.status = 'CONFIRMED' AND OLD.status <> 'CONFIRMED' THEN
        INSERT INTO Booking_Summary (customer_id, flight_id, seat_number)
        VALUES (NEW.customer_id, NEW.flight_id, NEW.seat_number);
        DELETE FROM Ticketstatus WHERE customer_id = NEW.customer_id;

    -- If status changes to PENDING
    ELSEIF NEW.status = 'PENDING' AND OLD.status <> 'PENDING' THEN
        INSERT INTO Ticketstatus (customer_id, positon)
        VALUES (NEW.customer_id, 'PENDING');
        DELETE FROM Booking_Summary WHERE customer_id = NEW.customer_id;

    -- If status changes to CANCELLED
    ELSEIF NEW.status = 'CANCELLED' AND OLD.status <> 'CANCELLED' THEN
        INSERT INTO Ticketstatus (customer_id, position)
        VALUES (NEW.customer_id, 'CANCELLED');
        DELETE FROM Booking_Summary WHERE customer_id = NEW.customer_id;
    END IF;
END$$

DELIMITER ;