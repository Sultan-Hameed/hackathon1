# Quickstart Guide: Physical AI and Humanoid Robotics Handbook

## Overview

This guide will help you set up the development environment for the Physical AI and Humanoid Robotics Handbook project. The handbook is built using Docusaurus and deployed to GitHub Pages.

## Prerequisites

Before starting, ensure you have the following installed:

- **Node.js**: Version 18 or higher
- **npm** or **yarn**: Package manager (npm comes with Node.js)
- **Git**: Version control system
- **A code editor**: VS Code, Vim, Emacs, or similar
- **Context7 MCP**: For retrieving official documentation and setup procedures

## Initial Setup

### 1. Clone the Repository
```bash
git clone https://github.com/[your-username]/[your-repository].git
cd [your-repository]
```

### 2. Install Dependencies
```bash
npm install
# OR if using yarn:
# yarn install
```

### 3. Verify Docusaurus Installation
```bash
npx docusaurus --version
```

## Development Environment

### 1. Using Context7 for Setup Information
As required by our constitution, use Context7 MCP for all setup and configuration information:

```text
use context7 to retrieve Docusaurus initialization procedures
use context7 to obtain docusaurus.config.js setup instructions
use context7 to access GitHub Pages deployment setup
use context7 to retrieve Docusaurus plugin information
```

### 2. Start the Development Server
```bash
npm run start
# OR with yarn:
# yarn start
```

This will start a local development server at `http://localhost:3000` with hot reloading enabled.

### 3. Project Structure
```
docs/                    # Handbook content
├── module1-ros2/        # Module 1: The Robotic Nervous System (ROS 2)
├── module2-digital-twin/ # Module 2: The Digital Twin (Gazebo & Unity)
├── module3-ai-brain/    # Module 3: The AI-Robot Brain (NVIDIA Isaac™)
├── module4-vla/         # Module 4: Vision-Language-Action (VLA)
├── glossary.md          # Terminology definitions
└── notation.md          # Mathematical symbol definitions

src/                    # Custom React components
├── components/         # Reusable components
├── css/               # Custom styles
└── pages/             # Custom pages

static/                 # Static assets
├── img/               # Images and diagrams
└── files/             # Downloadable resources

docusaurus.config.js    # Main Docusaurus configuration
sidebars.js            # Navigation configuration
```

## Creating Content

### 1. Adding a New Chapter
1. Create a new `.md` file in the appropriate module directory
2. Include the required frontmatter:
```markdown
---
title: Chapter Title
description: Brief description of the chapter content
keywords: [keyword1, keyword2, keyword3]
sidebar_position: X
---
```

3. Follow the constitutional chapter structure:
   - Learning Objectives (measurable)
   - Prerequisites (explicitly stated)
   - Content (Core Concepts → Implementation → Examples)
   - Summary
   - Exercises (minimum 3: logical, conceptual, implementation)

### 2. Adding Mathematical Content
- Ensure all mathematical formulas are validated
- Define any new mathematical symbols in `notation.md`
- Use consistent notation throughout the handbook

### 3. Adding Code Examples
- All code examples must be tested and functional
- Include comments explaining both WHAT the code does and WHY
- Specify all dependencies with exact versions
- Mark pseudocode explicitly if not fully functional

## Constitutional Compliance

### 1. Quality Gates
Before committing or submitting a pull request, ensure:

- [ ] Glossary.md includes all new terminology
- [ ] Notation.md includes all new mathematical symbols
- [ ] All code examples have been tested and are functional
- [ ] All citations follow APA format
- [ ] All technical claims have proper backing (citation, proof, or validation)
- [ ] All dependencies have version numbers specified
- [ ] No unverified hardware capability claims
- [ ] Content flows logically from fundamentals to advanced topics
- [ ] Each chapter declares explicit prerequisites
- [ ] Each chapter has measurable learning objectives
- [ ] All code includes explanatory comments (WHAT and WHY)
- [ ] All facts are traceable to sources
- [ ] All claims are verified against sources
- [ ] All pages have proper metadata (title, description, keywords, sidebar_position)
- [ ] Spell check passes with no errors
- [ ] All links are validated (internal and external)

### 2. Build Validation
Run the following to check if the documentation builds without errors:
```bash
npm run build
# OR with yarn:
# yarn build
```

## Deployment

### 1. GitHub Pages Deployment
The handbook is automatically deployed to GitHub Pages via GitHub Actions when changes are pushed to the main branch. To manually trigger a deployment:

```bash
# This command builds the site and pushes to the deployment branch
GIT_USER=<Your GitHub username> \
  CURRENT_BRANCH=main \
  USE_SSH=true \
  yarn deploy
```

### 2. Verifying Deployment
After deployment, verify the site is accessible and all features work:
- Check navigation works correctly
- Verify search functionality
- Confirm all links are valid
- Test all interactive components
- Verify mobile responsiveness

## Common Tasks

### 1. Adding Diagrams
1. Place images in the `static/img/` directory
2. Reference in markdown using: `![alt text](/img/image-name.png)`
3. Include appropriate alt text for accessibility

### 2. Updating Navigation
1. Modify the `sidebars.js` file to update navigation structure
2. Ensure sidebar_position values create the correct order
3. Verify navigation works correctly in development

### 3. Adding New Dependencies
1. Document the dependency in the relevant chapter
2. Include the exact version used
3. Reference the official documentation
4. Add to the dependencies section of the chapter

## Troubleshooting

### Build Issues
1. Check that all markdown files have proper frontmatter
2. Verify there are no syntax errors in docusaurus.config.js
3. Run `npm run swizzle` if you need to customize theme components

### Content Issues
1. Use Context7 MCP to verify documentation and configuration details
2. Ensure all content follows the constitutional requirements
3. Validate that all code examples work in the specified environment

### Performance Issues
1. Optimize images in the static/img/ directory
2. Minimize the use of heavy client-side components
3. Verify the site loads quickly on a 3G connection