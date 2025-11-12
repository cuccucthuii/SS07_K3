CREATE TABLE post (
      post_id SERIAL PRIMARY KEY,
      user_id INT NOT NULL,
      content TEXT,
      tags TEXT[],
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
       user_id INT NOT NULL,
       post_id INT NOT NULL,
       liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
       FOREIGN KEY (post_id) REFERENCES post(post_id),
       PRIMARY KEY (user_id, post_id)
);

INSERT INTO post (user_id, content, tags, is_public) VALUES
     (1, 'Bài đăng đầu tiên của tôi về SQL! Thật thú vị.', '{"SQL", "PostgreSQL", "Học lập trình"}', TRUE),
     (2, 'Chia sẻ công thức nấu ăn cuối tuần: Bún bò Huế.', '{"Ẩm thực", "Nấu ăn", "Việt Nam"}', TRUE),
     (1, 'Một suy nghĩ ngẫu hứng về cơ sở dữ liệu...', '{"Công nghệ", "CSDL"}', TRUE),
     (3, 'Thử nghiệm tính năng array trong PostgreSQL.', '{"PostgreSQL", "Test"}', FALSE),
     (2, 'Ảnh đi du lịch cuối năm, thật tuyệt vời!', '{"Du lịch", "Cuối năm"}', TRUE);

INSERT INTO post_like (user_id, post_id) VALUES
     (2, 1),
     (3, 1),
     (1, 2),
     (3, 5),
     (1, 3);

-- Tối ưu hóa truy vấn tìm kiếm bài đăng công khai theo từ khóa:
-- Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
    create index idx_Post_Content ON post(lower(content));

-- So sánh hiệu suất trước và sau khi tạo chỉ mục
    select *
        from post where is_public = TRUE and content ilike '%du lịch%';

-- Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags):
-- Tạo GIN Index cho cột tags
    CREATE INDEX idx_Post_Tags ON post using gin(tags);

-- Phân tích hiệu suất bằng EXPLAIN ANALYZE
    explain analyse select * from post where tags @> ARRAY['Du lịch'];

-- Tối ưu hóa truy vấn tìm bài đăng mới trong 7 ngày gần nhất:
-- Tạo Partial Index cho bài viết công khai gần đây:
    create index idx_Post_Recent_Public on post(created_at DESC )
    where is_public = TRUE;

-- Kiểm tra hiệu suất với truy vấn:
    select * from post
    where is_public = TRUE and created_at >= now() - interval '7 days';

-- Phân tích chỉ mục tổng hợp (Composite Index):
-- Tạo chỉ mục (user_id, created_at DESC)
    create index idx_Post_User_CreatedAt ON post(user_id, created_at DESC );

-- Kiểm tra hiệu suất khi người dùng xem “bài đăng gần đây của bạn bè”
    select * from post
    where user_id = 1;
