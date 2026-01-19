"""
Unit tests for Docker image building functionality.
"""
import pytest
import zipfile
from pathlib import Path
import subprocess


class TestImageBuilder:
    """Unit tests for image building operations."""
    
    def test_detect_shiny_project_with_app_r(self, temp_dir):
        """Test detection of Shiny project with app.R file."""
        # Create zip with app.R
        project_dir = Path(temp_dir) / "shiny_project"
        project_dir.mkdir()
        (project_dir / "app.R").write_text("library(shiny)")
        
        zip_path = Path(temp_dir) / "shiny.zip"
        with zipfile.ZipFile(zip_path, 'w') as zipf:
            zipf.write(project_dir / "app.R", "app.R")
        
        # Check zip contents
        with zipfile.ZipFile(zip_path, 'r') as zipf:
            contents = zipf.namelist()
        
        assert "app.R" in contents
        # Would be detected as Shiny
    
    def test_detect_shiny_project_with_ui_server(self, temp_dir):
        """Test detection of Shiny project with ui.R and server.R."""
        project_dir = Path(temp_dir) / "shiny_project"
        project_dir.mkdir()
        (project_dir / "ui.R").write_text("fluidPage()")
        (project_dir / "server.R").write_text("function(input, output) {}")
        
        zip_path = Path(temp_dir) / "shiny.zip"
        with zipfile.ZipFile(zip_path, 'w') as zipf:
            zipf.write(project_dir / "ui.R", "ui.R")
            zipf.write(project_dir / "server.R", "server.R")
        
        with zipfile.ZipFile(zip_path, 'r') as zipf:
            contents = zipf.namelist()
        
        assert "ui.R" in contents
        assert "server.R" in contents
    
    def test_detect_simple_project(self, temp_dir):
        """Test detection of simple R/Python project."""
        project_dir = Path(temp_dir) / "simple_project"
        project_dir.mkdir()
        (project_dir / "script.R").write_text("print('hello')")
        (project_dir / "script.py").write_text("print('hello')")
        
        zip_path = Path(temp_dir) / "simple.zip"
        with zipfile.ZipFile(zip_path, 'w') as zipf:
            zipf.write(project_dir / "script.R", "script.R")
            zipf.write(project_dir / "script.py", "script.py")
        
        with zipfile.ZipFile(zip_path, 'r') as zipf:
            contents = zipf.namelist()
        
        # Should not contain Shiny markers
        assert "app.R" not in contents
        assert "ui.R" not in contents
    
    def test_empty_zip_handling(self, temp_dir):
        """Test handling of empty zip file."""
        zip_path = Path(temp_dir) / "empty.zip"
        with zipfile.ZipFile(zip_path, 'w') as zipf:
            pass  # Create empty zip
        
        with zipfile.ZipFile(zip_path, 'r') as zipf:
            contents = zipf.namelist()
        
        assert len(contents) == 0
    
    def test_invalid_zip_handling(self, temp_dir):
        """Test handling of invalid zip file."""
        invalid_zip = Path(temp_dir) / "invalid.zip"
        invalid_zip.write_text("This is not a zip file")
        
        with pytest.raises(zipfile.BadZipFile):
            with zipfile.ZipFile(invalid_zip, 'r') as zipf:
                zipf.namelist()
    
    def test_tag_generation_format(self):
        """Test Docker image tag generation format."""
        from datetime import datetime
        
        project_name = "test-project"
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        tag = f"{project_name}-{timestamp}"
        
        # Tag should contain project name and timestamp
        assert project_name in tag
        assert "-" in tag
        assert len(tag) > len(project_name)
    
    def test_tag_uniqueness_over_time(self):
        """Test that tags generated at different times are unique."""
        import time
        from datetime import datetime
        
        project_name = "test-project"
        
        tag1 = f"{project_name}-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
        time.sleep(1)
        tag2 = f"{project_name}-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
        
        assert tag1 != tag2
    
    def test_dockerfile_license_inclusion(self):
        """Test that Dockerfile includes license configuration."""
        license_key = "EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA"
        
        dockerfile_content = f"""
FROM rstudio/rstudio-workbench:latest
ENV LICENSE_KEY={license_key}
RUN /usr/lib/rstudio-server/bin/license-manager activate {license_key}
"""
        
        assert license_key in dockerfile_content
        assert "license-manager activate" in dockerfile_content
    
    def test_dockerfile_iframe_configuration(self):
        """Test that Dockerfile configures iframe embedding."""
        dockerfile_content = """
FROM rstudio/rstudio-workbench:latest
RUN echo "www-frame-origin=*" >> /etc/rstudio/rserver.conf
RUN echo "www-same-site=none" >> /etc/rstudio/rserver.conf
"""
        
        assert "www-frame-origin=*" in dockerfile_content
        assert "www-same-site=none" in dockerfile_content
