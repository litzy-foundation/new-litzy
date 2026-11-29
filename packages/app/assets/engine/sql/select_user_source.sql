-- Copyright (c) 2026 Alessio Attilio and the litzy contributors
SELECT id, label, list_id, nntp_host, nntp_port, newsgroup, inbox_base_url
FROM user_sources WHERE id = ?
