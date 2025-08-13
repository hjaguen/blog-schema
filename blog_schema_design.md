# Blog Platform Database Schema Design

## Entity-Relationship Diagram

```mermaid
erDiagram
    Users ||--o{ Posts : creates
    Users ||--o{ Comments : writes
    Posts ||--o{ Comments : has
    Posts ||--o{ Post_Tags : has
    Tags ||--o{ Post_Tags : belongs_to

    Users {
        uuid id PK
        varchar(255) username UK
        varchar(255) email UK
        varchar(255) password_hash
        varchar(255) full_name
        text bio
        timestamp created_at
        timestamp updated_at
    }

    Posts {
        uuid id PK
        uuid user_id FK
        varchar(255) title
        text content
        varchar(100) status
        timestamp published_at
        timestamp created_at
        timestamp updated_at
    }

    Comments {
        uuid id PK
        uuid user_id FK
        uuid post_id FK
        text content
        timestamp created_at
        timestamp updated_at
    }

    Tags {
        uuid id PK
        varchar(50) name UK
        varchar(255) description
        timestamp created_at
        timestamp updated_at
    }

    Post_Tags {
        uuid post_id PK,FK
        uuid tag_id PK,FK
        timestamp created_at
    }
```

## Table Definitions

### Users Table

Stores user account information and profile details.

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    bio TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Unique constraints
    CONSTRAINT users_username_unique UNIQUE (username),
    CONSTRAINT users_email_unique UNIQUE (email)
);

-- Indexes
CREATE INDEX idx_users_username ON users (username);
CREATE INDEX idx_users_email ON users (email);
```

### Posts Table

Stores blog post content and metadata.

```sql
CREATE TABLE posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    status VARCHAR(100) NOT NULL DEFAULT 'draft',
    published_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key constraint
    CONSTRAINT fk_posts_user FOREIGN KEY (user_id) 
        REFERENCES users(id) ON DELETE CASCADE,
    
    -- Status check constraint
    CONSTRAINT check_post_status CHECK (status IN ('draft', 'published', 'archived'))
);

-- Indexes
CREATE INDEX idx_posts_user_id ON posts (user_id);
CREATE INDEX idx_posts_status ON posts (status);
CREATE INDEX idx_posts_published_at ON posts (published_at);
```

### Comments Table

Stores user comments on blog posts.

```sql
CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    post_id UUID NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key constraints
    CONSTRAINT fk_comments_user FOREIGN KEY (user_id) 
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_comments_post FOREIGN KEY (post_id) 
        REFERENCES posts(id) ON DELETE CASCADE
);

-- Indexes
CREATE INDEX idx_comments_user_id ON comments (user_id);
CREATE INDEX idx_comments_post_id ON comments (post_id);
CREATE INDEX idx_comments_created_at ON comments (created_at);
```

### Tags Table

Stores tags that can be applied to posts.

```sql
CREATE TABLE tags (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Unique constraint
    CONSTRAINT tags_name_unique UNIQUE (name)
);

-- Indexes
CREATE INDEX idx_tags_name ON tags (name);
```

### Post_Tags Table

Junction table implementing many-to-many relationship between posts and tags.

```sql
CREATE TABLE post_tags (
    post_id UUID NOT NULL,
    tag_id UUID NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Composite primary key
    PRIMARY KEY (post_id, tag_id),
    
    -- Foreign key constraints
    CONSTRAINT fk_post_tags_post FOREIGN KEY (post_id) 
        REFERENCES posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_post_tags_tag FOREIGN KEY (tag_id) 
        REFERENCES tags(id) ON DELETE CASCADE
);

-- Indexes
CREATE INDEX idx_post_tags_post_id ON post_tags (post_id);
CREATE INDEX idx_post_tags_tag_id ON post_tags (tag_id);
```

## Design Decisions and Notes

1. **UUID Primary Keys**: Using UUIDs instead of sequential integers for better scalability and distribution.

2. **Timestamps**: All tables include created_at and updated_at timestamps for audit purposes.

3. **Soft Deletes**: Not implemented by default but can be added with a deleted_at timestamp if needed.

4. **Post Status**: Includes draft, published, and archived states with a check constraint.

5. **Cascading Deletes**: 
   - When a user is deleted, all their posts and comments are deleted
   - When a post is deleted, all its comments and tag associations are deleted
   - When a tag is deleted, only the associations are removed

6. **Indexing Strategy**:
   - Foreign keys are indexed for faster joins
   - Frequently queried columns (username, email, status) are indexed
   - Timestamps used for sorting (created_at, published_at) are indexed

7. **Data Types**:
   - TEXT for unlimited length content (post content, comments)
   - VARCHAR with appropriate length limits for other string fields
   - TIMESTAMP for all datetime fields

8. **Constraints**:
   - NOT NULL on required fields
   - Unique constraints on username, email, and tag names
   - Check constraint on post status
   - Foreign key constraints with CASCADE delete where appropriate
