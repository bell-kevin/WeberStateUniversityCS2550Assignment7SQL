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
