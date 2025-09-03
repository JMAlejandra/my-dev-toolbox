#!/bin/bash

# Node.js TypeScript Project Setup Script
# This script creates a new Node.js project with TypeScript support

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}  Node.js TypeScript Setup${NC}"
    echo -e "${BLUE}================================${NC}"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to validate project name
validate_project_name() {
    local name="$1"
    if [[ ! "$name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        print_error "Project name can only contain letters, numbers, underscores, and hyphens"
        return 1
    fi
    return 0
}

# Function to validate and create folder path
validate_and_create_folder() {
    local folder_path="$1"
    local project_name="$2"
    local full_path="$folder_path/$project_name"
    
    # Check if folder path exists, if not, ask to create it
    if [[ ! -d "$folder_path" ]]; then
        if get_yes_no "Folder '$folder_path' does not exist. Create it?" "y"; then
            mkdir -p "$folder_path"
            print_status "Created folder: $folder_path"
        else
            print_error "Cannot proceed without the target folder"
            return 1
        fi
    fi
    
    # Check if project directory already exists
    if [[ -d "$full_path" ]]; then
        print_error "Project directory '$full_path' already exists"
        return 1
    fi
    
    return 0
}

# Function to get user input with default
get_input() {
    local prompt="$1"
    local default="$2"
    local input
    
    if [[ -n "$default" ]]; then
        read -p "$prompt [$default]: " input
        echo "${input:-$default}"
    else
        read -p "$prompt: " input
        echo "$input"
    fi
}

# Function to get yes/no input
get_yes_no() {
    local prompt="$1"
    local default="$2"
    local input
    
    while true; do
        if [[ -n "$default" ]]; then
            read -p "$prompt [y/N]: " input
            input="${input:-$default}"
        else
            read -p "$prompt (y/n): " input
        fi
        
        case "$input" in
            [Yy]|[Yy][Ee][Ss]) return 0 ;;
            [Nn]|[Nn][Oo]) return 1 ;;
            *) print_warning "Please answer yes or no" ;;
        esac
    done
}

# Main setup function
setup_project() {
    print_header
    
    # Check prerequisites
    print_status "Checking prerequisites..."
    
    if ! command_exists node; then
        print_error "Node.js is not installed. Please install Node.js first."
        exit 1
    fi
    
    if ! command_exists npm; then
        print_error "npm is not installed. Please install npm first."
        exit 1
    fi
    
    print_status "Prerequisites check passed ✓"
    
    # Get project details
    echo
    local project_name
    while true; do
        project_name=$(get_input "Enter project name")
        if validate_project_name "$project_name"; then
            break
        fi
    done
    
    local project_description
    project_description=$(get_input "Enter project description" "A Node.js TypeScript project")
    
    # Get target folder
    echo
    local target_folder
    while true; do
        target_folder=$(get_input "Enter target folder path" "$(pwd)")
        if validate_and_create_folder "$target_folder" "$project_name"; then
            break
        fi
    done
    
    # Ask about nodemon
    echo
    local use_nodemon=false
    if get_yes_no "Do you want to set up hot reload with nodemon?" "y"; then
        use_nodemon=true
    fi
    
    # Ask about git repository
    echo
    local init_git=false
    local git_repo_name=""
    if get_yes_no "Do you want to initialize a git repository?" "y"; then
        init_git=true
        git_repo_name=$(get_input "Enter git repository name" "$project_name")
    fi
    
    # Create project directory
    local full_project_path="$target_folder/$project_name"
    print_status "Creating project directory: $full_project_path"
    mkdir -p "$full_project_path"
    cd "$full_project_path"
    
    # Initialize package.json
    print_status "Initializing package.json..."
    npm init -y > /dev/null
    
    # Update package.json with project details
    print_status "Configuring package.json..."
    cat > package.json << EOF
{
  "name": "$project_name",
  "version": "1.0.0",
  "description": "$project_description",
  "type": "module",
  "main": "dist/index.js",
  "scripts": {
    "build": "tsc",
    "start": "node dist/index.js",
    "dev": "ts-node --esm src/index.ts"$(if [ "$use_nodemon" = true ]; then echo ",\n    \"dev:watch\": \"nodemon --exec 'ts-node --esm' src/index.ts\""; fi)
  },
  "keywords": ["nodejs", "typescript"],
  "author": "",
  "license": "ISC",
  "devDependencies": {
    "@types/node": "^20.0.0",
    "typescript": "^5.0.0",
    "ts-node": "^10.9.0"$(if [ "$use_nodemon" = true ]; then echo ",\n    \"nodemon\": \"^3.0.0\""; fi)
  }
}
EOF
    
    # Dependencies are already added to package.json
    print_status "Dependencies configured in package.json"
    
    # Create TypeScript configuration
    print_status "Creating TypeScript configuration..."
    cat > tsconfig.json << EOF
{
      "compilerOptions": {
    "target": "ES2020",
    "module": "ES2020",
    "moduleResolution": "node",
    "lib": ["ES2020"],
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
EOF
    
    # Create source directory and main file
    print_status "Creating project structure..."
    mkdir -p src
    
    cat > src/index.ts << EOF
console.log('Hello, TypeScript!');
console.log('Your Node.js TypeScript project is ready!');

// Example function
function greet(name: string): string {
    return \`Hello, \${name}!\`;
}

// Example usage
const message = greet('World');
console.log(message);

// Example ES module export
export { greet };
EOF
    
    # Create .gitignore
    print_status "Creating .gitignore..."
    cat > .gitignore << EOF
# Dependencies
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Build output
dist/
build/

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Logs
logs
*.log

# Runtime data
pids
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/

# nyc test coverage
.nyc_output

# Dependency directories
jspm_packages/

# Optional npm cache directory
.npm

# Optional REPL history
.node_repl_history

# Output of 'npm pack'
*.tgz

# Yarn Integrity file
.yarn-integrity
EOF
    
    # Initialize git repository if requested
    if [ "$init_git" = true ]; then
        print_status "Initializing git repository..."
        git init
        git add .
        git commit -m "Initial commit: Node.js TypeScript project setup"
        
        print_status "Git repository initialized with initial commit"
    fi
    
    # Create README
    print_status "Creating README.md..."
    cat > README.md << EOF
# $project_name

$project_description

## Getting Started

### Prerequisites
- Node.js (v16 or higher)
- npm

### Installation

\`\`\`bash
npm install
\`\`\`

**Note:** This project uses ES modules. Make sure your Node.js version supports ES modules (Node.js 14+ recommended).

### Development

To run the project in development mode:
\`\`\`bash
npm run dev
\`\`\`

$(if [ "$use_nodemon" = true ]; then echo "To run with hot reload (nodemon):
\`\`\`bash
npm run dev:watch
\`\`\`"; fi)

### Building

To build the project:
\`\`\`bash
npm run build
\`\`\`

### Production

To run the built project:
\`\`\`bash
npm start
\`\`\`

## Project Structure

\`\`\`
$project_name/
├── src/           # TypeScript source files
├── dist/          # Compiled JavaScript files
├── node_modules/  # Dependencies
├── package.json   # Project configuration
├── tsconfig.json  # TypeScript configuration
└── README.md      # This file
\`\`\`

## Scripts

- \`npm run dev\` - Run in development mode with ts-node
$(if [ "$use_nodemon" = true ]; then echo "- \`npm run dev:watch\` - Run with hot reload using nodemon"; fi)
- \`npm run build\` - Compile TypeScript to JavaScript
- \`npm start\` - Run the compiled JavaScript

## License

ISC
EOF
    
    # Final success message
    echo
    print_status "Project setup completed successfully! 🎉"
    echo
    echo -e "${GREEN}Project created:${NC} $project_name"
    echo -e "${GREEN}Location:${NC} $full_project_path"
    echo
    echo -e "${YELLOW}Next steps:${NC}"
    echo "1. cd \"$full_project_path\""
    echo "2. npm install    # Install all dependencies"
    echo "3. npm run dev    # Start development server"
    $(if [ "$use_nodemon" = true ]; then echo "   # or npm run dev:watch  # Start with hot reload"; fi)
    echo "4. Start coding in src/index.ts"
    echo
    $(if [ "$init_git" = true ]; then echo -e "${GREEN}Git repository initialized:${NC} $git_repo_name"; echo; fi)
    echo -e "${BLUE}Happy coding! 🚀${NC}"
}

# Run the setup
setup_project
