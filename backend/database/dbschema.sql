
create database gia_school;
use gia_school;


DROP TABLE IF EXISTS class_admins;
CREATE TABLE class_admins(
    admin_id int NOT NULL AUTO_INCREMENT,
  admin_mobile decimal(10,0) DEFAULT NULL,
  admin_name varchar(50) DEFAULT NULL,
  is_super_admin tinyint(1) DEFAULT '0',
  email varchar(50) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  PRIMARY KEY (admin_id)
);

CREATE TABLE otp (
	id INT NOT NULL AUTO_INCREMENT,
	mobile VARCHAR(50) NOT NULL,
	vid VARCHAR(10) NOT NULL,
	created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	PRIMARY KEY (id)
);

DROP TABLE IF EXISTS class_users;
CREATE TABLE class_users (
	  user_id int NOT NULL AUTO_INCREMENT,
  user_mobile decimal(10,0) DEFAULT NULL,
  user_name varchar(50) DEFAULT NULL,
  is_verified tinyint(1) DEFAULT '1',
  email varchar(50) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  dob timestamp NULL DEFAULT NULL,
  course_of_study varchar(100) DEFAULT NULL,
  profile_image varchar(255) DEFAULT NULL,
  PRIMARY KEY (user_id)
);

DROP TABLE IF EXISTS boards;
CREATE TABLE boards (
	board_id int NOT NULL AUTO_INCREMENT,
  board_name varchar(50) DEFAULT NULL,
   free_course boolean default false,
  created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  image_url varchar(255) DEFAULT NULL,
  PRIMARY KEY (board_id)
);

DROP TABLE IF EXISTS class;
CREATE TABLE class (
	class_id INT NOT NULL AUTO_INCREMENT,
     class_name varchar(50) DEFAULT NULL,
    class_created_by varchar(50) DEFAULT NULL,
	board_id int DEFAULT NULL,
  free_course boolean default false,
  price decimal(10,0) DEFAULT NULL,
	created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     image_url varchar(255) DEFAULT NULL,
    PRIMARY KEY (class_id),
	FOREIGN KEY (board_id) REFERENCES boards(board_id) ON DELETE CASCADE
);


DROP TABLE IF EXISTS subjects;
CREATE TABLE subjects (
	subject_id int NOT NULL AUTO_INCREMENT,
  subject_name varchar(50) DEFAULT NULL,
  subject_created_by varchar(50) DEFAULT NULL,
  created_date timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  price decimal(10,0) DEFAULT NULL,
  class_id int DEFAULT NULL,
  free_course boolean default false,
  image_url varchar(255) DEFAULT NULL,
  PRIMARY KEY (subject_id),

	FOREIGN KEY (class_id) REFERENCES class(class_id) ON DELETE CASCADE
);

DROP TABLE IF EXISTS sub_subjects;
CREATE TABLE sub_subjects (
	sub_subject_id int NOT NULL AUTO_INCREMENT,
    sub_subject_name varchar(50) DEFAULT NULL,
    sub_subject_created_by varchar(50) DEFAULT NULL,
    free_course boolean default false,
    subject_id int DEFAULT NULL,
    sub_created_date timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    price decimal(10,0) DEFAULT NULL,
    image_url varchar(255) DEFAULT NULL,
    PRIMARY KEY (sub_subject_id),
	FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

DROP TABLE IF EXISTS topics;
CREATE TABLE topics (
  topic_id int NOT NULL AUTO_INCREMENT,
  topic_name varchar(50) DEFAULT NULL,
  topic_created_by varchar(50) DEFAULT NULL,
  free_course boolean default false,
  chapter_id int DEFAULT NULL,
  qna json DEFAULT NULL,
  free_to_watch tinyint(1) DEFAULT '0',
  `description` varchar(255) DEFAULT NULL,
  created_date timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP, 
  video_url varchar(255) DEFAULT NULL,
  notes_url varchar(255) DEFAULT NULL,
  comments varchar(255) DEFAULT NULL,
  author varchar(50) DEFAULT NULL,
  `status` varchar(50) DEFAULT NULL,
  `language` varchar(20) DEFAULT NULL,
  image_url varchar(255) DEFAULT NULL,
    PRIMARY KEY (topic_id),
    FOREIGN KEY (chapter_id) REFERENCES chapters(chapter_id) ON DELETE CASCADE
);


DROP TABLE IF EXISTS about_subject;
CREATE TABLE about_subject (
  id int NOT NULL AUTO_INCREMENT,
  video_url varchar(255) DEFAULT NULL,
  notes_url varchar(255) DEFAULT NULL,
  comments varchar(255) DEFAULT NULL,
  author varchar(50) DEFAULT NULL,
  `status` varchar(50) DEFAULT NULL,
  `language` varchar(20) DEFAULT NULL,
  topic_id int DEFAULT NULL,
  created_date timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by varchar(50) DEFAULT NULL,
  image_url varchar(255) DEFAULT NULL,
  sub_subject_id int DEFAULT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (topic_id) REFERENCES topics(topic_id) ON DELETE CASCADE
);


DROP TABLE IF EXISTS chapters;
CREATE TABLE chapters (
    chapter_id INT NOT NULL AUTO_INCREMENT,
    chapter_name VARCHAR(50),
    chapter_created_by VARCHAR(50),
    serial_no VARCHAR(10),
    sub_subject_id INT DEFAULT NULL,
    subject_id INT DEFAULT NULL,
    description VARCHAR(255),
    created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (chapter_id),
    image_url VARCHAR(255),
    FOREIGN KEY (sub_subject_id) REFERENCES sub_subjects(sub_subject_id) ON DELETE SET NULL,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE SET NULL 
);


DROP TABLE IF EXISTS users_class_purchased;
CREATE TABLE users_class_purchased(
	purchase_id int NOT NULL AUTO_INCREMENT,
    user_id int DEFAULT NULL,
    class_id int DEFAULT NULL,
    is_active tinyint(1) DEFAULT '0',
	PRIMARY KEY (purchase_id),
	FOREIGN KEY (user_id) REFERENCES class_users(user_id) ON DELETE CASCADE,
	FOREIGN KEY (class_id) REFERENCES class (class_id) ON DELETE CASCADE
);


CREATE OR REPLACE VIEW boards_with_classes AS 
SELECT 
    b.board_id,
    b.board_name,
    b.created_at AS board_created_at,               
    c.class_id,
    c.class_name,
    c.free_course,
    c.class_created_by,
    c.price AS class_price,
    c.created_at AS class_created_at,
    c.image_url AS class_image_url  
FROM 
    boards b
LEFT JOIN 
    class c ON b.board_id = c.board_id;



CREATE VIEW subjects_with_class_and_boards AS
SELECT 
    s.subject_id,
    s.subject_name,
    s.subject_created_by,
    s.created_date AS subject_created_date,
    s.free_course,
    s.price AS subject_price,
    s.image_url as subject_image_url,
    c.class_id,
    c.class_name,
    c.class_created_by,
    c.price AS class_price,
    c.created_at AS class_created_at,
    b.board_id,
    b.board_name,
    b.created_at AS board_created_at
FROM 
    subjects s
LEFT JOIN 
    class c ON s.class_id = c.class_id
LEFT JOIN 
    boards b ON c.board_id = b.board_id;



CREATE or replace  VIEW sub_subjects_with_subject_class_boards AS
SELECT 
    ss.sub_subject_id,
    ss.sub_subject_name,
    ss.sub_subject_created_by,
    ss.sub_created_date AS sub_subject_created_date,
    ss.price AS sub_subject_price,
    ss.free_course,
    ss.image_url as sub_subject_image_url,
    s.subject_id,
    s.subject_name,
    s.subject_created_by,
    s.created_date AS subject_created_date,
    s.price AS subject_price,
    c.class_id,
    c.class_name,
    c.class_created_by,
    c.price AS class_price,
    c.created_at AS class_created_at,
    b.board_id,
    b.board_name,
    b.created_at AS board_created_at
FROM 
    sub_subjects ss
LEFT JOIN 
    subjects s ON ss.subject_id = s.subject_id
LEFT JOIN 
    class c ON s.class_id = c.class_id
LEFT JOIN 
    boards b ON c.board_id = b.board_id;



CREATE VIEW about_subject_with_all_details AS
SELECT 
    ab.id AS about_subject_id,
    ab.video_url,
    ab.notes_url,
    ab.comments,
    ab.author,
    ab.status,
    ab.language,
    ab.created_date AS about_subject_created_date,
    ab.created_by AS about_subject_created_by,
    ss.sub_subject_id,
    ss.sub_subject_name,
    ss.sub_subject_created_by,
    ss.sub_created_date AS sub_subject_created_date,
    ss.price AS sub_subject_price,
    s.subject_id,
    s.subject_name,
    s.subject_created_by,
    s.created_date AS subject_created_date,
    s.price AS subject_price,
    c.class_id,
    c.class_name,
    c.class_created_by,
    c.price AS class_price,
    c.created_at AS class_created_at,
    b.board_id,
    b.board_name,
    b.created_at AS board_created_at
FROM 
    about_subject ab 
LEFT JOIN 
    sub_subjects ss ON ab.sub_subject_id = ss.sub_subject_id
LEFT JOIN 
    subjects s ON ss.subject_id = s.subject_id
LEFT JOIN 
    class c ON s.class_id = c.class_id
LEFT JOIN 
    boards b ON c.board_id = b.board_id;



  CREATE VIEW users_class_purchased_with_all_details AS
SELECT 
    ucp.purchase_id,
    ucp.user_id,
    ucp.class_id,
    ucp.is_active,
    c.class_name,
    c.class_created_by,
    c.price AS class_price,
    c.created_at AS class_created_at,
    b.board_id,
    b.board_name,
    b.created_at AS board_created_at,
    s.subject_id,
    s.subject_name,
    s.subject_created_by,
    s.created_date AS subject_created_date,
    s.price AS subject_price,
    ss.sub_subject_id,
    ss.sub_subject_name,
    ss.sub_subject_created_by,
    ss.sub_created_date AS sub_subject_created_date,
    ss.price AS sub_subject_price,
    ab.id AS about_subject_id,
    ab.video_url,
    ab.notes_url,
    ab.comments,
    ab.author,
    ab.status,
    ab.language,
    ab.created_date AS about_subject_created_date,
    ab.created_by AS about_subject_created_by
FROM 
    users_class_purchased ucp
LEFT JOIN 
    class c ON ucp.class_id = c.class_id
LEFT JOIN 
    boards b ON c.board_id = b.board_id
LEFT JOIN 
    subjects s ON c.class_id = s.class_id
LEFT JOIN 
    sub_subjects ss ON s.subject_id = ss.subject_id
LEFT JOIN 
    about_subject ab ON ss.sub_subject_id = ab.sub_subject_id;


CREATE OR REPLACE VIEW view_chapters AS
SELECT 
    ch.chapter_id,
    ch.chapter_name,
    ch.serial_no,
    ch.chapter_created_by,
    ch.description AS chapter_description,
    ch.created_date AS chapter_created_date,
    ch.image_url as chapter_image_url,
    subsub.sub_subject_id,
    subsub.sub_subject_name,
    subsub.sub_subject_created_by,
    sub.subject_id,
    sub.subject_name,
    sub.subject_created_by,
    cls.class_id,
    cls.class_name,
    cls.class_created_by,
    brd.board_id,
    brd.board_name
FROM chapters ch
LEFT JOIN sub_subjects subsub ON ch.sub_subject_id = subsub.sub_subject_id
LEFT JOIN subjects sub ON COALESCE(ch.subject_id, subsub.subject_id) = sub.subject_id
LEFT JOIN class cls ON sub.class_id = cls.class_id
LEFT JOIN boards brd ON cls.board_id = brd.board_id;

CREATE OR REPLACE VIEW view_topics AS
SELECT 
    tp.topic_id,
    tp.topic_name,
    tp.topic_created_by,
    tp.qna,
    tp.free_to_watch,
    tp.free_course,  
    tp.description AS topic_description,
    tp.created_date AS topic_created_date,
    tp.video_url,
    tp.notes_url,
    tp.comments,
    tp.author,
    tp.status,
    tp.language,
    tp.image_url,
    ch.chapter_id,
    ch.chapter_name,
    ch.serial_no,
    ch.chapter_created_by,
    ch.description AS chapter_description,
    subsub.sub_subject_id,
    subsub.sub_subject_name,
    subsub.sub_subject_created_by,
    sub.subject_id,
    sub.subject_name,
    sub.subject_created_by,
    cls.class_id,
    cls.class_name,
    cls.class_created_by,
    brd.board_id,
    brd.board_name
FROM topics tp
INNER JOIN chapters ch ON tp.chapter_id = ch.chapter_id
LEFT JOIN sub_subjects subsub ON ch.sub_subject_id = subsub.sub_subject_id
LEFT JOIN subjects sub ON COALESCE(ch.subject_id, subsub.subject_id) = sub.subject_id
LEFT JOIN class cls ON sub.class_id = cls.class_id
LEFT JOIN boards brd ON cls.board_id = brd.board_id;



CREATE OR REPLACE VIEW view_about_subject AS
SELECT 
    ab.id AS about_subject_id,
    ab.video_url,
    ab.notes_url,
    ab.comments,
    ab.author,
    ab.status,
    ab.language,
    ab.created_date AS about_subject_created_date,
    ab.created_by AS about_subject_created_by,
    tp.topic_id,
    tp.topic_name,
    tp.free_to_watch,
    tp.description AS topic_description,
    ch.chapter_id,
    ch.chapter_name,
    ch.serial_no,
    ch.description AS chapter_description,
    subsub.sub_subject_id,
    subsub.sub_subject_name,
    sub.subject_id,
    sub.subject_name,
    cls.class_id,
    cls.class_name,
    brd.board_id,
    brd.board_name
FROM about_subject ab
INNER JOIN topics tp ON ab.topic_id = tp.topic_id
INNER JOIN chapters ch ON tp.chapter_id = ch.chapter_id
LEFT JOIN sub_subjects subsub ON ch.sub_subject_id = subsub.sub_subject_id
LEFT JOIN subjects sub ON COALESCE(ch.subject_id, subsub.subject_id) = sub.subject_id
LEFT JOIN class cls ON sub.class_id = cls.class_id
LEFT JOIN boards brd ON cls.board_id = brd.board_id;






DROP TABLE IF EXISTS qna;
CREATE TABLE qna (
question_id int NOT NULL AUTO_INCREMENT,
  user_id int DEFAULT NULL,
  topic_id int DEFAULT NULL,
  questionanswers json DEFAULT NULL,
  posted_date timestamp NULL DEFAULT NULL,
PRIMARY KEY (question_id),
FOREIGN KEY (user_id) REFERENCES class_users(user_id) ON DELETE CASCADE,
FOREIGN KEY (topic_id) REFERENCES topics(topic_id) ON DELETE CASCADE
);


DROP TABLE IF EXISTS classuser_favorites;
CREATE TABLE classuser_favorites (
   favorite_id int NOT NULL AUTO_INCREMENT,
   user_id int NOT NULL,
   subject_id int NOT NULL,
   added_at timestamp NULL DEFAULT CURRENT_TIMESTAMP,
   PRIMARY KEY (favorite_id),
   FOREIGN KEY (user_id) REFERENCES class_users(user_id) ON DELETE CASCADE,
   FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);


CREATE OR REPLACE VIEW qna_view AS
SELECT qna.question_id, qna.topic_id, qna.user_id, qna.posted_date, qna.questionanswers, class_users.user_name, topics.topic_name
 FROM qna INNER JOIN class_users ON class_users.user_id = qna.user_id 
 INNER JOIN topics ON topics.topic_id = qna.topic_id;


 DROP TABLE IF EXISTS cart_header;
 CREATE TABLE cart_header (
 cart_id int NOT NULL primary key,
  user_id int DEFAULT NULL,
  cart_amount decimal(10,0) DEFAULT NULL,
 created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (user_id) REFERENCES class_users(user_id) ON DELETE CASCADE
 );


DROP TABLE IF EXISTS cart_items;
 CREATE TABLE cart_items (
   item_id int NOT NULL AUTO_INCREMENT,
  cart_id int DEFAULT NULL,
  class_id int DEFAULT NULL,
  class_price decimal(10,0) DEFAULT NULL,
  PRIMARY KEY (item_id),
 FOREIGN KEY (cart_id) REFERENCES cart_header(cart_id) ON DELETE CASCADE
 );


DROP TABLE IF EXISTS payment_hsitory;
CREATE TABLE payment_hsitory (
     payment_id int NOT NULL AUTO_INCREMENT,
  user_id int DEFAULT NULL,
  payment_amount decimal(5,0) DEFAULT NULL,
  razorpay_trans_id varchar(255) DEFAULT NULL,
  payment_date timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  payment_status tinyint(1) DEFAULT NULL,
  PRIMARY KEY (payment_id),
    FOREIGN KEY (user_id) REFERENCES class_users (user_id) ON DELETE CASCADE
);


DROP TABLE IF EXISTS USER_CART;
CREATE TABLE USER_CART (
    cart_id INT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    subject_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (cart_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
    
);

CREATE OR REPLACE VIEW get_new_cart_id AS
SELECT IFNULL(MAX(cart_id) + 1, 1) AS new_cart_id
FROM cart_header;


CREATE OR REPLACE VIEW subjects_purchased_view AS
SELECT 
    sp.purchase_id,
    sp.user_id,
    sp.subject_id,
    s.subject_name,
    s.subject_created_by,
    s.created_date AS subject_created_date,
    s.price AS subject_price,
    s.image_url AS subject_image_url,
    c.class_id,
    c.class_name,
    c.class_created_by,
    c.price AS class_price,
    c.image_url AS class_image_url,
    b.board_id,
    b.board_name,
    b.image_url AS board_image_url,
    b.created_at AS board_created_date
FROM 
    subjects_purchased sp
INNER JOIN 
    subjects s ON sp.subject_id = s.subject_id
INNER JOIN 
    class c ON s.class_id = c.class_id
INNER JOIN 
    boards b ON c.board_id = b.board_id;


 DROP TABLE IF EXISTS testimonial;
    CREATE TABLE testimonial (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    -- designation VARCHAR(255) NOT NULL,
    image_url varchar(255) DEFAULT NULL,
    description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE enrolment_form (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact_no VARCHAR(15) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    college_name VARCHAR(150) NOT NULL,
    college_state VARCHAR(100),
    college_city VARCHAR(100),
    college_pincode VARCHAR(10),
    branch_course_name VARCHAR(150),
    passed_out_year YEAR,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE internship_details (
    id INT AUTO_INCREMENT PRIMARY KEY,
    enrolment_id INT NOT NULL,
    internship_title VARCHAR(150) NOT NULL,
    company_name VARCHAR(150) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    duration VARCHAR(50),
    stipend DECIMAL(10,2),
    certificate_issued BOOLEAN DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (enrolment_id) REFERENCES enrolment_form(id) ON DELETE CASCADE
);


DROP TABLE IF EXISTS college_form;
CREATE TABLE college_form(
 college_form_id int NOT NULL AUTO_INCREME
 mobile decimal(10,0) DEFAULT NULL,
 name varchar(50) DEFAULT NULL,
 College_name varchar(255) DEFAULT NULL,
 Message varchar(255) DEFAULT NULL,
 email varchar(50) DEFAULT NULL,
);
