create database SocialNetwork ;
use SocialNetwork ;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);


CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status ENUM('pending','accepted','rejected') DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ,
    CHECK (user_id != friend_id)
);


CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) 
);


INSERT INTO users(username, password, email)
VALUES 
('DuongSo', 'pass123', 'Gnoudmal@example.com'),
('AnhTC', 'pass123', 'anhtc@example.com'),
('carol', 'pass123', 'carol@example.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Nộp bài đi các em!'),
(2, 'Nhớ meeting nhé!'),
(3, 'Hôm nay chúng ta học bài 12!');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Thầy Dương chất quá!'),
(2, 3, 'Thầy ơi còn cứu được không ạ!'),
(3, 1, 'Thầy ơi, meeting nhưng quên gửi link ạ :(((.');

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted');

CREATE VIEW vw_UserInfo AS
	SELECT user_id, username, email, created_at
    FROM Users;
    
SELECT * FROM vw_UserInfo;

CREATE VIEW vw_PostStatistics AS
	SELECT p.post_id, p.content, u.username,
		   COALESCE(l.total_likes, 0) AS total_likes,
		   COALESCE(c.total_comments, 0) AS total_comments
	FROM Posts p
    
    JOIN Users u ON u.user_id = u.user_id
    
    LEFT JOIN (
		SELECT post_id, COUNT(*) AS total_likes
        FROM Likes 
        GROUP BY post_id
    ) l ON p.post_id = l.post_id
    
    LEFT JOIN (
		SELECT post_id, COUNT(*) AS total_comments
        FROM Comments
        GROUP BY post_id
    ) c ON p.post_id = c.post_id;
    
    SELECT * FROM vw_PostStatistics;
    
    DELIMITER //

CREATE PROCEDURE sp_AddUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email da duoc su dung';
    ELSE
        INSERT INTO users(username, password, email)
        VALUES(p_username, p_password, p_email);
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_CreatePost(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT new_post_id INT
)
BEGIN
    INSERT INTO posts(user_id, content)
    VALUES(p_user_id, p_content);

    SET new_post_id = LAST_INSERT_ID();
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_GetFriends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u 
        ON (u.user_id = f.friend_id AND f.user_id = p_user_id)
        OR (u.user_id = f.user_id AND f.friend_id = p_user_id)
    WHERE f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;