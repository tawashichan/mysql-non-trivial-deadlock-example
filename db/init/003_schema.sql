CREATE TABLE reservation (
  id INT PRIMARY KEY,
  room_id INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE INDEX idx_room_id ON reservation (room_id);