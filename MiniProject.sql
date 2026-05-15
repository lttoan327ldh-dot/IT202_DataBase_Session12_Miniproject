DROP DATABASE IF EXISTS SocialNetworkDB;
CREATE DATABASE SocialNetworkDB;
USE SocialNetworkDB;

-- ==========================================================
-- 1. KHỞI TẠO BẢNG 
-- ==========================================================

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20) CHECK (status IN ('pending', 'accepted')),
    PRIMARY KEY (user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CHECK (user_id != friend_id) 
);

CREATE TABLE likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id), 
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

CREATE INDEX idx_posts_created_at ON posts(created_at);

INSERT INTO users (username, password, email) VALUES
('tuananh99', '123456', 'tuananh99@gmail.com'),
('hoangmai_95', 'matkhau123', 'hoangmai95@gmail.com'),
('duykhanh_it', '123456789', 'duykhanh_it@gmail.com');

INSERT INTO posts (user_id, content) VALUES
(1, 'Xin chao moi nguoi! Hom nay troi dep qua.'),
(2, 'Dang lam do an database.'),
(1, 'Cuoi tuan di ca phe khong anh em?');

INSERT INTO comments (post_id, user_id, content) VALUES
(1, 2, 'Chao ban nhe!'),
(2, 3, 'Co can giup mot tay khong?');

INSERT INTO likes (user_id, post_id) VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO friends (user_id, friend_id, status) VALUES
(1, 2, 'accepted'),
(2, 3, 'pending'),
(1, 3, 'accepted');



CREATE OR REPLACE VIEW view_user_info AS
SELECT user_id, username, email, created_at
FROM users;

CREATE OR REPLACE VIEW view_post_statistics AS
SELECT 
    p.post_id, p.content, u.username,
    COUNT( l.user_id) AS total_likes,
    COUNT( c.comment_id) AS total_comments
FROM posts p
JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
WHERE p.is_deleted = FALSE
GROUP BY p.post_id, p.content, u.username
;




DELIMITER //

CREATE PROCEDURE sp_add_user(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100),
    OUT p_message VARCHAR(255)
)
BEGIN
    IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SET p_message = 'Error: Email da duoc su dung';
    ELSE
        INSERT INTO users (username, password, email) 
        VALUES (p_username, p_password, p_email);
        SET p_message = 'Success: Dang ky thanh cong';
    END IF;
END //


CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN
    INSERT INTO posts (user_id, content) 
    VALUES (p_user_id, p_content);
    
    SET p_new_post_id = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_get_friends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u ON (f.friend_id = u.user_id OR f.user_id = u.user_id)
    WHERE (f.user_id = p_user_id OR f.friend_id = p_user_id)
      AND u.user_id != p_user_id
      AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;




CALL sp_add_user('toan_it', 'matkhau123', 'toan@gmail.com', @ket_qua_1);

SELECT @ket_qua_1 AS ThongBao_KichBan1;

CALL sp_add_user('nguoilalyt', 'pass456', 'toan@gmail.com', @ket_qua_2);

SELECT @ket_qua_2 AS ThongBao_KichBan2;

SELECT * FROM users;