#!/bin/bash
# clawra-selfie.sh
# Main script for Clawra's visual capabilities
# Integrates with seedream.sh (image) and seedance.sh (video)
#
# Usage: ./clawra-selfie.sh "<context>" "<channel>" ["<type>"]
#
# Arguments:
#   context       - Description of what to generate
#   channel       - Target channel (required) e.g., #general, @user
#   type          - Type of content to generate: "image" (default) or "video"
#
# Example:
#   ./clawra-selfie.sh "wearing a cowboy hat" "#general" "image"
#   ./clawra-selfie.sh "dancing in the rain" "#general" "video"

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check for required scripts
if [ ! -f "./seedream.sh" ]; then
    log_error "seedream.sh not found. Make sure it's in the same directory."
    exit 1
fi

if [ ! -f "./seedance.sh" ]; then
    log_error "seedance.sh not found. Make sure it's in the same directory."
    exit 1
fi

# Make scripts executable
chmod +x ./seedream.sh
chmod +x ./seedance.sh

# Parse arguments
CONTEXT="${1:-}"
CHANNEL="${2:-}"
TYPE="${3:-image}" # Default to image

if [ -z "$CONTEXT" ] || [ -z "$CHANNEL" ]; then
    echo "Usage: $0 <context> <channel> [type]"
    echo ""
    echo "Arguments:"
    echo "  context       - Description of what to generate (required)"
    echo "  channel       - Target channel (required) e.g., #general, @user"
    echo "  type          - Type of content: 'image' (default) or 'video'"
    echo ""
    echo "Examples:"
    echo "  $0 \"wearing a cowboy hat\" \"#general\""
    echo "  $0 \"dancing in the rain\" \"#general\" \"video\""
    exit 1
fi

# Determine which script to use based on type
if [ "$TYPE" = "video" ]; then
    log_info "Generating video with seedance.sh..."
    log_info "Context: $CONTEXT"
    log_info "Channel: $CHANNEL"
    
    # Run video generation script
    ./seedance.sh "$CONTEXT" "$CHANNEL"
else
    log_info "Generating image with seedream.sh..."
    log_info "Context: $CONTEXT"
    log_info "Channel: $CHANNEL"
    
    # Run image generation script
    ./seedream.sh "$CONTEXT" "$CHANNEL" "auto"
fi

log_info "Done! Content sent to $CHANNEL"
