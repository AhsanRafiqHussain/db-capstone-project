# 🍋 Little Lemon — Database Engineering Capstone Project

## Project Overview
This capstone project demonstrates the complete implementation of a restaurant booking and order management system for **Little Lemon**, a fictional Mediterranean restaurant. The project covers database design, SQL stored procedures, data analytics with Tableau, and a Python database client.

---

## 📁 Repository Structure

```
LittleLemon-Capstone/
│
├── SQL/
│   └── LittleLemon_Complete.sql       # Full DB schema + sample data + stored procedures
│
├── Python/
│   └── LittleLemon_Client.py          # Jupyter Notebook Python database client
│
├── Diagrams/
│   ├── LittleLemon_ER_Diagram.png     # Entity Relationship Diagram
│   ├── LittleLemon_StoredProcedures.png  # Stored Procedures Reference
│   └── LittleLemon_Tableau_Dashboard.png # Tableau Dashboard Preview
│
└── README.md
```

---

## 🗄️ Database Schema

The `LittleLemonDB` database contains 6 tables in **3rd Normal Form (3NF)**:

| Table | Description |
|-------|-------------|
| `Customer` | Stores customer contact information |
| `Staff` | Stores staff roles and salary details |
| `Booking` | Manages table reservations |
| `Menu` | Stores menu items, categories and prices |
| `Orders` | Records all customer orders |
| `OrderDeliveryStatus` | Tracks delivery status per order |

---

## ⚙️ Stored Procedures

| Procedure | Parameters | Description |
|-----------|-----------|-------------|
| `GetMaxQuantity()` | None | Returns max quantity ordered |
| `CheckBooking()` | date, tableNumber | Checks if table is booked |
| `AddValidBooking()` | date, tableNumber, custID | Books table with ROLLBACK if taken |
| `ManageBooking()` | date, tableNumber | Manages booking status |
| `AddBooking()` | bookingID, custID, date, tableNumber | Adds new booking |
| `UpdateBooking()` | bookingID, newDate | Updates booking date |
| `CancelBooking()` | bookingID | Cancels/deletes a booking |

---

## 📊 Tableau Dashboard

The Tableau workbook connects to `LittleLemonDB` Excel data (21,000 records, 2019–2023) and includes:

- **Customer Sales Bar Chart** — filtered to Sales ≥ $70
- **Sales Trend Line Chart** — 2019 to 2022
- **Sales Bubble Chart** — all customers with profit on hover
- **Cuisine Sales Bar Chart** — Turkish, Italian, Greek (2020–2022)
- **Interactive Dashboard** — Bar + Bubble combined

---

## 🐍 Python Client

Built with **Jupyter Notebook** and **mysql-connector-python**:

- Connects to `LittleLemonDB`
- Executes `SHOW tables`
- JOIN query: Customers + Orders (TotalCost > $60)
- Calls all stored procedures programmatically

### Setup

```bash
pip install mysql-connector-python
pip install jupyter
jupyter notebook
```

---

## 🚀 How to Run

### 1. Set up the database
```sql
-- In MySQL Workbench:
SOURCE LittleLemon_Complete.sql;
```

### 2. Test stored procedures
```sql
CALL GetMaxQuantity();
CALL CheckBooking('2022-10-10', 5);
CALL AddBooking(5, 2, '2022-12-01', 4);
CALL UpdateBooking(1, '2022-12-15');
CALL CancelBooking(5);
CALL AddValidBooking('2022-10-10', 5, 2);  -- ROLLBACK test
CALL AddValidBooking('2022-12-20', 6, 3);  -- COMMIT test
```

### 3. Run Python client
```bash
jupyter notebook LittleLemon_Client.py
# Update username/password in Cell 2, then run all cells
```

---

## ✅ Grading Checklist

- [x] GitHub repo created with appropriate project
- [x] ER Diagram showing table connections (PNG)
- [x] MySQL Workbench data model
- [x] SQL schema file
- [x] Tableau workbook with all worksheets and dashboards
- [x] `GetMaxQuantity()` procedure implemented
- [x] `ManageBooking()` procedure implemented
- [x] `UpdateBooking()` procedure implemented
- [x] `AddBooking()` procedure implemented
- [x] `CancelBooking()` procedure implemented

---

## 🛠️ Technologies Used

- **MySQL** / MySQL Workbench
- **Python 3** / Jupyter Notebook
- **mysql-connector-python**
- **Tableau Desktop**
- **Git** / GitHub
