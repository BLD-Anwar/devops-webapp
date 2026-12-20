# Git Merge Conflict Resolution

## Branches

- feature/conflict-one
- feature/conflict-two

## Conflicting File

config/app.env

## Cause

Both branches modified the APP_NAME variable with different values.

## Resolution

The conflict was resolved by keeping the final value:
APP_NAME="DevOps Web App - Conflict Resolved"

All conflict markers were removed.

## Commands Used

- git switch -c feature/conflict-one
- git switch -c feature/conflict-two
- git merge feature/conflict-one
- git add config/app.env
- git commit -m "Resolve app configuration merge conflict"

## Result

The merge was successful and the working tree is clean.
