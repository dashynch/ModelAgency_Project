--PROCEDURE 1
--Сreate a procedure that will find the number of ACTIVE models for each agent (displaying the Agent's Last Name).
--If the number is lower than the provided input, show the message: “Agent [Last Name] has only [X] active models.”.
--At the end of the procedure, if the number of warnings is low (meaning the agency is healthy), give a 10% raise to
--the hardest working model (the one with the most confirmed bookings).
CREATE OR REPLACE PROCEDURE T1
    (input INT)
AS
    agentsTotal INT;
    countWar INT := 0;

    CURSOR cur IS
        SELECT a.Last_name, COUNT(m.Id)
        FROM Agents a
        JOIN Models m ON a.Id = m.Agents_Id
        WHERE m.Status_model_Id = 1
        GROUP BY a.Last_name;

    agentLastName Agents.Last_name%TYPE;
    count1 INT;

BEGIN

    SELECT COUNT(*) INTO agentsTotal FROM Agents;

    OPEN cur;

    LOOP
        FETCH cur INTO agentLastName, count1;
        EXIT WHEN cur%NOTFOUND;

        IF count1 < input THEN
            DBMS_OUTPUT.PUT_LINE('Agent ' || agentLastName || ' has only ' || count1 || ' active models.');
            countWar := countWar + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE('Agent ' || agentLastName || ' is doing well.');
        END IF;

    END LOOP;

    CLOSE cur;
    DBMS_OUTPUT.PUT_LINE('Total warnings: ' || countWar);

    IF countWar < (agentsTotal / 2) THEN
        UPDATE Model_Events
        SET Fee = Fee * 1.10
        WHERE Models_Id IN (SELECT Models_Id FROM Model_Events WHERE Booking_status_Id = 1 GROUP BY Models_Id HAVING COUNT(*) = (
                SELECT MAX(my_count)
                FROM (
                    SELECT COUNT(*) as my_count
                    FROM Model_Events
                    WHERE Booking_status_Id = 1
                    GROUP BY Models_Id
                )
            )
        );

        DBMS_OUTPUT.PUT_LINE('SUCCESS: Agency is healthy! A 10% raise was given to the hardest working model.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAILURE: Too many underperforming agents. No bonuses applied.');
    END IF;


END;



--CHECK
-- CALL T1(1);
--
-- SELECT
--     md.First_name,
--     md.Last_name,
--     m.Fee,
--     m.Booking_status_Id
-- FROM Model_Events m
-- JOIN Models md ON m.Models_Id = md.Id
-- WHERE m.Booking_status_Id = 1
-- ORDER BY md.First_name;




--PROCEDURE 2
--A procedure to process event cancellations. Accept an Event ID as input.
--Check the event date against the current date. If the event is more than 7 days away,
--perform a full deletion (remove participants first, then the event). If the event is less than 7 days away
--(late cancellation), do not delete records; instead, update the booking status to 'Cancelled' (Status ID 3)
--and pay a 50% compensation fee to all assigned models.
CREATE OR REPLACE PROCEDURE T2
(input INT)
AS
    eventDate DATE;
    daysLeft INT;
    modelCount INT;

BEGIN

    SELECT "Date" INTO eventDate FROM Events WHERE Id = input;

    daysLeft := eventDate - SYSDATE;

    SELECT COUNT(*) INTO modelCount FROM Model_Events WHERE Events_Id = input;

    DBMS_OUTPUT.PUT_LINE('Event Date: ' || eventDate);
    DBMS_OUTPUT.PUT_LINE('Days remaining: ' || daysLeft);

    IF daysLeft > 7 THEN
        DBMS_OUTPUT.PUT_LINE('Early cancellation. Removing all records.');
        DELETE FROM Model_Events WHERE Events_Id = input;
        DELETE FROM Events WHERE Id = input;
        DBMS_OUTPUT.PUT_LINE('Success: Event and ' || modelCount || ' booking fully deleted.');

        ELSE
        DBMS_OUTPUT.PUT_LINE('Late Cancellation!');
        UPDATE Model_Events
            SET Fee = Fee * 0.50, Booking_status_Id = 3 WHERE Events_Id = input;

        DBMS_OUTPUT.PUT_LINE('Updated: ' || modelCount || ' models received 50% fee. Status changed to Cancelled.');

    end if;

    EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Error: Event with ID ' || input || ' does not exist.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: Something went wrong.');
END;


--CHECK
-- CALL T2(1);
-- SELECT Events_Id, Fee, Booking_status_Id
-- FROM Model_Events
-- WHERE Events_Id = 1;





--Trigger 1 (BEFORE WITH CURSOR)
--A complex trigger on the Agents table that handles INSERT, UPDATE, and DELETE operations.
--INSERT: Check if the new agent provided a 'gmail' address. If so, display a warning message about using personal accounts.
--DELETE: Use a cursor to iterate through all models assigned to the agent being deleted. Automatically reassign these models to the 'Head Office' (Agent ID 1) to prevent data loss.
--UPDATE: Validate the hire date. Raise an error if a user tries to set the hire date to an earlier date than it currently is (prevent backdating fraud).
CREATE OR REPLACE TRIGGER Tr1
BEFORE INSERT OR UPDATE OR DELETE
ON Agents
FOR EACH ROW
DECLARE
    v_model_id Models.Id%TYPE;
    v_model_name Models.First_name%TYPE;

    CURSOR cur IS
        SELECT Id, First_name
        FROM Models
        WHERE Agents_Id = :OLD.Id;

BEGIN
    IF INSERTING THEN
        IF :NEW.Email LIKE '%gmail%' THEN
            DBMS_OUTPUT.PUT_LINE('WARNING: Agent ' || :NEW.Last_name || ' is using a personal Gmail account.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('LOG: New agent ' || :NEW.Last_name || ' registered successfully.');
        END IF;


    ELSIF DELETING THEN
        DBMS_OUTPUT.PUT_LINE('STARTING TERMINATION PROCESS FOR: ' || :OLD.Last_name);

        OPEN cur;
        LOOP
            FETCH cur INTO v_model_id, v_model_name;
            EXIT WHEN cur%NOTFOUND;

            UPDATE Models
            SET Agents_Id = 1
            WHERE Id = v_model_id;

            DBMS_OUTPUT.PUT_LINE('LOG: Model ' || v_model_name || ' (ID ' || v_model_id || ') reassigned to Head Office (Agent 1).');

        END LOOP;
        CLOSE cur;

        DBMS_OUTPUT.PUT_LINE('TERMINATION COMPLETE. Agent deleted.');


    ELSIF UPDATING THEN
        IF :NEW.Hire_date < :OLD.Hire_date THEN
            RAISE_APPLICATION_ERROR(-20002, 'FRAUD ALERT: Cannot backdate hire date for ' || :NEW.Last_name);
        END IF;

    END IF;

END;

--CHECK
-- INSERT INTO Agents (Id, First_name, Last_name, Email, Phone, Hire_date)
-- VALUES (99, 'Test', 'Junior', 'junior@gmail.com', '000000', SYSDATE);
--
--
-- UPDATE Agents
-- SET Hire_date = TO_DATE('2000-01-01', 'YYYY-MM-DD')
-- WHERE Id = 99;
--
--
-- INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
-- VALUES (101, 'Orphan', 'One', SYSDATE, 'F', 99, 3);
--
-- INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
-- VALUES (102, 'Orphan', 'Two', SYSDATE, 'F', 99, 3);
--
-- SELECT Id, First_name, Agents_Id FROM Models WHERE Id IN (101, 102);
--
--
-- DELETE FROM Agents WHERE Id = 99;
-- SELECT Id, First_name, Agents_Id FROM Models WHERE Id IN (101, 102);


-- --Delete before start
-- -- BEGIN
-- --     DELETE FROM Models WHERE Id IN (101, 102);
-- --
-- --     DELETE FROM Agents WHERE Id = 99;
-- --
-- --     COMMIT;
-- -- EXCEPTION
-- --     WHEN OTHERS THEN NULL;
-- -- END;




--Trigger 2 (AFTER)
-- A complex trigger on the Events table that handles INSERT, UPDATE, and DELETE operations.
-- INSERT: Compute and display the Day of the Week (e.g., 'Friday') for new events to assist managers with schedule planning.
-- UPDATE: Perform a cross-table check when a date changes. Count the affected models in the Model_Events table and display a warning level ('CRITICAL' or 'INFO') based on the impact.
-- DELETE: Archive the Event ID and Client ID by displaying a log message when an event is permanently deleted.
CREATE OR REPLACE TRIGGER Tr2
AFTER INSERT OR UPDATE OR DELETE
ON Events
FOR EACH ROW
DECLARE
    v_day_of_week VARCHAR2(20);
    v_affected_count INT;
    v_alert_level VARCHAR2(20);
BEGIN

    IF INSERTING THEN
        v_day_of_week := TO_CHAR(:NEW."Date", 'Day');

        DBMS_OUTPUT.PUT_LINE('>>> NEW EVENT LOG: Event ID ' || :NEW.Id || ' created.');
        DBMS_OUTPUT.PUT_LINE('>>> PLANNING INFO: This event falls on a ' || v_day_of_week);

    ELSIF UPDATING AND :NEW."Date" != :OLD."Date" THEN

        SELECT COUNT(*) INTO v_affected_count
        FROM Model_Events
        WHERE Events_Id = :NEW.Id;

        IF v_affected_count > 0 THEN
            v_alert_level := 'CRITICAL';
        ELSE
            v_alert_level := 'INFO';
        END IF;

        DBMS_OUTPUT.PUT_LINE('SCHEDULE ALERT [' || v_alert_level || ']');
        DBMS_OUTPUT.PUT_LINE('Date changed from ' || :OLD."Date" || ' to ' || :NEW."Date");
        DBMS_OUTPUT.PUT_LINE('IMPACT: ' || v_affected_count || ' models need to be notified immediately.');


    ELSIF DELETING THEN
        DBMS_OUTPUT.PUT_LINE('ARCHIVE SYSTEM: Event ID ' || :OLD.Id || ' (Client ID: ' || :OLD.Clients_Id || ') was permanently removed.');

    END IF;

END;

--CHECK
-- INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id)
-- VALUES (777, SYSDATE, 1, 1, 1);
--
-- UPDATE Events
-- SET "Date" = "Date" + 2
-- WHERE Id = 777;
--
--
-- INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Booking_status_Id, Job_titles_Id)
-- VALUES (1, 777, 1000, 1, 1);
--
-- UPDATE Events
-- SET "Date" = "Date" + 5
-- WHERE Id = 777;
--
--
-- UPDATE Model_Events
-- SET Booking_status_Id = 2
-- WHERE Events_Id = 777;
--
-- DELETE FROM Model_Events WHERE Events_Id = 777;
--
-- DELETE FROM Events WHERE Id = 777;


--Delete before start
-- BEGIN
--
--     UPDATE Model_Events
--     SET Booking_status_Id = 2
--     WHERE Events_Id = 777;
--
--     DELETE FROM Model_Events WHERE Events_Id = 777;
--
--     DELETE FROM Events WHERE Id = 777;
--
--     COMMIT;
-- END;