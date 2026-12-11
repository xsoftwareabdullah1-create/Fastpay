-- FastPay synthetic demo schema. Never store bank credentials, UPI PINs, CVVs, OTPs or passwords here.
CREATE TABLE demo_profiles (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  display_name VARCHAR(80) NOT NULL,
  demo_handle VARCHAR(120) NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE demo_activity (
  id VARCHAR(32) PRIMARY KEY,
  profile_id INTEGER NOT NULL REFERENCES demo_profiles(id),
  title VARCHAR(120) NOT NULL,
  detail VARCHAR(160) NOT NULL,
  amount_minor BIGINT NOT NULL CHECK (amount_minor >= 0),
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  direction VARCHAR(3) NOT NULL CHECK (direction IN ('in', 'out')),
  status VARCHAR(16) NOT NULL CHECK (status IN ('Completed', 'Pending')),
  occurred_at TIMESTAMP NOT NULL
);

INSERT INTO demo_profiles (display_name, demo_handle)
VALUES ('Demo User', 'demo@fastpay.test');

INSERT INTO demo_activity (id, profile_id, title, detail, amount_minor, direction, status, occurred_at)
VALUES
('FP-1042', 1, 'Coffee House', 'Synthetic demo merchant', 18000, 'out', 'Completed', CURRENT_TIMESTAMP),
('FP-1041', 1, 'Monthly allowance', 'Synthetic demo credit', 120000, 'in', 'Completed', CURRENT_TIMESTAMP);
