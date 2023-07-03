--Kevin Bell
--Dr. Robert Ball
--Computer Science 2550
--Summer 2023
--SQL Assignment 7

--1
SELECT DISTINCT
    professor.professorid,
    professor.firstname,
    professor.lastname
FROM
         professor
    INNER JOIN sections ON sections.professorid = professor.professorid
    INNER JOIN courses ON courses.courseid = sections.courseid
WHERE
        courses.subjectcode = 'CS'
    AND professor.professorid NOT IN (
        SELECT DISTINCT
            professor.professorid
        FROM
                 location
            INNER JOIN sections ON sections.locationid = location.locationid
            INNER JOIN courses ON courses.courseid = sections.courseid
            INNER JOIN professor ON professor.professorid = sections.professorid
        WHERE
                location.building = 'OL'
            AND courses.subjectcode = 'CS'
    )
ORDER BY
    professor.lastname,
    professor.firstname;

--2
SELECT
    students.firstname                                      AS firstname,
    students.lastname                                       AS lastname,
    to_char(students.admissiondate, 'Mon DD YYYY HH:MI AM') AS admitdate
FROM
    students
WHERE
        to_char(admissiondate, 'Mon YYYY') = 'Aug 2015'
    AND students.tuitionbalance > (
        SELECT
            AVG(tuitionbalance)
        FROM
            students
    )
ORDER BY
    students.lastname,
    students.firstname;

--3
WITH student_counts AS (
    SELECT
        COUNT(DISTINCT students.studentid) AS numstudents,
        city,
        state
    FROM
             registration
        INNER JOIN students ON registration.studentid = students.studentid
    GROUP BY
        city,
        state
)
SELECT
    city,
    state,
    numstudents
FROM
    student_counts
WHERE
    numstudents = (
        SELECT
            MAX(numstudents)
        FROM
            student_counts
    )
ORDER BY
    numstudents DESC;

--4
SELECT
    professor.professorid,
    professor.firstname,
    professor.lastname,
    sections.sectionid,
    courses.subjectcode,
    courses.coursenumber
FROM
         professor
    INNER JOIN sections ON professor.professorid = sections.professorid
    INNER JOIN courses ON sections.courseid = courses.courseid
WHERE
        courses.subjectcode = 'WEB'
    AND sections.capacity = (
        SELECT
            MAX(capacity)
        FROM
                 sections
            INNER JOIN courses ON sections.courseid = courses.courseid
        WHERE
            courses.subjectcode = 'WEB'
    )
ORDER BY
    courses.coursenumber;

--5
SELECT
    s.studentid,
    s.firstname,
    s.lastname,
    COUNT(s.studentid)
FROM
         students s
    INNER JOIN registration r ON s.studentid = r.studentid
    INNER JOIN sections     sec ON sec.sectionid = r.sectionid
    INNER JOIN courses      c ON c.courseid = sec.courseid
WHERE
        c.subjectcode = 'CS'
    AND c.coursenumber = 1400
GROUP BY
    s.studentid,
    s.firstname,
    s.lastname,
    c.coursenumber,
    c.subjectcode
HAVING
    COUNT(s.studentid) >= 2
ORDER BY
    s.lastname,
    s.firstname;

--6 
SELECT
    c.subjectcode        AS subj,
    c.subjectdescription AS subjectdescription,
    COUNT(s.studentid)   AS numstudents
FROM
         students s
    INNER JOIN registration r ON s.studentid = r.studentid
    INNER JOIN sections     sec ON sec.sectionid = r.sectionid
    INNER JOIN courses      c ON c.courseid = sec.courseid
GROUP BY
    c.subjectcode,
    c.subjectdescription
HAVING
    COUNT(s.studentid) = (
        SELECT
            MIN(numstudents)
        FROM
            (
                SELECT
                    COUNT(s.studentid) AS numstudents
                FROM
                         students s
                    INNER JOIN registration r ON s.studentid = r.studentid
                    INNER JOIN sections     sec ON sec.sectionid = r.sectionid
                    INNER JOIN courses      c ON c.courseid = sec.courseid
                GROUP BY
                    c.subjectcode,
                    c.subjectdescription
            )
    )
ORDER BY
    c.subjectdescription;

--7
SELECT
    l.building,
    COUNT(r.studentid) AS numstudents
FROM
         registration r
    INNER JOIN sections sec ON r.sectionid = sec.sectionid
    INNER JOIN location l ON l.locationid = sec.locationid
GROUP BY
    l.building
HAVING
    COUNT(r.studentid) = (
        SELECT
            MIN(numstudents)
        FROM
            (
                SELECT
                    COUNT(r.studentid) AS numstudents
                FROM
                         registration r
                    INNER JOIN sections sec ON r.sectionid = sec.sectionid
                    INNER JOIN location l ON l.locationid = sec.locationid
                GROUP BY
                    l.building
                ORDER BY
                    COUNT(r.sectionid)
            )
    )
ORDER BY
    COUNT(r.sectionid);

--8
SELECT
    s.firstname,
    s.lastname,
    c.courseid,
    c.subjectcode                                         AS subj,
    c.coursenumber                                        AS cours,
    to_char(sec.sectionstartdate, 'Mon DD YYYY HH:MI AM') AS sectime
FROM
         students s
    INNER JOIN registration r ON s.studentid = r.studentid
    INNER JOIN sections     sec ON sec.sectionid = r.sectionid
    INNER JOIN courses      c ON c.courseid = sec.courseid
WHERE
    c.courseid IN (
        SELECT
            sec2.courseid
        FROM
            sections sec2
        WHERE
            to_char(sec2.sectionstartdate, 'HH24:MI:SS') = '11:30:00'
    )
ORDER BY
    s.lastname,
    s.firstname,
    c.courseid,
    sec.sectionstartdate;

--9
SELECT
    s.firstname,
    s.lastname,
    s.streetaddress,
    s.city,
    s.state AS st,
    s.tuitionbalance
FROM
    students s
WHERE
    s.tuitionbalance = (
        SELECT
            MIN(s2.tuitionbalance)
        FROM
            students s2
    )
ORDER BY
    s.lastname,
    s.firstname;

--10 
SELECT
    firstname,
    lastname,
    city,
    state AS st
FROM
    students
WHERE
        to_char(admissiondate, 'Mon') = (
            SELECT
                month
            FROM
                (
                    SELECT
                        SUM(tuitionbalance)            AS sum_tuition,
                        to_char(admissiondate, 'Mon')  AS month,
                        to_char(admissiondate, 'YYYY') AS year
                    FROM
                        students
                    GROUP BY
                        to_char(admissiondate, 'Mon'),
                        to_char(admissiondate, 'YYYY')
                    ORDER BY
                        SUM(tuitionbalance) DESC
                )
            WHERE
                ROWNUM = 1
        )
    AND to_char(admissiondate, 'YYYY') = (
        SELECT
            year
        FROM
            (
                SELECT
                    SUM(tuitionbalance)            AS sum_tuition,
                    to_char(admissiondate, 'Mon')  AS month,
                    to_char(admissiondate, 'YYYY') AS year
                FROM
                    students
                GROUP BY
                    to_char(admissiondate, 'Mon'),
                    to_char(admissiondate, 'YYYY')
                ORDER BY
                    SUM(tuitionbalance) DESC
            )
        WHERE
            ROWNUM = 1
    )
ORDER BY
    lastname,
    firstname;
