-- Demo reviews (3 per course for the 15 seeded courses) written by 8 demo reviewer accounts. Safe to re-run: step 1 removes earlier demo rows.
DELETE FROM Reviews r USING Users u WHERE u.UserId = r.UserId AND u.Email LIKE 'demo.reviewer%@skilltrail.test';
DELETE FROM Users WHERE Email LIKE 'demo.reviewer%@skilltrail.test';

INSERT INTO Users (FullName, Email, PasswordHash, Role, IsAuthor, Locked)
VALUES
  ('Minh Anh', 'demo.reviewer1@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('Tuan Kiet', 'demo.reviewer2@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('Lan Phuong', 'demo.reviewer3@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('Hoang Long', 'demo.reviewer4@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('Thu Trang', 'demo.reviewer5@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('David Chen', 'demo.reviewer6@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('Sara Ahmed', 'demo.reviewer7@skilltrail.test', '!', 'STUDENT', FALSE, TRUE),
  ('Quoc Bao', 'demo.reviewer8@skilltrail.test', '!', 'STUDENT', FALSE, TRUE);

INSERT INTO Reviews (CourseId, UserId, Rating, Comment, CreatedAt)
SELECT f.CourseId, u.UserId, f.Rating, f.Comment,
       (CURRENT_DATE - (3 + abs(hashtext(f.CourseId::text || '-' || f.Slot::text || '-9')::bigint) % 115)::int)
         + ((abs(hashtext(f.CourseId::text || '-' || f.Slot::text || '-5')::bigint) % 1440)::int * INTERVAL '1 minute')
FROM (VALUES
  (1, 1, 5, 'Covers the full stack from Spring Boot to the front end. I finally understand how the layers fit together.'),
  (1, 2, 4, 'Great pace and real projects. A few lessons could use more exercises, but I learned a lot.'),
  (1, 3, 5, 'Built and deployed my first complete app by the end. Worth every dong.'),
  (2, 1, 5, 'Perfect starting point. Clear explanations and I had a working page after the first lesson.'),
  (2, 2, 4, 'Friendly and easy to follow. Wish there were a few more practice tasks.'),
  (2, 3, 5, 'Free and better than some paid courses I tried. Highly recommended for beginners.'),
  (3, 1, 4, 'Docker finally clicked for me. The compose examples are very practical.'),
  (3, 2, 5, 'Clear walkthrough of containers and CI pipelines. I used it at work the next week.'),
  (3, 3, 4, 'Good depth for an essentials course. Would love a follow-up on Kubernetes.'),
  (4, 1, 5, 'Explains the maths without drowning you in it. The model-evaluation section was excellent.'),
  (4, 2, 4, 'Solid foundations and well structured quizzes. Some topics move fast.'),
  (4, 3, 5, 'Best intro to machine learning I have found. The notebooks are easy to follow.'),
  (5, 1, 5, 'Went from zero to writing joins and window functions with confidence.'),
  (5, 2, 5, 'The data-analysis examples feel like real work tasks. Great for beginners.'),
  (5, 3, 4, 'Clear and well paced. A few more advanced queries would make it perfect.'),
  (6, 1, 5, 'Practical and visual. The wireframing and user-testing lessons were my favourites.'),
  (6, 2, 4, 'Good overview of the design process with useful templates.'),
  (6, 3, 5, 'Helped me redo my portfolio. The instructor gives very actionable feedback.'),
  (7, 1, 4, 'Covers SEO, ads, email and social in one place. Great overview for a small business owner.'),
  (7, 2, 5, 'Very practical campaigns and metrics. I started tracking my results straight away.'),
  (7, 3, 4, 'Engaging lessons. I would like more case studies from Vietnamese brands.'),
  (8, 1, 5, 'Meeting and email phrases I use every day now. My confidence at work has grown.'),
  (8, 2, 4, 'Useful vocabulary and realistic dialogues. Good value.'),
  (8, 3, 5, 'Clear lessons and helpful quizzes. Exactly what I needed for my job.'),
  (9, 1, 5, 'I was nervous about speaking in front of people. The exercises really helped.'),
  (9, 2, 4, 'Simple techniques that work. Free and very worthwhile.'),
  (9, 3, 5, 'My last presentation went much better thanks to the structure tips.'),
  (10, 1, 5, 'Hooks, state and routing explained clearly. I built a real app along the way.'),
  (10, 2, 4, 'Modern and up to date. The performance lesson was a nice bonus.'),
  (10, 3, 5, 'The best React course for working developers. Short lessons and clear code.'),
  (11, 1, 4, 'Made dashboards easy. I now build reports for my team every week.'),
  (11, 2, 5, 'Very clear steps from data import to publishing. Great for beginners.'),
  (11, 3, 4, 'Good practical examples. DAX could go a little deeper.'),
  (12, 1, 5, 'Learned the basics of both tools quickly. The layout projects were fun.'),
  (12, 2, 4, 'Clear demos and good downloadable files. Nice for beginners.'),
  (12, 3, 5, 'My social media graphics look so much better now.'),
  (13, 1, 5, 'Clear and practical. Planning, risks and stakeholders explained without jargon.'),
  (13, 2, 4, 'Good templates I could use straight away at work.'),
  (13, 3, 5, 'Helped me prepare for my first project lead role.'),
  (14, 1, 5, 'Strategies for each section made a big difference to my writing score.'),
  (14, 2, 4, 'Realistic practice tests and honest tips. Helpful before the exam.'),
  (14, 3, 5, 'Clear structure and good feedback on common mistakes.'),
  (15, 1, 4, 'Practical keyword and content planning. My blog traffic is already growing.'),
  (15, 2, 5, 'Easy to follow and full of examples. The on-page checklist is great.'),
  (15, 3, 4, 'Solid course. Would like a bit more on technical SEO.')
) AS f(CourseId, Slot, Rating, Comment)
JOIN Courses c ON c.CourseId = f.CourseId AND c.IsPersonal = FALSE
JOIN Users u ON u.Email = 'demo.reviewer' || CAST(1 + (f.CourseId + f.Slot) % 8 AS VARCHAR(2)) || '@skilltrail.test';

SELECT c.CourseId, c.Title, COUNT(r.ReviewId) AS Reviews, CAST(AVG(CAST(r.Rating AS FLOAT)) AS DECIMAL(3,2)) AS AvgRating
FROM Courses c LEFT JOIN Reviews r ON r.CourseId = c.CourseId WHERE c.IsPersonal = FALSE GROUP BY c.CourseId, c.Title ORDER BY c.CourseId;
