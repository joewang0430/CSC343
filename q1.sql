-- Unrated products


-- You must not change the next 2 lines or the table definition.
SET SEARCH_PATH TO Recommender;
DROP TABLE IF exists q1 CASCADE;

CREATE TABLE q1(
    CID INTEGER,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT  
);

-- You may find it convenient to do this for each of the views
-- that define your intermediate steps. (But give them better names!)

-- find item that havn't been rated
DROP VIEW IF EXISTS IntermediateStep CASCADE;
DROP VIEW IF EXISTS UnratedItems CASCADE; -- ensure multi running without error
CREATE VIEW UnratedItems AS
SELECT IID 
FROM Item
EXCEPT
SELECT IID 
FROM Review;

-- find the purchase records of these zero-rated products and their corresponding customer ids
DROP VIEW IF EXISTS CustomerUnratedPurchases CASCADE; -- ensure multi running without error
CREATE VIEW CustomerUnratedPurchases AS
SELECT p.CID, li.IID
FROM Purchase p
JOIN LineItem li ON p.PID = li.PID
WHERE li.IID IN (SELECT IID FROM UnratedItems);

-- final query: customers who have purchased at least 3 different zero-rated products and capture their detailed information
INSERT INTO q1
SELECT c.CID, c.first_name, c.last_name, c.email
FROM Customer c
JOIN CustomerUnratedPurchases cup ON c.CID = cup.CID
GROUP BY c.CID, c.first_name, c.last_name, c.email
HAVING COUNT(DISTINCT cup.IID) >= 3;