#!/usr/bin/env bash

# Add swap (for instances with minimal RAM)
fallocate -l 1G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
