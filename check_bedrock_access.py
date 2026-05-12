#!/usr/bin/env python3
"""
Script to check access to AWS Bedrock model: amazon.nova-micro-v1:0
"""

import boto3
import json
from botocore.exceptions import ClientError

def check_bedrock_model_access():
    """Check if we have access to the specified Bedrock model"""
    
    model_id = 'amazon.nova-micro-v1:0'
    profile_name = 'default'
    
    try:
        # Initialize Bedrock Runtime client with default profile
        session = boto3.Session(profile_name=profile_name)
        bedrock_runtime = session.client('bedrock-runtime', region_name='us-east-1')
        
        print(f"AWS Profile: {profile_name}")
        print(f"Testing access to model: {model_id}")
        print("-" * 60)
        
        # Prepare a simple test prompt
        request_body = {
            "messages": [
                {
                    "role": "user",
                    "content": [{"text": "Hello, can you respond with 'Access confirmed'?"}]
                }
            ],
            "inferenceConfig": {
                "maxTokens": 50,
                "temperature": 0.7
            }
        }
        
        # Try to invoke the model
        response = bedrock_runtime.converse(
            modelId=model_id,
            messages=request_body["messages"],
            inferenceConfig=request_body["inferenceConfig"]
        )
        
        # Extract response
        response_text = response['output']['message']['content'][0]['text']
        
        print("✅ SUCCESS! You have access to the model.")
        print(f"\nModel Response: {response_text}")
        print(f"\nStop Reason: {response['stopReason']}")
        print(f"Usage - Input Tokens: {response['usage']['inputTokens']}")
        print(f"Usage - Output Tokens: {response['usage']['outputTokens']}")
        print(f"Usage - Total Tokens: {response['usage']['totalTokens']}")
        
        return True
        
    except ClientError as e:
        error_code = e.response['Error']['Code']
        error_message = e.response['Error']['Message']
        
        print("❌ ERROR: Unable to access the model")
        print(f"\nError Code: {error_code}")
        print(f"Error Message: {error_message}")
        
        if error_code == 'AccessDeniedException':
            print("\n💡 Possible reasons:")
            print("   - Model access not enabled in AWS Bedrock console")
            print("   - Insufficient IAM permissions")
            print("   - Model not available in the selected region")
            print("\n🔧 To enable model access:")
            print("   1. Go to AWS Bedrock Console > Model access")
            print("   2. Request access to Amazon Nova models")
        elif error_code == 'ResourceNotFoundException':
            print("\n💡 Possible reasons:")
            print("   - Model ID is incorrect")
            print("   - Model not available in us-east-1 region")
        elif error_code == 'UnrecognizedClientException':
            print("\n💡 This usually means:")
            print("   - AWS credentials are expired or invalid")
            print("   - Session token has expired (if using temporary credentials)")
            print("\n🔧 To fix:")
            print("   1. Refresh your AWS credentials")
            print("   2. If using SSO: aws sso login")
            print("   3. If using access keys: aws configure")
        
        return False
        
    except Exception as e:
        print(f"❌ Unexpected error: {str(e)}")
        return False

def list_available_models():
    """List available Bedrock foundation models"""
    profile_name = 'default'
    try:
        session = boto3.Session(profile_name=profile_name)
        bedrock = session.client('bedrock', region_name='us-east-1')
        
        print("\n" + "=" * 60)
        print("Listing available Amazon Nova models in us-east-1:")
        print("=" * 60)
        
        response = bedrock.list_foundation_models(
            byProvider='Amazon'
        )
        
        nova_models = [model for model in response['modelSummaries'] 
                      if 'nova' in model['modelId'].lower()]
        
        if nova_models:
            for model in nova_models:
                print(f"\n📦 Model ID: {model['modelId']}")
                print(f"   Name: {model['modelName']}")
                print(f"   Status: {model.get('modelLifecycle', {}).get('status', 'N/A')}")
        else:
            print("No Amazon Nova models found.")
            
    except ClientError as e:
        print(f"\n⚠️  Could not list models: {e.response['Error']['Message']}")
    except Exception as e:
        print(f"\n⚠️  Unexpected error listing models: {str(e)}")

def verify_credentials():
    """Verify AWS credentials are valid"""
    profile_name = 'default'
    try:
        session = boto3.Session(profile_name=profile_name)
        sts = session.client('sts')
        identity = sts.get_caller_identity()
        
        print("\n" + "=" * 60)
        print("AWS Credentials Verification:")
        print("=" * 60)
        print(f"✅ Account ID: {identity['Account']}")
        print(f"✅ User ARN: {identity['Arn']}")
        print(f"✅ User ID: {identity['UserId']}")
        return True
    except ClientError as e:
        print("\n" + "=" * 60)
        print("AWS Credentials Verification:")
        print("=" * 60)
        print(f"❌ Credential Error: {e.response['Error']['Message']}")
        print("\n💡 Try refreshing your credentials:")
        print("   aws configure")
        return False
    except Exception as e:
        print(f"❌ Unexpected error verifying credentials: {str(e)}")
        return False

if __name__ == "__main__":
    print("AWS Bedrock Model Access Check")
    print("=" * 60)
    
    # First verify credentials
    creds_valid = verify_credentials()
    
    if not creds_valid:
        print("\n⚠️  Please fix credentials before testing model access")
        exit(1)
    
    # Check access to the specific model
    has_access = check_bedrock_model_access()
    
    # List available models for reference
    list_available_models()
    
    print("\n" + "=" * 60)
    if has_access:
        print("✅ Model access verified successfully!")
    else:
        print("❌ Model access check failed. See errors above.")
    print("=" * 60)
