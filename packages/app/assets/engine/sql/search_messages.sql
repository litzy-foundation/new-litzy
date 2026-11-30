SELECT id, bm25(messages_fts) AS rank,
       snippet(messages_fts, 2, ?, ?, ?, ?) AS snippet
FROM messages_fts
WHERE messages_fts MATCH ?
ORDER BY rank, id
