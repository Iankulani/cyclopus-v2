#!/usr/bin/env python3
# setup.py - CYCLOPUS Python Package Setup

from setuptools import setup, find_packages
import os

with open("README.md", "r", encoding="utf-8") as fh:
    long_description = fh.read()

with open("requirements.txt", "r", encoding="utf-8") as fh:
    requirements = [line.strip() for line in fh if line.strip() and not line.startswith("#")]

setup(
    name="cyclopus",
    version="2.0.0",
    author="Ian Carter Kulani",
    author_email="ian@cyclopus.security",
    description="Cybersecurity Command & Control Platform",
    long_description=long_description,
    long_description_content_type="text/markdown",
    url="https://github.com/iankulani/cyclopus",
    packages=find_packages(),
    classifiers=[
        "Development Status :: 5 - Production/Stable",
        "Intended Audience :: Information Technology",
        "Intended Audience :: System Administrators",
        "Topic :: Security",
        "License :: Other/Proprietary License",
        "Operating System :: OS Independent",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3.8",
        "Programming Language :: Python :: 3.9",
        "Programming Language :: Python :: 3.10",
        "Programming Language :: Python :: 3.11",
        "Programming Language :: Python :: 3.12",
    ],
    python_requires=">=3.8",
    install_requires=requirements,
    entry_points={
        "console_scripts": [
            "cyclopus=cyclopus:main",
            "cyclopus-cli=cyclopus:main",
        ],
    },
    include_package_data=True,
    package_data={
        "cyclopus": [
            "README.md",
            "requirements.txt",
            "cyclopus.yml",
            "templates/*.html",
            "wordlists/*.txt",
        ],
    },
    data_files=[
        ("share/cyclopus", ["cyclopus.yml", "requirements.txt"]),
        ("share/cyclopus/templates", ["templates/*.html"]),
    ],
    project_urls={
        "Bug Reports": "https://github.com/iankulani/cyclopus/issues",
        "Source": "https://github.com/iankulani/cyclopus",
        "Documentation": "https://cyclopus.readthedocs.io/",
    },
)