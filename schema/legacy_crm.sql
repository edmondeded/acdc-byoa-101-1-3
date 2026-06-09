-- Legacy CRM excerpt for ACDC BYOA 101-1-3.
-- Dialect: PostgreSQL-ish, exported from a system that mixed conventions.

CREATE TABLE customers (
  customer_id SERIAL PRIMARY KEY,
  company_name TEXT NOT NULL,
  account_owner_id INTEGER,
  status TEXT NOT NULL DEFAULT 'prospect',
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE contacts (
  contact_id SERIAL PRIMARY KEY,
  customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
  full_name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  last_seen_at TIMESTAMP
);

CREATE TABLE sales_reps (
  rep_id SERIAL PRIMARY KEY,
  display_name TEXT NOT NULL,
  region TEXT,
  active BOOLEAN NOT NULL DEFAULT TRUE
);

ALTER TABLE customers
  ADD CONSTRAINT customers_account_owner_fk
  FOREIGN KEY (account_owner_id) REFERENCES sales_reps(rep_id);

CREATE TABLE opportunities (
  opp_id SERIAL PRIMARY KEY,
  customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
  owner INTEGER REFERENCES sales_reps(rep_id),
  stage TEXT NOT NULL,
  amount_cents INTEGER NOT NULL DEFAULT 0,
  expected_close DATE,
  archived BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE invoices (
  invoice_no TEXT PRIMARY KEY,
  customer INTEGER NOT NULL REFERENCES customers(customer_id),
  opp_id INTEGER REFERENCES opportunities(opp_id),
  total_cents INTEGER NOT NULL,
  paid_cents INTEGER NOT NULL DEFAULT 0,
  issued_on DATE NOT NULL,
  due_on DATE NOT NULL
);

CREATE TABLE support_tickets (
  ticket_id SERIAL PRIMARY KEY,
  cust_id INTEGER NOT NULL REFERENCES customers(customer_id),
  contact_id INTEGER REFERENCES contacts(contact_id),
  severity TEXT NOT NULL DEFAULT 'normal',
  state TEXT NOT NULL DEFAULT 'open',
  opened_at TIMESTAMP NOT NULL DEFAULT NOW(),
  closed_at TIMESTAMP
);

CREATE TABLE rep_customer_cache (
  rep_id INTEGER NOT NULL,
  customer_id INTEGER NOT NULL,
  last_invoice_no TEXT,
  open_ticket_count INTEGER NOT NULL DEFAULT 0,
  refreshed_at TIMESTAMP NOT NULL DEFAULT NOW(),
  PRIMARY KEY (rep_id, customer_id)
);

CREATE TABLE old_leads_import_2019 (
  id SERIAL PRIMARY KEY,
  raw_payload JSONB NOT NULL,
  imported_at TIMESTAMP NOT NULL DEFAULT NOW(),
  processed BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE OR REPLACE FUNCTION refresh_rep_customer_cache()
RETURNS void AS $$
BEGIN
  DELETE FROM rep_customer_cache;

  INSERT INTO rep_customer_cache (rep_id, customer_id, last_invoice_no, open_ticket_count)
  SELECT
    COALESCE(c.account_owner_id, o.owner) AS rep_id,
    c.customer_id,
    MAX(i.invoice_no) AS last_invoice_no,
    COUNT(t.ticket_id) FILTER (WHERE t.state <> 'closed') AS open_ticket_count
  FROM customers c
  LEFT JOIN opportunities o ON o.customer_id = c.customer_id AND o.archived = FALSE
  LEFT JOIN invoices i ON i.customer = c.customer_id
  LEFT JOIN support_tickets t ON t.cust_id = c.customer_id
  WHERE c.status <> 'deleted'
  GROUP BY COALESCE(c.account_owner_id, o.owner), c.customer_id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION mark_dormant_customers()
RETURNS INTEGER AS $$
DECLARE
  changed_count INTEGER;
BEGIN
  UPDATE customers c
  SET status = 'dormant'
  WHERE c.status = 'active'
    AND NOT EXISTS (
      SELECT 1
      FROM invoices i
      WHERE i.customer = c.customer_id
        AND i.issued_on > CURRENT_DATE - INTERVAL '180 days'
    )
    AND NOT EXISTS (
      SELECT 1
      FROM support_tickets t
      WHERE t.cust_id = c.customer_id
        AND t.opened_at > NOW() - INTERVAL '90 days'
    );

  GET DIAGNOSTICS changed_count = ROW_COUNT;
  RETURN changed_count;
END;
$$ LANGUAGE plpgsql;

CREATE VIEW unpaid_invoices AS
SELECT
  invoice_no,
  customer,
  total_cents,
  paid_cents,
  due_on,
  total_cents - paid_cents AS balance_cents
FROM invoices
WHERE paid_cents < total_cents;
