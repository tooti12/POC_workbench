"""
Pytest configuration and shared fixtures for test suite.
"""
import pytest
import tempfile
import shutil
import os
from pathlib import Path


@pytest.fixture
def temp_dir():
    """Create a temporary directory for tests."""
    temp_path = tempfile.mkdtemp()
    yield temp_path
    shutil.rmtree(temp_path, ignore_errors=True)


@pytest.fixture
def sample_zip_file(temp_dir):
    """Create a sample zip file for testing."""
    import zipfile
    
    # Create sample project structure
    project_dir = Path(temp_dir) / "sample_project"
    project_dir.mkdir()
    
    # Create sample R file
    (project_dir / "app.R").write_text("""
library(shiny)
ui <- fluidPage(titlePanel("Test App"))
server <- function(input, output) {}
shinyApp(ui = ui, server = server)
""")
    
    # Create zip
    zip_path = Path(temp_dir) / "sample_project.zip"
    with zipfile.ZipFile(zip_path, 'w') as zipf:
        for file in project_dir.rglob('*'):
            if file.is_file():
                zipf.write(file, file.relative_to(project_dir))
    
    return str(zip_path)


@pytest.fixture
def sample_simple_zip(temp_dir):
    """Create a simple R/Python project zip (not Shiny)."""
    import zipfile
    
    project_dir = Path(temp_dir) / "simple_project"
    project_dir.mkdir()
    
    # Create simple R file
    (project_dir / "script.R").write_text("print('Hello from R')")
    
    # Create simple Python file
    (project_dir / "script.py").write_text("print('Hello from Python')")
    
    # Create zip
    zip_path = Path(temp_dir) / "simple_project.zip"
    with zipfile.ZipFile(zip_path, 'w') as zipf:
        for file in project_dir.rglob('*'):
            if file.is_file():
                zipf.write(file, file.relative_to(project_dir))
    
    return str(zip_path)


@pytest.fixture
def mock_registry_url():
    """Mock DigitalOcean registry URL."""
    return "registry.digitalocean.com/test-registry"


@pytest.fixture
def mock_deployment_url():
    """Mock deployment URL."""
    return "https://test-app-12345.ondigitalocean.app"
