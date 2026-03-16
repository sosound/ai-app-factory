# AI App Factory

This repo is designed for Claude Code autonomous cycles.

## What it does
Every cycle:
1. reads the backlog and scorecard
2. scores candidates
3. implements one low-risk utility product
4. runs checks
5. opens one PR or writes a failure report

## Human role
- maintain backlog
- review PRs
- merge or close
- do not micromanage implementation

## Start
1. create a private GitHub repo
2. add repository secret: ANTHROPIC_API_KEY
3. push this repo
4. run the workflow manually once
