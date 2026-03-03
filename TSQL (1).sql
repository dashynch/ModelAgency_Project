--PROCEDURE 1
--Reviews fees in 'Model_Events' using a cursor.
--Accepts a threshold parameter (p_MinFee). If a fee is lower, increases it by 10% and updates the table.
--Displays a log message showing the old and new fees, or confirms if the fee is sufficient.
CREATE PROCEDURE P1
    @MinFee DECIMAL(10,2)
AS
BEGIN
    DECLARE @ModelId INT;
    DECLARE @EventId INT;
    DECLARE @OldFee DECIMAL(10,2);
    DECLARE @NewFee DECIMAL(10,2);

    DECLARE cur CURSOR FOR
        SELECT Models_Id, Events_Id, Fee
        FROM Model_Events;

    OPEN cur;
    FETCH NEXT FROM cur INTO @ModelId, @EventId, @OldFee;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @OldFee < @MinFee
        BEGIN

            SET @NewFee = @OldFee * 1.10;
            UPDATE Model_Events
            SET Fee = @NewFee
            WHERE Models_Id = @ModelId AND Events_Id = @EventId;

            PRINT 'Updated Model ' + CONVERT(VARCHAR, @ModelId) + ': Fee increased from ' + CONVERT(VARCHAR, @OldFee) + ' to ' + CONVERT(VARCHAR, @NewFee);
        END
        ELSE
        BEGIN

            PRINT 'Model ' + CONVERT(VARCHAR, @ModelId) + ': Fee is OK.';

        END

        FETCH NEXT FROM cur INTO @ModelId, @EventId, @OldFee;

    END;

    CLOSE cur;
    DEALLOCATE cur;

END;

--CHECK
-- INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id)
-- VALUES (4, 1, 500.00, 1, 2);
--
-- EXEC P1 @MinFee = 1000;
--
-- SELECT * FROM Model_Events WHERE Models_Id = 4 AND Events_Id = 1;




--PROCEDURE 2
--Automatically promotes 'New Face' models (Id 3) to 'Active' (Id 1) if they meet a job threshold (@MinJobs).
--Uses a cursor to iterate models and count their confirmed bookings.
--Updates status if the count >= @MinJobs, printing a log message for each case and a final total.
CREATE PROCEDURE P2
    @MinJobs INT
AS
BEGIN

    DECLARE @ModelId INT;
    DECLARE @Name VARCHAR(20);
    DECLARE @JobCount INT;
    DECLARE @PromotedCount INT;

    SET @PromotedCount = 0;

    DECLARE cur CURSOR FOR
        SELECT Id, First_name
        FROM Models
        WHERE Status_model_Id = 3;

    OPEN cur;
    FETCH NEXT FROM cur INTO @ModelId, @Name;

    WHILE @@FETCH_STATUS = 0
    BEGIN

        SELECT @JobCount = COUNT(*)
        FROM Model_Events
        WHERE Models_Id = @ModelId AND Booking_status_Id = 1;

        IF @JobCount >= @MinJobs
        BEGIN

            UPDATE Models
            SET Status_model_Id = 1
            WHERE Id = @ModelId;

            SET @PromotedCount = @PromotedCount + 1;

            PRINT 'CONGRATS: ' + @Name + ' promoted to Active! (Jobs done: ' + CONVERT(VARCHAR, @JobCount) + ')';
        END
        ELSE
        BEGIN
            PRINT 'INFO: ' + @Name + ' needs more experience. Current jobs: ' + CONVERT(VARCHAR, @JobCount);
        END

        FETCH NEXT FROM cur INTO @ModelId, @Name;
    END;

    CLOSE cur;
    DEALLOCATE cur;

    PRINT 'Total models promoted: ' + CONVERT(VARCHAR, @PromotedCount);

END;


--CHECK
-- UPDATE Models SET Status_model_Id = 3 WHERE Id IN (1, 2);
--
-- EXEC P2 @MinJobs = 2;
--
-- SELECT Id, First_name, Status_model_Id FROM Models WHERE Id IN (1, 2);





--TRIGGER 1
--Create a trigger that will:
--Check if the inserted fee is lower than 500. If it is, automatically update it to 500.
--Show an error if you try to delete a confirmed booking (Booking_status_Id = 1) and reverse the deletion.
--Check if the fee is being reduced for a confirmed booking during an update. If it is, reverse the fee change to the original value.
CREATE TRIGGER Tr3 ON Model_Events
FOR INSERT, UPDATE, DELETE
AS
BEGIN
    IF EXISTS(SELECT * FROM inserted) AND NOT EXISTS(SELECT * FROM deleted)
    BEGIN

        UPDATE Model_Events
        SET Fee = 500

        WHERE Models_Id IN (
            SELECT Models_Id
            FROM inserted
            WHERE Fee < 500
        ) AND Events_Id IN (
            SELECT Events_Id
            FROM inserted
            WHERE Fee < 500
        );

        PRINT 'Correction: Low fees auto-updated to 500.';
    END

    ELSE IF EXISTS(SELECT * FROM deleted) AND NOT EXISTS(SELECT * FROM inserted)
    BEGIN

        IF EXISTS(SELECT * FROM deleted WHERE Booking_status_Id = 1)

        BEGIN

            RAISERROR('SECURITY ERROR: Cannot delete a confirmed booking!', 16, 1);

            INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id)
            SELECT Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id
            FROM deleted
            WHERE Booking_status_Id = 1;

        END
    END

    ELSE IF EXISTS(SELECT * FROM inserted) AND EXISTS(SELECT * FROM deleted)

    BEGIN
        UPDATE Model_Events
        SET Fee = (
            SELECT d.Fee
            FROM deleted d
            WHERE d.Models_Id = Model_Events.Models_Id AND d.Events_Id = Model_Events.Events_Id
        )

        WHERE EXISTS (
            SELECT 1
            FROM inserted i
            JOIN deleted d ON i.Models_Id = d.Models_Id AND i.Events_Id = d.Events_Id
            WHERE i.Models_Id = Model_Events.Models_Id
              AND i.Events_Id = Model_Events.Events_Id
              AND i.Booking_status_Id = 1
              AND i.Fee < d.Fee
        );

        PRINT 'Check completed. Fee reduction reverted if invalid.';
    END

END;

--CHECK

-- INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id)
-- VALUES (2, 4, 100.00, 1, 2);
--
-- SELECT * FROM Model_Events WHERE Models_Id = 2 AND Events_Id = 4;
--
-- INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id)
-- VALUES (2, 5, 5000.00, 1, 1);
--
-- DELETE FROM Model_Events WHERE Models_Id = 2 AND Events_Id = 5;
--
-- SELECT * FROM Model_Events WHERE Models_Id = 2 AND Events_Id = 5;
--
-- UPDATE Model_Events
-- SET Fee = 1000
-- WHERE Models_Id = 2 AND Events_Id = 5;
--
-- SELECT * FROM Model_Events WHERE Models_Id = 2 AND Events_Id = 5;



-- TRIGGER 2
-- An INSTEAD OF DELETE trigger on the Clients table that uses a cursor to ensure data integrity.
-- Iterates through records marked for deletion and checks for existing scheduled Events.
-- Blocks deletion and returns an error table if events exist; otherwise, proceeds with the deletion.
CREATE TRIGGER Tr4 ON Clients
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ClientId INT;
    DECLARE @ClientName VARCHAR(50);
    DECLARE @EventCount INT;

    DECLARE cur CURSOR FOR SELECT Id, Company_name FROM deleted;

    OPEN cur;
    FETCH NEXT FROM cur INTO @ClientId, @ClientName;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @EventCount = COUNT(*)
        FROM Events
        WHERE Clients_Id = @ClientId;

        IF @EventCount > 0
        BEGIN
            SELECT
                'ERROR' AS Status, 'Cannot delete: ' + @ClientName AS Message, @EventCount AS Events_Found;
        END
        ELSE
        BEGIN
            DELETE FROM Clients WHERE Id = @ClientId;

            SELECT
                'SUCCESS' AS Status, 'Client deleted: ' + @ClientName AS Message, 0 AS Events_Found;
        END

        FETCH NEXT FROM cur INTO @ClientId, @ClientName;
    END

    CLOSE cur;
    DEALLOCATE cur;
END;

--CHECK
--
-- DELETE FROM Events WHERE Clients_Id = 999;
--
-- DELETE FROM Clients WHERE Id = 999;
--
-- INSERT INTO Clients (Id, Company_name, Email, Industries_Id)
-- VALUES (999, 'Test Company', 'test@corp.com', 1);
--
-- DELETE FROM Clients WHERE Id = 999;
--
-- DELETE FROM Clients WHERE Id = 1;


