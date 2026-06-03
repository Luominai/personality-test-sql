DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS tests;
DROP TABLE IF EXISTS results;
DROP TABLE IF EXISTS truity_big_five;
DROP TABLE IF EXISTS buzzfeed_mlp_rainbow_food;
DROP TABLE IF EXISTS jupiter_34_mbti;


CREATE TABLE IF NOT EXISTS users(
	user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(50) NOT NULL
);
CREATE TABLE IF NOT EXISTS tests(
	test_id INT PRIMARY KEY AUTO_INCREMENT,
    test_name VARCHAR(50) NOT NULL
);
CREATE TABLE IF NOT EXISTS results(
	result_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    test_id INT NOT NULL,
    date_taken DATE 
);
CREATE TABLE IF NOT EXISTS truity_big_five(
	result_id INT PRIMARY KEY,
    openness FLOAT NOT NULL CHECK (openness <= 100),
    conscientiousness FLOAT NOT NULL CHECK (conscientiousness <= 100),
    extraversion FLOAT NOT NULL CHECK (extraversion <= 100),
    agreeableness FLOAT NOT NULL CHECK (agreeableness <= 100),
    neuroticism FLOAT NOT NULL CHECK (neuroticism <= 100)
);
CREATE TABLE IF NOT EXISTS buzzfeed_mlp_rainbow_food(
	result_id INT PRIMARY KEY,
    title VARCHAR(20) NOT NULL CHECK (
		title = "Pinkie Pie" OR 
        title = "Fluttershy" OR 
        title = "Rarity" OR
        title = "Rainbow Dash" OR
        title = "Twilight Sparkle" OR
        title = "Applejack"
	)
);
CREATE TABLE IF NOT EXISTS jupiter_34_mbti(
	result_id INT,
    title VARCHAR(4) NOT NULL CHECK (
		title = "INTJ" OR title = "INTP" OR title = "ENTJ" OR title = "ENTP" OR
        title = "INFJ" OR title = "INFP" OR title = "ENFJ" OR title = "ENFP" OR
        title = "ISTJ" OR title = "ISFJ" OR title = "ESTJ" OR title = "ESFJ" OR
        title = "ISTP" OR title = "ISFP" OR title = "ESTP" OR title = "ESFP"
    ),
    percent FLOAT NOT NULL CHECK (percent <= 100)
);


DROP PROCEDURE IF EXISTS add_result;
DROP PROCEDURE IF EXISTS add_entry;


DELIMITER //
CREATE PROCEDURE add_result (
	IN p_user_id INT,
    IN p_test_name VARCHAR(50),
    IN p_date DATE,
    OUT result_id INT
)
BEGIN
    INSERT INTO results(user_id, test_id, date_taken) VALUES(
		p_user_id, 
        (SELECT test_id FROM tests WHERE test_name = p_test_name),
        p_date
	);
    SELECT LAST_INSERT_ID() INTO result_id;
END //
CREATE PROCEDURE add_entry(
	IN p_table_name VARCHAR(50),
    IN p_user_id INT,
    IN p_date DATE,
    IN p_values TEXT
)
BEGIN
	CALL add_result(p_user_id, p_table_name, p_date, @result_id);
	SET @table_to_insert_into = p_table_name;
	SET @values_to_insert = p_values;
    SET @values_to_insert = REPLACE(
		@values_to_insert, '(', 
        CONCAT('(', @result_id, ',')
	);
    SET @s = CONCAT("INSERT INTO ", @table_to_insert_into, " VALUES ", @values_to_insert);
    PREPARE insert_entry FROM @s;
    EXECUTE insert_entry;
    DEALLOCATE PREPARE insert_entry;
END //
DELIMITER ;


INSERT INTO tests(test_name) VALUES("truity_big_five");
INSERT INTO tests(test_name) VALUES("buzzfeed_mlp_rainbow_food");
INSERT INTO tests(test_name) VALUES("jupiter_34_mbti");


DROP VIEW entries;
CREATE VIEW entries AS SELECT * FROM users NATURAL JOIN results NATURAL JOIN tests;