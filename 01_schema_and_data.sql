
CREATE TABLE currencies (
    currency_id SERIAL PRIMARY KEY,
    currency_code VARCHAR(10) NOT NULL UNIQUE,
    currency_name VARCHAR(80) NOT NULL,
    symbol VARCHAR(10)
);

CREATE TABLE branches (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(120) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    phone VARCHAR(30)
);

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    iin VARCHAR(12) NOT NULL UNIQUE,
    email VARCHAR(150),
    phone VARCHAR(30),
    branch_id INTEGER NOT NULL,
    registration_date DATE NOT NULL,

    CONSTRAINT fk_client_branch
        FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
);

CREATE TABLE account_types (
    account_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL,
    branch_id INTEGER NOT NULL,
    account_type_id INTEGER NOT NULL,
    currency_id INTEGER NOT NULL,
    iban VARCHAR(34) NOT NULL UNIQUE,
    balance NUMERIC(14,2) NOT NULL DEFAULT 0.00,
    status VARCHAR(30) NOT NULL DEFAULT 'Active',
    opened_date DATE NOT NULL,

    CONSTRAINT fk_account_client
        FOREIGN KEY (client_id)
        REFERENCES clients(client_id),

    CONSTRAINT fk_account_branch
        FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id),

    CONSTRAINT fk_account_type
        FOREIGN KEY (account_type_id)
        REFERENCES account_types(account_type_id),

    CONSTRAINT fk_account_currency
        FOREIGN KEY (currency_id)
        REFERENCES currencies(currency_id)
);

CREATE TABLE cards (
    card_id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL,
    card_number VARCHAR(19) NOT NULL UNIQUE,
    card_type VARCHAR(30) NOT NULL,
    expiry_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Active',

    CONSTRAINT fk_card_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
);

CREATE TABLE transaction_types (
    transaction_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL,
    direction VARCHAR(10) NOT NULL -- 'IN' немесе 'OUT'
);

CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL,
    card_id INTEGER,
    transaction_type_id INTEGER NOT NULL,
    amount NUMERIC(14,2) NOT NULL,
    transaction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Completed',
    description VARCHAR(255),

    CONSTRAINT fk_tx_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT fk_tx_card
        FOREIGN KEY (card_id)
        REFERENCES cards(card_id),

    CONSTRAINT fk_tx_type
        FOREIGN KEY (transaction_type_id)
        REFERENCES transaction_types(transaction_type_id)
);

CREATE TABLE transfers (
    transfer_id SERIAL PRIMARY KEY,
    from_account_id INTEGER NOT NULL,
    to_account_id INTEGER NOT NULL,
    amount NUMERIC(14,2) NOT NULL,
    transfer_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Completed',
    comment VARCHAR(255),

    CONSTRAINT fk_transfer_from_account
        FOREIGN KEY (from_account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT fk_transfer_to_account
        FOREIGN KEY (to_account_id)
        REFERENCES accounts(account_id)
);

CREATE TABLE loans (
    loan_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    principal_amount NUMERIC(14,2) NOT NULL,
    interest_rate NUMERIC(5,2) NOT NULL,
    term_months INTEGER NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Active',

    CONSTRAINT fk_loan_client
        FOREIGN KEY (client_id)
        REFERENCES clients(client_id),

    CONSTRAINT fk_loan_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
);

CREATE TABLE loan_payments (
    loan_payment_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL,
    payment_date DATE NOT NULL,
    amount NUMERIC(14,2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Paid',

    CONSTRAINT fk_loan_payment_loan
        FOREIGN KEY (loan_id)
        REFERENCES loans(loan_id)
);

CREATE TABLE deposit_types (
    deposit_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL,
    interest_rate NUMERIC(5,2) NOT NULL,
    term_months INTEGER NOT NULL
);

CREATE TABLE deposits (
    deposit_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    deposit_type_id INTEGER NOT NULL,
    amount NUMERIC(14,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Active',

    CONSTRAINT fk_deposit_client
        FOREIGN KEY (client_id)
        REFERENCES clients(client_id),

    CONSTRAINT fk_deposit_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT fk_deposit_type
        FOREIGN KEY (deposit_type_id)
        REFERENCES deposit_types(deposit_type_id)
);

CREATE TABLE fees (
    fee_id SERIAL PRIMARY KEY,
    fee_name VARCHAR(120) NOT NULL,
    amount NUMERIC(12,2) NOT NULL,
    fee_type VARCHAR(50) NOT NULL
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL,
    fee_id INTEGER,
    service_provider VARCHAR(120) NOT NULL,
    amount NUMERIC(14,2) NOT NULL,
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Completed',

    CONSTRAINT fk_payment_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT fk_payment_fee
        FOREIGN KEY (fee_id)
        REFERENCES fees(fee_id)
);


-- 2. CURRENCIES

INSERT INTO currencies (currency_code, currency_name, symbol) VALUES
('KZT', 'Қазақстан теңгесі', '₸'),
('USD', 'АҚШ доллары', '$'),
('EUR', 'Еуро', '€');


-- 3. BRANCHES

INSERT INTO branches (branch_name, city, address, phone) VALUES
('Алматы — Орталық', 'Алматы', 'Абай даңғылы, 52', '+77272500001'),
('Алматы — Медеу', 'Алматы', 'Достық даңғылы, 88', '+77272500002'),
('Астана — Есіл', 'Астана', 'Мәңгілік Ел, 20', '+77172500003'),
('Шымкент — Орталық', 'Шымкент', 'Тәуке хан, 15', '+77252500004');


-- 4. CLIENTS

INSERT INTO clients
(first_name, last_name, iin, email, phone, branch_id, registration_date)
VALUES
('Алихан', 'Серікұлы', '980115300111', 'alihan.s@mail.com', '+77011110001', 1, '2024-02-10'),
('Айдана', 'Ермекова', '990420400222', 'aidana.e@mail.com', '+77011110002', 3, '2024-03-15'),
('Данияр', 'Нұрланов', '970812300333', 'daniyar.n@mail.com', '+77011110003', 4, '2024-04-01'),
('Мадина', 'Қасымова', '001105400444', 'madina.k@mail.com', '+77011110004', 1, '2024-05-20'),
('Арман', 'Беков', '950630300555', 'arman.b@mail.com', '+77011110005', 2, '2024-06-12'),
('Аружан', 'Талғатова', '010918400666', 'aruzhan.t@mail.com', '+77011110006', 1, '2024-07-08');


-- 5. ACCOUNT TYPES

INSERT INTO account_types (type_name, description) VALUES
('Ағымдағы шот', 'Күнделікті төлемдер мен аударымдарға арналған шот'),
('Карталық шот', 'Банк картасы бекітілген шот'),
('Жинақ шоты', 'Қаражат жинауға арналған шот');


-- 6. ACCOUNTS

INSERT INTO accounts
(client_id, branch_id, account_type_id, currency_id, iban, balance, status, opened_date)
VALUES
(1, 1, 2, 1, 'KZ119980000001000001', 1250000.00, 'Active', '2024-02-10'),
(2, 3, 2, 1, 'KZ119980000001000002', 840000.00, 'Active', '2024-03-15'),
(3, 4, 1, 1, 'KZ119980000001000003', 430000.00, 'Active', '2024-04-01'),
(4, 1, 2, 1, 'KZ119980000001000004', 2150000.00, 'Active', '2024-05-20'),
(5, 2, 1, 2, 'KZ119980000001000005', 5200.00, 'Active', '2024-06-12'),
(6, 1, 3, 1, 'KZ119980000001000006', 1600000.00, 'Active', '2024-07-08');


-- 7. CARDS

INSERT INTO cards
(account_id, card_number, card_type, expiry_date, status)
VALUES
(1, '4400430112340001', 'Debit', '2028-02-28', 'Active'),
(2, '4400430112340002', 'Debit', '2028-03-31', 'Active'),
(4, '4400430112340003', 'Credit', '2027-05-31', 'Active'),
(5, '4400430112340004', 'Debit', '2028-06-30', 'Blocked');


-- 8. TRANSACTION TYPES

INSERT INTO transaction_types (type_name, direction) VALUES
('Толықтыру', 'IN'),
('Қолма-қол ақша алу', 'OUT'),
('P2P аударым', 'OUT'),
('Қызмет ақысын төлеу', 'OUT'),
('Депозит пайызы', 'IN');


-- 9. TRANSACTIONS

INSERT INTO transactions
(account_id, card_id, transaction_type_id, amount, transaction_date, status, description)
VALUES
(1, 1, 1, 500000.00, '2025-06-01 10:15:00', 'Completed', 'Шотты толықтыру'),
(1, 1, 2, 100000.00, '2025-06-02 14:20:00', 'Completed', 'Банкоматтан қолма-қол алу'),
(2, 2, 1, 300000.00, '2025-06-03 09:45:00', 'Completed', 'Жалақы түсуі'),
(3, NULL, 4, 25000.00, '2025-06-05 16:10:00', 'Completed', 'Коммуналдық төлем'),
(4, 3, 2, 150000.00, '2025-06-07 18:05:00', 'Completed', 'Сауда төлемі');


-- 10. TRANSFERS

INSERT INTO transfers
(from_account_id, to_account_id, amount, transfer_date, status, comment)
VALUES
(1, 2, 120000.00, '2025-06-04 11:30:00', 'Completed', 'P2P аударым'),
(4, 3, 85000.00, '2025-06-06 15:50:00', 'Completed', 'Қарыз қайтару'),
(2, 4, 50000.00, '2025-06-08 12:10:00', 'Failed', 'Лимиттен асу');


-- 11. LOANS

INSERT INTO loans
(client_id, account_id, principal_amount, interest_rate, term_months, start_date, end_date, status)
VALUES
(1, 1, 2000000.00, 16.50, 24, '2025-01-10', '2027-01-10', 'Active'),
(3, 3, 1200000.00, 18.00, 12, '2024-12-01', '2025-12-01', 'Overdue'),
(4, 4, 3500000.00, 15.00, 36, '2025-03-01', '2028-03-01', 'Active');


-- 12. LOAN PAYMENTS

INSERT INTO loan_payments
(loan_id, payment_date, amount, status)
VALUES
(1, '2025-02-10', 99500.00, 'Paid'),
(1, '2025-03-10', 99500.00, 'Paid'),
(2, '2025-01-01', 110000.00, 'Paid'),
(3, '2025-04-01', 121200.00, 'Paid');


-- 13. DEPOSIT TYPES

INSERT INTO deposit_types (type_name, interest_rate, term_months) VALUES
('Береке (Алу құқығымен)', 13.50, 12),
('Сенім (Жинақтаушы)', 15.20, 24);


-- 14. DEPOSITS

INSERT INTO deposits
(client_id, account_id, deposit_type_id, amount, start_date, end_date, status)
VALUES
(6, 6, 1, 1500000.00, '2025-02-01', '2026-02-01', 'Active'),
(2, 2, 2, 900000.00, '2025-04-15', '2027-04-15', 'Active');



-- 15. FEES


INSERT INTO fees (fee_name, amount, fee_type) VALUES
('Банкаралық аударым комиссиясы', 200.00, 'Transfer'),
('Картаға жылдық қызмет көрсету', 5000.00, 'Card'),
('Коммуналдық төлем комиссиясы', 0.00, 'Payment');



-- 16. PAYMENTS


INSERT INTO payments
(account_id, fee_id, service_provider, amount, payment_date, status)
VALUES
(3, 3, 'Алматы Су', 12500.00, '2025-06-05 16:05:00', 'Completed'),
(1, 3, 'Kcell / Activ', 8000.00, '2025-06-06 10:20:00', 'Completed'),
(2, 1, 'Қазақтелеком', 15000.00, '2025-06-07 13:40:00', 'Completed');


SELECT * FROM currencies;
SELECT * FROM branches;
SELECT * FROM clients;
SELECT * FROM account_types;
SELECT * FROM accounts;
SELECT * FROM cards;
SELECT * FROM transaction_types;
SELECT * FROM transactions;
SELECT * FROM transfers;
SELECT * FROM loans;
SELECT * FROM loan_payments;
SELECT * FROM deposit_types;
SELECT * FROM deposits;
SELECT * FROM fees;
SELECT * FROM payments;
