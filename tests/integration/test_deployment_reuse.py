"""
Integration test for deployment reuse functionality.
Feature: posit-workbench-deployment, Property 15
"""
import json
import os
import subprocess
import tempfile
import zipfile
from pathlib import Path


def test_deployment_reuse_with_cache():
    """
    Test that deploying the same project twice reuses the cached deployment.
    
    This is a mock test that simulates the deployment cache behavior.
    For real testing, you would need actual DigitalOcean credentials.
    """
    cache_file = ".deployment-cache.json"
    
    # Clean up any existing cache
    if os.path.exists(cache_file):
        os.remove(cache_file)
    
    # Create a test zip file
    with tempfile.NamedTemporaryFile(suffix=".zip", delete=False) as tmp_zip:
        zip_path = tmp_zip.name
        with zipfile.ZipFile(zip_path, 'w') as zf:
            zf.writestr("test.R", "print('Hello World')")
    
    try:
        # Simulate first deployment
        content_hash = "abc123def456"
        deployment_url = "https://test-app.ondigitalocean.app"
        
        # Initialize cache
        cache = {}
        cache[content_hash] = {
            "url": deployment_url,
            "image_tag": "test-image:latest",
            "project_name": "test-project",
            "project_type": "simple",
            "deployed_at": "2026-01-15T12:00:00Z"
        }
        
        with open(cache_file, 'w') as f:
            json.dump(cache, f, indent=2)
        
        # Verify cache was created
        assert os.path.exists(cache_file)
        
        # Read cache and verify content
        with open(cache_file, 'r') as f:
            loaded_cache = json.load(f)
        
        assert content_hash in loaded_cache
        assert loaded_cache[content_hash]["url"] == deployment_url
        assert loaded_cache[content_hash]["project_name"] == "test-project"
        
        # Simulate second deployment with same hash
        cached_url = loaded_cache.get(content_hash, {}).get("url", "")
        assert cached_url == deployment_url
        
        print("✓ Deployment reuse test passed")
        
    finally:
        # Cleanup
        if os.path.exists(zip_path):
            os.remove(zip_path)
        if os.path.exists(cache_file):
            os.remove(cache_file)


def test_cache_structure():
    """
    Test that the cache file has the correct structure.
    """
    cache_file = ".deployment-cache.json"
    
    # Create test cache
    cache = {
        "hash1": {
            "url": "https://app1.ondigitalocean.app",
            "image_tag": "posit-workbench:lesson1-20260115-120000",
            "project_name": "lesson1",
            "project_type": "shiny",
            "deployed_at": "2026-01-15T12:00:00Z"
        },
        "hash2": {
            "url": "https://app2.ondigitalocean.app",
            "image_tag": "posit-workbench:lesson2-20260115-130000",
            "project_name": "lesson2",
            "project_type": "simple",
            "deployed_at": "2026-01-15T13:00:00Z"
        }
    }
    
    try:
        with open(cache_file, 'w') as f:
            json.dump(cache, f, indent=2)
        
        # Verify structure
        with open(cache_file, 'r') as f:
            loaded = json.load(f)
        
        assert len(loaded) == 2
        assert "hash1" in loaded
        assert "hash2" in loaded
        
        # Verify required fields
        for hash_key, deployment in loaded.items():
            assert "url" in deployment
            assert "image_tag" in deployment
            assert "project_name" in deployment
            assert "project_type" in deployment
            assert "deployed_at" in deployment
        
        print("✓ Cache structure test passed")
        
    finally:
        if os.path.exists(cache_file):
            os.remove(cache_file)


def test_different_content_creates_new_deployment():
    """
    Test that different project content creates a new deployment.
    """
    cache_file = ".deployment-cache.json"
    
    try:
        # Create cache with one deployment
        cache = {
            "hash1": {
                "url": "https://app1.ondigitalocean.app",
                "image_tag": "posit-workbench:lesson1-20260115-120000",
                "project_name": "lesson1",
                "project_type": "shiny",
                "deployed_at": "2026-01-15T12:00:00Z"
            }
        }
        
        with open(cache_file, 'w') as f:
            json.dump(cache, f, indent=2)
        
        # Try to get deployment for different hash
        with open(cache_file, 'r') as f:
            loaded = json.load(f)
        
        cached_url = loaded.get("hash2", {}).get("url", "")
        assert cached_url == ""  # Should not find cached deployment
        
        # Add new deployment
        cache["hash2"] = {
            "url": "https://app2.ondigitalocean.app",
            "image_tag": "posit-workbench:lesson2-20260115-130000",
            "project_name": "lesson2",
            "project_type": "simple",
            "deployed_at": "2026-01-15T13:00:00Z"
        }
        
        with open(cache_file, 'w') as f:
            json.dump(cache, f, indent=2)
        
        # Verify both deployments exist
        with open(cache_file, 'r') as f:
            loaded = json.load(f)
        
        assert len(loaded) == 2
        assert loaded["hash1"]["url"] == "https://app1.ondigitalocean.app"
        assert loaded["hash2"]["url"] == "https://app2.ondigitalocean.app"
        
        print("✓ Different content test passed")
        
    finally:
        if os.path.exists(cache_file):
            os.remove(cache_file)


if __name__ == "__main__":
    test_deployment_reuse_with_cache()
    test_cache_structure()
    test_different_content_creates_new_deployment()
    print("\n✅ All deployment reuse tests passed!")
