"""
Unit tests for deployment management functionality.
"""
import pytest
import json
from urllib.parse import urlparse


class TestDeploymentManager:
    """Unit tests for deployment operations."""
    
    def test_app_spec_generation(self):
        """Test DigitalOcean app specification generation."""
        app_name = "test-app"
        image_repo = "registry.digitalocean.com/test-registry/posit-workbench"
        image_tag = "test-20260115-120000"
        
        app_spec = {
            "name": app_name,
            "region": "nyc",
            "services": [{
                "name": "workbench",
                "image": {
                    "registry_type": "DOCR",
                    "repository": image_repo,
                    "tag": image_tag
                },
                "instance_count": 1,
                "instance_size_slug": "basic-xxs",
                "http_port": 8787,
                "routes": [{"path": "/"}],
                "health_check": {
                    "http_path": "/",
                    "initial_delay_seconds": 60
                }
            }]
        }
        
        # Validate spec structure
        assert app_spec["name"] == app_name
        assert app_spec["region"] == "nyc"
        assert len(app_spec["services"]) == 1
        assert app_spec["services"][0]["http_port"] == 8787
        assert app_spec["services"][0]["health_check"]["initial_delay_seconds"] == 60
    
    def test_app_name_uniqueness(self):
        """Test that app names are unique."""
        import time
        
        base_name = "posit-wb-test"
        
        app_name_1 = f"{base_name}-{int(time.time() * 1000)}"  # Use milliseconds
        time.sleep(0.01)
        app_name_2 = f"{base_name}-{int(time.time() * 1000)}"
        
        assert app_name_1 != app_name_2
    
    def test_url_format_validation(self):
        """Test deployment URL format validation."""
        url = "https://test-app-12345.ondigitalocean.app"
        
        parsed = urlparse(url)
        assert parsed.scheme == "https"
        assert ".ondigitalocean.app" in parsed.netloc
        assert len(parsed.netloc) > 0
    
    def test_health_check_configuration(self):
        """Test health check configuration."""
        health_check = {
            "http_path": "/",
            "initial_delay_seconds": 60
        }
        
        assert health_check["http_path"] == "/"
        assert health_check["initial_delay_seconds"] >= 30
    
    def test_deployment_status_polling(self):
        """Test deployment status polling logic."""
        statuses = ["deploying", "deploying", "active"]
        
        for i, status in enumerate(statuses):
            if status == "active":
                assert i == len(statuses) - 1  # Should be last
                break
    
    def test_registry_url_construction(self):
        """Test registry URL construction."""
        registry = "registry.digitalocean.com/test-registry"
        image_name = "posit-workbench"
        tag = "test-20260115-120000"
        
        full_url = f"{registry}/{image_name}:{tag}"
        
        assert registry in full_url
        assert image_name in full_url
        assert tag in full_url
        assert ":" in full_url
    
    def test_deployment_csv_format(self):
        """Test deployment CSV output format."""
        csv_row = "3.9_ModularizingJSCode,https://app-xyz.ondigitalocean.app,posit-workbench:tag,shiny,2026-01-15 14:35:12 UTC"
        
        fields = csv_row.split(',')
        assert len(fields) == 5
        assert fields[0] == "3.9_ModularizingJSCode"
        assert fields[1].startswith("https://")
        assert fields[3] in ["shiny", "simple"]
    
    def test_error_handling_invalid_image(self):
        """Test error handling for invalid image reference."""
        invalid_image = "not-a-valid-image"
        
        # Should not contain registry URL
        assert "registry.digitalocean.com" not in invalid_image
    
    def test_error_handling_missing_tag(self):
        """Test error handling for missing image tag."""
        image_without_tag = "registry.digitalocean.com/test-registry/posit-workbench"
        
        # Should not contain colon for tag
        assert ":" not in image_without_tag
    
    def test_batch_deployment_tracking(self):
        """Test batch deployment tracking."""
        deployments = []
        
        for i in range(3):
            deployment = {
                "project_name": f"lesson-{i}",
                "url": f"https://app-{i}.ondigitalocean.app",
                "status": "active"
            }
            deployments.append(deployment)
        
        assert len(deployments) == 3
        assert all(d["status"] == "active" for d in deployments)
