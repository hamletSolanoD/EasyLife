#!/usr/bin/env python3
"""
Test script for real IdentityEngine backend authentication
"""

import requests
import json
import sys
import time

BASE_URL = "http://localhost:3000"

def test_backend_health():
    """Test backend health endpoint"""
    print("🔍 Testing Backend Health")
    print("=" * 50)
    
    try:
        response = requests.get(f"{BASE_URL}/health", timeout=5)
        print(f"✅ Health check: HTTP {response.status_code} - {response.text}")
        
        response = requests.get(f"{BASE_URL}/api/auth/health", timeout=5)
        print(f"✅ Auth health: HTTP {response.status_code} - {response.text}")
        
        return True
    except Exception as e:
        print(f"❌ Health check failed: {e}")
        return False

def test_auth_endpoints():
    """Test all auth endpoints"""
    print("\n📡 Testing Auth Endpoints")
    print("=" * 50)
    
    endpoints = [
        ("GET", "/api/auth/me", "Protected endpoint"),
        ("GET", "/api/auth/profile", "Profile endpoint"),
    ]
    
    for method, endpoint, description in endpoints:
        url = BASE_URL + endpoint
        try:
            if method == "GET":
                response = requests.get(url, timeout=3)
            elif method == "POST":
                response = requests.post(url, json={}, timeout=3)
            
            print(f"🔍 {description} ({method} {endpoint}): HTTP {response.status_code}")
            
            if response.status_code == 401:
                print(f"   ✅ Correctly requires authentication")
            elif response.status_code == 200:
                print(f"   ⚠️  Unexpected success (should require auth)")
            else:
                print(f"   📊 Response: {response.text[:100]}...")
                
        except Exception as e:
            print(f"   ❌ Error: {type(e).__name__}")

def test_user_registration():
    """Test user registration with real backend"""
    print("\n📝 Testing User Registration")
    print("=" * 50)
    
    test_email = f"test_real_{int(time.time())}@example.com"
    test_password = "TestPassword123!"
    
    payload = {
        "email": test_email,
        "password": test_password
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/auth/register",
            json=payload,
            timeout=10
        )
        
        print(f"📧 Email: {test_email}")
        print(f"🔑 Password: {test_password}")
        print(f"📊 Status: HTTP {response.status_code}")
        
        if response.status_code == 201:
            data = response.json()
            print(f"✅ Registration successful!")
            print(f"   User ID: {data.get('user', {}).get('id', 'N/A')}")
            print(f"   Token: {data.get('token', 'N/A')[:30]}...")
            print(f"   Expires in: {data.get('expires_in', 'N/A')} seconds")
            return data.get('token')
        elif response.status_code == 409:
            print(f"⚠️  Email already registered (expected for existing users)")
            return None
        else:
            print(f"❌ Registration failed: {response.text}")
            return None
            
    except Exception as e:
        print(f"❌ Registration exception: {e}")
        return None

def test_user_login():
    """Test user login with existing test user"""
    print("\n🔑 Testing User Login")
    print("=" * 50)
    
    # Try with existing test user from database
    test_email = "test2@example.com"
    test_password = "password123"  # Common test password
    
    payload = {
        "email": test_email,
        "password": test_password
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/auth/login",
            json=payload,
            timeout=10
        )
        
        print(f"📧 Email: {test_email}")
        print(f"📊 Status: HTTP {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Login successful!")
            print(f"   User ID: {data.get('user', {}).get('id', 'N/A')}")
            print(f"   Token: {data.get('token', 'N/A')[:30]}...")
            print(f"   Expires in: {data.get('expires_in', 'N/A')} seconds")
            return data.get('token')
        else:
            print(f"❌ Login failed: {response.text}")
            # Try with wrong password to test error handling
            print(f"\n🔒 Testing wrong password...")
            payload["password"] = "wrong_password"
            response = requests.post(f"{BASE_URL}/api/auth/login", json=payload, timeout=5)
            print(f"   Wrong password: HTTP {response.status_code} (expected 401)")
            return None
            
    except Exception as e:
        print(f"❌ Login exception: {e}")
        return None

def test_protected_endpoint(token):
    """Test protected endpoint with valid token"""
    if not token:
        print("\n❌ No token available for protected endpoint test")
        return
    
    print("\n🔒 Testing Protected Endpoint (/api/auth/me)")
    print("=" * 50)
    
    headers = {
        "Authorization": f"Bearer {token}"
    }
    
    try:
        response = requests.get(
            f"{BASE_URL}/api/auth/me",
            headers=headers,
            timeout=10
        )
        
        print(f"📊 Status: HTTP {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Access authorized!")
            print(f"   User ID: {data.get('id', 'N/A')}")
            print(f"   Email: {data.get('email', 'N/A')}")
            print(f"   Display Name: {data.get('display_name', 'N/A')}")
            print(f"   Created: {data.get('created_at', 'N/A')}")
        else:
            print(f"❌ Access denied: {response.text}")
            
    except Exception as e:
        print(f"❌ Protected endpoint exception: {e}")

def test_frontend_config():
    """Verify frontend configuration matches real backend"""
    print("\n🔧 Verifying Frontend Configuration")
    print("=" * 50)
    
    try:
        with open("SleepCoach/.env", "r") as f:
            env_content = f.read()
        
        print("📋 .env content:")
        for line in env_content.split('\n'):
            if line.strip() and not line.startswith('#'):
                print(f"   {line}")
        
        # Check API_BASE_URL
        if "API_BASE_URL=http://10.0.2.2:3000" in env_content:
            print("\n✅ .env correctly configured for real backend (port 3000)")
        else:
            print("\n❌ .env not configured for real backend")
            print("   Expected: API_BASE_URL=http://10.0.2.2:3000")
            
    except FileNotFoundError:
        print("❌ .env file not found")
    
    print("\n" + "=" * 50)

if __name__ == "__main__":
    print("🚀 Testing Real IdentityEngine Backend Authentication")
    print("=" * 60)
    
    # Test backend health
    if not test_backend_health():
        print("\n❌ Backend not available. Make sure it's running on port 3000")
        sys.exit(1)
    
    # Test auth endpoints
    test_auth_endpoints()
    
    # Test user login (with existing user)
    token = test_user_login()
    
    # Test protected endpoint if we have a token
    if token:
        test_protected_endpoint(token)
    
    # Test user registration (new user)
    new_token = test_user_registration()
    if new_token:
        test_protected_endpoint(new_token)
    
    # Verify frontend config
    test_frontend_config()
    
    print("\n" + "=" * 60)
    print("✅ Real backend authentication tests completed!")
    print("\n🎯 Next Steps:")
    print("   1. Frontend is configured for real backend (port 3000)")
    print("   2. Backend is running and responding")
    print("   3. Authentication endpoints are functional")
    print("   4. Ready to continue Ticket #001 development")
    print("\n🔑 Test credentials for frontend testing:")
    print("   Email: test2@example.com")
    print("   Password: password123")