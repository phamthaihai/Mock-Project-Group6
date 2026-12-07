-- Makes two courses free and adds " Free." to their tagline. Safe to re-run (the tagline is only changed once).
UPDATE Courses
SET Price = 0,
    Details = CASE WHEN Details IS NOT NULL AND (Details::jsonb ->> 'tagline') IS NOT NULL AND (Details::jsonb ->> 'tagline') NOT LIKE '% Free.'
                   THEN jsonb_set(Details::jsonb, '{tagline}', to_jsonb((Details::jsonb ->> 'tagline') || ' Free.'))::text ELSE Details END
WHERE IsPersonal = FALSE
  AND Title IN ('SQL & Data Analysis', 'Public Speaking & Presentation Skills');

-- check: every course that is free now
SELECT CourseId, Title, Price FROM Courses WHERE Price = 0 AND IsPersonal = FALSE ORDER BY CourseId;
