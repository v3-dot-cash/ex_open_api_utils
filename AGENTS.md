# AGENTS.md

This file provides coding standards and best practices for coding agents when working with this repository.

---

## Git Conventions

```bash
# Use conventional commits with sign-off
git commit -s -m "feat(schema): add new validation

- Add validation for required fields
- Update tests
- Update documentation

Fixes #123"
```

**Commit Types:**
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation
- `refactor:` - Code restructuring
- `test:` - Adding tests
- `chore:` - Maintenance
- `deps:` - Dependency updates

**Always use `-s` flag for sign-off**

**Pull request titles** start with the issue number, then the conventional
commit title:

```
GH-41 feat(encoder): auto Jason.Encoder for generated schemas
```

Only the pull request title takes the `GH-<issue>` prefix. The commit message
stays `feat(encoder): ...`, because Release Please reads the commit type from
its start.

---

## Development Commands

**Testing**
```bash
mix test                     # Run all tests
mix test --cover             # Run tests with coverage
```

**Dependencies**
```bash
mix deps.get                 # Get dependencies
mix deps.update --all        # Update all dependencies
```

**Code Quality**
```bash
mix format                   # Format code
mix credo                    # Code quality checks
mix docs                     # Generate documentation
```

---

## Publishing to Hex

Publishing is a manual step. Merging the release-please pull request creates
the tag and the GitHub release, but nothing publishes to Hex on its own. From
an up-to-date `main`:

```bash
mix hex.publish              # Publish package to Hex.pm
```

Hex asks for a one-time code, so this cannot run in CI.
