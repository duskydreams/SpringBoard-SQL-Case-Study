/* Welcome to the SQL mini project. You will carry out this project partly in
the PHPMyAdmin interface, and partly in Jupyter via a Python connection.

This is Tier 2 of the case study, which means that there'll be less guidance for you about how to setup
your local SQLite connection in PART 2 of the case study. This will make the case study more challenging for you: 
you might need to do some digging, aand revise the Working with Relational Databases in Python chapter in the previous resource.

Otherwise, the questions in the case study are exactly the same as with Tier 1. 

PART 1: PHPMyAdmin
You will complete questions 1-9 below in the PHPMyAdmin interface. 
Log in by pasting the following URL into your browser, and
using the following Username and Password:

URL: https://sql.springboard.com/
Username: student
Password: learn_sql@springboard

The data you need is in the "country_club" database. This database
contains 3 tables:
    i) the "Bookings" table,
    ii) the "Facilities" table, and
    iii) the "Members" table.

In this case study, you'll be asked a series of questions. You can
solve them using the platform, but for the final deliverable,
paste the code for each solution into this script, and upload it
to your GitHub.

Before starting with the questions, feel free to take your time,
exploring the data, and getting acquainted with the 3 tables. */


/* QUESTIONS 
/* Q1: Some of the facilities charge a fee to members, but some do not.
Write a SQL query to produce a list of the names of the facilities that do. */

SELECT name
FROM `Facilities` 
WHERE membercost > 0;

/* Q2: How many facilities do not charge a fee to members? */

SELECT COUNT(name)
FROM `Facilities` 
WHERE membercost = 0;

/* Q3: Write an SQL query to show a list of facilities that charge a fee to members,
where the fee is less than 20% of the facility's monthly maintenance cost.
Return the facid, facility name, member cost, and monthly maintenance of the
facilities in question. */

SELECT facid, name, membercost,monthlymaintenance
FROM `Facilities` 
WHERE membercost < (.2 * monthlymaintenance);


/* Q4: Write an SQL query to retrieve the details of facilities with ID 1 and 5.
Try writing the query without using the OR operator. */

SELECT * 
FROM Facilities
WHERE facid in (1,5);

/* Q5: Produce a list of facilities, with each labelled as
'cheap' or 'expensive', depending on if their monthly maintenance cost is
more than $100. Return the name and monthly maintenance of the facilities
in question. */

SELECT 
    name,
    monthlymaintenance,
	CASE 
    	WHEN monthlymaintenance > 100 THEN 'Expensive'
    	ELSE 'Cheap' END AS 'expenseclass'
FROM Facilities;

/* Q6: You'd like to get the first and last name of the last member(s)
who signed up. Try not to use the LIMIT clause for your solution. */
SELECT 
	firstname, 
    surname, 
    joindate
FROM 
	Members
order by joindate DESC
LIMIT 1;

/* Q7: Produce a list of all members who have used a tennis court.
Include in your output the name of the court, and the name of the member
formatted as a single column. Ensure no duplicate data, and order by
the member name. */

SELECT DISTINCT(CONCAT(f.name, ' ',m.firstname, ' ',m.surname)) as record
FROM Facilities as f
INNER JOIN Bookings as b
ON f.facid = b.facid
INNER JOIN Members as m
ON b.memid = m.memid
WHERE 
	(f.name LIKE 'Tennis%')
ORDER BY m.firstname, m.surname, f.name;



/* Q8: Produce a list of bookings on the day of 2012-09-14 which
will cost the member (or guest) more than $30. Remember that guests have
different costs to members (the listed costs are per half-hour 'slot'), and
the guest user's ID is always 0. Include in your output the name of the
facility, the name of the member formatted as a single column, and the cost.
Order by descending cost, and do not use any subqueries. */

SELECT Facilities.name as "Facilities Name", 
	CONCAT(Members.firstname, ' ',Members.surname) as Name, 
    CASE
        WHEN Members.memid = 0 THEN Facilities.guestcost * Bookings.slots
        ELSE Facilities.membercost * Bookings.slots END AS COST
FROM Bookings
INNER JOIN Members
on Bookings.memid = Members.memid
INNER JOIN Facilities
on Bookings.facid = Facilities.facid
WHERE 
	(Bookings.starttime > '2012-09-14 00:00:00') 
	AND 
    (Bookings.starttime < '2012-09-15 00:00:00')
    AND 
    ( (Members.memid = 0) OR (Members.memid != 0))
	AND 
    ( 
       	Members.memid = 0 and (Facilities.guestcost * Bookings.slots) > 30 
         OR 
         Members.memid != 0 and (Facilities.membercost * Bookings.slots) > 30
	)
ORDER BY COST desc;
    

/* Q9: This time, produce the same result as in Q8, but using a subquery. */

SELECT * FROM 
(SELECT Facilities.name as "Facilities Name", 
	CONCAT(Members.firstname, ' ',Members.surname) as Name, 
    CASE
        WHEN Members.memid = 0 THEN Facilities.guestcost * Bookings.slots
        ELSE Facilities.membercost * Bookings.slots END AS COST
FROM Bookings
INNER JOIN Members
on Bookings.memid = Members.memid
INNER JOIN Facilities
on Bookings.facid = Facilities.facid
WHERE 
	(Bookings.starttime > '2012-09-14 00:00:00') 
	AND 
    (Bookings.starttime < '2012-09-15 00:00:00')
) AS BookingCosts
where BookingCosts.COST > 30
ORDER BY BookingCosts.COST desc;
    

/* PART 2: SQLite

Export the country club data from PHPMyAdmin, and connect to a local SQLite instance from Jupyter notebook 
for the following questions.  

QUESTIONS:
/* Q10: Produce a list of facilities with a total revenue less than 1000.
The output of facility name and total revenue, sorted by revenue. Remember
that there's a different cost for guests and members! */
    query = """

            SELECT (BookingCosts.COST - BookingCosts.monthlymaintenance) as Total_Revenue FROM 
            (SELECT Facilities.name as "Facilities Name", 
            	CONCAT(Members.firstname, ' ',Members.surname) as Name, 
                CASE
                    WHEN Members.memid = 0 THEN Facilities.guestcost * Bookings.slots
                    ELSE Facilities.membercost * Bookings.slots END AS COST,
                Facilities.MonthlyMaintenance
            FROM Bookings
            INNER JOIN Members
            on Bookings.memid = Members.memid
            INNER JOIN Facilities
            on Bookings.facid = Facilities.facid 
            ) AS BookingCosts
            where (BookingCosts.COST - BookingCosts.monthlymaintenance) < 1000
            ORDER BY Total_Revenue desc;
"""


/* Q11: Produce a report of members and who recommended them in alphabetic surname,firstname order */
    query = """
            Select 
                concat(members2.firstname, ' ',members2.surname) as Member,
                concat(members1.firstname, ' ',members1.surname) as Referred_By
            From 
            	Members as members1, 
                Members as members2
            WHERE members1.memid = members2.recommendedby
            AND members1.memid != members2.memid
            AND members1.memid != 0
            AND members2.memid != 0
            ORDER BY members1.firstname asc;            
"""

/* Q12: Find the facilities with their usage by member, but not guests */
    
    query = """
    SELECT Facilities.name, COUNT(slots) * .5 as "Hours Booked By Members"
    FROM Bookings
    JOIN Facilities 
    ON Bookings.facid = Facilities.facid
    WHERE Bookings.memid != 0
    GROUP BY Facilities.name
    Order By COUNT(slots) desc;      
    """

/* Q13: Find the facilities usage by month, but not guests */

query = """
SELECT Facilities.name, EXTRACT(Month FROM starttime) as Month, COUNT(slots) as HoursBooked
FROM Bookings
JOIN Facilities 
ON Bookings.facid = Facilities.facid
WHERE Bookings.memid != 0
GROUP BY Facilities.name, MONTH
ORDER BY name desc;
"""