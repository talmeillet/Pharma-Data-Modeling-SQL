-- create tables
-- create a table of all the approval bodies that the company work with
CREATE TABLE approval_body (
    ApprovalBodyID INT PRIMARY KEY,
    ApprovalBodyName VARCHAR(255) UNIQUE,
    Country VARCHAR(255) NOT NULL
)
;
-- create a table of all the employees of the company
CREATE TABLE employee (
    EmployeeID INT PRIMARY KEY,
    FirstName VARCHAR(255) NOT NULL,
    LastName VARCHAR(255) NOT NULL,
    Role VARCHAR(255)
)
;
-- create a table that will have all the trials we did in the company
CREATE TABLE trial (
    TrialID INT PRIMARY KEY,
    Phase VARCHAR(255) NOT NULL,
    NumOfParticipant INT,
    Duration INT  -- in months
)
;
-- create a link table between employee and trial
-- because the employee conduct the trial
CREATE TABLE employee_trial (
    EmployeeID INT NOT NULL,
    TrialID INT NOT NULL,
    PRIMARY KEY (EmployeeID, TrialID),      -- composite key
    FOREIGN KEY (EmployeeID) REFERENCES employee(EmployeeID),
    FOREIGN KEY (TrialID) REFERENCES trial(TrialID)
)
;
-- create a link table between trial and approval_body
-- because the trials gives us data that we need to give to the approval body
CREATE TABLE trial_approval_body (
    TrialID INT NOT NULL,
    ApprovalBodyID INT NOT NULL,
    PRIMARY KEY (TrialID, ApprovalBodyID),  -- composite key
    FOREIGN KEY (TrialID) REFERENCES trial(TrialID),
    FOREIGN KEY (ApprovalBodyID) REFERENCES approval_body(ApprovalBodyID)
)
;
-- create a link table between employee and approval body
-- because the employee id is submitting the application to the approval body
CREATE TABLE employee_approval_body (
    EmployeeID INT NOT NULL,
    ApprovalBodyID INT NOT NULL,
    Status VARCHAR(255) NOT NULL,
    PRIMARY KEY (EmployeeID, ApprovalBodyID),  -- composite key
    FOREIGN KEY (EmployeeID) REFERENCES employee(EmployeeID),
    FOREIGN KEY (ApprovalBodyID) REFERENCES approval_body(ApprovalBodyID)
)
;

-- insert table
-- insert data of approval bodies that the company work with to approval_body table
INSERT INTO approval_body (ApprovalBodyID, ApprovalBodyName, Country)
VALUES (1, 'Health Ministry', 'USA'),
       (2, 'FDA', 'USA'),
       (3, 'EMA', 'EU'),
       (4, 'MHRA', 'UK'),
       (5, 'TGA', 'Australia')
;

-- insert employee details to the employee table
INSERT INTO employee (EmployeeID, FirstName, LastName, Role)
VALUES (111, 'Roni', 'Cohen', 'Researcher'),
       (112, 'Dan', 'Levi', 'Salespeople'),
       (113, 'Yossi', 'Kelly', 'Manager'),
       (114, 'Dana', 'Shwartz', 'Analyst'),
       (115, 'Eve', 'Davis', 'Pharmacists')
;

-- insert trials that were/are in process in the company to the trial table
INSERT INTO trial (TrialID, Phase, NumOfParticipant, Duration)
VALUES (1234, 'Phase 1', 50, 10),
       (3452, 'Phase 2', 200, 17),
       (7863, 'Phase 3', 1000, 35),
       (4684, 'Preclinical', 10, 4),
       (4605, 'Post-Market', 300, 24)
;

-- insert data to employee_trial table
INSERT INTO employee_trial (EmployeeID, TrialID)
VALUES (111, 1234),
       (112, 4605),
       (113, 3452),
       (114, 7863),
       (115, 4684)
;

-- insert data to trial_approval_body table
INSERT INTO trial_approval_body (TrialID, ApprovalBodyID)
VALUES (4605, 1),
       (4605, 2),
       (7863, 1),
       (7863, 4),
       (7863, 5)
;

-- insert data to employee_approval_body table
INSERT INTO employee_approval_body (EmployeeID, ApprovalBodyID, Status)
VALUES (112, 1, 'Pending'),
       (112, 2, 'Approved'),
       (114, 3, 'Pending'),
       (114, 4, 'Not submitted yet'),
       (114, 5, 'Not submitted yet')
;

-- update
-- update the role of the employee with EmployeeID = 112
UPDATE employee
SET Role = 'Junior Researcher'
WHERE EmployeeID = 112
;

-- update the duration of the trial with TrialID = 7863
UPDATE trial
SET Duration = 40
WHERE TrialID = 7863
;

-- select
-- show all the trials that are longer than 20 months
SELECT *
FROM trial AS t
WHERE t.Duration > 20
;

-- show the details of the employee with EmployeeID = 111
SELECT *
FROM employee AS e
WHERE e.EmployeeID = 111
;

-- join
-- show the first and last name of employees, and the ID and phase of the trials they conducted
SELECT e.FirstName,
    e.LastName,
    t.TrialID,
    t.Phase
FROM employee AS e
JOIN employee_trial AS et
ON e.EmployeeID = et.EmployeeID
JOIN trial AS t
ON et.TrialID = t.TrialID
;

-- show every trial with the approval bodies it was submitted to
-- a trial with no submission yet has NULL in the ApprovalBodyName column
SELECT t.TrialID,
    t.Phase,
    ab.ApprovalBodyName
FROM trial AS t
LEFT JOIN trial_approval_body AS tab
ON t.TrialID = tab.TrialID
LEFT JOIN approval_body AS ab
ON tab.ApprovalBodyID = ab.ApprovalBodyID
;

-- nested queries
-- show the name of the employee that conducted the trial with TrialID = 1234
SELECT FirstName, LastName
FROM employee
WHERE EmployeeID IN (
    SELECT EmployeeID
    FROM employee_trial
    WHERE TrialID = 1234
)
;

-- show the trials that have no submission to any approval body yet
SELECT TrialID, Phase
FROM trial
WHERE TrialID NOT IN (
    SELECT TrialID
    FROM trial_approval_body
)
;

-- delete
-- the linked rows are deleted first, because of the foreign keys
-- delete the employee with EmployeeID = 113
DELETE FROM employee_trial
WHERE EmployeeID = 113
;
DELETE FROM employee
WHERE EmployeeID = 113
;

-- delete the trial with TrialID = 3452
DELETE FROM employee_trial
WHERE TrialID = 3452
;
DELETE FROM trial
WHERE TrialID = 3452
;
