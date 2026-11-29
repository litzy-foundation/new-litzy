-- Copyright (c) 2026 Alessio Attilio and the litzy contributors
INSERT INTO user_sources (
  id, label, list_id, nntp_host, nntp_port, newsgroup, inbox_base_url, created_at
)
VALUES (?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT(id) DO UPDATE SET
  label = excluded.label,
  list_id = excluded.list_id,
  nntp_host = excluded.nntp_host,
  nntp_port = excluded.nntp_port,
  newsgroup = excluded.newsgroup,
  inbox_base_url = excluded.inbox_base_url
