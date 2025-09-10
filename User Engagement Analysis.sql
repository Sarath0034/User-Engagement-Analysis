
CREATE TABLE posts (
  post_id    INT PRIMARY KEY,
  post_content TEXT NOT NULL,
  post_date  TIMESTAMP NOT NULL
);

CREATE TABLE user_reactions (
  reaction_id   INT PRIMARY KEY,
  user_id       INT NOT NULL,
  post_id       INT NOT NULL REFERENCES posts(post_id),
  reaction_type TEXT NOT NULL CHECK (reaction_type IN ('like','comment','share')),
  reaction_date TIMESTAMP NOT NULL
);


INSERT INTO posts (post_id, post_content, post_date) VALUES
 (1, 'Lorem ipsum dolor sit amet',          '2023-08-25 10:00:00'),
 (2, 'Exploring the beauty of nature',      '2023-08-26 15:30:00'),
 (3, 'Unveiling the latest tech trends',    '2023-08-27 12:00:00'),
 (4, 'Journey into the world of literature','2023-08-28 09:45:00'),
 (5, 'Capturing the essence of city life',  '2023-08-29 16:20:00');

INSERT INTO user_reactions (reaction_id, user_id, post_id, reaction_type, reaction_date) VALUES
 (1, 101, 1, 'like',    '2023-08-25 10:15:00'),
 (2, 102, 1, 'comment', '2023-08-25 11:30:00'),
 (3, 103, 1, 'share',   '2023-08-26 12:45:00'),
 (4, 101, 2, 'like',    '2023-08-26 15:45:00'),
 (5, 102, 2, 'comment', '2023-08-27 09:20:00'),
 (6, 104, 2, 'like',    '2023-08-27 10:00:00'),
 (7, 105, 3, 'comment', '2023-08-27 14:30:00'),
 (8, 101, 3, 'like',    '2023-08-28 08:15:00'),
 (9, 103, 4, 'like',    '2023-08-28 10:30:00'),
 (10,105, 4, 'share',   '2023-08-29 11:15:00'),
 (11,104, 5, 'like',    '2023-08-29 16:30:00'),
 (12,101, 5, 'comment', '2023-08-30 09:45:00');
 
 SELECT * FROM public.user_reactions
 
 
 -- counts for a single post (parameterize post id)
SELECT
  p.post_id,
  p.post_content,
  COALESCE(SUM(CASE WHEN r.reaction_type = 'like'    THEN 1 ELSE 0 END), 0)    AS num_likes,
  COALESCE(SUM(CASE WHEN r.reaction_type = 'comment' THEN 1 ELSE 0 END), 0)    AS num_comments,
  COALESCE(SUM(CASE WHEN r.reaction_type = 'share'   THEN 1 ELSE 0 END), 0)    AS num_shares
FROM posts p
LEFT JOIN user_reactions r ON r.post_id = p.post_id
WHERE p.post_id = 2    -- <- change 2 to the post_id you want
GROUP BY p.post_id, p.post_content;


-- Task 2 — Daily engagement (distinct users, totals, averages)
SELECT
  DATE(r.reaction_date) AS reaction_day,
  COUNT(DISTINCT r.user_id) AS distinct_users,
  COUNT(*) AS total_reactions,
  ROUND(COUNT(*)::NUMERIC / COUNT(DISTINCT r.user_id), 4) AS avg_reactions_per_user
FROM user_reactions r
GROUP BY DATE(r.reaction_date)
ORDER BY reaction_day;

--Task 3 — Top 3 most engaging posts in last 7 days

SELECT
  p.post_id,
  p.post_content,
  COUNT(r.reaction_id) AS total_reactions
FROM posts p
LEFT JOIN user_reactions r
  ON p.post_id = r.post_id
 AND DATE(r.reaction_date) BETWEEN '2023-08-24' AND '2023-08-30'
GROUP BY p.post_id, p.post_content
ORDER BY total_reactions DESC, p.post_id
LIMIT 3;







