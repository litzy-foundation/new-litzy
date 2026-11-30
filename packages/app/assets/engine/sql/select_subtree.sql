WITH RECURSIVE
  traversal (format, separator) AS (
    SELECT ?, ?
  ),
  subtree (id, depth, path, visited) AS (
    SELECT
      m.id,
      0,
      printf(t.format, m.date_epoch, t.separator, hex(m.id), t.separator),
      hex(m.id)
    FROM messages m
    CROSS JOIN traversal t
    WHERE m.id = ?
    UNION ALL
    SELECT
      m.id,
      s.depth + 1,
      s.path || printf(
        t.format,
        m.date_epoch,
        t.separator,
        hex(m.id),
        t.separator
      ),
      s.visited || t.separator || hex(m.id)
    FROM subtree s
    JOIN messages m ON m.parent_id = s.id
    CROSS JOIN traversal t
    WHERE s.depth < ?
      AND instr(
        t.separator || s.visited || t.separator,
        t.separator || hex(m.id) || t.separator
      ) = 0
  )
SELECT m.*
FROM messages m
JOIN subtree s ON m.id = s.id
ORDER BY s.path
