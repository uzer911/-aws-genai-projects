#!/bin/bash

# Start Jupyter Notebook locally
# Make sure you have Python 3.10+ installed

echo "Starting Jupyter Notebook..."
echo "Note: This project is designed for AWS SageMaker."
echo "Some features may require AWS credentials and SageMaker access."
echo ""

# Check if jupyter is installed
if ! command -v jupyter &> /dev/null
then
    echo "Jupyter not found. Installing..."
    pip install jupyter notebook
fi

# Start Jupyter Notebook
jupyter notebook

# Alternative: Start Jupyter Lab (more modern interface)
# jupyter lab
