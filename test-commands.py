#!/usr/bin/env python3
# test-commands.py - CYCLOPUS Command Test Suite

import sys
import os
import time
import json
import subprocess
from typing import Dict, List, Tuple, Any
from datetime import datetime

# ANSI Colors
class Colors:
    RESET = '\033[0m'
    RED = '\033[91m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    MAGENTA = '\033[95m'
    CYAN = '\033[96m'
    BOLD = '\033[1m'

class TestResult:
    def __init__(self, name: str, success: bool, output: str, error: str = None, duration: float = 0):
        self.name = name
        self.success = success
        self.output = output
        self.error = error
        self.duration = duration
        self.timestamp = datetime.now().isoformat()

class CommandTester:
    def __init__(self):
        self.results: List[TestResult] = []
        self.total_tests = 0
        self.passed_tests = 0
        self.failed_tests = 0
    
    def run_test(self, name: str, command: str, expected_substring: str = "", timeout: int = 10) -> TestResult:
        """Run a single test"""
        print(f"{Colors.BLUE}Testing: {Colors.BOLD}{name}{Colors.RESET}")
        
        start_time = time.time()
        try:
            result = subprocess.run(
                command,
                shell=True,
                capture_output=True,
                text=True,
                timeout=timeout
            )
            duration = time.time() - start_time
            
            output = result.stdout + result.stderr
            
            if expected_substring:
                success = expected_substring.lower() in output.lower()
            else:
                success = result.returncode == 0
            
            error = None if success else f"Exit code: {result.returncode}"
            
            test_result = TestResult(name, success, output[:500], error, duration)
            
            if success:
                print(f"  {Colors.GREEN}✅ PASSED{Colors.RESET} ({duration:.2f}s)")
            else:
                print(f"  {Colors.RED}❌ FAILED{Colors.RESET} ({duration:.2f}s)")
                if error:
                    print(f"  {Colors.RED}Error: {error}{Colors.RESET}")
                if output:
                    print(f"  Output: {output[:200]}...")
            
            return test_result
            
        except subprocess.TimeoutExpired:
            duration = time.time() - start_time
            test_result = TestResult(name, False, "", f"Timeout after {timeout}s", duration)
            print(f"  {Colors.RED}❌ TIMEOUT{Colors.RESET} ({duration:.2f}s)")
            return test_result
        
        except Exception as e:
            duration = time.time() - start_time
            test_result = TestResult(name, False, "", str(e), duration)
            print(f"  {Colors.RED}❌ ERROR{Colors.RESET} ({duration:.2f}s): {e}")
            return test_result

def run_all_tests():
    """Run all tests"""
    tester = CommandTester()
    
    print(f"{Colors.CYAN}{'='*60}{Colors.RESET}")
    print(f"{Colors.BOLD}🦒 CYCLOPUS Command Test Suite{Colors.RESET}")
    print(f"{Colors.CYAN}{'='*60}{Colors.RESET}")
    print(f"Started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    
    # Test 1: Help command
    tester.results.append(tester.run_test("Help Command", "python3 cyclopus.py --help", "help"))
    
    # Test 2: Version command
    tester.results.append(tester.run_test("Version Check", "python3 cyclopus.py --version", "CYCLOPUS"))
    
    # Test 3: Basic ping
    tester.results.append(tester.run_test("Ping Test", "python3 -c \"import subprocess; subprocess.run(['ping', '-c', '1', '8.8.8.8'])\"", "64 bytes"))
    
    # Test 4: Network tool check
    tester.results.append(tester.run_test("Nmap Check", "which nmap", "/usr/bin/nmap", timeout=5))
    
    # Test 5: Python import test
    tester.results.append(tester.run_test("Import Test", "python3 -c \"import requests, psutil, cryptography, paramiko, flask, scapy\"", "", timeout=5))
    
    # Test 6: Database initialization
    tester.results.append(tester.run_test("Database Check", "python3 -c \"import sqlite3; conn = sqlite3.connect(':memory:'); conn.execute('CREATE TABLE test(id INTEGER)')\"", "", timeout=5))
    
    # Test 7: Configuration test
    tester.results.append(tester.run_test("Config Test", "python3 -c \"import os, json; os.makedirs('.cyclopus', exist_ok=True); json.dump({'test': True}, open('.cyclopus/config.json', 'w'))\"", "", timeout=5))
    
    # Test 8: Docker check (if available)
    if subprocess.run("which docker", shell=True, capture_output=True).returncode == 0:
        tester.results.append(tester.run_test("Docker Check", "docker --version", "Docker version", timeout=5))
    
    # Test 9: System information
    tester.results.append(tester.run_test("System Info", "python3 -c \"import platform; print(platform.system())\"", "", timeout=5))
    
    # Test 10: Memory check
    tester.results.append(tester.run_test("Memory Check", "python3 -c \"import psutil; print(psutil.virtual_memory().percent)\"", "", timeout=5))
    
    # Print summary
    print(f"\n{Colors.CYAN}{'='*60}{Colors.RESET}")
    print(f"{Colors.BOLD}📊 Test Summary{Colors.RESET}")
    print(f"{Colors.CYAN}{'='*60}{Colors.RESET}")
    
    passed = sum(1 for r in tester.results if r.success)
    failed = len(tester.results) - passed
    total = len(tester.results)
    
    print(f"Total Tests: {total}")
    print(f"✅ Passed: {Colors.GREEN}{passed}{Colors.RESET}")
    print(f"❌ Failed: {Colors.RED}{failed}{Colors.RESET}")
    print(f"📈 Pass Rate: {Colors.BOLD}{(passed/total*100):.1f}%{Colors.RESET}")
    
    print(f"\n{Colors.BLUE}Detailed Results:{Colors.RESET}")
    for result in tester.results:
        status = f"{Colors.GREEN}✅ PASS{Colors.RESET}" if result.success else f"{Colors.RED}❌ FAIL{Colors.RESET}"
        print(f"  {status} - {result.name} ({result.duration:.2f}s)")
        if result.error and not result.success:
            print(f"    Error: {result.error}")
    
    if failed == 0:
        print(f"\n{Colors.GREEN}{Colors.BOLD}🎉 All tests passed! CYCLOPUS is ready to use.{Colors.RESET}")
    else:
        print(f"\n{Colors.YELLOW}⚠️ Some tests failed. Review the output above.{Colors.RESET}")
    
    # Save results to file
    results_file = f"test_results_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
    with open(results_file, 'w') as f:
        json.dump([{
            'name': r.name,
            'success': r.success,
            'duration': r.duration,
            'error': r.error,
            'timestamp': r.timestamp
        } for r in tester.results], f, indent=2)
    
    print(f"\n📁 Results saved to: {results_file}")
    print(f"{Colors.CYAN}{'='*60}{Colors.RESET}")

def main():
    """Main entry point"""
    try:
        run_all_tests()
    except KeyboardInterrupt:
        print(f"\n{Colors.YELLOW}⚠️ Test interrupted{Colors.RESET}")
        sys.exit(1)
    except Exception as e:
        print(f"{Colors.RED}❌ Error: {e}{Colors.RESET}")
        sys.exit(1)

if __name__ == "__main__":
    main()