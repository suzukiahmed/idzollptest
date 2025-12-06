#!/bin/bash

# IDZO Lite Version Bump and Deploy Script
# Usage: ./deploy.sh [patch|minor|major]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Function to get current version from pubspec.yaml
get_current_version() {
    grep "^version:" pubspec.yaml | cut -d' ' -f2
}

# Function to bump version
bump_version() {
    local bump_type=$1
    local current_version=$(get_current_version)
    local version_part=$(echo $current_version | cut -d'+' -f1)
    local build_part=$(echo $current_version | cut -d'+' -f2)
    
    # Split version into parts
    IFS='.' read -ra VERSION_PARTS <<< "$version_part"
    local major=${VERSION_PARTS[0]}
    local minor=${VERSION_PARTS[1]}
    local patch=${VERSION_PARTS[2]}
    
    # Increment build number
    local new_build=$((build_part + 1))
    
    # Bump version based on type
    case $bump_type in
        "patch")
            patch=$((patch + 1))
            ;;
        "minor")
            minor=$((minor + 1))
            patch=0
            ;;
        "major")
            major=$((major + 1))
            minor=0
            patch=0
            ;;
    esac
    
    local new_version="${major}.${minor}.${patch}+${new_build}"
    
    # Update pubspec.yaml
    sed -i.bak "s/^version:.*/version: ${new_version}/" pubspec.yaml
    rm pubspec.yaml.bak
    
    echo $new_version
}

# Main script
main() {
    print_status "🚀 IDZO Lite Deployment Script"
    echo ""
    
    # Check if we're in the right directory
    if [ ! -f "pubspec.yaml" ]; then
        print_error "pubspec.yaml not found. Are you in the Flutter project root?"
        exit 1
    fi
    
    # Check if git is clean
    if [ -n "$(git status --porcelain)" ]; then
        print_warning "Working directory is not clean. Uncommitted changes detected."
        echo ""
        git status --short
        echo ""
        read -p "Do you want to continue? (y/N): " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Deployment cancelled."
            exit 0
        fi
    fi
    
    # Determine version bump type
    local bump_type="patch"
    if [ $# -eq 1 ]; then
        case $1 in
            "patch"|"minor"|"major")
                bump_type=$1
                ;;
            *)
                print_error "Invalid version bump type. Use: patch, minor, or major"
                exit 1
                ;;
        esac
    fi
    
    # Show current version
    local current_version=$(get_current_version)
    print_status "Current version: $current_version"
    
    # Bump version
    print_status "Bumping $bump_type version..."
    local new_version=$(bump_version $bump_type)
    print_success "New version: $new_version"
    
    # Run Flutter checks
    print_status "Running Flutter doctor..."
    flutter doctor --no-version-check
    
    print_status "Getting dependencies..."
    flutter pub get
    
    print_status "Running code generation..."
    flutter packages pub run build_runner build --delete-conflicting-outputs
    
    print_status "Analyzing code..."
    flutter analyze --no-fatal-infos
    
    # Test build locally (optional)
    print_warning "Testing local build (this may take a few minutes)..."
    flutter build appbundle --release --no-pub
    
    if [ $? -eq 0 ]; then
        print_success "Local build successful!"
    else
        print_error "Local build failed. Please fix issues before deploying."
        exit 1
    fi
    
    # Commit and push
    print_status "Committing version bump..."
    git add pubspec.yaml
    git commit -m "Bump version to $new_version"
    
    print_status "Pushing version bump..."
    git push origin main
    
    # Deploy
    print_status "Triggering deployment to Play Store..."
    git commit --allow-empty -m "PLAY CONSOLE UPDATE"
    git push origin main
    
    print_success "🎉 Deployment triggered!"
    print_status "📱 New version: $new_version"
    print_status "🎯 Target: Google Play Store Internal Testing"
    print_status "📊 Monitor progress: https://github.com/mojanth/idzo_lite/actions"
    
    echo ""
    print_warning "📋 Next Steps:"
    echo "  1. Monitor GitHub Actions for build status"
    echo "  2. Check Google Play Console for the new release"
    echo "  3. Test the internal release before promoting"
    echo ""
    print_success "Happy deploying! 🚀"
}

# Run main function with all arguments
main "$@"