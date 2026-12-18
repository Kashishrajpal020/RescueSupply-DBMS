CREATE DATABASE dbms_project2;
use dbms_project2;

CREATE TABLE RESTAURANT (
 Restaurant_ID INT NOT NULL,
 Restaurant_Name VARCHAR(100) NOT NULL,
 Contact_Number VARCHAR(20) NOT NULL,
 Email VARCHAR(100),
 Street VARCHAR(100), Area VARCHAR(80), City VARCHAR(60) NOT NULL,
 State VARCHAR(60), Pincode VARCHAR(10),
 Registration_Date DATE NOT NULL,
 Restaurant_Status VARCHAR(10) NOT NULL DEFAULT 'Active',
 PRIMARY KEY (Restaurant_ID),
 UNIQUE (Email),
 CHECK (Restaurant_Status IN ('Active','Inactive'))
);
CREATE TABLE NGO (
 NGO_ID INT NOT NULL,
 NGO_Name VARCHAR(100) NOT NULL,
 Contact_Number VARCHAR(20) NOT NULL,
 Email VARCHAR(100),
 Street VARCHAR(100), Area VARCHAR(80), City VARCHAR(60),
 State VARCHAR(60), Pincode VARCHAR(10),
 Registration_Date DATE NOT NULL,
 NGO_Status VARCHAR(10) NOT NULL DEFAULT 'Active',
 PRIMARY KEY (NGO_ID),
 UNIQUE (Email),
 CHECK (NGO_Status IN ('Active','Inactive'))
);
CREATE TABLE VOLUNTEER (
 Volunteer_ID INT NOT NULL,
 Volunteer_Name VARCHAR(100) NOT NULL,
 Contact_Number VARCHAR(20) NOT NULL,
 Email VARCHAR(100),
 Street VARCHAR(100), Area VARCHAR(80), City VARCHAR(60),
 State VARCHAR(60), Pincode VARCHAR(10),
 Availability VARCHAR(100),
 Joining_Date DATE NOT NULL,
 Volunteer_Status VARCHAR(10) NOT NULL DEFAULT 'Active',
 PRIMARY KEY (Volunteer_ID),
 UNIQUE (Email),
 CHECK (Volunteer_Status IN ('Active','Inactive'))
);

CREATE TABLE BENEFICIARY (
 Beneficiary_ID INT NOT NULL,
 Beneficiary_Name VARCHAR(100) NOT NULL,
 Beneficiary_Type VARCHAR(30) NOT NULL,
 Contact_Number VARCHAR(20),
 Street VARCHAR(100), Area VARCHAR(80), City VARCHAR(60) NOT NULL,
 State VARCHAR(60), Pincode VARCHAR(10),
 Estimated_People_Served INT,
 Beneficiary_Status VARCHAR(10) NOT NULL DEFAULT 'Active',
 PRIMARY KEY (Beneficiary_ID),
 CHECK (Estimated_People_Served IS NULL OR Estimated_People_Served >= 0),
 CHECK (Beneficiary_Status IN ('Active','Inactive'))
);
CREATE TABLE FOOD_CATEGORY (
 Category_ID INT NOT NULL,
 Category_Name VARCHAR(50) NOT NULL,
 Category_Description VARCHAR(255),
 PRIMARY KEY (Category_ID),
 UNIQUE (Category_Name)
);
CREATE TABLE LOCATION (
 Location_ID INT NOT NULL,
 Street VARCHAR(100), Area VARCHAR(80),
 City VARCHAR(60) NOT NULL, State VARCHAR(60) NOT NULL,
 Pincode VARCHAR(10),
 Latitude DECIMAL(9,6), Longitude DECIMAL(9,6),
 Location_Type VARCHAR(20) NOT NULL,
 PRIMARY KEY (Location_ID),
 CHECK (Location_Type IN ('Restaurant','Pickup','Beneficiary','Other')),
 CHECK (Latitude IS NULL OR Latitude BETWEEN -90 AND 90),
 CHECK (Longitude IS NULL OR Longitude BETWEEN -180 AND 180)
);
CREATE TABLE FOOD_DONATION (
 Donation_ID INT NOT NULL,
 Restaurant_ID INT NOT NULL,
 Category_ID INT NOT NULL,
 Location_ID INT NOT NULL,
 Accepted_NGO_ID INT,
 Food_Name VARCHAR(100) NOT NULL,
 Food_Description TEXT,
 Quantity DECIMAL(10,2) NOT NULL,
 Quantity_Unit VARCHAR(20) NOT NULL,
 Number_of_Meals INT NOT NULL,
 Food_Condition VARCHAR(100) NOT NULL,
 Prepared_Date_Time DATETIME,
 Available_Until DATETIME NOT NULL,
 Donation_Date_Time DATETIME NOT NULL,
 Donation_Status VARCHAR(20) NOT NULL DEFAULT 'Available',
 PRIMARY KEY (Donation_ID),
 FOREIGN KEY (Restaurant_ID) REFERENCES RESTAURANT(Restaurant_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Category_ID) REFERENCES FOOD_CATEGORY(Category_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Location_ID) REFERENCES LOCATION(Location_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Accepted_NGO_ID) REFERENCES NGO(NGO_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CHECK (Quantity > 0),
 CHECK (Number_of_Meals > 0),
 CHECK (Available_Until > Donation_Date_Time),
 CHECK (Donation_Status IN
 ('Available','Pickup Assigned','Picked Up','Delivered','Rescued','Cancelled'))
);
CREATE TABLE PICKUP (
 Pickup_ID INT NOT NULL,
 Donation_ID INT NOT NULL,
 Assigned_Volunteer_ID INT,
 Coordinating_NGO_ID INT,
 Pickup_Date DATE, Pickup_Time TIME,
 Pickup_Status VARCHAR(15) NOT NULL DEFAULT 'Assigned',
 Assigned_Date_Time DATETIME,
 Actual_Pickup_Date_Time DATETIME,
 Pickup_Notes TEXT,
 PRIMARY KEY (Pickup_ID),
 UNIQUE (Donation_ID),
 FOREIGN KEY (Donation_ID) REFERENCES FOOD_DONATION(Donation_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Assigned_Volunteer_ID) REFERENCES VOLUNTEER(Volunteer_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Coordinating_NGO_ID) REFERENCES NGO(NGO_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CHECK (Pickup_Status IN ('Assigned','Picked Up','Cancelled','Completed')),
 CHECK (Actual_Pickup_Date_Time IS NULL OR Assigned_Date_Time IS NULL
 OR Actual_Pickup_Date_Time >= Assigned_Date_Time)
);
CREATE TABLE DELIVERY (
 Delivery_ID INT NOT NULL,
 Pickup_ID INT NOT NULL,
 Beneficiary_ID INT NOT NULL,
 Delivery_Date DATE, Delivery_Time TIME,
 Meals_Delivered INT NOT NULL,
 Delivery_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
 Delivery_Notes TEXT,
 PRIMARY KEY (Delivery_ID),
 UNIQUE (Pickup_ID),
 FOREIGN KEY (Pickup_ID) REFERENCES PICKUP(Pickup_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Beneficiary_ID) REFERENCES BENEFICIARY(Beneficiary_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CHECK (Meals_Delivered > 0),
 CHECK (Delivery_Status IN ('Pending','In Transit','Delivered','Failed','Cancelled'))
);
CREATE TABLE IMPACT_RECORD (
 Impact_ID INT NOT NULL,
 Restaurant_ID INT NOT NULL,
 Meals_Rescued INT NOT NULL DEFAULT 0,
 Food_Waste_Prevented DECIMAL(10,2) NOT NULL DEFAULT 0,
 People_Served INT NOT NULL DEFAULT 0,
 Successful_Pickups INT NOT NULL DEFAULT 0,
 Impact_Date DATE NOT NULL,
 PRIMARY KEY (Impact_ID),
 FOREIGN KEY (Restaurant_ID) REFERENCES RESTAURANT(Restaurant_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CHECK (Meals_Rescued >= 0),
 CHECK (Food_Waste_Prevented >= 0),
 CHECK (People_Served >= 0),
 CHECK (Successful_Pickups >= 0)
);
CREATE TABLE VOLUNTEER_DONATION_ASSISTANCE (
 Volunteer_ID INT NOT NULL,
 Donation_ID INT NOT NULL,
 Assistance_Date DATETIME NOT NULL,
 Assistance_Role VARCHAR(50) NOT NULL,
 Hours_Contributed DECIMAL(5,2),
 Assistance_Status VARCHAR(20) NOT NULL DEFAULT 'Assigned',
 PRIMARY KEY (Volunteer_ID, Donation_ID),
 FOREIGN KEY (Volunteer_ID) REFERENCES VOLUNTEER(Volunteer_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Donation_ID) REFERENCES FOOD_DONATION(Donation_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CHECK (Hours_Contributed IS NULL OR Hours_Contributed >= 0),
 CHECK (Assistance_Status IN ('Assigned','In Progress','Completed','Cancelled'))
);


INSERT INTO RESTAURANT
(Restaurant_ID,Restaurant_Name,Contact_Number,Email,Street,Area,City,State,Pincode,Registration_Date)
VALUES
(1,'Green Leaf Restaurant','9876500001','greenleaf@example.com','Sector22','Chandigarh','Chandigarh','Punjab','160022','2026-01-10'),
(2,'Punjabi Rasoi','9876500002','punjabirasoi@example.com','Main Market','Rajpura','Rajpura','Punjab','140401','2026-01-12');
INSERT INTO NGO
(NGO_ID,NGO_Name,Contact_Number,Email,Street,Area,City,State,Pincode,Registration_Date)
VALUES
(10,'Helping Hands NGO','9876500010','helpinghands@example.org','Civil Lines','Sector 15','Chandigarh','Punjab','160015','2026-02-01');
INSERT INTO VOLUNTEER
(Volunteer_ID,Volunteer_Name,Contact_Number,Email,Street,Area,City,State,Pincode,Availability,Joining_Date)
VALUES
(20,'Aman Sharma','9876500020','aman@example.com','Hostel Road','Rajpura','Rajpura','Punjab','140401','Weekends','2026-02-10');
INSERT INTO BENEFICIARY
(Beneficiary_ID,Beneficiary_Name,Beneficiary_Type,Contact_Number,Street,Area,City,State,Pincode,Estimated_People_Served)
VALUES
(30,'Community Kitchen','NGO Kitchen','9876500030','Model Town','Sector 20','Chandigarh','Punjab','160020',80);
INSERT INTO FOOD_CATEGORY (Category_ID,Category_Name,Category_Description)
VALUES (40,'Cooked Meals','Prepared ready-to-eat food');
INSERT INTO LOCATION
(Location_ID,Street,Area,City,State,Pincode,Latitude,Longitude,Location_Type)
VALUES
(50,'Sector 22 Market','Sector 22','Chandigarh','Punjab','160022',30.733300,76.779400,'Pickup');
INSERT INTO FOOD_DONATION
(Donation_ID,Restaurant_ID,Category_ID,Location_ID,Accepted_NGO_ID,Food_Name,Food_Description,Quantity,Quantity_Unit,Number_of_Meals,Food_Condition,Prepared_Date_Time,Available_Until,Donation_Date_Time,Donation_Status)
VALUES
(60,1,40,50,10,'Vegetable Pulao','Fresh surplus lunch portions',12.50,'kg',25,'Fresh','2026-11-13 11:00:00','2026-11-13 18:00:00','2026-11-13 12:00:00','Pickup Assigned');
INSERT INTO PICKUP
(Pickup_ID,Donation_ID,Assigned_Volunteer_ID,Coordinating_NGO_ID,Pickup_Date,Pickup_Time,Pickup_Status,Assigned_Date_Time
,Actual_Pickup_Date_Time,Pickup_Notes)
VALUES
(70,60,20,10,'2026-11-13','13:00:00','Picked Up','2026-11-13 12:15:00','2026-11-13 13:05:00','Collected in insulated containers');
INSERT INTO DELIVERY
(Delivery_ID,Pickup_ID,Beneficiary_ID,Delivery_Date,Delivery_Time,Meals_Delivered,Delivery_Status,Delivery_Notes)
VALUES
(80,70,30,'2026-11-13','14:00:00',25,'Delivered','All meal portions delivered');
INSERT INTO IMPACT_RECORD
(Impact_ID,Restaurant_ID,Meals_Rescued,Food_Waste_Prevented,People_Served,Successful_Pickups,Impact_Date)
VALUES
(90,1,25,12.50,25,1,'2026-11-13');
INSERT INTO VOLUNTEER_DONATION_ASSISTANCE
(Volunteer_ID,Donation_ID,Assistance_Date,Assistance_Role,Hours_Contributed,Assistance_Status)
VALUES
(20,60,'2026-11-13 12:30:00','Food pickup and transport',1.50,'Completed');


SHOW TABLES;
DESCRIBE RESTAURANT;
DESCRIBE FOOD_DONATION;
DESCRIBE PICKUP;
DESCRIBE DELIVERY;
DESCRIBE VOLUNTEER_DONATION_ASSISTANCE;

SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;

SELECT d.Donation_ID, d.Food_Name, r.Restaurant_Name,
 c.Category_Name, l.City AS Pickup_City, n.NGO_Name,
 d.Number_of_Meals, d.Donation_Status
FROM FOOD_DONATION d
JOIN RESTAURANT r ON d.Restaurant_ID = r.Restaurant_ID
JOIN FOOD_CATEGORY c ON d.Category_ID = c.Category_ID
JOIN LOCATION l ON d.Location_ID = l.Location_ID
LEFT JOIN NGO n ON d.Accepted_NGO_ID = n.NGO_ID;

SELECT p.Pickup_ID, d.Food_Name, v.Volunteer_Name, n.NGO_Name,
 p.Pickup_Date, p.Pickup_Status
FROM PICKUP p
JOIN FOOD_DONATION d ON p.Donation_ID = d.Donation_ID
LEFT JOIN VOLUNTEER v ON p.Assigned_Volunteer_ID = v.Volunteer_ID
LEFT JOIN NGO n ON p.Coordinating_NGO_ID = n.NGO_ID;

SELECT de.Delivery_ID, p.Pickup_ID, b.Beneficiary_Name,
 de.Meals_Delivered, de.Delivery_Status
FROM DELIVERY de
JOIN PICKUP p ON de.Pickup_ID = p.Pickup_ID
JOIN BENEFICIARY b ON de.Beneficiary_ID = b.Beneficiary_ID;

SELECT v.Volunteer_Name, d.Food_Name, a.Assistance_Date,
 a.Assistance_Role, a.Hours_Contributed, a.Assistance_Status
FROM VOLUNTEER_DONATION_ASSISTANCE a
JOIN VOLUNTEER v ON a.Volunteer_ID = v.Volunteer_ID
JOIN FOOD_DONATION d ON a.Donation_ID = d.Donation_ID;

SELECT r.Restaurant_Name, i.Impact_Date, i.Meals_Rescued,
 i.Food_Waste_Prevented, i.People_Served, i.Successful_Pickups
FROM IMPACT_RECORD i
JOIN RESTAURANT r ON i.Restaurant_ID = r.Restaurant_ID;

DELIMITER $$
CREATE PROCEDURE sp_cursor_available_donations()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_donation_id INT;
 DECLARE v_food_name VARCHAR(100);
 DECLARE v_restaurant_name VARCHAR(100);
 DECLARE v_meals INT;
 DECLARE v_available_until DATETIME;
 DECLARE v_status VARCHAR(20);
 DECLARE donation_cursor CURSOR FOR
 SELECT d.Donation_ID, d.Food_Name, r.Restaurant_Name,
 d.Number_of_Meals, d.Available_Until, d.Donation_Status
 FROM FOOD_DONATION d
 JOIN RESTAURANT r ON r.Restaurant_ID = d.Restaurant_ID
 WHERE d.Donation_Status = 'Available'
 ORDER BY d.Available_Until;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
 DROP TEMPORARY TABLE IF EXISTS tmp_available_donation_report;
 RESIGNAL;
 END;
 DROP TEMPORARY TABLE IF EXISTS tmp_available_donation_report;
 CREATE TEMPORARY TABLE tmp_available_donation_report (
 Donation_ID INT,
 Food_Name VARCHAR(100),
 Restaurant_Name VARCHAR(100),
 Number_of_Meals INT,
 Available_Until DATETIME,
 Action_Note VARCHAR(100)
 );
 OPEN donation_cursor;
 donation_loop: LOOP
 FETCH donation_cursor
 INTO v_donation_id, v_food_name, v_restaurant_name,
 v_meals, v_available_until, v_status;
 IF v_done = 1 THEN
 LEAVE donation_loop;
 END IF;
 INSERT INTO tmp_available_donation_report
 VALUES (
 v_donation_id, v_food_name, v_restaurant_name,
 v_meals, v_available_until,
 CASE
 WHEN v_available_until <= NOW() THEN 'Expiry time reached - review'
 ELSE 'Available for NGO acceptance'
 END
 );
 END LOOP;
 CLOSE donation_cursor;
 SELECT * FROM tmp_available_donation_report
 ORDER BY Available_Until;
END$$
DELIMITER ;
-- Execute:
CALL sp_cursor_available_donations();

DELIMITER $$
CREATE PROCEDURE sp_cursor_volunteer_workload()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_volunteer_id INT;
 DECLARE v_volunteer_name VARCHAR(100);
 DECLARE v_assignment_count INT;
 DECLARE v_total_hours DECIMAL(8,2);
 DECLARE volunteer_cursor CURSOR FOR
 SELECT v.Volunteer_ID, v.Volunteer_Name,
 COUNT(a.Donation_ID),
 COALESCE(SUM(a.Hours_Contributed), 0)
 FROM VOLUNTEER v
 LEFT JOIN VOLUNTEER_DONATION_ASSISTANCE a
 ON a.Volunteer_ID = v.Volunteer_ID
 GROUP BY v.Volunteer_ID, v.Volunteer_Name
 ORDER BY v.Volunteer_Name;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
 DROP TEMPORARY TABLE IF EXISTS tmp_volunteer_workload;
 RESIGNAL;
 END;
 DROP TEMPORARY TABLE IF EXISTS tmp_volunteer_workload;
 CREATE TEMPORARY TABLE tmp_volunteer_workload (
 Volunteer_ID INT,
 Volunteer_Name VARCHAR(100),
 Assignment_Count INT,
 Total_Hours DECIMAL(8,2),
 Workload_Level VARCHAR(20)
 );
 OPEN volunteer_cursor;
 volunteer_loop: LOOP
 FETCH volunteer_cursor
 INTO v_volunteer_id, v_volunteer_name,
 v_assignment_count, v_total_hours;
 IF v_done = 1 THEN
 LEAVE volunteer_loop;
 END IF;
 INSERT INTO tmp_volunteer_workload
 VALUES (
 v_volunteer_id, v_volunteer_name,
 v_assignment_count, v_total_hours,
 CASE
 WHEN v_assignment_count = 0 THEN 'No assignments'
 WHEN v_assignment_count >= 5 OR v_total_hours >= 20 THEN 'High'
 WHEN v_assignment_count >= 3 OR v_total_hours >= 10 THEN 'Medium'
 ELSE 'Low'
 END
 );
 END LOOP;
 CLOSE volunteer_cursor;
 SELECT * FROM tmp_volunteer_workload
 ORDER BY Assignment_Count DESC, Total_Hours DESC;
END$$
DELIMITER ;
-- Execute:
CALL sp_cursor_volunteer_workload();

DELIMITER $$
CREATE PROCEDURE sp_create_pickup(
 IN p_donation_id INT,
 IN p_volunteer_id INT,
 IN p_ngo_id INT,
 IN p_pickup_date DATE,
 IN p_pickup_time TIME,
 OUT p_pickup_id INT,
 OUT p_message VARCHAR(255)
)
BEGIN
 DECLARE v_donation_status VARCHAR(20);
 DECLARE v_volunteer_status VARCHAR(10);
 DECLARE v_ngo_status VARCHAR(10);
 DECLARE v_count INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
 ROLLBACK;
 SET p_pickup_id = NULL;
 SET p_message = 'Pickup creation failed; transaction rolled back.';
 END;
 SET p_pickup_id = NULL;
 SET p_message = '';
 START TRANSACTION;
 SELECT COUNT(*) INTO v_count
 FROM FOOD_DONATION
 WHERE Donation_ID = p_donation_id;
 IF v_count = 0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Donation ID does not exist.';
 END IF;
 SELECT Donation_Status INTO v_donation_status
 FROM FOOD_DONATION
 WHERE Donation_ID = p_donation_id
 FOR UPDATE;
 IF v_donation_status <> 'Available' THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Donation is not available for pickup.';
 END IF;
 SELECT COUNT(*) INTO v_count
FROM PICKUP
 WHERE Donation_ID = p_donation_id;
 IF v_count > 0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'A pickup is already assigned to this donation.';
 END IF;
 SELECT Volunteer_Status INTO v_volunteer_status
 FROM VOLUNTEER
 WHERE Volunteer_ID = p_volunteer_id;
 IF v_volunteer_status <> 'Active' THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Volunteer is not active.';
 END IF;
 SELECT NGO_Status INTO v_ngo_status
 FROM NGO
 WHERE NGO_ID = p_ngo_id;
 IF v_ngo_status <> 'Active' THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'NGO is not active.';
 END IF;
 INSERT INTO PICKUP (
 Pickup_ID, Donation_ID, Assigned_Volunteer_ID,
 Coordinating_NGO_ID, Pickup_Date, Pickup_Time,
 Pickup_Status, Assigned_Date_Time
 )
 SELECT COALESCE(MAX(Pickup_ID), 0) + 1,
 p_donation_id, p_volunteer_id, p_ngo_id,
 p_pickup_date, p_pickup_time, 'Assigned', NOW()
 FROM PICKUP;
 SET p_pickup_id = LAST_INSERT_ID();
 -- Pickup_ID is not AUTO_INCREMENT in the Phase 3 schema.
 -- Read back the inserted key using the donation's UNIQUE key.
SELECT Pickup_ID INTO p_pickup_id
 FROM PICKUP
 WHERE Donation_ID = p_donation_id;
 UPDATE FOOD_DONATION
 SET Donation_Status = 'Pickup Assigned'
 WHERE Donation_ID = p_donation_id;
 COMMIT;
 SET p_message = 'Pickup assigned successfully.';
END$$
DELIMITER ;
-- Execute with an eligible donation that has no existing PICKUP row:
CALL sp_create_pickup(101, 20, 10,
 CURDATE(), '15:00:00', @new_pickup_id, @message);
SELECT @new_pickup_id AS Pickup_ID, @message AS Result;

DELIMITER $$
CREATE PROCEDURE sp_update_delivery_status(
 IN p_delivery_id INT,
 IN p_new_status VARCHAR(15),
 OUT p_message VARCHAR(255)
)
BEGIN
 DECLARE v_count INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
 ROLLBACK;
 SET p_message = 'Delivery status update failed; transaction rolled back.';
 END;
 SET p_message = '';
 START TRANSACTION;
 IF p_new_status NOT IN
 ('Pending', 'In Transit', 'Delivered', 'Failed', 'Cancelled') THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Invalid delivery status.';
 END IF;
 SELECT COUNT(*) INTO v_count
 FROM DELIVERY
 WHERE Delivery_ID = p_delivery_id;
 IF v_count = 0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Delivery ID does not exist.';
 END IF;
 UPDATE DELIVERY
 SET Delivery_Status = p_new_status,
 Delivery_Date = CASE
 WHEN p_new_status = 'Delivered' THEN CURDATE()
 ELSE Delivery_Date
 END,
 Delivery_Time = CASE
 WHEN p_new_status = 'Delivered' THEN CURTIME()
 ELSE Delivery_Time
 END
 WHERE Delivery_ID = p_delivery_id;
 COMMIT;
 SET p_message = 'Delivery status updated successfully.';
END$$
DELIMITER ;
-- Execute:
CALL sp_update_delivery_status(80, 'In Transit', @message);
SELECT @message AS Result;

DELIMITER $$
CREATE FUNCTION fn_donation_hours_remaining(
 p_donation_id INT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
 DECLARE v_available_until DATETIME;
 DECLARE v_found INT DEFAULT 1;
 DECLARE CONTINUE HANDLER FOR NOT FOUND
 SET v_found = 0;
 IF p_donation_id IS NULL THEN
 RETURN -1.00;
 END IF;
 SELECT Available_Until
 INTO v_available_until
 FROM FOOD_DONATION
 WHERE Donation_ID = p_donation_id;
 IF v_found = 0 THEN
 RETURN -1.00;
 END IF;
 RETURN ROUND(
 TIMESTAMPDIFF(SECOND, NOW(), v_available_until) / 3600,
 2
 );
END$$
DELIMITER ;
-- Execute:
SELECT Donation_ID, Food_Name,
 fn_donation_hours_remaining(Donation_ID) AS Hours_Remaining
FROM FOOD_DONATION;

DELIMITER $$
CREATE FUNCTION fn_restaurant_delivery_rate(
 p_restaurant_id INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
 DECLARE v_total INT DEFAULT 0;
 DECLARE v_delivered INT DEFAULT 0;
 DECLARE v_error INT DEFAULT 0;
 BEGIN
 SET v_error = 1;
 END;
 IF p_restaurant_id IS NULL THEN
 RETURN 0.00;
 END IF;
 SELECT COUNT(DISTINCT d.Donation_ID),
 COUNT(DISTINCT CASE
 WHEN de.Delivery_Status = 'Delivered'
 THEN d.Donation_ID
 END)
 INTO v_total, v_delivered
 FROM FOOD_DONATION d
 LEFT JOIN PICKUP p ON p.Donation_ID = d.Donation_ID
 LEFT JOIN DELIVERY de ON de.Pickup_ID = p.Pickup_ID
 WHERE d.Restaurant_ID = p_restaurant_id;
 IF v_error = 1 THEN
 RETURN 0.00;
 END IF;
 IF v_total = 0 THEN
 RETURN 0.00;
 END IF;
 RETURN ROUND((v_delivered * 100.0) / v_total, 2);
END$$
DELIMITER ;
-- Execute:
SELECT Restaurant_ID, Restaurant_Name,
 fn_restaurant_delivery_rate(Restaurant_ID) AS Delivery_Rate_Percent
FROM RESTAURANT;


DELIMITER $$
CREATE TRIGGER trg_validate_food_donation_before_insert
BEFORE INSERT ON FOOD_DONATION
FOR EACH ROW
BEGIN
 IF NEW.Food_Name IS NULL OR TRIM(NEW.Food_Name) = '' THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Food name cannot be empty.';
 END IF;
 IF NEW.Quantity IS NULL OR NEW.Quantity <= 0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Donation quantity must be greater than zero.';
 END IF;
 IF NEW.Number_of_Meals IS NULL OR NEW.Number_of_Meals <= 0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Number of meals must be greater than zero.';
 END IF;
 IF NEW.Available_Until IS NULL
 OR NEW.Donation_Date_Time IS NULL
 OR NEW.Available_Until <= NEW.Donation_Date_Time THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Availability deadline must be after donation time.';
 END IF;
END$$
DELIMITER ;
-- Demonstration: this invalid insert should be rejected.
-- Use valid existing Restaurant_ID, Category_ID and Location_ID values.
INSERT INTO FOOD_DONATION
(Donation_ID, Restaurant_ID, Category_ID, Location_ID,
Food_Name, Quantity, Quantity_Unit, Number_of_Meals,
Food_Condition, Available_Until, Donation_Date_Time)
VALUES
(999, 1, 40, 50, 'Invalid Test Food', 0, 'kg', 10,
'Fresh', '2026-12-10 18:00:00', '2026-12-10 12:00:00');

DELIMITER $$
CREATE TRIGGER trg_delivery_after_update
AFTER UPDATE ON DELIVERY
FOR EACH ROW
BEGIN
 DECLARE v_meals_available INT;
 DECLARE v_pickup_status VARCHAR(15);
 IF NEW.Delivery_Status NOT IN
 ('Pending', 'In Transit', 'Delivered', 'Failed', 'Cancelled') THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Invalid delivery status.';
 END IF;
 IF NEW.Meals_Delivered <= 0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Meals delivered must be greater than zero.';
 END IF;
 IF NEW.Delivery_Status = 'Delivered'
 AND OLD.Delivery_Status <> 'Delivered' THEN
 SELECT d.Number_of_Meals, p.Pickup_Status
 INTO v_meals_available, v_pickup_status
 FROM PICKUP p
 JOIN FOOD_DONATION d ON d.Donation_ID = p.Donation_ID
 WHERE p.Pickup_ID = NEW.Pickup_ID;
 IF NEW.Meals_Delivered > v_meals_available THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Delivered meals cannot exceed donated meals.';
 END IF;
 IF v_pickup_status NOT IN ('Picked Up', 'Completed') THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT = 'Pickup must be completed before delivery.';
 END IF;
 UPDATE FOOD_DONATION d
 JOIN PICKUP p ON p.Donation_ID = d.Donation_ID
 SET d.Donation_Status = 'Delivered'
 WHERE p.Pickup_ID = NEW.Pickup_ID;
 END IF;
END$$
DELIMITER ;
-- Demonstration:
-- First set an existing delivery to In Transit, then mark it Delivered.
UPDATE DELIVERY
SET Delivery_Status = 'In Transit'
WHERE Delivery_ID = 80;
UPDATE DELIVERY
SET Delivery_Status = 'Delivered',
 Delivery_Date = CURDATE(),
 Delivery_Time = CURTIME()
WHERE Delivery_ID = 80;
-- Verify the automatic status synchronization:
SELECT d.Donation_ID, d.Food_Name, d.Donation_Status,
 de.Delivery_Status
FROM FOOD_DONATION d
JOIN PICKUP p ON p.Donation_ID = d.Donation_ID
JOIN DELIVERY de ON de.Pickup_ID = p.Pickup_ID
WHERE de.Delivery_ID = 80;