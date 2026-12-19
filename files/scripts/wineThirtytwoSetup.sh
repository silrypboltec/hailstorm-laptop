#!/usr/bin/env bash

echo "Starting Setup..."
echo "Probing Directory $HOME/.wine-thirtytwo..."

DIR="$HOME/.wine-thirtytwo"
if [ ! -d "$DIR" ]; then
  echo "Creating Directory $HOME/.wine-thirtytwo..."
  mkdir $HOME/.wine-thirtytwo
else
  echo "Found Directory $HOME/.wine-thirtytwo..."
fi

echo "Setting Wineprefix..."
export WINEPREFIX="$HOME/.wine-thirtytwo"
echo "Exporting Winearch..."
export WINEARCH=win32
echo "Booting Wine..."
wineboot --init
echo "Installing Winetricks Packages (dotnet40,d3dx9,corefonts,gdiplus,fontsmooth=rgb,ie8)..."
winetricks -q dotnet40 d3dx9 corefonts gdiplus fontsmooth=rgb ie8
echo "Setup Complete!"
