-- ============================================================
-- AIRLINE RESERVATION AND FLIGHT BOOKING SYSTEM
-- Combined MySQL source code: Phase 3 (schema, sample data, queries)
-- and Phase 4 (cursors, procedures, functions and triggers)
-- Source: Tanisha_DBMS_All_4_Phases.pdf
-- Run in MySQL Workbench / MySQL 8.0+.
-- Execute this script in a NEW/EMPTY schema. It does not drop data.
-- ============================================================

CREATE DATABASE IF NOT EXISTS AirlineReservationDB;
USE AirlineReservationDB;

-- ------------------------- PHASE 3: TABLES --------------------
CREATE TABLE Passenger (
    PassengerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(60) NOT NULL,
    LastName VARCHAR(60) NOT NULL,
    DateOfBirth DATE,
    Gender VARCHAR(20),
    PassportNumber VARCHAR(20) UNIQUE,
    Email VARCHAR(254)
);

CREATE TABLE PassengerContact (
    PassengerID INT NOT NULL,
    ContactNumber VARCHAR(20) NOT NULL,
    PRIMARY KEY (PassengerID, ContactNumber),
    FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID)
);

CREATE TABLE Airport (
    AirportCode CHAR(3) PRIMARY KEY,
    AirportName VARCHAR(120) NOT NULL,
    City VARCHAR(80) NOT NULL,
    Country VARCHAR(80) NOT NULL
);

CREATE TABLE Route (
    RouteID INT AUTO_INCREMENT PRIMARY KEY,
    OriginAirportCode CHAR(3) NOT NULL,
    DestinationAirportCode CHAR(3) NOT NULL,
    DistanceKm DECIMAL(8,2),
    EstimatedFlightTime TIME,
    CHECK (OriginAirportCode <> DestinationAirportCode),
    FOREIGN KEY (OriginAirportCode) REFERENCES Airport(AirportCode),
    FOREIGN KEY (DestinationAirportCode) REFERENCES Airport(AirportCode)
);

CREATE TABLE Aircraft (
    AircraftID INT AUTO_INCREMENT PRIMARY KEY,
    RegistrationNumber VARCHAR(20) NOT NULL UNIQUE,
    Model VARCHAR(60) NOT NULL,
    Manufacturer VARCHAR(60),
    TotalSeatingCapacity SMALLINT UNSIGNED NOT NULL,
    CHECK (TotalSeatingCapacity > 0)
);

CREATE TABLE Seat (
    AircraftID INT NOT NULL,
    SeatNumber VARCHAR(5) NOT NULL,
    SeatClass ENUM('Economy','Business','First') NOT NULL,
    SeatType ENUM('Window','Aisle','Middle') NOT NULL,
    PRIMARY KEY (AircraftID, SeatNumber),
    FOREIGN KEY (AircraftID) REFERENCES Aircraft(AircraftID)
);

CREATE TABLE Crew (
    CrewID INT AUTO_INCREMENT PRIMARY KEY,
    CrewName VARCHAR(100) NOT NULL,
    Designation ENUM('Pilot','Co-Pilot','Cabin Crew') NOT NULL,
    LicenseNumber VARCHAR(40),
    ContactNumber VARCHAR(20),
    CHECK (Designation NOT IN ('Pilot','Co-Pilot') OR LicenseNumber IS NOT NULL)
);

CREATE TABLE Flight (
    FlightID INT AUTO_INCREMENT PRIMARY KEY,
    FlightNumber VARCHAR(10) NOT NULL,
    DepartureTime DATETIME NOT NULL,
    ArrivalTime DATETIME NOT NULL,
    FlightStatus ENUM('Scheduled','Delayed','Departed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    AircraftID INT NOT NULL,
    RouteID INT NOT NULL,
    UNIQUE (FlightID, AircraftID),
    CHECK (ArrivalTime > DepartureTime),
    FOREIGN KEY (AircraftID) REFERENCES Aircraft(AircraftID),
    FOREIGN KEY (RouteID) REFERENCES Route(RouteID)
);

CREATE TABLE Booking (
    BookingID INT AUTO_INCREMENT PRIMARY KEY,
    PassengerID INT NOT NULL,
    BookingDate DATETIME NOT NULL,
    PNR VARCHAR(10) NOT NULL UNIQUE,
    Status ENUM('Confirmed','Pending','Cancelled') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID)
);

CREATE TABLE Ticket (
    TicketID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL,
    FlightID INT NOT NULL,
    AircraftID INT NOT NULL,
    SeatNumber VARCHAR(5) NOT NULL,
    FareClass ENUM('Economy','Business','First') NOT NULL,
    Fare DECIMAL(10,2) NOT NULL,
    IssueDate DATETIME NOT NULL,
    UNIQUE (FlightID, AircraftID, SeatNumber),
    CHECK (Fare >= 0),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (FlightID, AircraftID) REFERENCES Flight(FlightID, AircraftID),
    FOREIGN KEY (AircraftID, SeatNumber) REFERENCES Seat(AircraftID, SeatNumber)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentDate DATETIME NOT NULL,
    PaymentMethod ENUM('Card','UPI','NetBanking') NOT NULL,
    PaymentStatus ENUM('Success','Failed','Pending') NOT NULL,
    CHECK (Amount > 0),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

CREATE TABLE FlightCrew (
    FlightID INT NOT NULL,
    CrewID INT NOT NULL,
    DutyRole VARCHAR(40) NOT NULL,
    ShiftDuty VARCHAR(60) NOT NULL,
    PRIMARY KEY (FlightID, CrewID, DutyRole),
    FOREIGN KEY (FlightID) REFERENCES Flight(FlightID),
    FOREIGN KEY (CrewID) REFERENCES Crew(CrewID)
);

CREATE TABLE Baggage (
    BaggageID INT AUTO_INCREMENT PRIMARY KEY,
    TicketID INT NOT NULL,
    WeightKg DECIMAL(5,2) NOT NULL,
    BaggageType ENUM('Checked-in','Cabin') NOT NULL,
    TagNumber VARCHAR(30) NOT NULL UNIQUE,
    CHECK (WeightKg > 0),
    FOREIGN KEY (TicketID) REFERENCES Ticket(TicketID)
);

CREATE TABLE CheckIn (
    CheckInID INT AUTO_INCREMENT PRIMARY KEY,
    TicketID INT NOT NULL UNIQUE,
    CheckInTime DATETIME NOT NULL,
    CounterNumber VARCHAR(10),
    BoardingGate VARCHAR(10),
    FOREIGN KEY (TicketID) REFERENCES Ticket(TicketID)
);

CREATE TABLE FrequentFlyerAccount (
    AccountID INT AUTO_INCREMENT PRIMARY KEY,
    PassengerID INT NOT NULL UNIQUE,
    TierLevel ENUM('Silver','Gold','Platinum') NOT NULL,
    FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID)
);

-- ---------------------- PHASE 3: SAMPLE DATA ------------------
INSERT INTO Passenger
(PassengerID, FirstName, LastName, DateOfBirth, Gender, PassportNumber, Email)
VALUES
(1,'Aarav','Sharma','2002-04-12','Male','P1234567','aarav@example.com'),
(2,'Meera','Kapoor','2001-09-21','Female','P7654321','meera@example.com');

INSERT INTO PassengerContact VALUES
(1,'9876543210'), (1,'9811122233'), (2,'9898989898');

INSERT INTO Airport VALUES
('DEL','Indira Gandhi International Airport','Delhi','India'),
('BOM','Chhatrapati Shivaji Maharaj International Airport','Mumbai','India');

INSERT INTO Route
(RouteID,OriginAirportCode,DestinationAirportCode,DistanceKm,EstimatedFlightTime)
VALUES (1,'DEL','BOM',1148.00,'02:10:00');

INSERT INTO Aircraft
(AircraftID,RegistrationNumber,Model,Manufacturer,TotalSeatingCapacity)
VALUES (1,'VT-ABC','A320','Airbus',180);

INSERT INTO Seat VALUES
(1,'12A','Economy','Window'),
(1,'12B','Economy','Middle');

INSERT INTO Crew
(CrewID,CrewName,Designation,LicenseNumber,ContactNumber)
VALUES
(1,'Rohan Verma','Pilot','LIC-P-1001','9000000001'),
(2,'Sara Khan','Cabin Crew',NULL,'9000000002');

INSERT INTO Flight
(FlightID,FlightNumber,DepartureTime,ArrivalTime,FlightStatus,AircraftID,RouteID)
VALUES
(1,'AI101','2026-12-01 08:00:00','2026-12-01 10:10:00','Scheduled',1,1);

INSERT INTO Booking
(BookingID,PassengerID,BookingDate,PNR,Status)
VALUES
(1,1,'2026-11-13 10:00:00','AB12CD','Confirmed'),
(2,2,'2026-11-13 11:00:00','EF34GH','Pending');

INSERT INTO Ticket
(TicketID,BookingID,FlightID,AircraftID,SeatNumber,FareClass,Fare,IssueDate)
VALUES
(1,1,1,1,'12A','Economy',5500.00,'2026-11-13 10:05:00'),
(2,2,1,1,'12B','Economy',5500.00,'2026-11-13 11:05:00');

INSERT INTO Payment
(PaymentID,BookingID,Amount,PaymentDate,PaymentMethod,PaymentStatus)
VALUES
(1,1,5500.00,'2026-11-13 10:02:00','UPI','Success'),
(2,2,5500.00,'2026-11-13 11:02:00','Card','Pending');

INSERT INTO FlightCrew VALUES
(1,1,'Captain','Morning shift'),
(1,2,'Cabin attendant','Morning shift');

INSERT INTO Baggage
(BaggageID,TicketID,WeightKg,BaggageType,TagNumber)
VALUES (1,1,18.50,'Checked-in','BG-0001');

INSERT INTO CheckIn
(CheckInID,TicketID,CheckInTime,CounterNumber,BoardingGate)
VALUES (1,1,'2026-12-01 06:30:00','C12','A4');

INSERT INTO FrequentFlyerAccount
(AccountID,PassengerID,TierLevel)
VALUES (1,1,'Silver');

-- ---------------- PHASE 3: VERIFICATION / JOIN QUERIES --------
SHOW TABLES;
SELECT * FROM Passenger;
SELECT * FROM Booking;
SELECT * FROM Ticket;
SELECT * FROM Payment;
SELECT * FROM FlightCrew;

SELECT p.PassengerID, CONCAT(p.FirstName,' ',p.LastName) AS PassengerName,
       b.PNR, b.Status AS BookingStatus, t.TicketID, t.Fare
FROM Passenger p
JOIN Booking b ON b.PassengerID = p.PassengerID
JOIN Ticket t ON t.BookingID = b.BookingID;

SELECT f.FlightNumber, f.DepartureTime, f.ArrivalTime,
       ao.AirportName AS OriginAirport,
       ad.AirportName AS DestinationAirport
FROM Flight f
JOIN Route r ON r.RouteID = f.RouteID
JOIN Airport ao ON ao.AirportCode = r.OriginAirportCode
JOIN Airport ad ON ad.AirportCode = r.DestinationAirportCode;

SELECT t.TicketID, t.FareClass, t.Fare, s.SeatNumber,
       s.SeatClass, a.RegistrationNumber
FROM Ticket t
JOIN Seat s ON s.AircraftID = t.AircraftID AND s.SeatNumber = t.SeatNumber
JOIN Aircraft a ON a.AircraftID = t.AircraftID;

SELECT f.FlightNumber, c.CrewName, c.Designation, fc.DutyRole, fc.ShiftDuty
FROM FlightCrew fc
JOIN Flight f ON f.FlightID = fc.FlightID
JOIN Crew c ON c.CrewID = fc.CrewID;

SELECT b.PNR, p.Amount, p.PaymentMethod, p.PaymentStatus
FROM Booking b JOIN Payment p ON p.BookingID = b.BookingID;

SELECT FlightID, AircraftID, SeatNumber, COUNT(*) AS AllocationCount
FROM Ticket GROUP BY FlightID, AircraftID, SeatNumber HAVING COUNT(*) > 1;

SELECT t.TicketID
FROM Ticket t LEFT JOIN Booking b ON b.BookingID = t.BookingID
WHERE b.BookingID IS NULL;

SELECT b.BookingID, b.PNR, SUM(t.Fare) AS TotalFare
FROM Booking b JOIN Ticket t ON t.BookingID = b.BookingID
GROUP BY b.BookingID, b.PNR;

-- ------------------------- PHASE 4 ----------------------------
-- 1. CURSOR PROCEDURE: passenger-wise booking and fare report
DROP PROCEDURE IF EXISTS sp_cursor_passenger_booking_report;
DELIMITER $$
CREATE PROCEDURE sp_cursor_passenger_booking_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_passenger_id INT;
    DECLARE v_name VARCHAR(130);
    DECLARE v_booking_count INT;
    DECLARE v_total_fare DECIMAL(12,2);

    DECLARE passenger_cursor CURSOR FOR
        SELECT p.PassengerID,
               CONCAT(p.FirstName, ' ', p.LastName),
               COUNT(DISTINCT b.BookingID),
               COALESCE(SUM(t.Fare), 0)
        FROM Passenger p
        LEFT JOIN Booking b ON b.PassengerID = p.PassengerID
        LEFT JOIN Ticket t ON t.BookingID = b.BookingID
        GROUP BY p.PassengerID, p.FirstName, p.LastName
        ORDER BY p.PassengerID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        CLOSE passenger_cursor;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS PassengerBookingReport;
    CREATE TEMPORARY TABLE PassengerBookingReport (
        PassengerID INT,
        PassengerName VARCHAR(130),
        BookingCount INT,
        TotalTicketFare DECIMAL(12,2)
    );

    OPEN passenger_cursor;
    passenger_loop: LOOP
        FETCH passenger_cursor
        INTO v_passenger_id, v_name, v_booking_count, v_total_fare;
        IF v_done = 1 THEN
            LEAVE passenger_loop;
        END IF;
        INSERT INTO PassengerBookingReport
        VALUES (v_passenger_id, v_name, v_booking_count, v_total_fare);
    END LOOP;
    CLOSE passenger_cursor;

    SELECT * FROM PassengerBookingReport ORDER BY PassengerID;
END$$
DELIMITER ;

-- 2. CURSOR PROCEDURE: pending payment report
DROP PROCEDURE IF EXISTS sp_cursor_pending_payment_report;
DELIMITER $$
CREATE PROCEDURE sp_cursor_pending_payment_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_payment_id INT;
    DECLARE v_pnr VARCHAR(10);
    DECLARE v_amount DECIMAL(10,2);
    DECLARE v_method VARCHAR(20);
    DECLARE v_payment_date DATETIME;

    DECLARE pending_payment_cursor CURSOR FOR
        SELECT pay.PaymentID, b.PNR, pay.Amount, pay.PaymentMethod, pay.PaymentDate
        FROM Payment pay
        JOIN Booking b ON b.BookingID = pay.BookingID
        WHERE pay.PaymentStatus = 'Pending'
        ORDER BY pay.PaymentDate;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        CLOSE pending_payment_cursor;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS PendingPaymentReport;
    CREATE TEMPORARY TABLE PendingPaymentReport (
        PaymentID INT,
        PNR VARCHAR(10),
        Amount DECIMAL(10,2),
        PaymentMethod VARCHAR(20),
        PaymentDate DATETIME
    );

    OPEN pending_payment_cursor;
    payment_loop: LOOP
        FETCH pending_payment_cursor
        INTO v_payment_id, v_pnr, v_amount, v_method, v_payment_date;
        IF v_done = 1 THEN
            LEAVE payment_loop;
        END IF;
        INSERT INTO PendingPaymentReport
        VALUES (v_payment_id, v_pnr, v_amount, v_method, v_payment_date);
    END LOOP;
    CLOSE pending_payment_cursor;

    SELECT * FROM PendingPaymentReport ORDER BY PaymentDate;
END$$
DELIMITER ;

-- 3. STORED PROCEDURE: create a booking
DROP PROCEDURE IF EXISTS sp_create_booking;
DELIMITER $$
CREATE PROCEDURE sp_create_booking(
    IN p_passenger_id INT,
    IN p_pnr VARCHAR(10),
    OUT p_new_booking_id INT
)
BEGIN
    DECLARE v_passenger_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_new_booking_id = NULL;

    IF p_pnr IS NULL OR TRIM(p_pnr) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PNR cannot be empty';
    END IF;

    SELECT COUNT(*) INTO v_passenger_exists
    FROM Passenger WHERE PassengerID = p_passenger_id;

    IF v_passenger_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Passenger does not exist';
    END IF;

    START TRANSACTION;
    INSERT INTO Booking (PassengerID, BookingDate, PNR, Status)
    VALUES (p_passenger_id, NOW(), p_pnr, 'Pending');
    SET p_new_booking_id = LAST_INSERT_ID();
    COMMIT;
END$$
DELIMITER ;

-- 4. STORED PROCEDURE: update payment status
DROP PROCEDURE IF EXISTS sp_update_payment_status;
DELIMITER $$
CREATE PROCEDURE sp_update_payment_status(
    IN p_payment_id INT,
    IN p_new_status VARCHAR(20),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_payment_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_result = 'Operation not completed';

    IF p_new_status NOT IN ('Success', 'Failed', 'Pending') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid payment status';
    END IF;

    SELECT COUNT(*) INTO v_payment_exists
    FROM Payment WHERE PaymentID = p_payment_id;

    IF v_payment_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment record not found';
    END IF;

    START TRANSACTION;
    UPDATE Payment SET PaymentStatus = p_new_status
    WHERE PaymentID = p_payment_id;
    COMMIT;

    SET p_result = 'Payment status updated successfully';
END$$
DELIMITER ;

-- 5. FUNCTION: calculate total fare of a booking
DROP FUNCTION IF EXISTS fn_booking_total_fare;
DELIMITER $$
CREATE FUNCTION fn_booking_total_fare(p_booking_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

    IF p_booking_id IS NULL OR p_booking_id <= 0 THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(SUM(Fare), 0) INTO v_total
    FROM Ticket WHERE BookingID = p_booking_id;
    RETURN v_total;
END$$
DELIMITER ;

-- 6. FUNCTION: calculate available seats for a flight
DROP FUNCTION IF EXISTS fn_available_seats;
DELIMITER $$
CREATE FUNCTION fn_available_seats(p_flight_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_capacity INT DEFAULT NULL;
    DECLARE v_booked INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_capacity = NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

    IF p_flight_id IS NULL OR p_flight_id <= 0 THEN
        RETURN NULL;
    END IF;

    SELECT a.TotalSeatingCapacity INTO v_capacity
    FROM Flight f
    JOIN Aircraft a ON a.AircraftID = f.AircraftID
    WHERE f.FlightID = p_flight_id;

    IF v_capacity IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT COUNT(*) INTO v_booked FROM Ticket WHERE FlightID = p_flight_id;
    RETURN GREATEST(v_capacity - v_booked, 0);
END$$
DELIMITER ;

-- 7. TRIGGER: validate ticket before insertion
DROP TRIGGER IF EXISTS trg_before_ticket_insert;
DELIMITER $$
CREATE TRIGGER trg_before_ticket_insert
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE v_flight_status VARCHAR(20) DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_flight_status = NULL;

    SELECT FlightStatus INTO v_flight_status
    FROM Flight WHERE FlightID = NEW.FlightID;

    IF v_flight_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot issue ticket: flight does not exist';
    END IF;

    IF v_flight_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot issue ticket for a cancelled flight';
    END IF;

    IF NEW.Fare < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket fare cannot be negative';
    END IF;

    IF NEW.FareClass NOT IN ('Economy', 'Business', 'First') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid fare class';
    END IF;
END$$
DELIMITER ;

-- 8. TRIGGER: maintain booking status audit
CREATE TABLE IF NOT EXISTS BookingStatusAudit (
    AuditID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL,
    OldStatus VARCHAR(20),
    NewStatus VARCHAR(20),
    ChangedAt DATETIME NOT NULL,
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

DROP TRIGGER IF EXISTS trg_after_booking_status_update;
DELIMITER $$
CREATE TRIGGER trg_after_booking_status_update
AFTER UPDATE ON Booking
FOR EACH ROW
BEGIN
    IF NOT (OLD.Status <=> NEW.Status) THEN
        INSERT INTO BookingStatusAudit
            (BookingID, OldStatus, NewStatus, ChangedAt)
        VALUES
            (NEW.BookingID, OLD.Status, NEW.Status, NOW());
    END IF;
END$$
DELIMITER ;

-- ---------------------- PHASE 4: TEST CALLS -------------------
-- Run these individually after all objects have been created.
-- Cursor reports:
-- CALL sp_cursor_passenger_booking_report();
-- CALL sp_cursor_pending_payment_report();
-- Create a booking (use a PNR that is not already present):
-- CALL sp_create_booking(1, 'NEW789', @new_booking_id);
-- SELECT @new_booking_id AS NewBookingID;
-- Update a payment status:
-- CALL sp_update_payment_status(2, 'Success', @message);
-- SELECT @message AS Result;
-- Functions:
-- SELECT fn_booking_total_fare(1) AS TotalFare;
-- SELECT fn_available_seats(1) AS AvailableSeats;
-- Audit table:
-- SELECT * FROM BookingStatusAudit;

-- Note: The demonstration INSERT/UPDATE statements from the report are
-- intentionally not run automatically, to avoid duplicate seat allocations
-- or unintended changes to sample booking/payment statuses.
