#!/bin/bash

# Weather App Environment Setup Script
# This script helps you set up the environment configuration for the Weather App

echo "🌤️  Weather App Environment Setup"
echo "=================================="
echo ""

# Check if .env already exists
if [ -f ".env" ]; then
    echo "⚠️  .env file already exists!"
    read -p "Do you want to overwrite it? (y/N): " overwrite
    if [[ ! $overwrite =~ ^[Yy]$ ]]; then
        echo "Setup cancelled."
        exit 0
    fi
fi

# Copy template
if [ ! -f "env.example" ]; then
    echo "❌ Error: env.example template file not found!"
    exit 1
fi

cp env.example .env
echo "✅ Created .env file from template"

# Prompt for API key
echo ""
echo "📝 Please enter your OpenWeather API key:"
echo "   (Get one free at: https://openweathermap.org/api)"
echo ""
read -p "API Key: " api_key

if [ -z "$api_key" ]; then
    echo "❌ No API key provided. Please edit .env manually."
    exit 1
fi

# Replace placeholder in .env file
sed -i.bak "s/YOUR_API_KEY_HERE/$api_key/" .env && rm .env.bak
echo "✅ API key configured successfully!"

echo ""
echo "🎉 Environment setup complete!"
echo ""
echo "Next steps:"
echo "1. Run: flutter pub get"
echo "2. Run: flutter packages pub run build_runner build"
echo "3. Run: flutter run"
echo ""
echo "⚠️  Remember: Never commit your .env file to version control!"

