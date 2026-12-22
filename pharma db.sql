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
    Duration INT  --in months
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
-- because the employee id submitting the application to the approval body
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

--insert data to employee_trial table
INSERT INTO employee_trial (EmployeeID, TrialID)
VALUES (111, 1234),
       (112, 4605),
       (113, 3452),
       (114, 7863),
       (115, 4684)
;

--insert data to trial_approval_body table
INSERT INTO trial_approval_body (TrialID, ApprovalBodyID)
VALUES (4605, 1),
       (4605, 2),
       (7863, 1),
       (7863, 4),
       (7863, 5)
;

--insert data to employee_approval_body table
INSERT INTO employee_approval_body (EmployeeID, ApprovalBodyID, Status)
VALUES (112, 1, 'Pending'),
       (112, 2, 'Approved'),
       (114, 3, 'Pending'),
       (114, 4, 'Not submited yet'),
       (114, 5, 'Not submited yet')
;

--update
--in table employee, update the role of the employee with employeeID= 112
UPDATE employee
SET Role = 'Junior Researcher'
WHERE EmployeeID = 112
;

--in table trial, update the duration of the trial with trialID=7863
UPDATE trial
SET Duration = 40
WHERE TrialID = 7863
;

--select
--show all the trials that are longer than 20 month
SELECT *
FROM trial AS t
WHERE t.Duration > 20
;

-- show the details of the employee with employeeID=111
SELECT *
FROM employee AS e
WHERE e.EmployeeID = 111
;

--join employee table to employee_trial in order to join to trial table
--shows the first and last name of employees, trialID and the phase of the trial they did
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

--join trial table to trial_approval_body in order to join to approval_body table
--shows the trialID and the phase of trials, and the approval body that we open a demand to approve the medication
--if there is a trial that does not have an open demand, it will have NULL in the approvalbodyname column
SELECT t.TrialID,
    t.Phase,
    ab.ApprovalBodyName
FROM Trial AS  t
LEFT JOIN trial_approval_body AS tab
ON t.TrialID = tab.TrialID
LEFT JOIN approval_body AS ab
ON tab.ApprovalBodyId = ab.ApprovalBodyID
;

--showing the name of the employee that did the trial that have trialID=1234
SELECT FirstName, LastName
FROM employee
WHERE EmployeeID IN (
    SELECT EmployeeID
    FROM employee_trial
    WHERE TrialID = 1234
)
;

-- showing the trialID of trial that didn't approve to the approval body with their phase
SELECT TrialID, Phase
FROM trial
WHERE TrialID NOT IN (
    SELECT TrialID
    FROM trial_approval_body
)
;

--deleting employeeID=113 from employee table
DELETE FROM employee
WHERE EmployeeID = 113
;

--deleting trialID = 3452 from trial table
DELETE FROM trial
WHERE TrialID = 3452
;
