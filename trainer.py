#!/usr/bin/env python3
import json
import os
import sys
from decimal import Decimal

import pymysql


def load_challenges(path="challenges.json"):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def get_connection():
    return pymysql.connect(
        host=os.getenv("MYSQL_HOST", "127.0.0.1"),
        port=int(os.getenv("MYSQL_PORT", "3306")),
        user=os.getenv("MYSQL_USER", "trainer"),
        password=os.getenv("MYSQL_PASSWORD", "trainerpass"),
        database=os.getenv("MYSQL_DATABASE", "sql_practice"),
        cursorclass=pymysql.cursors.Cursor,
        autocommit=True,
    )


def read_multiline_sql():
    print("\nEnter your SQL. End input with a line containing only ';'\n")
    lines = []
    while True:
        line = input("sql> ")
        if line.strip() == ";":
            break
        lines.append(line)
    return "\n".join(lines).strip().rstrip(";")


def normalize_rows(rows):
    normalized = []
    for row in rows:
        normalized_row = []
        for value in row:
            if isinstance(value, Decimal):
                normalized_row.append(float(value))
            else:
                normalized_row.append(value)
        normalized.append(tuple(normalized_row))
    return sorted(normalized)


def execute_query(connection, sql):
    with connection.cursor() as cursor:
        cursor.execute(sql)
        rows = cursor.fetchall()
        columns = [desc[0] for desc in cursor.description] if cursor.description else []
    return columns, rows


def evaluate(connection, challenge, user_sql):
    user_columns, user_rows = execute_query(connection, user_sql)
    solution_columns, solution_rows = execute_query(connection, challenge["solution_sql"])

    if not user_columns:
        return False, "Your query did not return any columns."

    if len(user_columns) != len(solution_columns):
        return False, (
            f"Column count mismatch. Expected {len(solution_columns)} columns, got {len(user_columns)}."
        )

    if normalize_rows(user_rows) != normalize_rows(solution_rows):
        return False, "Result mismatch. Tip: verify filters, joins, grouping, and ordering assumptions."

    return True, "Correct! Result set matches the expected answer."


def choose_level(challenges):
    levels = ["easy", "medium", "hard"]
    print("\nChoose a level:")
    for i, level in enumerate(levels, start=1):
        count = sum(1 for c in challenges if c["level"] == level)
        print(f"  {i}. {level.title()} ({count} challenges)")

    raw = input("\nLevel number: ").strip()
    if raw not in {"1", "2", "3"}:
        return None
    return levels[int(raw) - 1]


def choose_challenge(challenges, level):
    options = [c for c in challenges if c["level"] == level]
    print(f"\n{level.title()} challenges:")
    for i, challenge in enumerate(options, start=1):
        print(f"  {i}. {challenge['title']} ({challenge['id']})")

    raw = input("\nChallenge number: ").strip()
    if not raw.isdigit() or not (1 <= int(raw) <= len(options)):
        return None
    return options[int(raw) - 1]


def main():
    print("MySQL Query Trainer")
    print("Practice with progressive SQL problems: easy → medium → hard.")

    challenges = load_challenges()

    try:
        connection = get_connection()
    except Exception as exc:
        print(f"\nDatabase connection failed: {exc}")
        print("Make sure MySQL is running (try: docker compose up -d).")
        return 1

    with connection:
        while True:
            level = choose_level(challenges)
            if not level:
                print("Invalid level selection.")
                continue

            challenge = choose_challenge(challenges, level)
            if not challenge:
                print("Invalid challenge selection.")
                continue

            print("\n--- Challenge ---")
            print(f"Title: {challenge['title']}")
            print(f"Prompt: {challenge['prompt']}")
            print(f"Expected columns: {', '.join(challenge['expected_columns'])}")
            print(f"Hint: {challenge['hint']}")

            user_sql = read_multiline_sql()
            if not user_sql:
                print("No SQL entered.")
                continue

            try:
                passed, message = evaluate(connection, challenge, user_sql)
                print(f"\n{message}")
            except Exception as exc:
                print(f"\nError running query: {exc}")

            again = input("\nTry another challenge? (y/n): ").strip().lower()
            if again != "y":
                break

    print("\nGreat work. Keep practicing!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
