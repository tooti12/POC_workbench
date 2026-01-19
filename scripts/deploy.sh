#!/bin/bash
# Universal deployment script for Posit Workbench
# Handles: single projects, batch deployments, lesson zip creation
# Auto-detects: Shiny apps vs simple R/Python projects

set -e

IMAGE_NAME="posit-workbench"
REGISTRY="registry.digitalocean.com/your-registry"
DEPLOYMENT_CACHE=".deployment-cache.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

show_usage() {
    echo "Usage: ./deploy.sh <command> [options]"
    echo ""
    echo "Commands:"
    echo "  single <zip-file> [--force]  Deploy a single project"
    echo "  batch <directory>            Deploy all zips in a directory"
    echo "  create-zips                  Create lesson zips from examples/"
    echo ""
    echo "Options:"
    echo "  --force                      Force new deployment (skip cache check)"
    echo ""
    echo "Examples:"
    echo "  ./deploy.sh single examples/hello-world.zip"
    echo "  ./deploy.sh single lesson-zips/3.9_ModularizingJSCode.zip"
    echo "  ./deploy.sh single lesson-zips/3.9_ModularizingJSCode.zip --force"
    echo "  ./deploy.sh create-zips"
    echo "  ./deploy.sh batch lesson-zips"
    echo ""
    echo "Deployment Reuse:"
    echo "  The system automatically caches deployments based on project content."
    echo "  If you deploy the same zip file again, it will reuse the existing"
    echo "  deployment URL instead of creating a new one. Use --force to override."
    echo ""
}

detect_project_type() {
    local zip_file=$1
    if unzip -l "$zip_file" | grep -qE "app\.R|ui\.R|server\.R|DESCRIPTION"; then
        echo "shiny"
    else
        echo "simple"
    fi
}

compute_zip_hash() {
    local zip_file=$1
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$zip_file" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$zip_file" | awk '{print $1}'
    else
        # Fallback: use file size and name
        echo "$(stat -f%z "$zip_file" 2>/dev/null || stat -c%s "$zip_file")-$(basename "$zip_file")"
    fi
}

init_deployment_cache() {
    if [ ! -f "$DEPLOYMENT_CACHE" ]; then
        echo "{}" > "$DEPLOYMENT_CACHE"
    fi
}

get_cached_deployment() {
    local content_hash=$1
    if [ -f "$DEPLOYMENT_CACHE" ]; then
        python3 -c "import json; cache=json.load(open('$DEPLOYMENT_CACHE')); print(cache.get('$content_hash', {}).get('url', ''))" 2>/dev/null || echo ""
    else
        echo ""
    fi
}

cache_deployment() {
    local content_hash=$1
    local deployment_url=$2
    local image_tag=$3
    local project_name=$4
    local project_type=$5
    
    init_deployment_cache
    
    python3 -c "
import json
from datetime import datetime

try:
    with open('$DEPLOYMENT_CACHE', 'r') as f:
        cache = json.load(f)
except:
    cache = {}

cache['$content_hash'] = {
    'url': '$deployment_url',
    'image_tag': '$image_tag',
    'project_name': '$project_name',
    'project_type': '$project_type',
    'deployed_at': datetime.utcnow().isoformat() + 'Z'
}

with open('$DEPLOYMENT_CACHE', 'w') as f:
    json.dump(cache, f, indent=2)
"
}

build_and_deploy_single() {
    local PROJECT_ZIP=$1
    local FORCE_DEPLOY=${2:-false}
    
    if [ ! -f "$PROJECT_ZIP" ]; then
        echo -e "${RED}Error: Zip file not found: $PROJECT_ZIP${NC}"
        return 1
    fi
    
    # Generate unique tag
    local ZIP_BASENAME=$(basename "$PROJECT_ZIP" .zip)
    
    echo -e "${GREEN}===== Building and Deploying =====${NC}"
    echo "Project: $PROJECT_ZIP"
    echo ""
    
    # Check for existing deployment
    echo "Computing content hash..."
    local CONTENT_HASH=$(compute_zip_hash "$PROJECT_ZIP")
    echo "Content hash: ${CONTENT_HASH:0:16}..."
    echo ""
    
    if [ "$FORCE_DEPLOY" != "true" ]; then
        local CACHED_URL=$(get_cached_deployment "$CONTENT_HASH")
        if [ -n "$CACHED_URL" ]; then
            echo -e "${YELLOW}====================================="
            echo "Deployment Already Exists!"
            echo "=====================================${NC}"
            echo "This project has already been deployed."
            echo "URL: $CACHED_URL"
            echo ""
            echo "Reusing existing deployment (no rebuild needed)."
            echo ""
            
            # Save to last-deployment files
            echo "$CACHED_URL" > .last-deployment
            echo "$ZIP_BASENAME" > .last-lesson
            
            echo -e "${GREEN}====================================="
            echo "Deployment Reused!"
            echo "=====================================${NC}"
            echo "URL: $CACHED_URL"
            echo ""
            echo "Embed code:"
            echo "<iframe src=\"$CACHED_URL\" width=\"100%\" height=\"800\"></iframe>"
            echo ""
            echo "To force a new deployment, use: --force"
            echo ""
            return 0
        fi
    fi
    
    echo "No existing deployment found. Creating new deployment..."
    echo ""
    
    local TAG="${ZIP_BASENAME}-$(date +%Y%m%d-%H%M%S)"
    local FULL_IMAGE_NAME="${REGISTRY}/${IMAGE_NAME}:${TAG}"
    
    echo "Image: $FULL_IMAGE_NAME"
    echo ""
    
    # Detect project type
    echo "Detecting project type..."
    local PROJECT_TYPE=$(detect_project_type "$PROJECT_ZIP")
    
    if [ "$PROJECT_TYPE" = "shiny" ]; then
        local DOCKERFILE="docker/Dockerfile.shiny-simple"
        local HTTP_PORT=3838
        echo "Type: Shiny application (direct app view)"
    else
        local DOCKERFILE="docker/Dockerfile"
        local HTTP_PORT=8787
        echo "Type: Simple R/Python project"
    fi
    echo ""
    
    # Create temporary build directory
    local BUILD_DIR=$(mktemp -d)
    
    # Copy necessary files
    cp "$PROJECT_ZIP" "$BUILD_DIR/project.zip"
    cp "$DOCKERFILE" "$BUILD_DIR/Dockerfile"
    
    # Copy license if exists
    if [ -f "2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA" ]; then
        cp "2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA" "$BUILD_DIR/"
    fi
    
    # Copy renv.lock if exists (for Shiny projects)
    if [ "$PROJECT_TYPE" = "shiny" ] && [ -f "examples/renv.lock" ]; then
        cp "examples/renv.lock" "$BUILD_DIR/"
    fi
    
    # Build image
    echo "Building Docker image..."
    docker build -t "$FULL_IMAGE_NAME" "$BUILD_DIR"
    
    # Cleanup build directory
    rm -rf "$BUILD_DIR"
    
    # Save image info
    echo "$FULL_IMAGE_NAME" > .last-image
    echo "$ZIP_BASENAME" > .last-lesson
    
    echo ""
    echo -e "${GREEN}Build complete!${NC}"
    echo ""
    
    # Deploy to DigitalOcean
    echo "Pushing to registry..."
    docker push "$FULL_IMAGE_NAME"
    
    # Create app name
    local APP_NAME="posit-wb-${ZIP_BASENAME}-$(date +%s)"
    
    # Extract registry and tag
    local IMAGE_REPO="${FULL_IMAGE_NAME%:*}"
    local IMAGE_TAG="${FULL_IMAGE_NAME##*:}"
    
    # Create DigitalOcean App
    echo "Creating DigitalOcean App..."
    
    # Determine HTTP port based on project type
    local HTTP_PORT=3838
    if [ "$PROJECT_TYPE" != "shiny" ]; then
        HTTP_PORT=8787
    fi
    
    cat <<EOF | doctl apps create --spec -
{
  "name": "${APP_NAME}",
  "region": "nyc",
  "services": [{
    "name": "workbench",
    "image": {
      "registry_type": "DOCR",
      "repository": "${IMAGE_REPO}",
      "tag": "${IMAGE_TAG}"
    },
    "instance_count": 1,
    "instance_size_slug": "basic-xxs",
    "http_port": ${HTTP_PORT},
    "routes": [{
      "path": "/"
    }],
    "health_check": {
      "http_path": "/",
      "initial_delay_seconds": 60
    }
  }]
}
EOF
    
    # Wait for deployment
    echo "Waiting for deployment..."
    sleep 30
    
    # Get app URL
    local APP_URL=$(doctl apps list --format ID,DefaultIngress | grep "$APP_NAME" | awk '{print $2}')
    
    if [ -n "$APP_URL" ]; then
        local DEPLOYMENT_URL="https://${APP_URL}"
        echo "$DEPLOYMENT_URL" > .last-deployment
        
        # Cache the deployment
        echo "Caching deployment for future reuse..."
        cache_deployment "$CONTENT_HASH" "$DEPLOYMENT_URL" "$FULL_IMAGE_NAME" "$ZIP_BASENAME" "$PROJECT_TYPE"
        
        echo ""
        echo -e "${GREEN}====================================="
        echo "Deployment Complete!"
        echo "=====================================${NC}"
        echo "App Name: ${APP_NAME}"
        echo "URL: $DEPLOYMENT_URL"
        echo "Type: ${PROJECT_TYPE}"
        echo "Content Hash: ${CONTENT_HASH:0:16}..."
        echo ""
        echo "Embed code:"
        echo "<iframe src=\"$DEPLOYMENT_URL\" width=\"100%\" height=\"800\"></iframe>"
        echo ""
        echo "This deployment is cached. Future deployments of identical"
        echo "project content will reuse this URL automatically."
        echo ""
        return 0
    else
        echo -e "${RED}Warning: Could not retrieve app URL${NC}"
        echo "Check: doctl apps list"
        return 1
    fi
}

batch_deploy() {
    local SOURCE_DIR=$1
    local DEPLOYMENTS_FILE="deployments.csv"
    
    if [ ! -d "$SOURCE_DIR" ]; then
        echo -e "${RED}Error: Directory not found: $SOURCE_DIR${NC}"
        return 1
    fi
    
    echo -e "${YELLOW}===== Batch Deployment =====${NC}"
    echo "Source: $SOURCE_DIR"
    echo ""
    echo "This will deploy all zip files in $SOURCE_DIR"
    echo "WARNING: This may take a long time and incur costs!"
    echo ""
    read -p "Continue? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled"
        return 1
    fi
    
    # Create CSV header
    echo "project_name,deployment_url,image_tag,project_type,deployed_at" > "$DEPLOYMENTS_FILE"
    
    local count=0
    local success=0
    local failed=0
    
    # Process each zip file
    for zip_file in "$SOURCE_DIR"/*.zip; do
        if [ -f "$zip_file" ]; then
            local project_name=$(basename "$zip_file" .zip)
            
            echo ""
            echo "=========================================="
            echo "[$count] Processing: $project_name"
            echo "=========================================="
            
            # Build and deploy
            if build_and_deploy_single "$zip_file"; then
                # Get deployment info
                if [ -f ".last-deployment" ]; then
                    local deployment_url=$(cat .last-deployment)
                    local image_tag=$(cat .last-image)
                    local project_type=$(detect_project_type "$zip_file")
                    local deployed_at=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
                    
                    # Add to CSV
                    echo "$project_name,$deployment_url,$image_tag,$project_type,$deployed_at" >> "$DEPLOYMENTS_FILE"
                    
                    echo -e "${GREEN}✓ Deployed: $deployment_url${NC}"
                    ((success++))
                else
                    echo -e "${RED}✗ Deployment failed for $project_name${NC}"
                    echo "$project_name,FAILED,N/A,unknown,$(date -u +"%Y-%m-%d %H:%M:%S UTC")" >> "$DEPLOYMENTS_FILE"
                    ((failed++))
                fi
            else
                echo -e "${RED}✗ Build/deploy failed for $project_name${NC}"
                echo "$project_name,FAILED,N/A,unknown,$(date -u +"%Y-%m-%d %H:%M:%S UTC")" >> "$DEPLOYMENTS_FILE"
                ((failed++))
            fi
            
            ((count++))
            
            # Wait between deployments
            if [ $count -lt $(ls -1 "$SOURCE_DIR"/*.zip 2>/dev/null | wc -l) ]; then
                echo "Waiting 30 seconds before next deployment..."
                sleep 30
            fi
        fi
    done
    
    echo ""
    echo -e "${GREEN}====================================="
    echo "Batch Deployment Complete!"
    echo "=====================================${NC}"
    echo "Total processed: $count"
    echo "Successful: $success"
    echo "Failed: $failed"
    echo ""
    echo "Deployment mapping: $DEPLOYMENTS_FILE"
    echo ""
}

create_lesson_zips() {
    local EXAMPLES_DIR="examples"
    local OUTPUT_DIR="lesson-zips"
    
    # Create output directory
    mkdir -p "$OUTPUT_DIR"
    
    echo -e "${GREEN}===== Creating Lesson Zips =====${NC}"
    echo ""
    
    local count=0
    
    # Find all lesson folders
    find "$EXAMPLES_DIR" -type d \( -name "*_problem" -o -name "*_solution" \) | while read -r lesson_dir; do
        local lesson_name=$(basename "$lesson_dir")
        local parent_dir=$(basename "$(dirname "$lesson_dir")")
        local zip_name="${parent_dir}.zip"
        local zip_path="$OUTPUT_DIR/$zip_name"
        
        echo "Processing: $lesson_dir"
        echo "  -> Creating: $zip_name"
        
        # Create zip file
        cd "$lesson_dir"
        zip -r "../../$zip_path" . \
            -x "*.git*" \
            -x "*.DS_Store" \
            -x "*.Rproj.user*" \
            -x "*.Rhistory" \
            > /dev/null 2>&1
        cd - > /dev/null
        
        count=$((count + 1))
        echo -e "  ${GREEN}✓ Created${NC}"
        echo ""
    done
    
    echo -e "${GREEN}====================================="
    echo "Created lesson zips in $OUTPUT_DIR/"
    echo "=====================================${NC}"
}

# Main command dispatcher
case "${1:-}" in
    single)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Zip file required${NC}"
            show_usage
            exit 1
        fi
        if [ "$3" = "--force" ]; then
            build_and_deploy_single "$2" true
        else
            build_and_deploy_single "$2" false
        fi
        ;;
    batch)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Directory required${NC}"
            show_usage
            exit 1
        fi
        batch_deploy "$2"
        ;;
    create-zips)
        create_lesson_zips
        ;;
    *)
        show_usage
        exit 1
        ;;
esac
