# ============================================================
#  LITTLE LEMON DATABASE CLIENT
#  Run each cell in Jupyter Notebook sequentially
# ============================================================


# ============================================================
# CELL 1 — Install & Import mysql-connector
# ============================================================
# Run this in terminal first:
#   pip install mysql-connector-python

import mysql.connector as connector
print("mysql-connector imported successfully.")


# ============================================================
# CELL 2 — Establish Connection to LittleLemonDB
# ============================================================

connection = connector.connect(
    user     = "your_username",   # Replace with your MySQL username
    password = "your_password",   # Replace with your MySQL password
    db       = "LittleLemonDB"
)

cursor = connection.cursor()
print("Connection established successfully.")
print("Connected to database:", connection.database)


# ============================================================
# CELL 3 — Show All Tables in Database
# ============================================================

show_tables_query = "SHOW tables"
cursor.execute(show_tables_query)

results = cursor.fetchall()
print("\nTables in LittleLemonDB:")
for table in results:
    print(" -", table[0])


# ============================================================
# CELL 4 — Query: Customers who spent more than $60
#           (JOIN: Customer + Orders)
# ============================================================

query = """
    SELECT
        CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
        c.Phone,
        c.Email,
        o.TotalCost
    FROM Customer c
    JOIN Orders o ON c.CustomerID = o.CustomerID
    WHERE o.TotalCost > 60
    ORDER BY o.TotalCost DESC;
"""

cursor.execute(query)
results = cursor.fetchall()

print("\nCustomers with orders over $60:")
print(f"{'Full Name':<25} {'Phone':<15} {'Email':<30} {'Total Cost'}")
print("-" * 80)
for row in results:
    print(f"{row[0]:<25} {row[1]:<15} {row[2]:<30} ${row[3]}")


# ============================================================
# CELL 5 — Call GetMaxQuantity() Stored Procedure
# ============================================================

cursor.callproc("GetMaxQuantity")

for result in cursor.stored_results():
    print("\nMax Quantity Result:")
    print(result.fetchall())


# ============================================================
# CELL 6 — Call CheckBooking() Stored Procedure
# ============================================================

cursor.callproc("CheckBooking", ["2022-10-10", 5])

for result in cursor.stored_results():
    print("\nCheckBooking Result:")
    print(result.fetchone()[0])


# ============================================================
# CELL 7 — Call AddBooking() Stored Procedure
# ============================================================

cursor.callproc("AddBooking", [5, 2, "2022-12-01", 4])
connection.commit()

for result in cursor.stored_results():
    print("\nAddBooking Result:")
    print(result.fetchone()[0])


# ============================================================
# CELL 8 — Call UpdateBooking() Stored Procedure
# ============================================================

cursor.callproc("UpdateBooking", [1, "2022-12-15"])
connection.commit()

for result in cursor.stored_results():
    print("\nUpdateBooking Result:")
    print(result.fetchone()[0])


# ============================================================
# CELL 9 — Call CancelBooking() Stored Procedure
# ============================================================

cursor.callproc("CancelBooking", [5])
connection.commit()

for result in cursor.stored_results():
    print("\nCancelBooking Result:")
    print(result.fetchone()[0])


# ============================================================
# CELL 10 — Call AddValidBooking() — Test ROLLBACK
# ============================================================

# This should ROLLBACK (table 5 is already booked on 2022-10-10)
cursor.callproc("AddValidBooking", ["2022-10-10", 5, 2])

for result in cursor.stored_results():
    print("\nAddValidBooking (Rollback Test):")
    print(result.fetchone()[0])


# ============================================================
# CELL 11 — Call AddValidBooking() — Test COMMIT
# ============================================================

# This should COMMIT (new date and table)
cursor.callproc("AddValidBooking", ["2022-12-20", 6, 3])
connection.commit()

for result in cursor.stored_results():
    print("\nAddValidBooking (Commit Test):")
    print(result.fetchone()[0])


# ============================================================
# CELL 12 — View: All Orders with Customer Details
# ============================================================

cursor.execute("SELECT * FROM OrdersView LIMIT 10;")
rows = cursor.fetchall()

print("\nOrdersView (first 10 records):")
print(f"{'OrderID':<10} {'Date':<12} {'Qty':<5} {'Cost':<10} {'Customer':<20} {'Item'}")
print("-" * 75)
for row in rows:
    print(f"{row[0]:<10} {str(row[1]):<12} {row[2]:<5} ${row[3]:<9} {row[4]:<20} {row[5]}")


# ============================================================
# CELL 13 — Close Connection
# ============================================================

cursor.close()
connection.close()
print("\nConnection closed.")
