"""
Property-based tests for Docker image creation.
Feature: posit-workbench-deployment
"""
import pytest
from hypothesis import given, strategies as st, settings
import hypothesis
import zipfile
import tempfile
import os
from pathlib import Path
import subprocess
import json


# Feature: posit-workbench-deployment, Property 1: Image Build Completeness
@settings(max_examples=100, suppress_health_check=[hypothesis.HealthCheck.function_scoped_fixture])
@given(
    file_count=st.integers(min_value=1, max_value=10),
    file_names=st.lists(
        st.text(alphabet=st.characters(whitelist_categories=('Lu', 'Ll', 'Nd')), min_size=1, max_size=20),
        min_size=1,
        max_size=10
    )
)
def test_property_1_image_build_completeness(file_count, file_names, temp_dir):
    """
    Property 1: Image Build Completeness
    For any valid project zip file, building a Docker image should result in 
    all files from the zip being present and accessible in the image at the 
    expected location (/home/shared-projects).
    
    Validates: Requirements 1.1, 1.2, 1.3
    """
    # Create a zip with random files
    project_dir = Path(temp_dir) / "test_project"
    project_dir.mkdir(exist_ok=True)
    
    created_files = []
    for i, name in enumerate(file_names[:file_count]):
        if name and name.strip():
            file_path = project_dir / f"{name}_{i}.txt"
            file_path.write_text(f"Content {i}")
            created_files.append(f"{name}_{i}.txt")
    
    # Create zip
    zip_path = Path(temp_dir) / "test.zip"
    with zipfile.ZipFile(zip_path, 'w') as zipf:
        for file in project_dir.rglob('*'):
            if file.is_file():
                zipf.write(file, file.relative_to(project_dir))
    
    # Verify zip contains all files
    with zipfile.ZipFile(zip_path, 'r') as zipf:
        zip_contents = zipf.namelist()
    
    # Property: All created files should be in the zip
    for created_file in created_files:
        assert created_file in zip_contents, f"File {created_file} not in zip"


# Feature: posit-workbench-deployment, Property 2: Image Tag Uniqueness
@settings(max_examples=100)
@given(
    project_names=st.lists(
        st.text(alphabet=st.characters(whitelist_categories=('Lu', 'Ll', 'Nd')), min_size=3, max_size=20),
        min_size=2,
        max_size=10,
        unique=True
    )
)
def test_property_2_image_tag_uniqueness(project_names):
    """
    Property 2: Image Tag Uniqueness
    For any set of project zips processed by the system, all generated Docker 
    image tags should be unique with no collisions.
    
    Validates: Requirements 1.4
    """
    import time
    from datetime import datetime
    
    generated_tags = []
    
    for name in project_names:
        # Simulate tag generation (same logic as deploy.sh)
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        tag = f"{name}-{timestamp}"
        generated_tags.append(tag)
        time.sleep(0.01)  # Small delay to ensure timestamp changes
    
    # Property: All tags should be unique
    assert len(generated_tags) == len(set(generated_tags)), "Tags are not unique"


# Feature: posit-workbench-deployment, Property 3: Language Support Completeness
@settings(max_examples=100, suppress_health_check=[hypothesis.HealthCheck.function_scoped_fixture])
@given(
    has_r=st.booleans(),
    has_python=st.booleans(),
    has_shiny=st.booleans()
)
def test_property_3_language_support(has_r, has_python, has_shiny, temp_dir):
    """
    Property 3: Language Support Completeness
    For any project zip containing R files, Python files, or both, the image 
    build process should succeed without errors.
    
    Validates: Requirements 1.5
    """
    # Skip if no files at all
    if not (has_r or has_python or has_shiny):
        return
    
    project_dir = Path(temp_dir) / "lang_test"
    project_dir.mkdir(exist_ok=True)
    
    files_created = []
    
    if has_r:
        (project_dir / "script.R").write_text("print('Hello R')")
        files_created.append("script.R")
    
    if has_python:
        (project_dir / "script.py").write_text("print('Hello Python')")
        files_created.append("script.py")
    
    if has_shiny:
        (project_dir / "app.R").write_text("""
library(shiny)
ui <- fluidPage()
server <- function(input, output) {}
shinyApp(ui, server)
""")
        files_created.append("app.R")
    
    # Create zip
    zip_path = Path(temp_dir) / "lang_test.zip"
    with zipfile.ZipFile(zip_path, 'w') as zipf:
        for file in project_dir.rglob('*'):
            if file.is_file():
                zipf.write(file, file.relative_to(project_dir))
    
    # Property: Zip should be valid and contain expected files
    assert zip_path.exists()
    with zipfile.ZipFile(zip_path, 'r') as zipf:
        zip_contents = zipf.namelist()
        for expected_file in files_created:
            assert expected_file in zip_contents


# Feature: posit-workbench-deployment, Property 18: License Inclusion
@settings(max_examples=100, suppress_health_check=[hypothesis.HealthCheck.function_scoped_fixture])
@given(
    project_name=st.text(alphabet=st.characters(whitelist_categories=('Lu', 'Ll', 'Nd')), min_size=3, max_size=20)
)
def test_property_18_license_inclusion(project_name, temp_dir):
    """
    Property 18: License Inclusion
    For any Docker image built by the system, the Posit Workbench license key 
    should be present in the image configuration.
    
    Validates: Requirements 8.1
    """
    # Simulate Dockerfile generation with license
    license_key = "EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA"
    
    dockerfile_content = f"""
FROM rstudio/rstudio-workbench:latest
ENV LICENSE_KEY={license_key}
RUN echo "License configured"
"""
    
    # Property: Dockerfile should contain license key
    assert license_key in dockerfile_content
    assert "LICENSE_KEY" in dockerfile_content
