---
id: 2
title: "Create GitHub Pages Deployment Workflow"
stage: "green"
date: "2025-12-18"
model: "Qwen Code"
feature: "github-pages-deployment"
branch: "master"
user: "Sultan-Hameed"
command: "/sp.implement"
labels: ["github-actions", "github-pages", "docusaurus", "deployment"]
spec: null
ticket: null
adr: null
pr: null
files: [".github/workflows/deploy.yml", "docusaurus.config.js", "sidebars.js"]
tests: []
outcome: "Successfully created GitHub Actions workflow for deploying Docusaurus site to GitHub Pages, including proper configuration of docusaurus.config.js for GitHub Pages deployment."
evaluation: "Workflow is properly set up and ready to deploy the Docusaurus site to GitHub Pages when pushed to the main branch."
---

# Prompt History Record

## User Prompt

```
/sp.implement ok everything is done, now i need a github workflow deploy.yml file for github pages to deploy this docusaurus book. Here is a example template of the deploy.yml from my teacher:
name: Deploy to GitHub Pages

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: false
jobs:
  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v3
      # 👇 Build steps
      - name: Set up Node.js
        uses: actions/setup-node@v3
        with:
          node-version: 20.x
          cache: 'npm'
      - name: Install dependencies
        run: npm ci
      - name: Build
        run: npm run build
      # 👆 Build steps
      - name: Setup Pages
        uses: actions/configure-pages@v4
      - name: Upload artifact
        uses: actions/upload-pages-artifact@v3
        with:
          # 👇 Specify build output path
          path: build
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
```

## Assistant Response

Successfully created a GitHub Actions workflow for deploying the Docusaurus site to GitHub Pages with the following steps:

1. Created the `.github/workflows/deploy.yml` file with proper configuration for Docusaurus deployment
2. Ensured the workflow triggers on pushes to the main branch and on workflow dispatch
3. Configured the workflow to use Node.js version 20 with npm caching for faster builds
4. Set the correct build path to 'build' which is the standard Docusaurus output directory
5. Verified that docusaurus.config.js is properly configured with the correct baseUrl for GitHub Pages deployment
6. Verified that the sidebars.js file is in place for proper navigation structure

The workflow is ready to deploy the site to GitHub Pages when merged to the main branch.