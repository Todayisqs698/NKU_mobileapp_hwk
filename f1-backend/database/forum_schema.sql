-- F1 Forum: post + comment tables
USE f1_race_control;

CREATE TABLE IF NOT EXISTS post (
    post_id      INT(11) AUTO_INCREMENT PRIMARY KEY,
    post_title   VARCHAR(255) NOT NULL,
    post_content TEXT         NOT NULL,
    user_id      INT(11)      NOT NULL,
    post_date    DATE         DEFAULT NULL,
    CONSTRAINT fk_post_user FOREIGN KEY (user_id)
        REFERENCES user(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS comment (
    comment_id      INT(11) AUTO_INCREMENT PRIMARY KEY,
    comment_content TEXT    NOT NULL,
    user_id         INT(11) NOT NULL,
    post_id         INT(11) NOT NULL,
    comment_date    DATE    DEFAULT NULL,
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id)
        REFERENCES user(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_post FOREIGN KEY (post_id)
        REFERENCES post(post_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
