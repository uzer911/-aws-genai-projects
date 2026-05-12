#!/usr/bin/env python3
"""
Local testing script for Lambda function.
Loads environment variables from .env file and runs the Lambda handler.
"""

import os
import sys
from pathlib import Path

# Load environment variables from .env file
def load_env_file(env_file='.env'):
    """Load environment variables from .env file"""
    env_path = Path(__file__).parent / env_file
    
    if not env_path.exists():
        print(f"⚠️  Warning: {env_file} not found at {env_path}")
        return
    
    print(f"📄 Loading environment variables from {env_file}...")
    with open(env_path, 'r') as f:
        for line in f:
            line = line.strip()
            # Skip comments and empty lines
            if line and not line.startswith('#'):
                if '=' in line:
                    key, value = line.split('=', 1)
                    os.environ[key.strip()] = value.strip()
                    print(f"   ✓ {key.strip()} = {value.strip()}")
    print()

# Load .env before importing lambda_function
load_env_file()

# Now import the lambda function
import lambda_function

def create_test_event(bucket, key):
    """Create a test S3 event"""
    return {
        "Records": [
            {
                "eventVersion": "2.1",
                "eventSource": "aws:s3",
                "awsRegion": os.environ.get('AWS_REGION', 'us-east-1'),
                "eventTime": "2026-05-12T10:00:00.000Z",
                "eventName": "ObjectCreated:Put",
                "s3": {
                    "s3SchemaVersion": "1.0",
                    "configurationId": "testConfigRule",
                    "bucket": {
                        "name": bucket,
                        "arn": f"arn:aws:s3:::{bucket}"
                    },
                    "object": {
                        "key": key,
                        "size": 1024
                    }
                }
            }
        ]
    }

def main():
    """Main test function"""
    print("╔════════════════════════════════════════════════════════════════╗")
    print("║          Lambda Function Local Test                           ║")
    print("╚════════════════════════════════════════════════════════════════╝")
    print()
    
    # Check if arguments provided
    if len(sys.argv) < 3:
        print("Usage: python3 test_local.py <bucket-name> <object-key>")
        print()
        print("Example:")
        print("  python3 test_local.py invoice-uploads-347152105990 invoice_3.png")
        print()
        sys.exit(1)
    
    bucket = sys.argv[1]
    key = sys.argv[2]
    
    print(f"📦 Bucket: {bucket}")
    print(f"📄 Object: {key}")
    print()
    
    # Create test event
    event = create_test_event(bucket, key)
    
    # Create mock context
    class MockContext:
        def __init__(self):
            self.function_name = "test-function"
            self.memory_limit_in_mb = 512
            self.invoked_function_arn = "arn:aws:lambda:us-east-1:123456789012:function:test-function"
            self.aws_request_id = "test-request-id"
    
    context = MockContext()
    
    print("🚀 Invoking Lambda handler...")
    print("─" * 64)
    print()
    
    try:
        # Invoke the Lambda handler
        response = lambda_function.lambda_handler(event, context)
        
        print()
        print("─" * 64)
        print("✅ Lambda execution completed!")
        print()
        print("Response:")
        print(f"  Status Code: {response.get('statusCode')}")
        print(f"  Body: {response.get('body')}")
        print()
        
    except Exception as e:
        print()
        print("─" * 64)
        print(f"❌ Lambda execution failed!")
        print(f"Error: {str(e)}")
        print()
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    main()
