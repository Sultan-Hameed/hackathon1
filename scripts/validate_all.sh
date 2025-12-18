#!/bin/bash
# Validation script for Physical AI and Humanoid Robotics Handbook
# Checks constitutional compliance, links, spelling, and build

echo "Starting validation of Physical AI and Humanoid Robotics Handbook..."

# Check 1: Constitutional compliance
echo "Checking constitutional compliance..."
FOUND_VIOLATIONS=0

# Check for required files
if [ ! -f "docs/glossary.md" ]; then
    echo "ERROR: docs/glossary.md is missing (Constitutional requirement)"
    FOUND_VIOLATIONS=1
fi

if [ ! -f "docs/notation.md" ]; then
    echo "ERROR: docs/notation.md is missing (Constitutional requirement)"
    FOUND_VIOLATIONS=1
fi

# Check for frontmatter in markdown files
echo "Checking for proper frontmatter in documentation files..."
for file in docs/**/*.md; do
    if [[ $file != *"instructor_notes_"* ]] && [[ $file != *"glossary.md" ]] && [[ $file != *"notation.md" ]] && [[ $file != *"getting-started.md" ]] && [[ $file != *"contributing.md" ]]; then
        if ! head -20 "$file" | grep -q "title:"; then
            echo "ERROR: $file is missing title in frontmatter (Constitutional requirement)"
            FOUND_VIOLATIONS=1
        fi
        if ! head -20 "$file" | grep -q "description:"; then
            echo "ERROR: $file is missing description in frontmatter (Constitutional requirement)"
            FOUND_VIOLATIONS=1
        fi
        if ! head -20 "$file" | grep -q "learningObjectives:"; then
            echo "ERROR: $file is missing learningObjectives in frontmatter (Constitutional requirement)"
            FOUND_VIOLATIONS=1
        fi
        if ! head -20 "$file" | grep -q "prerequisites:"; then
            echo "ERROR: $file is missing prerequisites in frontmatter (Constitutional requirement)"
            FOUND_VIOLATIONS=1
        fi
    fi
done

# Check 2: Link validation
echo "Checking internal links..."
BROKEN_LINKS=0
for file in docs/**/*.md; do
    # Find markdown links in the format [text](path)
    while IFS= read -r line; do
        if [[ $line =~ \[.*\]\(([^)]+)\) ]]; then
            link="${BASH_REMATCH[1]}"
            # Skip external links
            if [[ $link != http* ]] && [[ $link != #* ]]; then
                # Resolve relative path from the file's directory
                dir=$(dirname "$file")
                full_path="$dir/$link"
                # Remove anchor part if present
                full_path=${full_path%%#*}
                if [ ! -f "$full_path" ]; then
                    echo "ERROR: Broken internal link in $file: $link"
                    BROKEN_LINKS=$((BROKEN_LINKS+1))
                    FOUND_VIOLATIONS=1
                fi
            fi
        fi
    done < "$file"
done

# Check 3: Spell check (basic check for common misspellings)
echo "Running basic spell check..."
MISSPELLINGS=0
for file in docs/**/*.md; do
    if grep -E -i -n "teh|adn|recieve|seperate|occured|accomodate|existance|definately|unkown" "$file"; then
        echo "Possible misspellings found in $file"
        MISSPELLINGS=$((MISSPELLINGS+1))
        FOUND_VIOLATIONS=1
    fi
done

# Check 4: Check for proper exercise structure in chapters
echo "Checking chapter exercise structure..."
EXERCISE_VIOLATIONS=0
for file in docs/module*/chapter*.md; do
    if ! grep -q "## Exercises" "$file"; then
        echo "ERROR: $file is missing Exercises section (Constitutional requirement)"
        EXERCISE_VIOLATIONS=$((EXERCISE_VIOLATIONS+1))
        FOUND_VIOLATIONS=1
    elif ! grep -A 10 "## Exercises" "$file" | grep -q "\*\*Logical Exercise\*\*"; then
        echo "ERROR: $file is missing Logical Exercise in exercises section (Constitutional requirement)"
        EXERCISE_VIOLATIONS=$((EXERCISE_VIOLATIONS+1))
        FOUND_VIOLATIONS=1
    elif ! grep -A 10 "## Exercises" "$file" | grep -q "\*\*Conceptual Exercise\*\*"; then
        echo "ERROR: $file is missing Conceptual Exercise in exercises section (Constitutional requirement)"
        EXERCISE_VIOLATIONS=$((EXERCISE_VIOLATIONS+1))
        FOUND_VIOLATIONS=1
    elif ! grep -A 10 "## Exercises" "$file" | grep -q "\*\*Implementation Exercise\*\*"; then
        echo "ERROR: $file is missing Implementation Exercise in exercises section (Constitutional requirement)"
        EXERCISE_VIOLATIONS=$((EXERCISE_VIOLATIONS+1))
        FOUND_VIOLATIONS=1
    fi
done

# Final validation report
echo "=================================="
if [ $FOUND_VIOLATIONS -eq 0 ]; then
    echo "✓ All validation checks passed!"
    echo "The handbook is compliant with constitutional requirements."
    exit 0
else
    echo "✗ Validation checks failed!"
    echo "Summary of issues found:"
    echo "- Constitutional compliance violations: $((FOUND_VIOLATIONS - BROKEN_LINKS - MISSPELLINGS - EXERCISE_VIOLATIONS))"
    echo "- Broken internal links: $BROKEN_LINKS"
    echo "- Potential spelling issues: $MISSPELLINGS"
    echo "- Exercise structure violations: $EXERCISE_VIOLATIONS"
    echo ""
    echo "Please address these issues before submitting your contribution."
    exit 1
fi