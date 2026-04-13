# GitHub Setup

## 1) Create repository on GitHub

Create a new repository named `capacitor-lottie-splashscreen` under your account.

## 2) Initialize git locally

```bash
cd "/Users/azerty/spalsh screen"
git init
git add .
git commit -m "chore: initial plugin scaffold"
```

## 3) Connect remote and push

```bash
git branch -M main
git remote add origin https://github.com/azerty/capacitor-lottie-splashscreen.git
git push -u origin main
```

## 4) Enable GitHub Actions

The CI workflow is already included at `.github/workflows/ci.yml`.

## 5) Optional repository settings

- Enable Issues and Discussions
- Enable dependency alerts and secret scanning
- Require PR checks on `main`
