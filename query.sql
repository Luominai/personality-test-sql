INSERT INTO users(user_name) VALUES("Kevin");
INSERT INTO users(user_name) VALUES("Michael");
INSERT INTO users(user_name) VALUES("Ashley");
INSERT INTO users(user_name) VALUES("Jessie");
INSERT INTO users(user_name) VALUES("Ryan");
INSERT INTO users(user_name) VALUES("Helen");
INSERT INTO users(user_name) VALUES("Matthew");
INSERT INTO users(user_name) VALUES("Stephanie");
INSERT INTO users(user_name) VALUES("Jason");
INSERT INTO users(user_name) VALUES("Professor Yoomin Song");

CALL add_entry("truity_big_five", 1, '2026-05-18', "(77, 19, 31, 65, 75)");
CALL add_entry("truity_big_five", 2, '2026-05-18', "(94, 33, 73, 35, 79)");
CALL add_entry("truity_big_five", 3, '2026-05-18', "(71, 38, 35, 77, 77)");
CALL add_entry("truity_big_five", 4, '2025-12-26', "(73, 54, 71, 48, 44)");
CALL add_entry("truity_big_five", 5, '2025-12-26', "(56, 27, 48, 50, 90)");
CALL add_entry("truity_big_five", 6, '2025-12-26', "(73, 52, 4, 67, 67)");
CALL add_entry("truity_big_five", 1, '2025-12-26', "(77, 21, 31, 62.5, 62.5)");
CALL add_entry("truity_big_five", 7, '2025-12-26', "(44, 56, 40, 58, 71)");
CALL add_entry("truity_big_five", 8, '2025-12-26', "(87.5, 50, 46, 71, 21)");
CALL add_entry("truity_big_five", 3, '2025-12-26', "(65, 27, 25, 85, 75)");
CALL add_entry("buzzfeed_mlp_rainbow_food", 1, '2026-04-15', '("Rainbow Dash")');
CALL add_entry("buzzfeed_mlp_rainbow_food", 9, '2026-04-15', '("Rarity")');
CALL add_entry("buzzfeed_mlp_rainbow_food", 3, '2026-05-18', '("Pinkie Pie")');
CALL add_entry("buzzfeed_mlp_rainbow_food", 2, '2026-05-24', '("Pinkie Pie")');
CALL add_entry("buzzfeed_mlp_rainbow_food", 8, '2026-05-24', '("Pinkie Pie")');
CALL add_entry("buzzfeed_mlp_rainbow_food", 5, '2026-05-24', '("Fluttershy")');
CALL add_entry("buzzfeed_mlp_rainbow_food", 9, '2026-05-24', '("Twilight Sparkle")');
CALL add_entry("jupiter_34_mbti", 8, '2025-10-19', '("ISFJ", 25), ("ISTP", 22), ("ISFP", 17), ("INFP", 10), ("INTP", 9)');
CALL add_entry("jupiter_34_mbti", 5, '2025-10-19', '("ESTP", 39), ("ESFJ", 15), ("ISTJ", 14), ("ESTJ", 12), ("ISFJ", 9)');
CALL add_entry("jupiter_34_mbti", 1, '2025-10-19', '("INFP", 34), ("INTP", 14), ("INFJ", 10), ("INTJ", 10), ("ENFP", 7)');
CALL add_entry("jupiter_34_mbti", 3, '2025-10-19', '("INFP", 40), ("INTP", 23), ("ENTP", 6), ("INTJ", 5), ("ISTP", 5)');
CALL add_entry("jupiter_34_mbti", 6, '2025-10-19', '("INFJ", 25), ("ISFJ", 19), ("ENFJ", 16), ("ISFP", 8), ("INTJ", 7)');
CALL add_entry("jupiter_34_mbti", 4, '2025-10-19', '("ESTJ", 51), ("ENTJ", 14), ("ESFJ", 7), ("ESTP", 7), ("ISTJ", 6)');
CALL add_entry("jupiter_34_mbti", 2, '2025-10-19', '("ENTP", 87), ("ENFP", 3), ("ENTJ", 3), ("INTP", 3), ("ESTP", 1)');
CALL add_entry("jupiter_34_mbti", 1, '2026-03-21', '("INFP", 74), ("INFJ", 7), ("INTP", 6), ("ISFP", 6), ("ENFP", 5)');
CALL add_entry("jupiter_34_mbti", 5, '2026-03-21', '("ISTP", 60), ("ISFP", 11), ("ISTJ", 9), ("ESTP", 6), ("ISFJ", 4)');
CALL add_entry("jupiter_34_mbti", 2, '2026-03-21', '("ENTP", 99), ("ENFJ", 0), ("ENFP", 0), ("ENTJ", 0), ("ESFJ", 0)');
CALL add_entry("jupiter_34_mbti", 3, '2026-05-24', '("INFP", 40), ("INFJ", 16), ("ISFP", 16), ("INTP", 9), ("ISTP", 5)');

-- SELECT * FROM entries NATURAL JOIN buzzfeed_mlp_rainbow_food;
-- SELECT * FROM entries NATURAL JOIN truity_big_five;
-- SELECT * FROM entries NATURAL JOIN jupiter_34_mbti;


-- When was the last time everyone took the mbti test? 
SELECT users.user_id, user_name, most_recent_date FROM users LEFT JOIN (
	SELECT user_id, max(date_taken) AS most_recent_date 
    FROM entries WHERE test_id = 3 
    GROUP BY user_id
) AS most_recent_dates
ON users.user_id = most_recent_dates.user_id; 


-- What was the most dominant personality on everyone's most recent mbti test?
WITH 
	-- get the date of the last time each person took the mbti test 
	a AS (
		SELECT user_id, max(date_taken) AS date_taken
		FROM entries NATURAL JOIN jupiter_34_mbti 
		GROUP BY user_id
	),
    -- select each user's mbti entries that happened on the date they last took the test
    b AS (
		SELECT * 
        FROM entries NATURAL JOIN jupiter_34_mbti
		WHERE entries.date_taken = (SELECT a.date_taken FROM a WHERE a.user_id = entries.user_id)
    ),
	-- select the percent of each user's most dominant personality (selects multiple if there is a tie)
    c AS (
		SELECT user_id, max(percent) as max_percent
        FROM b
        GROUP BY b.user_id
    )
-- select the title(s) corresponding to each user's biggest percent
SELECT * 
FROM b
WHERE b.percent = (SELECT c.max_percent FROM c WHERE c.user_id = b.user_id);


-- Which users have not taken which tests?
WITH 
	-- get all test ids
	a AS (
		SELECT test_id FROM tests
	),
    -- get all user ids
	b AS (
		SELECT user_id FROM users
	),
    -- cartesian product of test ids and user ids
    c AS (
		SELECT * FROM a CROSS JOIN b
    ),
    -- get all distinct (user_id, test_id) combos currently in entries
    d AS (
		SELECT DISTINCT user_id, test_id FROM entries
    ),
    -- figure out which tuples in the cartesian product are not in entries
    e AS (
		SELECT * FROM c WHERE (c.user_id, c.test_id) NOT IN (SELECT * FROM d)
    )
-- join the missing tuples to the users and tests tables, then project the names of the users and tests 
SELECT user_id, user_name, test_id, test_name 
FROM e NATURAL JOIN users NATURAL JOIN tests;


-- What is the average big five result for all people who are considered introverted according to the mbti?
WITH 
	-- get the date of the last time each person took the mbti test 
	a AS (
		SELECT user_id, max(date_taken) AS date_taken
		FROM entries NATURAL JOIN jupiter_34_mbti 
		GROUP BY user_id
	),
    -- select each user's mbti entries that happened on the date they last took the test
    b AS (
		SELECT * 
        FROM entries NATURAL JOIN jupiter_34_mbti
		WHERE entries.date_taken = (SELECT a.date_taken FROM a WHERE a.user_id = entries.user_id)
    ),
	-- select the percent of each user's most dominant personality (selects multiple if there is a tie)
    c AS (
		SELECT user_id, max(percent) as max_percent
        FROM b
        GROUP BY b.user_id
    ),
	-- select the users whose most dominant mbti personalities begin with I (meaning introverted)
    d AS (
		SELECT DISTINCT user_id, user_name 
		FROM b
		WHERE b.percent = (SELECT c.max_percent FROM c WHERE c.user_id = b.user_id) AND b.title LIKE 'I%'
    ),
	-- select the users whose most dominant mbti personalities begin with E (meaning extroverted)
    e AS (
		SELECT DISTINCT user_id, user_name 
		FROM b
		WHERE b.percent = (SELECT c.max_percent FROM c WHERE c.user_id = b.user_id) AND b.title LIKE 'E%'
    ),
    -- select all entries from introverted users on the big five test
    f AS (
		SELECT * FROM d NATURAL JOIN (SELECT * FROM entries NATURAL JOIN truity_big_five) as t
        WHERE test_id = 1
    ),
    -- select all entries from extroverted users on the big five test
    g AS (
		SELECT * FROM e NATURAL JOIN (SELECT * FROM entries NATURAL JOIN truity_big_five) as t
        WHERE test_id = 1
    )
SELECT * FROM (
	SELECT AVG(openness), AVG(conscientiousness), AVG(extraversion), AVG(agreeableness), AVG(neuroticism), COUNT(*) FROM f
) AS introverted_avg
UNION ALL (
	SELECT AVG(openness), AVG(conscientiousness), AVG(extraversion), AVG(agreeableness), AVG(neuroticism), COUNT(*) FROM g
);


-- What mbti personalities do users who got Pinkie Pie have?
WITH 
	-- get the date of the last time each person took the mbti test 
	a AS (
		SELECT user_id, max(date_taken) AS date_taken
		FROM entries NATURAL JOIN jupiter_34_mbti 
		GROUP BY user_id
	),
    -- select each user's mbti entries that happened on the date they last took the test
    b AS (
		SELECT * 
        FROM entries NATURAL JOIN jupiter_34_mbti
		WHERE entries.date_taken = (SELECT a.date_taken FROM a WHERE a.user_id = entries.user_id)
    ),
	-- select the percent of each user's most dominant personality (selects multiple if there is a tie)
    c AS (
		SELECT user_id, max(percent) as max_percent
        FROM b
        GROUP BY b.user_id
    ),
    -- select the title(s) corresponding to each user's biggest percent
    d AS (
		SELECT * 
		FROM b
		WHERE b.percent = (SELECT c.max_percent FROM c WHERE c.user_id = b.user_id)
	),
	-- get the date of the last time each person took the mlp test 
	e AS (
		SELECT user_id, max(date_taken) AS date_taken
		FROM entries NATURAL JOIN buzzfeed_mlp_rainbow_food 
		GROUP BY user_id
	),
    -- select each user who got pinkie pie the last time they took the test
    f AS (
		SELECT * 
        FROM entries NATURAL JOIN buzzfeed_mlp_rainbow_food
		WHERE entries.date_taken = (SELECT e.date_taken FROM e WHERE e.user_id = entries.user_id) 
        AND buzzfeed_mlp_rainbow_food.title = "Pinkie Pie"
    )
SELECT d.user_id, d.user_name, d.title FROM d JOIN f ON d.user_id = f.user_id;


-- How has a user's mbti score changed over time?
WITH 
    -- select all mbti entries corresponding to a single user
    a AS (
		SELECT * 
        FROM entries NATURAL JOIN jupiter_34_mbti
		WHERE entries.user_id = 2
    ),
	-- select the percent of each user's most dominant personality at each date
    b AS (
		SELECT date_taken, max(percent) as max_percent
        FROM a
        GROUP BY a.date_taken
    ),
    -- select the title(s) corresponding to each user's biggest percent
    c AS (
		SELECT * 
		FROM a
		WHERE a.percent = (SELECT b.max_percent FROM b WHERE b.date_taken = a.date_taken)
	)
SELECT user_id, user_name, title, percent, date_taken FROM c
ORDER BY date_taken DESC;


SELECT * FROM entries NATURAL JOIN buzzfeed_mlp_rainbow_food;
SELECT * FROM entries NATURAL JOIN jupiter_34_mbti;
SELECT * FROM entries NATURAL JOIN truity_big_five;