-- Blog Database Schema Creation Script

-- Create the database
USE master;
GO

IF EXISTS(SELECT * FROM sys.databases WHERE name = 'BlogDB')
BEGIN
    ALTER DATABASE BlogDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BlogDB;
END
GO

CREATE DATABASE BlogDB;
GO

USE BlogDB;
GO

-- Create Users table
CREATE TABLE Users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    last_login DATETIME NULL,
    is_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT CHK_Email CHECK (email LIKE '%@%.%')
);

-- Create Categories table
CREATE TABLE Categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE()
);

-- Create Posts table
CREATE TABLE Posts (
    post_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    author_id INT NOT NULL,
    category_id INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    views_count INT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Posts_Users FOREIGN KEY (author_id) 
        REFERENCES Users(user_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE,
    CONSTRAINT FK_Posts_Categories FOREIGN KEY (category_id)
        REFERENCES Categories(category_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE,
    CONSTRAINT CHK_PostStatus CHECK (status IN ('draft', 'published', 'archived'))
);

-- Create Comments table
CREATE TABLE Comments (
    comment_id INT IDENTITY(1,1) PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    is_approved BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Comments_Posts FOREIGN KEY (post_id)
        REFERENCES Posts(post_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT FK_Comments_Users FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);

-- Create Tags table
CREATE TABLE Tags (
    tag_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    created_at DATETIME NOT NULL DEFAULT GETDATE()
);

-- Create PostTags junction table
CREATE TABLE PostTags (
    post_id INT NOT NULL,
    tag_id INT NOT NULL,
    CONSTRAINT PK_PostTags PRIMARY KEY (post_id, tag_id),
    CONSTRAINT FK_PostTags_Posts FOREIGN KEY (post_id)
        REFERENCES Posts(post_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT FK_PostTags_Tags FOREIGN KEY (tag_id)
        REFERENCES Tags(tag_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Create non-clustered indexes for better query performance
CREATE NONCLUSTERED INDEX IX_Posts_AuthorId ON Posts(author_id);
CREATE NONCLUSTERED INDEX IX_Posts_CategoryId ON Posts(category_id);
CREATE NONCLUSTERED INDEX IX_Comments_PostId ON Comments(post_id);
CREATE NONCLUSTERED INDEX IX_Comments_UserId ON Comments(user_id);
CREATE NONCLUSTERED INDEX IX_Posts_CreatedAt ON Posts(created_at DESC);
CREATE NONCLUSTERED INDEX IX_Comments_CreatedAt ON Comments(created_at DESC);

-- Insert sample data to verify integrity

-- Insert Users
INSERT INTO Users (username, email, password_hash, created_at, last_login, is_active)
VALUES 
    ('john_doe', 'john@example.com', 'hash123', GETDATE(), GETDATE(), 1),
    ('jane_smith', 'jane@example.com', 'hash456', GETDATE(), GETDATE(), 1),
    ('admin_user', 'admin@example.com', 'hash789', GETDATE(), GETDATE(), 1);

-- Insert Categories
INSERT INTO Categories (name, description)
VALUES 
    ('Technology', 'Posts about technology and software development'),
    ('Lifestyle', 'Posts about daily life and experiences'),
    ('Travel', 'Travel experiences and tips');

-- Insert Tags
INSERT INTO Tags (name)
VALUES 
    ('coding'),
    ('web-dev'),
    ('sql'),
    ('travel-tips'),
    ('food');

-- Insert Posts
INSERT INTO Posts (title, content, author_id, category_id, status, created_at)
VALUES 
    ('Getting Started with SQL', 'Content about SQL basics...', 1, 1, 'published', GETDATE()),
    ('My Travel Story', 'Amazing travel experience...', 2, 3, 'published', GETDATE()),
    ('Tech News', 'Latest in technology...', 3, 1, 'draft', GETDATE());

-- Insert Comments
INSERT INTO Comments (post_id, user_id, content, is_approved)
VALUES 
    (1, 2, 'Great article about SQL!', 1),
    (1, 3, 'Very helpful tutorial', 1),
    (2, 1, 'Amazing travel story!', 1);

-- Insert PostTags
INSERT INTO PostTags (post_id, tag_id)
VALUES 
    (1, 1), -- coding tag for SQL post
    (1, 3), -- sql tag for SQL post
    (2, 4); -- travel-tips for travel post

-- Verify data integrity with a few SELECT statements
SELECT * FROM Users;
SELECT * FROM Categories;
SELECT * FROM Posts;
SELECT * FROM Comments;
SELECT * FROM Tags;
SELECT * FROM PostTags;

-- Test some relationships
SELECT p.title, u.username as author, c.name as category
FROM Posts p
JOIN Users u ON p.author_id = u.user_id
JOIN Categories c ON p.category_id = c.category_id;

SELECT p.title, t.name as tag
FROM Posts p
JOIN PostTags pt ON p.post_id = pt.post_id
JOIN Tags t ON pt.tag_id = t.tag_id;

SELECT p.title, c.content as comment, u.username as commenter
FROM Posts p
JOIN Comments c ON p.post_id = c.post_id
JOIN Users u ON c.user_id = u.user_id;
