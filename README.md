# Posit Workbench Deployment System

A comprehensive deployment system for Posit Workbench projects (Shiny apps and R/Python projects) to DigitalOcean App Platform with intelligent caching and batch deployment capabilities.

## Features

- **Universal Deployment**: Handles both Shiny applications and simple R/Python projects
- **Intelligent Caching**: Automatically reuses deployments for identical project content
- **Batch Processing**: Deploy multiple projects at once
- **Auto-Detection**: Automatically detects project type (Shiny vs simple)
- **Lesson Management**: Create and deploy lesson zip files from examples
- **Docker-Based**: Containerized deployments using RStudio Server
- **Authentication**: Built-in basic auth support
- **License Management**: Automatic license file handling

## Quick Start

### Prerequisites

- Docker installed and running
- DigitalOcean account with App Platform access
- `doctl` CLI installed and authenticated
- Docker registry access: `doctl registry login`

### Basic Usage

```bash
# Deploy a single project
scripts\deploy.bat single examples\hello-world.zip

# Deploy with force rebuild (skip cache)
scripts\deploy.bat single lesson-zips\3.9_ModularizingJSCode.zip --force

# Create lesson zips from examples
scripts\deploy.bat create-zips

# Batch deploy all lessons
scripts\deploy.bat batch lesson-zips
```

## Project Structure

```
.
├── docker/
│   └── Dockerfile              # Universal Dockerfile for all projects
├── scripts/
│   ├── deploy.bat              # Main deployment script (Windows)
│   ├── deploy.sh               # Main deployment script (Unix)
│   ├── create_lesson_zips.bat  # Lesson zip creation
│   └── validate-deployment.bat # Deployment validation
├── examples/                   # Example projects and lessons
├── lesson-zips/               # Generated lesson zip files
├── licenses/                  # Posit Workbench license files
├── auth/                      # Authentication configuration
├── tests/                     # Test suite
│   ├── unit/                 # Unit tests
│   ├── integration/          # Integration tests
│   ├── property/             # Property-based tests
│   └── e2e/                  # End-to-end tests
└── web/                       # Test HTML files for iframe embedding
```

## Deployment Commands

### Single Project Deployment

Deploy a single zip file:

```bash
scripts\deploy.bat single <zip-file> [--force]
```

**Options:**
- `--force`: Force new deployment, bypassing cache

**Examples:**
```bash
scripts\deploy.bat single examples\hello-world.zip
scripts\deploy.bat single lesson-zips\4.5_TeamPage.zip
scripts\deploy.bat single lesson-zips\5.2_ManifestServiceWorkerAndOfflinePage.zip --force
```

### Batch Deployment

Deploy all zip files in a directory:

```bash
scripts\deploy.bat batch <directory>
```

**Example:**
```bash
scripts\deploy.bat batch lesson-zips
```

Creates a `deployments.csv` file with all deployment URLs.

### Create Lesson Zips

Generate zip files from example folders:

```bash
scripts\deploy.bat create-zips
```

**How it works:**
1. Drop any `.zip` files into the `examples/` folder (the script will extract them automatically)
2. Or manually create folders directly in `examples/`
3. Run the script - it extracts any zip files and then zips all folders into `lesson-zips/`

The script dynamically discovers all folders in the `examples/` directory and creates corresponding zip files in `lesson-zips/`. Original zip files in `examples/` are removed after extraction.

## Deployment Caching

The system automatically caches deployments based on project content hash (SHA256). When you deploy the same project again:

1. Content hash is computed
2. Cache is checked for existing deployment
3. If found, existing URL is returned (no rebuild)
4. If not found, new deployment is created and cached

**Cache file:** `.deployment-cache.json`

**Benefits:**
- Faster redeployments
- Cost savings (no duplicate apps)
- Consistent URLs for identical content

**Override cache:**
```bash
scripts\deploy.bat single project.zip --force
```

## Project Types

### Shiny Applications

Detected by presence of:
- `app.R`
- `ui.R` and `server.R`
- `DESCRIPTION` file

**Features:**
- Full RStudio Server environment
- Automatic package installation
- `renv` support
- Node.js for JavaScript builds

### Simple R/Python Projects

Any project without Shiny files.

**Features:**
- RStudio Server IDE
- Python 3 support
- Common R packages pre-installed

## Docker Image

Based on `rocker/rstudio:latest` with:

- RStudio Server
- Python 3 + pip
- Node.js 18
- Common R packages (shiny, dplyr, ggplot2, etc.)
- Iframe embedding support
- Authentication enabled by default

**Default credentials:**
- Username: `rstudio`
- Password: `rstudio`

## Testing

Comprehensive test suite with property-based testing:

```bash
# Install test dependencies
pip install -r tests/requirements.txt

# Run all tests
python -m pytest tests/ -v

# Run with coverage
python -m pytest tests/ --cov=. --cov-report=html

# Run specific test types
python -m pytest tests/unit/ -v
python -m pytest tests/property/ -v
python -m pytest tests/integration/ -v
python -m pytest tests/e2e/ -v
```

**Test categories:**
- **Unit tests**: Component-level testing
- **Property tests**: 18 property-based tests using Hypothesis
- **Integration tests**: Deployment reuse and caching
- **E2E tests**: Full deployment workflows

## Configuration

### Authentication

Edit `auth/basic-auth.conf` to configure basic authentication.

### License

Place your Posit Workbench license file in the `licenses/` directory. The deployment script automatically detects and includes it.

### Registry

Default registry: `registry.digitalocean.com/posit-poc`

To change, edit the `REGISTRY` variable in `scripts/deploy.bat`.

## Output Files

- `.last-deployment`: URL of most recent deployment
- `.last-image`: Docker image tag of most recent deployment
- `.last-lesson`: Name of most recent deployed lesson
- `.deployment-cache.json`: Deployment cache database
- `deployments.csv`: Batch deployment results

## Troubleshooting

### Build fails
- Check Docker is running
- Verify project.zip is valid
- Check Dockerfile syntax

### Push fails
- Run `doctl registry login`
- Verify registry access
- Check network connection

### App not accessible
- Wait 2-3 minutes for deployment
- Check `doctl apps list`
- Verify app status in DigitalOcean console

### Cache issues
- Use `--force` flag to bypass cache
- Delete `.deployment-cache.json` to reset cache
- Check content hash computation

## Examples

### Deploy a Shiny Mobile lesson
```bash
scripts\deploy.bat single lesson-zips\3.10_CustomMessageHandlers.zip
```

### Deploy PWA lesson
```bash
scripts\deploy.bat single lesson-zips\5.2_ManifestServiceWorkerAndOfflinePage.zip
```

### Create all lesson zips and deploy
```bash
scripts\deploy.bat create-zips
scripts\deploy.bat batch lesson-zips
```

### Force redeploy after changes
```bash
scripts\deploy.bat single examples\my-app.zip --force
```

## Embedding

After deployment, embed the app in an iframe:

```html
<iframe src="https://your-app-url.ondigitalocean.app" 
        width="100%" 
        height="800">
</iframe>
```

## License

This deployment system is for use with Posit Workbench. Ensure you have appropriate licenses for Posit products.

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review test suite for examples
3. Check DigitalOcean App Platform documentation
4. Verify `doctl` CLI is properly configured
