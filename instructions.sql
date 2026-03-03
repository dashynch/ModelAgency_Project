CREATE TABLE Address (
    Id integer  NOT NULL,
    Street varchar2(20)  NOT NULL,
    "Number" integer  NOT NULL,
    PostalCode varchar2(9)  NOT NULL,
    City_Id integer  NOT NULL,
    CONSTRAINT Address_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Agents (
    Id integer  NOT NULL,
    First_name varchar2(20)  NOT NULL,
    Last_name varchar2(20)  NOT NULL,
    Email varchar2(20)  NOT NULL,
    Phone varchar2(9)  NOT NULL,
    Hire_date date  NOT NULL,
    CONSTRAINT Agents_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Booking_status (
    Id integer  NOT NULL,
    Status_name varchar2(20)  NOT NULL,
    CONSTRAINT Booking_status_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Casting_Participants (
    Models_Id integer  NOT NULL,
    Castings_Id integer  NOT NULL,
    Result char(1)  NOT NULL,
    CONSTRAINT Casting_Participants_pk PRIMARY KEY (Models_Id,Castings_Id)
) ;

CREATE TABLE Castings (
    Id integer  NOT NULL,
    Title_casting varchar2(20)  NOT NULL,
    "Date" date  NOT NULL,
    Requirements varchar2(50)  NOT NULL,
    Clients_Id integer  NOT NULL,
    Address_Id integer  NOT NULL,
    CONSTRAINT Castings_pk PRIMARY KEY (Id)
) ;

CREATE TABLE City (
    Id integer  NOT NULL,
    Name varchar2(20)  NOT NULL,
    CONSTRAINT City_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Clients (
    Id integer  NOT NULL,
    Company_name varchar2(20)  NOT NULL,
    Email varchar2(20)  NOT NULL,
    Industries_Id integer  NOT NULL,
    CONSTRAINT Clients_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Contract_type (
    Id integer  NOT NULL,
    Type_name varchar2(20)  NOT NULL,
    Description varchar2(50)  NOT NULL,
    CONSTRAINT Contract_type_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Contracts (
    Id integer  NOT NULL,
    Start_date date  NOT NULL,
    End_date date  NOT NULL,
    Commission_percentage number(5,2)  NOT NULL,
    Contract_type_Id integer  NOT NULL,
    Models_Id integer  NOT NULL,
    CONSTRAINT Contracts_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Event_type (
    Id integer  NOT NULL,
    Type_name varchar2(20)  NOT NULL,
    Description varchar2(50)  NOT NULL,
    CONSTRAINT Event_type_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Events (
    Id integer  NOT NULL,
    "Date" date  NOT NULL,
    Clients_Id integer  NOT NULL,
    Event_type_Id integer  NOT NULL,
    Address_Id integer  NOT NULL,
    CONSTRAINT Events_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Industries (
    Id integer  NOT NULL,
    Name varchar2(20)  NOT NULL,
    CONSTRAINT Industries_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Job_titles (
    Id integer  NOT NULL,
    Title_name varchar2(20)  NOT NULL,
    CONSTRAINT Job_titles_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Model_Events (
    Models_Id integer  NOT NULL,
    Events_Id integer  NOT NULL,
    Fee number(10,2)  NOT NULL,
    Job_titles_Id integer  NOT NULL,
    Booking_status_Id integer  NOT NULL,
    CONSTRAINT Model_Events_pk PRIMARY KEY (Events_Id,Models_Id)
) ;

CREATE TABLE Model_stats (
    Id integer  NOT NULL,
    Models_Id integer  NOT NULL,
    Height integer  NOT NULL,
    Weight integer  NOT NULL,
    Bust integer  NOT NULL,
    Waist integer  NOT NULL,
    Hips integer  NOT NULL,
    Hair_color varchar2(10)  NOT NULL,
    Eye_color varchar2(10)  NOT NULL,
    Shoe_size integer  NOT NULL,
    CONSTRAINT Model_stats_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Models (
    Id integer  NOT NULL,
    First_name varchar2(20)  NOT NULL,
    Last_name varchar2(20)  NOT NULL,
    Birth_date date  NOT NULL,
    Gender varchar2(1)  NOT NULL,
    Agents_Id integer  NOT NULL,
    Status_model_Id integer  NOT NULL,
    CONSTRAINT Models_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Photographers (
    Id integer  NOT NULL,
    First_name varchar2(20)  NOT NULL,
    Last_name varchar2(20)  NOT NULL,
    Contract_info varchar2(30)  NOT NULL,
    CONSTRAINT Photographers_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Portfolio_category (
    Id integer  NOT NULL,
    Name varchar2(20)  NOT NULL,
    CONSTRAINT Portfolio_category_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Portfolios (
    Id integer  NOT NULL,
    Date_publication date  NOT NULL,
    Models_Id integer  NOT NULL,
    Portfolio_category_Id integer  NOT NULL,
    Photographers_Id integer  NOT NULL,
    CONSTRAINT Portfolios_pk PRIMARY KEY (Id)
) ;

CREATE TABLE Status_model (
    Id integer  NOT NULL,
    Status_name varchar2(20)  NOT NULL,
    CONSTRAINT Status_model_pk PRIMARY KEY (Id)
) ;


ALTER TABLE Casting_Participants ADD CONSTRAINT Casting_Participants_Castings
    FOREIGN KEY (Castings_Id)
    REFERENCES Castings (Id);

ALTER TABLE Casting_Participants ADD CONSTRAINT Casting_Participants_Models
    FOREIGN KEY (Models_Id)
    REFERENCES Models (Id);

ALTER TABLE Castings ADD CONSTRAINT Castings_Address
    FOREIGN KEY (Address_Id)
    REFERENCES Address (Id);

ALTER TABLE Castings ADD CONSTRAINT Castings_Clients
    FOREIGN KEY (Clients_Id)
    REFERENCES Clients (Id);

ALTER TABLE Clients ADD CONSTRAINT Clients_Industries
    FOREIGN KEY (Industries_Id)
    REFERENCES Industries (Id);

ALTER TABLE Contracts ADD CONSTRAINT Contracts_Contract_type
    FOREIGN KEY (Contract_type_Id)
    REFERENCES Contract_type (Id);

ALTER TABLE Contracts ADD CONSTRAINT Contracts_Models
    FOREIGN KEY (Models_Id)
    REFERENCES Models (Id);

ALTER TABLE Events ADD CONSTRAINT Events_Address
    FOREIGN KEY (Address_Id)
    REFERENCES Address (Id);

ALTER TABLE Events ADD CONSTRAINT Events_Clients
    FOREIGN KEY (Clients_Id)
    REFERENCES Clients (Id);

ALTER TABLE Events ADD CONSTRAINT Events_Event_type
    FOREIGN KEY (Event_type_Id)
    REFERENCES Event_type (Id);

ALTER TABLE Address ADD CONSTRAINT Locations_City
    FOREIGN KEY (City_Id)
    REFERENCES City (Id);

ALTER TABLE Model_Events ADD CONSTRAINT Model_Events_Booking_status
    FOREIGN KEY (Booking_status_Id)
    REFERENCES Booking_status (Id);

ALTER TABLE Model_Events ADD CONSTRAINT Model_Events_Events
    FOREIGN KEY (Events_Id)
    REFERENCES Events (Id);

ALTER TABLE Model_Events ADD CONSTRAINT Model_Events_Job_titles
    FOREIGN KEY (Job_titles_Id)
    REFERENCES Job_titles (Id);

ALTER TABLE Model_Events ADD CONSTRAINT Model_Events_Models
    FOREIGN KEY (Models_Id)
    REFERENCES Models (Id);

ALTER TABLE Model_stats ADD CONSTRAINT Model_stats_Models
    FOREIGN KEY (Models_Id)
    REFERENCES Models (Id);

ALTER TABLE Models ADD CONSTRAINT Models_Agents
    FOREIGN KEY (Agents_Id)
    REFERENCES Agents (Id);

ALTER TABLE Models ADD CONSTRAINT Models_Status_model
    FOREIGN KEY (Status_model_Id)
    REFERENCES Status_model (Id);

ALTER TABLE Portfolios ADD CONSTRAINT Portfolios_Models
    FOREIGN KEY (Models_Id)
    REFERENCES Models (Id);

ALTER TABLE Portfolios ADD CONSTRAINT Portfolios_Photographers
    FOREIGN KEY (Photographers_Id)
    REFERENCES Photographers (Id);

ALTER TABLE Portfolios ADD CONSTRAINT Portfolios_Portfolio_category
    FOREIGN KEY (Portfolio_category_Id)
    REFERENCES Portfolio_category (Id);


INSERT INTO City (Id, Name) VALUES (1, 'Los Angeles');
INSERT INTO City (Id, Name) VALUES (2, 'Paris');
INSERT INTO City (Id, Name) VALUES (3, 'Madrid');
INSERT INTO City (Id, Name) VALUES (4, 'Milan');
INSERT INTO City (Id, Name) VALUES (5, 'Tokyo');

INSERT INTO Address (Id, Street, "Number", PostalCode, City_Id) VALUES (1, 'Ocean Avenue', 101, '90291', 1);
INSERT INTO Address (Id, Street, "Number", PostalCode, City_Id) VALUES (2, 'Champs-Elysees', 55, '75008', 2);
INSERT INTO Address (Id, Street, "Number", PostalCode, City_Id) VALUES (3, 'Carretas', 20, '28012', 3);
INSERT INTO Address (Id, Street, "Number", PostalCode, City_Id) VALUES (4, 'Via Montenapoleone', 12, '20121', 4);
INSERT INTO Address (Id, Street, "Number", PostalCode, City_Id) VALUES (5, 'Hollywood Boulevard', 500, '90028', 1);
INSERT INTO Address (Id, Street, "Number", PostalCode, City_Id) VALUES (6, 'Shibuya Crossing', 1, '150-00', 5);

INSERT INTO Industries (Id, Name) VALUES (1, 'Fashion');
INSERT INTO Industries (Id, Name) VALUES (2, 'Commercial');
INSERT INTO Industries (Id, Name) VALUES (3, 'Editorial');
INSERT INTO Industries (Id, Name) VALUES (4, 'TV & Film');

INSERT INTO Status_model (Id, Status_name) VALUES (1, 'Active');
INSERT INTO Status_model (Id, Status_name) VALUES (2, 'On Leave');
INSERT INTO Status_model (Id, Status_name) VALUES (3, 'New Face');
INSERT INTO Status_model (Id, Status_name) VALUES (4, 'Blacklisted');

INSERT INTO Booking_status (Id, Status_name) VALUES (1, 'Confirmed');
INSERT INTO Booking_status (Id, Status_name) VALUES (2, 'Pending');
INSERT INTO Booking_status (Id, Status_name) VALUES (3, 'Canceled');
INSERT INTO Booking_status (Id, Status_name) VALUES (4, 'Completed');

INSERT INTO Job_titles (Id, Title_name) VALUES (1, 'Main Model');
INSERT INTO Job_titles (Id, Title_name) VALUES (2, 'Supporting Model');
INSERT INTO Job_titles (Id, Title_name) VALUES (3, 'Extra');
INSERT INTO Job_titles (Id, Title_name) VALUES (4, 'Stand-in');

INSERT INTO Contract_type (Id, Type_name, Description) VALUES (1, 'Exclusive', 'Cannot work with other agencies');
INSERT INTO Contract_type (Id, Type_name, Description) VALUES (2, 'Non-Exclusive', 'Can work with others agencies');
INSERT INTO Contract_type (Id, Type_name, Description) VALUES (3, 'Mother Agency', 'First agency of the model');

INSERT INTO Event_type (Id, Type_name, Description) VALUES (1, 'Angel Runway', 'Victoria Secret Fashion Show');
INSERT INTO Event_type (Id, Type_name, Description) VALUES (2, 'Met Gala', 'The Oscars of Fashion - Red Carpet');
INSERT INTO Event_type (Id, Type_name, Description) VALUES (3, 'Cannes Festival', 'Red carpet appearance at film premiere');
INSERT INTO Event_type (Id, Type_name, Description) VALUES (4, 'Vogue September', 'Magazine cover of the year');
INSERT INTO Event_type (Id, Type_name, Description) VALUES (5, 'High Jewelry', 'Exclusive Cartier private event');

INSERT INTO Portfolio_category (Id, Name) VALUES (1, 'Black & White');
INSERT INTO Portfolio_category (Id, Name) VALUES (2, 'Color Snapshots');
INSERT INTO Portfolio_category (Id, Name) VALUES (3, 'Runway');
INSERT INTO Portfolio_category (Id, Name) VALUES (4, 'Beauty Headshots');

INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (1, TO_DATE('2024-01-10', 'YYYY-MM-DD'), 1, 1, 1);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (2, TO_DATE('2024-02-14', 'YYYY-MM-DD'), 2, 2, 2);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (3, TO_DATE('2023-11-20', 'YYYY-MM-DD'), 3, 3, 3);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (4, TO_DATE('2024-03-05', 'YYYY-MM-DD'), 4, 1, 4);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (5, TO_DATE('2024-04-12', 'YYYY-MM-DD'), 5, 2, 1);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (6, TO_DATE('2024-05-18', 'YYYY-MM-DD'), 8, 4, 2);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (7, TO_DATE('2023-12-01', 'YYYY-MM-DD'), 9, 3, 3);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (8, TO_DATE('2024-01-25', 'YYYY-MM-DD'), 10, 1, 4);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (9, TO_DATE('2024-03-10', 'YYYY-MM-DD'), 6, 1, 3);
INSERT INTO Portfolios (Id, Date_publication, Models_Id, Portfolio_category_Id, Photographers_Id) VALUES (10, TO_DATE('2023-09-05', 'YYYY-MM-DD'), 7, 4, 1);

INSERT INTO Agents (Id, First_name, Last_name, Email, Phone, Hire_date)
VALUES (1, 'Sarah', 'Doukas', 's.doukas@gmail.com', '111222333', TO_DATE('2018-01-15', 'YYYY-MM-DD'));
INSERT INTO Agents (Id, First_name, Last_name, Email, Phone, Hire_date)
VALUES (2, 'Ashleah', 'Gonzales', 'ashleah@gmail.com', '444555666', TO_DATE('2020-05-20', 'YYYY-MM-DD'));
INSERT INTO Agents (Id, First_name, Last_name, Email, Phone, Hire_date)
VALUES (3, 'Luiz', 'Mattos', 'luiz.m@gmail.com', '777888999', TO_DATE('2015-03-10', 'YYYY-MM-DD'));
INSERT INTO Agents (Id, First_name, Last_name, Email, Phone, Hire_date)
VALUES (4, 'Ivan', 'Bart', 'ivan.b@gmail.com', '000111222', TO_DATE('2019-11-01', 'YYYY-MM-DD'));

INSERT INTO Photographers (Id, First_name, Last_name, Contract_info) VALUES (1, 'Mario', 'Testino', 'mario@gmail.com');
INSERT INTO Photographers (Id, First_name, Last_name, Contract_info) VALUES (2, 'Annie', 'Leibovitz', 'annie@gmail.com');
INSERT INTO Photographers (Id, First_name, Last_name, Contract_info) VALUES (3, 'Peter', 'Lindbergh', 'peter@gmail.com');
INSERT INTO Photographers (Id, First_name, Last_name, Contract_info) VALUES (4, 'Steven', 'Meisel', 'steven@gmail.com');

INSERT INTO Clients (Id, Company_name, Email, Industries_Id) VALUES (1, 'Chanel', 'casting@gmail.com', 1);
INSERT INTO Clients (Id, Company_name, Email, Industries_Id) VALUES (6, 'Victoria''s Secret', 'angels@gmail.com', 1);
INSERT INTO Clients (Id, Company_name, Email, Industries_Id) VALUES (2, 'Vogue', 'editor@gmail.com', 3);
INSERT INTO Clients (Id, Company_name, Email, Industries_Id) VALUES (3, 'Zara', 'models@gmail.com', 2);
INSERT INTO Clients (Id, Company_name, Email, Industries_Id) VALUES (4, 'Calvin Klein', 'casting@gmail.com', 2);
INSERT INTO Clients (Id, Company_name, Email, Industries_Id) VALUES (5, 'Netflix', 'casting@gmail.com', 4);

INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (1, 'Bella', 'Hadid', TO_DATE('1996-10-09', 'YYYY-MM-DD'), 'F', 3, 1);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (2, 'Gigi', 'Hadid', TO_DATE('1995-04-23', 'YYYY-MM-DD'), 'F', 3, 1);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (3, 'David', 'Gandy', TO_DATE('1980-02-19', 'YYYY-MM-DD'), 'M', 1, 1);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (4, 'Sean', 'Opry', TO_DATE('1989-07-05', 'YYYY-MM-DD'), 'M', 2, 1);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (5, 'Kaia', 'Gerber', TO_DATE('2001-09-03', 'YYYY-MM-DD'), 'F', 1, 3);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (6, 'Lila', 'Moss', TO_DATE('2002-09-29', 'YYYY-MM-DD'), 'F', 1, 3);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (7, 'Cara', 'Delevingne', TO_DATE('1992-08-12', 'YYYY-MM-DD'), 'F', 4, 2);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (8, 'Kendall', 'Jenner', TO_DATE('1995-11-03', 'YYYY-MM-DD'), 'F', 2, 1);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (9, 'Liu', 'Wen', TO_DATE('1988-01-27', 'YYYY-MM-DD'), 'F', 3, 1);
INSERT INTO Models (Id, First_name, Last_name, Birth_date, Gender, Agents_Id, Status_model_Id)
VALUES (10, 'Lucky', 'Smith', TO_DATE('1998-06-04', 'YYYY-MM-DD'), 'M', 4, 1);

INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (1, 1, 175, 55, 86, 61, 89, 'Brown', 'Green', 39);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (2, 2, 179, 57, 86, 64, 89, 'Blonde', 'Blue', 39);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (3, 3, 191, 85, 100, 82, 98, 'Dark', 'Blue', 44);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (4, 4, 185, 75, 96, 79, 92, 'Brown', 'Blue', 43);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (5, 5, 175, 54, 81, 60, 87, 'Brown', 'Brown', 39);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (6, 6, 168, 50, 80, 58, 86, 'Blonde', 'Blue', 37);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (7, 7, 173, 51, 80, 59, 87, 'Blonde', 'Blue', 38);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (8, 8, 179, 59, 84, 61, 88, 'Black', 'Brown', 40);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (9, 9, 178, 52, 82, 60, 89, 'Black', 'Brown', 39);
INSERT INTO Model_stats (Id, Models_Id, Height, Weight, Bust, Waist, Hips, Hair_color, Eye_color, Shoe_size) VALUES (10, 10, 189, 76, 96, 78, 94, 'Brown', 'Blue', 44);

INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (1, TO_DATE('2023-01-01', 'YYYY-MM-DD'), TO_DATE('2026-01-01', 'YYYY-MM-DD'), 10.00, 1, 1);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (2, TO_DATE('2023-01-01', 'YYYY-MM-DD'), TO_DATE('2026-01-01', 'YYYY-MM-DD'), 10.00, 1, 2);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (3, TO_DATE('2024-06-01', 'YYYY-MM-DD'), TO_DATE('2025-06-01', 'YYYY-MM-DD'), 30.00, 3, 5);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (4, TO_DATE('2024-06-01', 'YYYY-MM-DD'), TO_DATE('2025-06-01', 'YYYY-MM-DD'), 30.00, 3, 6);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (5, TO_DATE('2022-01-01', 'YYYY-MM-DD'), TO_DATE('2025-12-31', 'YYYY-MM-DD'), 20.00, 2, 3);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (6, TO_DATE('2022-01-01', 'YYYY-MM-DD'), TO_DATE('2025-12-31', 'YYYY-MM-DD'), 20.00, 2, 4);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (7, TO_DATE('2024-01-01', 'YYYY-MM-DD'), TO_DATE('2025-01-01', 'YYYY-MM-DD'), 20.00, 2, 8);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (8, TO_DATE('2022-05-01', 'YYYY-MM-DD'), TO_DATE('2025-05-01', 'YYYY-MM-DD'), 20.00, 2, 7);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (9, TO_DATE('2023-11-01', 'YYYY-MM-DD'), TO_DATE('2026-11-01', 'YYYY-MM-DD'), 15.00, 1, 9);
INSERT INTO Contracts (Id, Start_date, End_date, Commission_percentage, Contract_type_Id, Models_Id) VALUES (10, TO_DATE('2024-02-01', 'YYYY-MM-DD'), TO_DATE('2025-02-01', 'YYYY-MM-DD'), 20.00, 2, 10);

INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id) VALUES (1, TO_DATE('2024-12-05', 'YYYY-MM-DD'), 6, 1, 1);
INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id) VALUES (2, TO_DATE('2024-05-06', 'YYYY-MM-DD'), 2, 2, 5);
INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id) VALUES (3, TO_DATE('2024-05-15', 'YYYY-MM-DD'), 1, 3, 2);
INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id) VALUES (4, TO_DATE('2024-08-20', 'YYYY-MM-DD'), 2, 4, 1);
INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id) VALUES (5, TO_DATE('2024-06-10', 'YYYY-MM-DD'), 4, 2, 1);
INSERT INTO Events (Id, "Date", Clients_Id, Event_type_Id, Address_Id) VALUES (6, TO_DATE('2024-07-05', 'YYYY-MM-DD'), 1, 5, 2);

INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (1, 1, 50000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (2, 1, 50000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (8, 1, 45000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (5, 1, 2000.00, 3, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (2, 2, 20000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (8, 2, 20000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (1, 3, 25000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (5, 3, 1500.00, 2, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (5, 4, 5000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (4, 4, 10000.00, 1, 2);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (3, 5, 35000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (10, 5, 25000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (7, 6, 15000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (9, 6, 18000.00, 1, 1);
INSERT INTO Model_Events (Models_Id, Events_Id, Fee, Job_titles_Id, Booking_status_Id) VALUES (6, 2, 1500.00, 3, 1);

INSERT INTO Castings (Id, Title_casting, "Date", Requirements, Clients_Id, Address_Id) VALUES (1, 'Netflix Series Lead', TO_DATE('2024-02-01', 'YYYY-MM-DD'), 'Acting skills', 5, 1);
INSERT INTO Castings (Id, Title_casting, "Date", Requirements, Clients_Id, Address_Id) VALUES (2, 'Zara Lookbook', TO_DATE('2024-03-15', 'YYYY-MM-DD'), 'Height 175+', 3, 4);

INSERT INTO Casting_Participants (Models_Id, Castings_Id, Result) VALUES (1, 2, 'Y');
INSERT INTO Casting_Participants (Models_Id, Castings_Id, Result) VALUES (5, 2, 'Y');
INSERT INTO Casting_Participants (Models_Id, Castings_Id, Result) VALUES (6, 2, 'N');
INSERT INTO Casting_Participants (Models_Id, Castings_Id, Result) VALUES (10, 1, 'Y');

COMMIT;

