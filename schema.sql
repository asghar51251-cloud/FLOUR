CREATE TABLE IF NOT EXISTS devices (
  device_id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  platform TEXT NOT NULL CHECK(platform IN ('android','windows','other')),
  app_version TEXT,
  schema_version INTEGER NOT NULL DEFAULT 1,
  tenant_id TEXT NOT NULL DEFAULT 'private',
  token_hash TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)),
  created_at INTEGER NOT NULL,
  last_seen_at INTEGER,
  last_pull_seq INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS records (
  tenant_id TEXT NOT NULL,
  table_name TEXT NOT NULL,
  row_id TEXT NOT NULL,
  version INTEGER NOT NULL,
  payload TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER,
  last_change_id TEXT NOT NULL,
  PRIMARY KEY(tenant_id, table_name, row_id)
);
CREATE TABLE IF NOT EXISTS change_log (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id TEXT NOT NULL,
  table_name TEXT NOT NULL,
  row_id TEXT NOT NULL,
  version INTEGER NOT NULL,
  op TEXT NOT NULL CHECK(op IN ('upsert','delete')),
  origin_device TEXT NOT NULL,
  changed_at INTEGER NOT NULL,
  payload TEXT,
  change_id TEXT NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS ix_change_log_tenant_seq ON change_log(tenant_id, seq);
CREATE INDEX IF NOT EXISTS ix_change_log_tenant_row ON change_log(tenant_id, table_name, row_id);
CREATE TABLE IF NOT EXISTS processed_changes (
  tenant_id TEXT NOT NULL,
  change_id TEXT NOT NULL,
  device_id TEXT NOT NULL,
  response_json TEXT NOT NULL,
  processed_at INTEGER NOT NULL,
  PRIMARY KEY(tenant_id, change_id)
);
