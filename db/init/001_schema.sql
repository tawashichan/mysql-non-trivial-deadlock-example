CREATE TABLE gap_test (
  id INT PRIMARY KEY,
  note VARCHAR(64) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO gap_test (id, note) VALUES
  (1, 'seed-1'),
  (4, 'seed-4');
