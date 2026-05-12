# File Changes Summary

## 1. `user-default-efs/requirements.txt`

### BEFORE:
```txt
accelerate>=0.20.3,<1
bitsandbytes==0.44.0
triton==2.1.0
datasets>=2.10.0,<3
faiss-cpu==1.7.4
transformers==4.28.1
peft==0.3.0
scipy
protobuf>=6.31.1
```

### AFTER:
```txt
accelerate>=0.35.0
bitsandbytes>=0.49.0
triton>=2.2.0
datasets>=2.10.0,<3
faiss-cpu>=1.8.0
transformers>=4.30.0
peft>=0.4.0
scipy
protobuf>=3.20.0
tf-keras>=2.21.0
```

### Explanations:
- `accelerate>=0.35.0` - Required by transformers 4.57.6
- `bitsandbytes>=0.49.0` - Compatibility with triton 3.x
- `triton>=2.2.0` - Version 2.1.0 unavailable in PyPI
- `faiss-cpu>=1.8.0` - Old version not available
- `transformers>=4.30.0` - Avoid Rust compiler requirement
- `peft>=0.4.0` - Function names updated in newer version
- `protobuf>=3.20.0` - Invalid version number corrected
- `tf-keras>=2.21.0` - Required for Keras 3 compatibility

---

## 2. `user-default-efs/lora_model/requirements.txt`

### COMPLETE FILE:
```txt
accelerate==0.20.3
bitsandbytes==0.39.0
transformers==4.30.2
peft==0.4.0
torch>=2.0.0
scipy>=1.11.1
```

### Explanation:
Deployment container needs exact compatible versions for inference

---

## 3. `user-default-efs/utils/deployment_model.py`

### BEFORE (Lines 238-250):
```python
def load_base_model(adapter_checkpoint, adapter_name):
    #model_name = "databricks/dolly-v2-3b"
    model_name = "verseAI/databricks-dolly-v2-3b"
    tokenizer = AutoTokenizer.from_pretrained(model_name, padding_side="left")
    tokenizer.pad_token = tokenizer.eos_token
    
    model = AutoModelForCausalLM.from_pretrained(
        model_name,
        device_map="balanced",
        load_in_8bit=True,
    )
    
    model = PeftModel.from_pretrained(model, adapter_checkpoint, adapter_name)
    return model, tokenizer
```

### AFTER (Lines 238-256):
```python
def load_base_model(adapter_checkpoint, adapter_name):
    #model_name = "databricks/dolly-v2-3b"
    model_name = "verseAI/databricks-dolly-v2-3b"
    tokenizer = AutoTokenizer.from_pretrained(model_name, padding_side="left")
    tokenizer.pad_token = tokenizer.eos_token
    
    # Add special tokens that were used during training
    # IMPORTANT: Must match EXACTLY what was used during training (RESPONSE_KEY_NL includes newline)
    tokenizer.add_special_tokens(
        {"additional_special_tokens": ["### End", "### Instruction:", "### Response:\n"]}
    )
    
    model = AutoModelForCausalLM.from_pretrained(
        model_name,
        device_map="balanced",
        load_in_8bit=True,
    )
    
    # Resize model embeddings to match tokenizer vocabulary size
    model.resize_token_embeddings(len(tokenizer))
    
    model = PeftModel.from_pretrained(model, adapter_checkpoint, adapter_name)
    return model, tokenizer
```

### Explanation:
Match training tokenizer vocabulary including newline character in Response token

---

## 4. `user-default-efs/lora_model/model.py`

### BEFORE (Lines 238-250):
```python
def load_base_model(adapter_checkpoint, adapter_name):
    #model_name = "databricks/dolly-v2-3b"
    model_name = "verseAI/databricks-dolly-v2-3b"
    tokenizer = AutoTokenizer.from_pretrained(model_name, padding_side="left")
    tokenizer.pad_token = tokenizer.eos_token
    
    model = AutoModelForCausalLM.from_pretrained(
        model_name,
        device_map="balanced",
        load_in_8bit=True,
    )
    
    model = PeftModel.from_pretrained(model, adapter_checkpoint, adapter_name)
    return model, tokenizer
```

### AFTER (Lines 238-256):
```python
def load_base_model(adapter_checkpoint, adapter_name):
    #model_name = "databricks/dolly-v2-3b"
    model_name = "verseAI/databricks-dolly-v2-3b"
    tokenizer = AutoTokenizer.from_pretrained(model_name, padding_side="left")
    tokenizer.pad_token = tokenizer.eos_token
    
    # Add special tokens that were used during training
    # IMPORTANT: Must match EXACTLY what was used during training (RESPONSE_KEY_NL includes newline)
    tokenizer.add_special_tokens(
        {"additional_special_tokens": ["### End", "### Instruction:", "### Response:\n"]}
    )
    
    model = AutoModelForCausalLM.from_pretrained(
        model_name,
        device_map="balanced",
        load_in_8bit=True,
    )
    
    # Resize model embeddings to match tokenizer vocabulary size
    model.resize_token_embeddings(len(tokenizer))
    
    model = PeftModel.from_pretrained(model, adapter_checkpoint, adapter_name)
    return model, tokenizer
```

### Explanation:
Identical to deployment_model.py, requires same tokenizer configuration for deployment
