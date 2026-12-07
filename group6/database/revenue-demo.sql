-- Demo data for the revenue chart: 5 demo buyers who each buy every PAID public course once.
-- Safe to re-run: step 1 removes the earlier demo rows first.

-- 1) remove earlier demo rows (enrollments first, then the accounts)
DELETE FROM Enrollments e USING Users u WHERE u.UserId = e.UserId AND u.Email LIKE 'demo.buyer%@skilltrail.test';
DELETE FROM Users WHERE Email LIKE 'demo.buyer%@skilltrail.test';
-- ( stop here if you only wanted to clean up )

-- 2) demo buyers
INSERT INTO Users (FullName, Email, PasswordHash, Role, IsAuthor, Locked)
SELECT 'Demo Buyer ' || v.n, 'demo.buyer' || v.n || '@skilltrail.test', '!', 'STUDENT', FALSE, TRUE
FROM (VALUES (1),(2),(3),(4),(5)) AS v(n);

-- 3) every demo buyer buys every PAID public course once, on a pseudo-random day within the last ~360 days
--    (more recent days are more likely, so the chart trends upward). hashtext() replaces SQL Server's CHECKSUM().
INSERT INTO Enrollments (CourseId, UserId, PricePaid, PaymentMethod, EnrolledAt)
SELECT c.CourseId, u.UserId, c.Price,
       (ARRAY['CARD', 'EWALLET', 'BANK'])[1 + (abs(hashtext(c.CourseId::text || '-' || u.UserId::text || '-7')::bigint) % 3)::int],
       (CURRENT_DATE - FLOOR(360.0 * power((abs(hashtext(c.CourseId::text || '-' || u.UserId::text || '-11')::bigint) % 1000) / 1000.0, 2))::int)
         + ((abs(hashtext(c.CourseId::text || '-' || u.UserId::text || '-3')::bigint) % 1440)::int * INTERVAL '1 minute')
FROM Courses c
JOIN Users u ON u.Email LIKE 'demo.buyer%@skilltrail.test'
WHERE c.IsPersonal = FALSE AND c.Status = 'PUBLISHED' AND c.Price > 0;

SELECT COUNT(*) AS DemoPaidEnrollments, SUM(PricePaid) AS DemoRevenue FROM Enrollments e JOIN Users u ON u.UserId = e.UserId WHERE u.Email LIKE 'demo.buyer%@skilltrail.test';
