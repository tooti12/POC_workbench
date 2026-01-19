#!/usr/bin/env python3
"""
Simple Python Hello World Script
This demonstrates Python is working in Posit Workbench
"""

import sys
import platform

# Print a greeting
print("Hello from Python!")
print("=" * 40)

# Show Python version
print(f"Python Version: {sys.version}")
print(f"Platform: {platform.platform()}")

# Simple calculation
result = 2 + 2
print(f"2 + 2 = {result}")

# Create a simple list
numbers = [1, 2, 3, 4, 5]
print(f"Sum of 1-5: {sum(numbers)}")

# Create a simple dictionary
person = {
    "name": "Alice",
    "age": 25,
    "score": 85
}

print("\nSample Dictionary:")
for key, value in person.items():
    print(f"  {key}: {value}")

# Simple list comprehension
squares = [x**2 for x in range(1, 6)]
print(f"\nSquares of 1-5: {squares}")

print("\n" + "=" * 40)
print("✓ Python environment is working!")
print("Try running: import numpy; print(numpy.__version__)")
