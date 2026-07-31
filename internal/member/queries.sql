-- name: CreateMember :one
INSERT INTO members (
    name,
    email
)
VALUES (
    sqlc.arg(name),
    sqlc.arg(email)
)
RETURNING id, name, email, joined_at;

-- name: GetMember :one
SELECT id, name, email, joined_at
FROM members
WHERE id = $1;

-- name: ListMembers :many
SELECT id, name, email, joined_at
FROM members
ORDER BY joined_at ASC, id ASC;

-- name: UpdateMember :one
UPDATE members
SET
    name = sqlc.arg(name),
    email = sqlc.arg(email)
WHERE id = sqlc.arg(id)
RETURNING id, name, email, joined_at;

-- name: DeleteMember :one
DELETE FROM members
WHERE id = $1
RETURNING id, name, email, joined_at;

-- name: ListMemberCourses :many
SELECT
    c.id AS course_id,
    c.title AS course_title,
    e.status AS status,
    e.enrolled_at AS enrolled_at
FROM members AS m
JOIN enrollments AS e ON e.member_id = m.id
JOIN courses AS c ON c.id = e.course_id
WHERE e.member_id = $1
ORDER BY c.title ASC, c.id ASC;

-- name: ListClassmates :many
SELECT DISTINCT
    m.id AS member_id,
    m.name AS member_name,
    m.email AS member_email
FROM enrollments AS requested_enrollment
JOIN enrollments AS classmate_enrollment
    ON classmate_enrollment.course_id = requested_enrollment.course_id
JOIN members AS m ON m.id = classmate_enrollment.member_id
WHERE requested_enrollment.member_id = $1
  AND requested_enrollment.status = 'enrolled'
  AND classmate_enrollment.status = 'enrolled'
  AND classmate_enrollment.member_id <> $1
ORDER BY m.name ASC, m.id ASC;
