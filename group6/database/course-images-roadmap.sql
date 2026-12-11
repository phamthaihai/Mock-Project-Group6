-- Points the 9 roadmap courses at their new local illustrations (safe to re-run). Run once on an existing database.
UPDATE Courses SET ImageUrl = '/img/courses/advanced-java-microservices.svg' WHERE Title = 'Advanced Java: Microservices with Spring Cloud' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/advanced-ml-deployment.svg' WHERE Title = 'Advanced Machine Learning & Model Deployment' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/interaction-design-systems.svg' WHERE Title = 'Interaction Design & Design Systems' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/product-design-strategy.svg' WHERE Title = 'Advanced Product Design & UX Strategy' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/leadership-team-management.svg' WHERE Title = 'Leadership & Team Management' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/strategic-leadership-change.svg' WHERE Title = 'Strategic Leadership & Change Management' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/english-beginners.svg' WHERE Title = 'English for Beginners: Everyday Communication' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/advanced-business-english.svg' WHERE Title = 'Advanced Business English: Negotiation & Presentations' AND IsPersonal = FALSE;
UPDATE Courses SET ImageUrl = '/img/courses/performance-marketing.svg' WHERE Title = 'Performance Marketing & Marketing Analytics' AND IsPersonal = FALSE;
SELECT CourseId, Title, ImageUrl FROM Courses WHERE IsPersonal = FALSE ORDER BY CourseId;
