import json

def convert_to_openai_jsonl(data, system_prompt="You are a helpful assistant."):
    # Example template for OpenAI Chat Format
    jsonl_lines = []
    for item in data:
        line = {
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": str(item.get('input', ''))},
                {"role": "assistant", "content": str(item.get('output', ''))}
            ]
        }
        jsonl_lines.append(json.dumps(line))
    return "\n".join(jsonl_lines)

# Dummy example to show the conversion logic
sample_data = [
    {"input": "What is 2+2?", "output": "4"},
    {"input": "Capital of France?", "output": "Paris"}
]

print(convert_to_openai_jsonl(sample_data))