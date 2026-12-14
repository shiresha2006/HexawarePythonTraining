def greet():
    print("Welcome to Python")

def add(a, b):
    print("Addition:", a + b)

def subtract(a, b):
    print("Subtraction:", a - b)

def square(n):
    print("Square:", n * n)

def is_even(n):
    if n % 2 == 0:
        print("Even number")
    else:
        print("Odd number")

greet()
add(10, 5)
subtract(10, 5)
square(4)
is_even(8)

class Employee:

    def display(self):
        print("Employee Management System")

    def employee_name(self):
        print("Employee Name: Ravi")

    def employee_age(self):
        print("Employee Age: 25")

    def calculate_salary(self, basic_salary, bonus):
        print("Total Salary:", basic_salary + bonus)

    def employee_status(self):
        print("Employee Status: Active")

emp = Employee()
emp.display()
emp.employee_name()
emp.employee_age()
emp.calculate_salary(30000, 5000)
emp.employee_status()