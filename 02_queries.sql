-- =========================================================
-- 1. Сүзу және шығару (Кемінде 8 сұраныс)
-- =========================================================

-- 1. Барлық клиенттерді шығару
SELECT * FROM clients;

-- 2. Бірегей (қайталанбайтын) шот мәртебелерін алу (DISTINCT)
SELECT DISTINCT status FROM accounts;

-- 3. Белсенді шоттарды балансы бойынша кему ретімен сұрыптап, алғашқы 3-еуін алу (WHERE + ORDER BY + LIMIT)
SELECT iban, balance, status
FROM accounts
WHERE status = 'Active'
ORDER BY balance DESC
LIMIT 3;

-- 4. Көп шартты сүзу: балансы 500 000-нан жоғары және мәртебесі 'Active' шоттар (AND)
SELECT account_id, iban, balance
FROM accounts
WHERE balance > 500000 AND status = 'Active';

-- 5. Көп шартты сүзу: мәртебесі 'Overdue' немесе 'Blocked' несиелер (OR + NOT)
SELECT loan_id, client_id, principal_amount, status
FROM loans
WHERE status = 'Overdue' OR NOT status = 'Closed';

-- 6. Сомасы 100 000 мен 1 000 000 аралығындағы несиелер (BETWEEN)
SELECT loan_id, principal_amount
FROM loans
WHERE principal_amount BETWEEN 100000 AND 1000000;

-- 7. Белгілі бір валюта ID-лері бойынша шоттар (IN)
SELECT account_id, currency_id, balance
FROM accounts
WHERE currency_id IN (1, 2);

-- 8. Тегі «ов» немесе «ева»-мен аяқталатын клиенттер (LIKE)
SELECT first_name, last_name, phone
FROM clients
WHERE last_name LIKE '%ов' OR last_name LIKE '%ева';


-- 2. Агрегаттау (Кемінде 5 сұраныс)

-- 1. Жалпы клиенттер саны (COUNT)
SELECT COUNT(*) AS total_clients FROM clients;

-- 2. Шоттардағы қаражаттың жалпы сомасы (SUM)
SELECT SUM(balance) AS total_balance FROM accounts;

-- 3. Шоттардың орташа балансы (AVG)
SELECT AVG(balance) AS avg_balance FROM accounts;

-- 4. Ең аз несие сомасы (MIN)
SELECT MIN(principal_amount) AS min_loan FROM loans;

-- 5. Ең көп депозит сомасы (MAX)
SELECT MAX(amount) AS max_deposit FROM deposits;


-- 3. Топтау және сүзу (Кемінде 5 GROUP BY және 5 HAVING)

-- 1. Мәртебе бойынша шоттар саны (GROUP BY + HAVING)
SELECT status, COUNT(*) AS cnt
FROM accounts
WHERE balance > 0
GROUP BY status
HAVING COUNT(*) >= 1;

-- 2. Валюта бойынша орташа баланс (GROUP BY + HAVING)
SELECT currency_id, AVG(balance) AS avg_bal
FROM accounts
WHERE status = 'Active'
GROUP BY currency_id
HAVING AVG(balance) > 1000;

-- 3. Филиал бойынша клиенттер саны (GROUP BY + HAVING)
SELECT branch_id, COUNT(*) AS client_cnt
FROM clients
WHERE registration_date >= '2024-01-01'
GROUP BY branch_id
HAVING COUNT(*) >= 1;

-- 4. Несие мәртебесі бойынша жалпы сома (GROUP BY + HAVING)
SELECT status, SUM(principal_amount) AS total_loan
FROM loans
WHERE principal_amount > 500000
GROUP BY status
HAVING SUM(principal_amount) >= 1000000;

-- 5. Транзакция мәртебесі бойынша сомалар қосындысы (GROUP BY + HAVING)
SELECT status, SUM(amount) AS total_tx
FROM transactions
WHERE amount > 10000
GROUP BY status
HAVING SUM(amount) > 20000;


-- 4. Реляциялық JOIN (Кемінде 8 JOIN сұранысы, кемінде 2-еуі 3+ кесте)

-- 1. INNER JOIN: Клиенттер мен олардың шоттары
SELECT c.first_name, c.last_name, a.iban, a.balance
FROM clients c
INNER JOIN accounts a ON c.client_id = a.client_id;

-- 2. LEFT JOIN: Барлық клиенттер және олардың несиелері (несиесі жоқтары да шығады)
SELECT c.first_name, c.last_name, l.principal_amount, l.status
FROM clients c
LEFT JOIN loans l ON c.client_id = l.client_id;

-- 3. RIGHT JOIN: Барлық шоттар және оларға бекітілген карталар
SELECT c.card_number, c.status AS card_status, a.iban
FROM cards c
RIGHT JOIN accounts a ON c.account_id = a.account_id;

-- 4. FULL OUTER JOIN (PostgreSQL-де тікелей FULL OUTER JOIN қолданылады, қажет болса UNION-мен де жазуға болады)
SELECT c.client_id, c.first_name, d.amount AS deposit_amount
FROM clients c
FULL OUTER JOIN deposits d ON c.client_id = d.client_id;

-- Егер міндетті түрде FULL OUTER JOIN (UNION) түрінде көрсету керек болса:
SELECT c.first_name, d.amount
FROM clients c LEFT JOIN deposits d ON c.client_id = d.client_id
UNION
SELECT c.first_name, d.amount
FROM clients c RIGHT JOIN deposits d ON c.client_id = d.client_id;

-- 5. 3 кесте (JOIN): Клиент + Шот + Валюта атауы
SELECT c.first_name, c.last_name, a.iban, cur.currency_code
FROM clients c
JOIN accounts a ON c.client_id = a.client_id
JOIN currencies cur ON a.currency_id = cur.currency_id;

-- 6. 3 кесте (JOIN): Клиент + Филиал + Шот
SELECT c.first_name, b.branch_name, a.balance
FROM clients c
JOIN branches b ON c.branch_id = b.branch_id
JOIN accounts a ON c.client_id = a.client_id;

-- 7. 4 кесте (JOIN): Клиент + Шот + Транзакция + Транзакция түрі
SELECT c.last_name, a.iban, tt.type_name, t.amount
FROM clients c
JOIN accounts a ON c.client_id = a.client_id
JOIN transactions t ON a.account_id = t.account_id
JOIN transaction_types tt ON t.transaction_type_id = tt.transaction_type_id;

-- 8. JOIN: Несиелер және несие төлемдері
SELECT l.loan_id, l.principal_amount, lp.payment_date, lp.amount AS paid_amount
FROM loans l
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id;


-- 5. Шартты логика — CASE WHEN (Кемінде 4 сұраныс)

-- 1. Баланс бойынша клиент сегменті
SELECT account_id, iban, balance,
    CASE
        WHEN balance >= 1500000 THEN 'VIP клиент'
        WHEN balance >= 500000 THEN 'Орташа сегмент'
        ELSE 'Базалық сегмент'
    END AS client_segment
FROM accounts;

-- 2. Несие мәртебесін қазақша көрсету
SELECT loan_id, principal_amount, status,
    CASE
        WHEN status = 'Overdue' THEN 'Мерзімі өткен (Ескерту)'
        WHEN status = 'Active' THEN 'Белсенді'
        ELSE 'Басқа'
    END AS status_kz
FROM loans;

-- 3. Карта мәртебесі бойынша қолжетімділік
SELECT card_id, card_number,
    CASE
        WHEN status = 'Active' THEN 'Қолдануға болады'
        ELSE 'Бұғатталған'
    END AS availability
FROM cards;

-- 4. Транзакция сомасына қарай бонус есептеу
SELECT transaction_id, amount,
    CASE
        WHEN amount >= 300000 THEN amount * 0.02
        WHEN amount >= 100000 THEN amount * 0.01
        ELSE 0
    END AS bonus_amount
FROM transactions;


-- 6. Деректерді басқару (UPDATE, DELETE, ALTER TABLE, DROP TABLE)

-- 1. UPDATE (1): Шот балансын жаңарту
UPDATE accounts
SET balance = balance + 50000
WHERE account_id = 3;

-- 2. UPDATE (2): Несие мәртебесін өзгерту
UPDATE loans
SET status = 'Active'
WHERE loan_id = 2;

-- 3. DELETE (1): Қате өткен аударымды өшіру
DELETE FROM transfers
WHERE status = 'Failed';

-- 4. ALTER TABLE (1): clients кестесіне жаңа баған қосу
ALTER TABLE clients
ADD COLUMN birth_date DATE;

-- 5. ALTER TABLE (2): қосылған бағанның атын өзгерту
ALTER TABLE clients
RENAME COLUMN birth_date TO dob;

-- 6. DROP TABLE (1): Тестілік кесте құрып, оны өшіру
CREATE TABLE temp_test_table (
    id SERIAL PRIMARY KEY,
    note VARCHAR(50)
);

DROP TABLE temp_test_table;
