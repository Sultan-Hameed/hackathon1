---
title: Build and Deployment Documentation
description: Instructions for building and deploying the Physical AI and Humanoid Robotics Handbook
learningObjectives:
  - Set up the development environment for the handbook
  - Build the handbook for local development and production
  - Deploy the handbook to GitHub Pages or other platforms
prerequisites:
  - Basic knowledge of Node.js and npm
  - Understanding of GitHub Pages deployment
keywords:
  - Build
  - Deployment
  - Docusaurus
  - GitHub Pages
---

# Build and Deployment Documentation

This document provides instructions for building and deploying the Physical AI and Humanoid Robotics Handbook.

## Prerequisites

Before building the handbook, ensure you have:

- Node.js version 18 or higher
- npm or yarn package manager
- Git for version control (if not already installed)

## Local Development Setup

1. Clone the repository:
```bash
git clone https://github.com/your-username/hackathon1.git
cd hackathon1
```

2. Install dependencies:
```bash
npm install
```

3. Start the development server:
```bash
npm start
```

This will start a local server at `http://localhost:3000` where you can view the handbook as you make changes.

## Building for Production

To build the handbook for production deployment:

```bash
npm run build
```

This generates a static site in the `build/` directory that can be served by any web server.

## Configuration

The handbook uses a standard Docusaurus configuration. Key files to customize:

- `docusaurus.config.js` - Main site configuration, metadata, and plugin settings
- `sidebars.js` - Navigation structure
- `src/css/custom.css` - Custom styles
- `static/` - Static assets like images, favicon, and robots.txt

## Deployment to GitHub Pages

1. Ensure your `docusaurus.config.js` has the correct GitHub Pages settings:
   - `url`: Your GitHub Pages URL (e.g., `https://your-username.github.io`)
   - `baseUrl`: Your project name (e.g., `/hackathon1/`)
   - `organizationName`: Your GitHub username
   - `projectName`: Your repository name

2. Build the site:
```bash
npm run build
```

3. Deploy using the deploy script:
```bash
npm run deploy
```

This will automatically deploy the built site to the `gh-pages` branch of your repository.

## Manual Deployment

If you prefer to manually deploy:

1. Build the site: `npm run build`
2. The `build/` folder contains all static files
3. Upload these files to your web server or hosting platform

## Quality Assurance

Before deployment, run the quality gates check:

```bash
python scripts/quality_gates_check.py
```

This validates:
- Constitutional compliance
- Link integrity
- Common spelling errors
- Build process

## Validation Scripts

The handbook includes several validation scripts in the `scripts/` directory:

- `quality_gates_check.py`: Comprehensive validation of all requirements
- `validate_all.sh`: Bash script for quick validation checks
- `check_links.py`: Verify all internal and external links

## Troubleshooting

### Build Issues

If you encounter build issues:
1. Clear the Docusaurus cache: `npx docusaurus clear`
2. Reinstall dependencies: `rm -rf node_modules && npm install`
3. Check the console for specific error messages

### Configuration Issues

If the site doesn't appear as expected:
1. Verify `docusaurus.config.js` settings match your deployment environment
2. Check that `baseUrl` matches your GitHub Pages path (if applicable)
3. Ensure all required metadata is present in markdown files

## Updating Content

When adding new content:

1. For new chapters, use the template in `docs/chapter_template.md`
2. Ensure all markdown files have proper frontmatter with required fields
3. Run validation scripts before committing changes
4. Update `sidebars.js` to include new pages in navigation if needed
5. Test locally before pushing changes

## Continuous Integration

The handbook is designed to work with common CI/CD setups. When setting up CI:

1. Install Node.js environment
2. Run `npm install` to install dependencies
3. Run `npm run build` to build the site
4. Run quality checks: `python scripts/quality_gates_check.py`
5. Deploy the build output to your hosting platform