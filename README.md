# Banking Management System (SQL, PostgreSQL)

Банк басқару жүйесінің дерекқоры: 15 кесте, тест деректері және SQL сұраныстары.

## Файлдар

| Файл | Мазмұны |
|------|---------|
| `01_schema_and_data.sql` | Кестелерді құру (CREATE TABLE) және тест деректерін енгізу (INSERT) |
| `02_queries.sql` | Сүзу, агрегаттау, GROUP BY/HAVING, JOIN, CASE WHEN, UPDATE/DELETE/ALTER/DROP сұраныстары |

## Іске қосу

1. PostgreSQL-де жаңа дерекқор құрыңыз (мысалы `banking`).
2. Алдымен `01_schema_and_data.sql`, содан кейін `02_queries.sql` орындаңыз.

Командалық жолмен:

```bash
psql -U postgres -d banking -f 01_schema_and_data.sql
psql -U postgres -d banking -f 02_queries.sql
```
"# Bank" 
"# zhako" 
