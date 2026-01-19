"""
End-to-end tests that prove the deployment system works.
These tests actually deploy to DigitalOcean and verify functionality.

WARNING: These tests will incur DigitalOcean costs!
Set ENABLE_E2E_TESTS=true to run them.
"""
import os
import subprocess
import time
import requests
from pathlib import Path
import pytest


# Only run if explicitly enabled
pytestmark = pytest.mark.skipif(
    os.getenv("ENABLE_E2E_TESTS") != "true",
    reason="E2E tests disabled. Set ENABLE_E2E_TESTS=true to run."
)


@pytest.fixture(scope="module")
def deployed_url():
    """Deploy a test project and return the URL."""
    # Create test zip if needed
    test_zip = Path("examples/hello-world.zip")
    if not test_zip.exists():
        subprocess.run([
            "powershell", "-Command",
            "Compress-Archive -Path examples/hello-world/* -DestinationPath examples/hello-world.zip -Force"
        ], check=True)
    
    # Deploy
    result = subprocess.run(
        ["deploy.bat", "single", str(test_zip)],
        capture_output=True,
        text=True
    )
    
    assert result.returncode == 0, f"Deployment failed: {result.stderr}"
    
    # Get URL
    url_file = Path(".last-deployment")
    assert url_file.exists(), "No deployment URL generated"
    
    url = url_file.read_text().strip()
    
    # Wait for deployment to be ready
    max_attempts = 60
    for i in range(max_attempts):
        try:
            response = requests.get(url, timeout=10, allow_redirects=False)
            if response.status_code in [200, 401, 302]:
                break
        except requests.RequestException:
            pass
        time.sleep(10)
    
    yield url
    
    # Cleanup handled manually


def test_deployment_url_accessible(deployed_url):
    """Prove: Zip → Docker → DigitalOcean works end-to-end."""
    response = requests.get(deployed_url, timeout=30, allow_redirects=False)
    assert response.status_code in [200, 401, 302], \
        f"Deployment not accessible: HTTP {response.status_code}"


def test_iframe_headers_configured(deployed_url):
    """Prove: Environment can be embedded in iframe."""
    response = requests.get(deployed_url, timeout=30, allow_redirects=False)
    headers = response.headers
    
    # Check for iframe-friendly headers
    # Note: Actual header names may vary based on Posit Workbench config
    assert any([
        'www-frame-origin' in str(headers).lower(),
        'x-frame-options' not in headers,  # Should NOT block frames
        'frame-ancestors' in str(headers).lower()
    ]), "Iframe headers not properly configured"


def test_authentication_required(deployed_url):
    """Prove: Basic authentication works."""
    response = requests.get(deployed_url, timeout=30, allow_redirects=False)
    
    # Should require authentication (401) or redirect to login (302)
    assert response.status_code in [401, 302], \
        f"Authentication not required: HTTP {response.status_code}"


def test_workbench_detected(deployed_url):
    """Prove: Posit Workbench is running."""
    response = requests.get(deployed_url, timeout=30, allow_redirects=True)
    content = response.text.lower()
    
    # Check for Posit Workbench indicators
    assert any([
        'rstudio' in content,
        'posit' in content,
        'workbench' in content
    ]), "Posit Workbench not detected in response"


def test_deployment_reuse():
    """Prove: Deployment reuse works."""
    test_zip = Path("examples/hello-world.zip")
    
    # First deployment
    result1 = subprocess.run(
        ["deploy.bat", "single", str(test_zip)],
        capture_output=True,
        text=True
    )
    url1 = Path(".last-deployment").read_text().strip()
    
    # Second deployment (should reuse)
    result2 = subprocess.run(
        ["deploy.bat", "single", str(test_zip)],
        capture_output=True,
        text=True
    )
    url2 = Path(".last-deployment").read_text().strip()
    
    # Should return same URL
    assert url1 == url2, "Deployment reuse failed"
    
    # Should mention reuse in output
    assert "already exists" in result2.stdout.lower() or \
           "reusing" in result2.stdout.lower(), \
           "Deployment reuse not indicated in output"


def test_automation_repeatable():
    """Prove: Entire flow can be automated."""
    test_zip = Path("examples/hello-world.zip")
    
    # Run deployment command
    result = subprocess.run(
        ["deploy.bat", "single", str(test_zip), "--force"],
        capture_output=True,
        text=True,
        timeout=1800  # 30 minutes max
    )
    
    # Should complete without manual intervention
    assert result.returncode == 0, \
        f"Automated deployment failed: {result.stderr}"
    
    # Should generate URL
    assert Path(".last-deployment").exists(), \
        "No deployment URL generated"
