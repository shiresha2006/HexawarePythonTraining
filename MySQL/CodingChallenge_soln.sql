-- Setup

CREATE DATABASE crime_management;
USE crime_management;

CREATE TABLE Crime (
    CrimeID INT PRIMARY KEY,
    IncidentType VARCHAR(255),
    IncidentDate DATE,
    Location VARCHAR(255),
    Description TEXT,
    Status VARCHAR(20)
);

CREATE TABLE Victim (
    VictimID INT PRIMARY KEY,
    CrimeID INT,
    Name VARCHAR(255),
    ContactInfo VARCHAR(255),
    Injuries VARCHAR(255),
    Age INT,
    FOREIGN KEY (CrimeID) REFERENCES Crime (CrimeID)
);

CREATE TABLE Suspect (
    SuspectID INT PRIMARY KEY,
    CrimeID INT,
    Name VARCHAR(255),
    Description TEXT,
    CriminalHistory TEXT,
    Age INT,
    FOREIGN KEY (CrimeID) REFERENCES Crime (CrimeID)
);


-- Insert sample data

INSERT INTO Crime (CrimeID, IncidentType, IncidentDate, Location, Description, Status)
VALUES
    (1, 'Robbery', '2023-09-15', '123 Main St, Cityville', 'Armed robbery at a convenience store', 'Open'),
    (2, 'Homicide', '2023-09-20', '456 Elm St, Townsville', 'Investigation into a murder case', 'Under Investigation'),
    (3, 'Theft', '2023-09-10', '789 Oak St, Villagetown', 'Shoplifting incident at a mall', 'Closed');

INSERT INTO Victim (VictimID, CrimeID, Name, ContactInfo, Injuries, Age)
VALUES
    (1, 1, 'John Doe', 'johndoe@example.com', 'Minor injuries', 30),
    (2, 2, 'Jane Smith', 'janesmith@example.com', 'Deceased', 42),
    (3, 3, 'Alice Johnson', 'alicejohnson@example.com', 'None', 25);

INSERT INTO Suspect (SuspectID, CrimeID, Name, Description, CriminalHistory, Age)
VALUES
    (1, 1, 'Robber 1', 'Armed and masked robber', 'Previous robbery convictions', 35),
    (2, 2, 'Unknown', 'Investigation ongoing', NULL, NULL),
    (3, 3, 'Suspect 1', 'Shoplifting suspect', 'Prior shoplifting arrests', 28);


-- Practice queries

-- 1. Select all open incidents.
SELECT * FROM Crime
WHERE Status = 'Open';

-- 2. Find the total number of incidents.
SELECT COUNT(*) AS TotalIncidents
FROM Crime;

-- 3. List all unique incident types.
SELECT DISTINCT IncidentType
FROM Crime;

-- 4. Retrieve incidents that occurred between '2023-09-01' and '2023-09-10'.
SELECT * FROM Crime
WHERE IncidentDate BETWEEN '2023-09-01' AND '2023-09-10';

-- 5. List persons involved in incidents in descending order of age.
SELECT Name, Age, 'Victim' AS Role FROM Victim
UNION ALL
SELECT Name, Age, 'Suspect' AS Role FROM Suspect
ORDER BY Age DESC;

-- 6. Find the average age of persons involved in incidents.
SELECT AVG(Age) AS AverageAge
FROM (
    SELECT Age FROM Victim
    UNION ALL
    SELECT Age FROM Suspect
) AS Persons;

-- 7. List incident types and their counts, only for open cases.
SELECT IncidentType, COUNT(*) AS OpenCount
FROM Crime
WHERE Status = 'Open'
GROUP BY IncidentType;

-- 8. Find persons with names containing 'Doe'.
SELECT Name, 'Victim' AS Role FROM Victim WHERE Name LIKE '%Doe%'
UNION ALL
SELECT Name, 'Suspect' AS Role FROM Suspect WHERE Name LIKE '%Doe%';

-- 9. Retrieve the names of persons involved in open cases and closed cases.
SELECT p.Name, p.Role, c.Status
FROM Crime c
JOIN (
    SELECT CrimeID, Name, 'Victim' AS Role FROM Victim
    UNION ALL
    SELECT CrimeID, Name, 'Suspect' AS Role FROM Suspect
) AS p ON c.CrimeID = p.CrimeID
WHERE c.Status IN ('Open', 'Closed');

-- 10. List incident types where there are persons aged 30 or 35 involved.
SELECT DISTINCT c.IncidentType
FROM Crime c
JOIN (
    SELECT CrimeID, Age FROM Victim
    UNION ALL
    SELECT CrimeID, Age FROM Suspect
) AS p ON c.CrimeID = p.CrimeID
WHERE p.Age IN (30, 35);

-- 11. Find persons involved in incidents of the same type as 'Robbery'.
SELECT p.Name, p.Role, c.IncidentType
FROM Crime c
JOIN (
    SELECT CrimeID, Name, 'Victim' AS Role FROM Victim
    UNION ALL
    SELECT CrimeID, Name, 'Suspect' AS Role FROM Suspect
) AS p ON c.CrimeID = p.CrimeID
WHERE c.IncidentType = 'Robbery';

-- 12. List incident types with more than one open case.
SELECT IncidentType, COUNT(*) AS OpenCount
FROM Crime
WHERE Status = 'Open'
GROUP BY IncidentType
HAVING COUNT(*) > 1;

-- 13. List all incidents with suspects whose names also appear as victims in other incidents.
SELECT DISTINCT c.*
FROM Crime c
JOIN Suspect s ON c.CrimeID = s.CrimeID
WHERE EXISTS (
    SELECT 1 FROM Victim v
    WHERE v.Name = s.Name AND v.CrimeID <> s.CrimeID
);

-- 14. Retrieve all incidents along with victim and suspect details.
SELECT
    c.CrimeID,
    c.IncidentType,
    c.IncidentDate,
    c.Status,
    v.VictimID,
    v.Name AS VictimName,
    v.Injuries,
    v.Age AS VictimAge,
    s.SuspectID,
    s.Name AS SuspectName,
    s.CriminalHistory,
    s.Age AS SuspectAge
FROM Crime c
LEFT JOIN Victim v ON c.CrimeID = v.CrimeID
LEFT JOIN Suspect s ON c.CrimeID = s.CrimeID;

-- 15. Find incidents where the suspect is older than any victim.
SELECT DISTINCT c.*
FROM Crime c
JOIN Suspect s ON c.CrimeID = s.CrimeID
WHERE s.Age > ANY (
    SELECT v.Age FROM Victim v
    WHERE v.CrimeID = c.CrimeID AND v.Age IS NOT NULL
);

-- 16. Find suspects involved in multiple incidents.
SELECT Name, COUNT(DISTINCT CrimeID) AS IncidentCount
FROM Suspect
GROUP BY Name
HAVING COUNT(DISTINCT CrimeID) > 1;

-- 17. List incidents with no suspects involved.
SELECT c.*
FROM Crime c
LEFT JOIN Suspect s ON c.CrimeID = s.CrimeID
WHERE s.SuspectID IS NULL;

-- 18. List all cases where at least one incident is of type 'Homicide' and all other incidents are of type 'Robbery'.
SELECT *
FROM Crime
WHERE EXISTS (
    SELECT 1 FROM Crime WHERE IncidentType = 'Homicide'
)
AND NOT EXISTS (
    SELECT 1 FROM Crime WHERE IncidentType NOT IN ('Homicide', 'Robbery')
);

-- 19. Retrieve a list of all incidents and the associated suspects, showing suspects for each incident, or 'No Suspect' if there are none.
SELECT
    c.CrimeID,
    c.IncidentType,
    c.IncidentDate,
    c.Status,
    COALESCE(s.Name, 'No Suspect') AS SuspectName
FROM Crime c
LEFT JOIN Suspect s ON c.CrimeID = s.CrimeID;

-- 20. List all suspects who have been involved in incidents with incident types 'Robbery' or 'Assault'.
SELECT DISTINCT s.*
FROM Suspect s
JOIN Crime c ON s.CrimeID = c.CrimeID
WHERE c.IncidentType IN ('Robbery', 'Assault');