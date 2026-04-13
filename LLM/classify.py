import json
import re
import time
from typing import Optional

import anthropic
import pandas as pd

API_KEY = (
    "-----"
    "-----"
)

CLIENT = anthropic.Anthropic(api_key=API_KEY)

# Global token tracking
TOTAL_INPUT_TOKENS = 0
TOTAL_OUTPUT_TOKENS = 0

SYSTEM_PROMPT = """You are an expert at classifying participant responses from behavioral experiments.

Your task: Indicate whether each response falls into each of these categories based on what influences the participant's decision-making regarding the message they sent to their worker.

Categories:
1. Influenced by a preference for transparency or honesty.
2. Influenced by a preference for discretion or ambiguity.
3. Influenced by a sense of duty to provide their worker with performance information.
4. Influenced by an avoidance of responsibility toward giving feedback information to the worker.
5. Influenced by an avoidance of their worker regretting their decision.
6. Influenced by a concern about how the message will affect the worker's ego or self-esteem.
7. Influenced by a concern about how the message will affect the worker's motivation.
8. Influenced by a concern about how the message will affect the worker's feelings and emotions.
9. Influenced by image concerns, that is, how the participant will be perceived by their worker.
10. Influenced by how the participant's own performance compares to the worker's.
11. Influenced by a consideration of the usefulness of the message sent to the worker.
12. Influenced by ambiguity in the information the participant has received about the worker's performance.
13. Made the decision randomly.
14. Made a mistake in their decision.
15. Other factors that do not belong to any of the above categories. 

Instructions:
- Output valid JSON in this exact format: {"evidence": "brief explanation citing specific phrases from the text in quotes", "categories": <list of integers corresponding to all the categories from 1 to 15 that the response falls under>}
- The evidence field must quote key phrases from the participant's response
- Be precise and consistent in your classifications"""


def extract_json_from_response(response_text: str) -> Optional[dict]:
    """Robustly extracts JSON from Claude's response."""
    # Try parsing entire response
    try:
        return json.loads(response_text.strip())
    except json.JSONDecodeError:
        pass

    # Try last non-empty line
    for line in reversed(response_text.strip().split("\n")):
        if line.strip().startswith("{"):
            try:
                return json.loads(line.strip())
            except json.JSONDecodeError:
                pass

    # Try regex to find any JSON object with categories
    for match in re.finditer(r"\{[^{}]*\}", response_text, re.DOTALL):
        try:
            data = json.loads(match.group())
            if "categories" in data:
                return data
        except json.JSONDecodeError:
            pass

    return None


def validate_classification_result(result: dict) -> bool:
    """Validates classification result has correct structure."""
    if not isinstance(result, dict):
        return False

    if "categories" not in result or "evidence" not in result:
        return False

    categories = result["categories"]

    # Must be a list (or tuple) of int-like values
    if not isinstance(categories, (list, tuple)):
        return False

    normalized_categories = []
    for c in categories:
        try:
            c_int = int(c)
        except (ValueError, TypeError):
            return False
        if not 1 <= c_int <= 15:
            return False
        normalized_categories.append(c_int)

    # Normalize back into the dict as a list of ints
    result["categories"] = normalized_categories

    # Evidence must still be a non-empty string
    return isinstance(result["evidence"], str) and len(result["evidence"].strip()) > 0


def classify_leader_response(participant_response: str, max_retries: int = 5) -> dict:
    """
    Classifies a participant's response with retry logic.

    Returns dict with 'evidence' (str) and 'categories' (list).
    """
    participant_response = str(participant_response).strip().replace('"""', "'''")
    if not participant_response:
        raise ValueError("participant_response cannot be empty")

    messages = [
        # Category 1 examples: Influenced by a preference for transparency or honesty.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI preferred to be transparent.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'preference for transparency or honesty\'", "categories": [1]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI preferred to be honest.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'preference for transparency or honesty\'", "categories": [1]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI preferred to tell the truth.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'preference for transparency or honesty\'", "categories": [1]}',
        },
        # Category 2 examples: Influenced by a preference for discretion or ambiguity.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI preferred to be discreet.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'preference for discretion or ambiguity\'", "categories": [2]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI preferred to be ambiguous.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'preference for discretion or ambiguity\'", "categories": [2]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI preferred to be a bit more vague.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'preference for discretion or ambiguity\'", "categories": [2]}',
        },
        # Category 3 examples: Influenced by a sense of duty to provide their worker with performance information.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nIt was my duty to provide my worker with performance information.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'sense of duty\' to provide their worker with performance information.", "categories": [3]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI have a responsibility for sending my worker information about their performance.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'sense of duty\' to provide their worker with performance information.", "categories": [3]}',
        },
        # Category 4 examples: Influenced by an avoidance of responsibility toward giving feedback information to the worker.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI did not want to be responsible for providing my worker with performance information.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by an \'avoidance of responsibility\' toward giving feedback information to the worker.", "categories": [4]}',
        },
        # Category 5 examples: Influenced by an avoidance of their worker regretting their decision.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI did not want my worker to regret the choice that they have made.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by an \'avoidance of regret\' by their worker about their decision.", "categories": [5]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI did not want my worker to regret the choice that they will have to make later.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by an \'avoidance of regret\' by their worker about their decision.", "categories": [5]}',
        },
        # Category 6 examples: Influenced by a concern about how the message will affect the worker's ego or self-esteem.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message may affect the ego of my worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a concern about \'how the message will affect the ego or self-esteem\' of the worker.", "categories": [6]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message may affect the self-esteem of my worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a concern about \'how the message will affect the ego or self-esteem\' of the worker.", "categories": [6]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message may affect the confidence of my worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a concern about \'how the message will affect the ego or self-esteem\' of the worker.", "categories": [6]}',
        },
        # Category 7 examples: Influenced by a concern about how the message will affect the worker's motivation.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message may affect the motivation of my worker to improve their performance.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a concern about \'how the message will affect the motivation\' of the worker.", "categories": [7]}',
        },
        # Category 8 examples: Influenced by a concern about how the message will affect the worker's feelings and emotions.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message may affect the emotions of my worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a concern about \'how the message will affect the emotions and feelings\' of the worker.", "categories": [8]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message may affect the feelings of my worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a concern about \'how the message will affect the emotions and feelings\' of the worker.", "categories": [8]}',
        },
        # Category 9 examples: Influenced by image concerns, that is, how the participant will be perceived by their worker.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI cared about the opinion of my worker toward me.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by \'image concerns\', or \'how the worker is going to view the participant\'.", "categories": [9]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI cared about what my worker will think of me.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by \'image concerns\', or \'how the worker is going to view the participant\'.", "categories": [9]}',
        },
        # Category 10 examples: Influenced by how the participant's own performance compares to the worker's.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI compared the performance of my worker to my own performance.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'comparison of the performance of the worker to their own\'.", "categories": [10]}',
        },
        # Category 11 examples: Influenced by a consideration of the usefulness of the message sent to the worker.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered the usefulness of the message to my worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'consideration of the usefulness of the message\' sent to the worker.", "categories": [11]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message will influence the decision of the worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'consideration of the usefulness of the message\' sent to the worker.", "categories": [11]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI considered how the message will allow the worker to make the right payment choice.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'consideration of the usefulness of the message\' sent to the worker.", "categories": [11]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI thought about how the message will not affect the payment of the worker.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by a \'consideration of the usefulness of the message\' sent to the worker.", "categories": [11]}',
        },
        # Category 12 examples: Influenced by ambiguity in the information the participant has received about the worker's performance.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI was uncertain about the ability of my worker based on the information I received.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by \'ambiguity in the information the participant has received\' about the performance of the worker.", "categories": [12]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nIt was unclear to me what exact rank the worker got based on the information I received.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Influenced by \'ambiguity in the information the participant has received\' about the performance of the worker.", "categories": [12]}',
        },
        # Category 13 examples: Made the decision randomly.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI chose randomly.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Made the decision \'randomly\'.", "categories": [13]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI did not care about the message I sent.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Made the decision \'randomly\'.", "categories": [13]}',
        },
        # Category 14 examples: Made a mistake in their decision.
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI made a mistake.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Made a \'mistake in their decision\'.", "categories": [14]}',
        },
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\nI did not understand what I was doing.\n"""',
        },
        {
            "role": "assistant",
            "content": '{"evidence": "Made a \'mistake in their decision\'.", "categories": [14]}',
        },
        # User's actual response to classify
        {
            "role": "user",
            "content": 'PARTICIPANT RESPONSE = """\n' + participant_response + '\n"""',
        },
    ]

    for attempt in range(max_retries):
        try:
            response = CLIENT.messages.create(
                model="claude-opus-4-1-20250805",
                max_tokens=500,
                temperature=0.0,
                system=SYSTEM_PROMPT,
                messages=messages,
            )

            global TOTAL_INPUT_TOKENS, TOTAL_OUTPUT_TOKENS
            TOTAL_INPUT_TOKENS += response.usage.input_tokens
            TOTAL_OUTPUT_TOKENS += response.usage.output_tokens

            response_text = response.content[0].text.strip()
            result = extract_json_from_response(response_text)

            if result and validate_classification_result(result):
                return result

            raise ValueError(f"Invalid response: {response_text[:200]}")

        except anthropic.RateLimitError:
            if attempt < max_retries - 1:
                time.sleep(2 ** (attempt + 1))
        except anthropic.APIError:
            if attempt < max_retries - 1:
                time.sleep(attempt + 1)
        except Exception:
            if attempt < max_retries - 1:
                time.sleep(0.5)

    raise ValueError(f"Failed after {max_retries} attempts")


def process_excel_file(input_excel_path: str, output_csv_path: str):
    """Classifies responses in Excel file and saves to CSV."""
    global TOTAL_INPUT_TOKENS, TOTAL_OUTPUT_TOKENS
    TOTAL_INPUT_TOKENS = 0
    TOTAL_OUTPUT_TOKENS = 0

    print(f"Reading: {input_excel_path}")
    df = pd.read_excel(input_excel_path)

    if "reason_feedback" not in df.columns:
        raise ValueError("Excel file must contain 'reason_feedback' column")

    print(f"Classifying {len(df)} rows...")

    df["classification_categories"] = None
    df["classification_evidence"] = None

    for idx in range(len(df)):
        response_text = df.loc[idx, "reason_feedback"]

        if pd.isna(response_text) or not str(response_text).strip():
            print(f"{idx + 1}/{len(df)}: Empty, skipping")
            continue

        result = classify_leader_response(str(response_text))
        df.at[idx, "classification_categories"] = result["categories"]
        df.at[idx, "classification_evidence"] = result["evidence"]
        print(f"{idx + 1}/{len(df)}: Categories {result['categories']}")

    print(f"\nSaving to: {output_csv_path}")
    df.to_csv(output_csv_path, index=False)

    # Print summary
    print(f"\n{'='*60}")
    print(f"Total rows: {len(df)}")
    # print("\nCategories distribution:")
    # for cat, count in df["classification_categories"].value_counts().sort_index().items():
    #     if pd.notna(cat):
    #         print(f"  Categories {int(cat)}: {count} ({100*count/len(df):.1f}%)")

    null_count = df["classification_categories"].isna().sum()
    if null_count:
        print(f"  Unclassified: {null_count} ({100*null_count/len(df):.1f}%)")

    print(f"\nTokens: {TOTAL_INPUT_TOKENS:,} in, {TOTAL_OUTPUT_TOKENS:,} out")
    classified = len(df) - null_count
    if classified:
        print(
            f"Avg: {(TOTAL_INPUT_TOKENS + TOTAL_OUTPUT_TOKENS) / classified:.1f} tokens/row"
        )
    print(f"{'='*60}")

    return df


if __name__ == "__main__":
    process_excel_file(
        "cleaned-main-manager-text_analysis.xlsx", "output_classified.csv"
    )
