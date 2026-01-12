CREATE TABLE secondary_gap (
  id INT PRIMARY KEY,
  group_id INT NOT NULL,
  note VARCHAR(64) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_group_id (group_id)
) ENGINE=InnoDB;

INSERT INTO secondary_gap (id, group_id, note) VALUES
  (1, 10, 'seed-10-1'),
  (4, 40, 'seed-40-4');
