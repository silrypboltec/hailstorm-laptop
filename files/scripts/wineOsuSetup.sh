#!/usr/bin/env bash

echo "Starting Setup..."
echo "Probing Directory $HOME/.wine-osu..."

DIR="$HOME/.wine-osu"
if [ ! -d "$DIR" ]; then
  echo "Creating Directory $HOME/.wine-osu..."
  mkdir $HOME/.wine-osu
else
  echo "Found Directory $HOME/.wine-osu..."
fi

echo "Setting Wineprefix..."
export WINEPREFIX="$HOME/.wine-osu"
echo "Booting Wine..."
wineboot --init
echo "Installing Winetricks Packages (dotnet40,d3dx9,corefonts,gdiplus,fontsmooth=rgb)..."
winetricks -q dotnet40 d3dx9 corefonts gdiplus fontsmooth=rgb
echo "Setup Complete!"
