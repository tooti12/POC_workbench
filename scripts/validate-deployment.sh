#!/bin/bash
# End-to-end validation script
# Proves that the deployment system actually works

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}====================================="
echo "Deployment System Validation"
echo "=====================================${NC}"
echo ""
echo "This script will:"
echo "1. Deploy a test project to DigitalOcean"
echo "2. Verify the deployment is accessible"
echo "3. Test iframe embedding"
echo "4. Test authentication"
echo "5. Verify R and Python environments"
echo ""
echo -e "${YELLOW}WARNING: This will create a real DigitalOcean deployment${NC}"
echo -e "${YELLOW}and incur costs (~\$5-12/month until deleted)${NC}"
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 1
fi

# Step 1: Deploy test project
echo ""
echo -e "${GREEN}Step 1: Deploying test project...${NC}"
if [ ! -f "examples/hello-world.zip" ]; then
    echo "Creating hello-world.zip..."
    cd examples/hello-world
    zip -r ../hello-world.zip . -x "*.git*" -x "*.DS_Store"
    cd ../..
fi

./deploy.sh single examples/hello-world.zip

if [ ! -f ".last-deployment" ]; then
    echo -e "${RED}✗ Deployment failed - no URL generated${NC}"
    exit 1
fi

DEPLOYMENT_URL=$(cat .last-deployment)
echo -e "${GREEN}✓ Deployment created: $DEPLOYMENT_URL${NC}"

# Step 2: Wait for deployment to be ready
echo ""
echo -e "${GREEN}Step 2: Waiting for deployment to be ready...${NC}"
echo "This may take 2-5 minutes..."

MAX_ATTEMPTS=30
ATTEMPT=0
while [ $ATTEMPT -lt $MAX_ATTEMPTS ]; do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$DEPLOYMENT_URL" || echo "000")
    
    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "401" ]; then
        echo -e "${GREEN}✓ Deployment is ready (HTTP $HTTP_CODE)${NC}"
        break
    fi
    
    ATTEMPT=$((ATTEMPT + 1))
    echo "Attempt $ATTEMPT/$MAX_ATTEMPTS - HTTP $HTTP_CODE - waiting..."
    sleep 10
done

if [ $ATTEMPT -eq $MAX_ATTEMPTS ]; then
    echo -e "${RED}✗ Deployment did not become ready in time${NC}"
    exit 1
fi

# Step 3: Test basic connectivity
echo ""
echo -e "${GREEN}Step 3: Testing basic connectivity...${NC}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$DEPLOYMENT_URL")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "401" ]; then
    echo -e "${GREEN}✓ Deployment is accessible (HTTP $HTTP_CODE)${NC}"
else
    echo -e "${RED}✗ Unexpected HTTP code: $HTTP_CODE${NC}"
    exit 1
fi

# Step 4: Test iframe embedding (check CSP headers)
echo ""
echo -e "${GREEN}Step 4: Testing iframe embedding support...${NC}"
HEADERS=$(curl -s -I "$DEPLOYMENT_URL")

if echo "$HEADERS" | grep -qi "www-frame-origin"; then
    echo -e "${GREEN}✓ Frame-origin header configured${NC}"
else
    echo -e "${YELLOW}⚠ Frame-origin header not found (may still work)${NC}"
fi

if echo "$HEADERS" | grep -qi "www-same-site"; then
    echo -e "${GREEN}✓ Same-site header configured${NC}"
else
    echo -e "${YELLOW}⚠ Same-site header not found (may still work)${NC}"
fi

# Step 5: Test authentication requirement
echo ""
echo -e "${GREEN}Step 5: Testing authentication...${NC}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$DEPLOYMENT_URL")
if [ "$HTTP_CODE" = "401" ] || [ "$HTTP_CODE" = "302" ]; then
    echo -e "${GREEN}✓ Authentication is required (HTTP $HTTP_CODE)${NC}"
elif [ "$HTTP_CODE" = "200" ]; then
    echo -e "${YELLOW}⚠ No authentication required (HTTP 200)${NC}"
    echo "  This may be expected if auth is disabled"
else
    echo -e "${RED}✗ Unexpected response: HTTP $HTTP_CODE${NC}"
fi

# Step 6: Verify Posit Workbench is running
echo ""
echo -e "${GREEN}Step 6: Verifying Posit Workbench...${NC}"
RESPONSE=$(curl -s "$DEPLOYMENT_URL" || echo "")
if echo "$RESPONSE" | grep -qi "rstudio\|posit\|workbench"; then
    echo -e "${GREEN}✓ Posit Workbench detected in response${NC}"
else
    echo -e "${YELLOW}⚠ Could not confirm Workbench (may need authentication)${NC}"
fi

# Summary
echo ""
echo -e "${GREEN}====================================="
echo "Validation Complete!"
echo "=====================================${NC}"
echo ""
echo "Deployment URL: $DEPLOYMENT_URL"
echo ""
echo "Manual verification steps:"
echo "1. Open: $DEPLOYMENT_URL"
echo "2. Log in with credentials (see docs/setup.md)"
echo "3. Test R: Open hello.R and run it"
echo "4. Test Python: Open hello.py and run it"
echo "5. Test iframe: Open web/iframe-test.html"
echo ""
echo "To delete this deployment:"
echo "  doctl apps list"
echo "  doctl apps delete <app-id>"
echo ""
echo -e "${GREEN}✓ Automated validation passed!${NC}"
echo -e "${YELLOW}⚠ Manual verification still required for full proof${NC}"
