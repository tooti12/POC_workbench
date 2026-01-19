# Test Suite for Posit Workbench Deployment System

This directory contains property-based tests and unit tests for the deployment system.

## Test Structure

```
tests/
├── property/          # Property-based tests (18 properties)
├── unit/             # Unit tests for components
├── integration/      # Integration tests
└── fixtures/         # Test data and fixtures
```

## Running Tests

### All Tests
```bash
# Python tests
python -m pytest tests/ -v

# With coverage
python -m pytest tests/ --cov=. --cov-report=html
```

### Property Tests Only
```bash
python -m pytest tests/property/ -v
```

### Unit Tests Only
```bash
python -m pytest tests/unit/ -v
```

## Test Framework

- **Property-Based Testing**: Hypothesis (Python)
- **Unit Testing**: pytest
- **Minimum Iterations**: 100 per property test

## Requirements

Install test dependencies:
```bash
pip install pytest hypothesis pytest-cov
```
