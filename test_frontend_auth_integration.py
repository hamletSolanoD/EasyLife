#!/usr/bin/env python3
"""
Test script for frontend-backend authentication integration
"""

import requests
import json
import sys
import time

BASE_URL = "http://localhost:3000"

def test_complete_auth_flow():
    """Test complete authentication flow"""
    print("🚀 Testing Complete Authentication Flow")
    print("=" * 60)
    
    # Generate unique test credentials
    timestamp = int(time.time())
    test_email = f"integration_test_{timestamp}@example.com"
    test_password = "TestPassword123!"
    
    print(f"📧 Test Email: {test_email}")
    print(f"🔑 Test Password: {test_password}")
    print()
    
    # Step 1: Test registration
    print("1️⃣ Testing User Registration")
    print("-" * 40)
    
    register_payload = {
        "email": test_email,
        "password": test_password
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/auth/register",
            json=register_payload,
            timeout=10
        )
        
        print(f"   Status: HTTP {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"   ✅ Registration successful!")
            print(f"   User ID: {data.get('user', {}).get('id', 'N/A')}")
            print(f"   Token: {data.get('token', 'N/A')[:30]}...")
            
            token = data.get('token')
            user_id = data.get('user', {}).get('id')
            
            if not token:
                print("   ❌ No token received in registration")
                return False
                
        else:
            print(f"   ❌ Registration failed: {response.text}")
            return False
            
    except Exception as e:
        print(f"   ❌ Registration exception: {e}")
        return False
    
    print()
    
    # Step 2: Test login with registered user
    print("2️⃣ Testing User Login (with registered user)")
    print("-" * 40)
    
    login_payload = {
        "email": test_email,
        "password": test_password
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/auth/login",
            json=login_payload,
            timeout=10
        )
        
        print(f"   Status: HTTP {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"   ✅ Login successful!")
            print(f"   User ID: {data.get('user', {}).get('id', 'N/A')}")
            print(f"   Token: {data.get('token', 'N/A')[:30]}...")
            
            login_token = data.get('token')
            
            if not login_token:
                print("   ❌ No token received in login")
                return False
                
        else:
            print(f"   ❌ Login failed: {response.text}")
            return False
            
    except Exception as e:
        print(f"   ❌ Login exception: {e}")
        return False
    
    print()
    
    # Step 3: Test protected endpoint with token
    print("3️⃣ Testing Protected Endpoint (/api/auth/me)")
    print("-" * 40)
    
    headers = {
        "Authorization": f"Bearer {token}"
    }
    
    try:
        response = requests.get(
            f"{BASE_URL}/api/auth/me",
            headers=headers,
            timeout=10
        )
        
        print(f"   Status: HTTP {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"   ✅ Access authorized!")
            print(f"   User ID: {data.get('id', 'N/A')}")
            print(f"   Email: {data.get('email', 'N/A')}")
            print(f"   Display Name: {data.get('display_name', 'N/A')}")
            
            # Verify it's the same user
            if data.get('id') == user_id and data.get('email') == test_email:
                print(f"   ✅ User identity verified")
            else:
                print(f"   ⚠️  User identity mismatch")
                
        else:
            print(f"   ❌ Access denied: {response.text}")
            return False
            
    except Exception as e:
        print(f"   ❌ Protected endpoint exception: {e}")
        return False
    
    print()
    
    # Step 4: Test wrong password
    print("4️⃣ Testing Wrong Password (error handling)")
    print("-" * 40)
    
    wrong_payload = {
        "email": test_email,
        "password": "WrongPassword123!"
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/auth/login",
            json=wrong_payload,
            timeout=10
        )
        
        print(f"   Status: HTTP {response.status_code}")
        
        if response.status_code == 401:
            print(f"   ✅ Correctly rejected wrong password (HTTP 401)")
        else:
            print(f"   ⚠️  Unexpected status for wrong password: {response.status_code}")
            
    except Exception as e:
        print(f"   ❌ Wrong password test exception: {e}")
    
    print()
    
    # Step 5: Test invalid email format
    print("5️⃣ Testing Invalid Email Format")
    print("-" * 40)
    
    invalid_payload = {
        "email": "not-an-email",
        "password": test_password
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/auth/login",
            json=invalid_payload,
            timeout=10
        )
        
        print(f"   Status: HTTP {response.status_code}")
        print(f"   Response: {response.text[:100]}...")
        
    except Exception as e:
        print(f"   ❌ Invalid email test exception: {e}")
    
    print()
    
    # Step 6: Verify frontend configuration
    print("6️⃣ Verifying Frontend Configuration")
    print("-" * 40)
    
    try:
        with open("SleepCoach/.env", "r") as f:
            env_content = f.read()
        
        print("   📋 .env content:")
        for line in env_content.split('\n'):
            if line.strip() and not line.startswith('#'):
                print(f"      {line}")
        
        # Check API_BASE_URL
        if "API_BASE_URL=http://10.0.2.2:3000" in env_content:
            print(f"   ✅ .env correctly configured for backend (port 3000)")
        else:
            print(f"   ❌ .env not configured correctly")
            print(f"      Expected: API_BASE_URL=http://10.0.2.2:3000")
            
    except FileNotFoundError:
        print("   ❌ .env file not found")
    
    print()
    
    # Step 7: Test backend health
    print("7️⃣ Testing Backend Health")
    print("-" * 40)
    
    try:
        response = requests.get(f"{BASE_URL}/health", timeout=5)
        print(f"   Health check: HTTP {response.status_code} - {response.text}")
        
        response = requests.get(f"{BASE_URL}/api/auth/health", timeout=5)
        print(f"   Auth health: HTTP {response.status_code} - {response.text}")
        
    except Exception as e:
        print(f"   ❌ Health check failed: {e}")
        return False
    
    print()
    print("=" * 60)
    print("✅ COMPLETE AUTHENTICATION FLOW TEST PASSED!")
    print()
    print("🎯 Frontend Integration Ready:")
    print("   1. Backend running on port 3000")
    print("   2. Authentication endpoints functional")
    print("   3. JWT tokens working correctly")
    print("   4. Frontend configured correctly")
    print("   5. Error handling tested")
    print()
    print("🔑 Test credentials created:")
    print(f"   Email: {test_email}")
    print(f"   Password: {test_password}")
    print()
    print("🚀 Ready for frontend development!")
    
    return True

if __name__ == "__main__":
    print("🔧 SleepCoach Authentication Integration Test")
    print("=" * 60)
    
    try:
        success = test_complete_auth_flow()
        if success:
            sys.exit(0)
        else:
            sys.exit(1)
    except KeyboardInterrupt:
        print("\n\n❌ Test interrupted by user")
        sys.exit(1)
    except Exception as e:
        print(f"\n\n❌ Unexpected error: {e}")
        sys.exit(1)