# 🚀 Deploy a 3-Tier App on AWS

A step-by-step guide to deploying a full-stack 3-tier application
(**MongoDB + Express.js + React.js + Node.js + Nginx**) on an AWS EC2 Ubuntu instance.

---

## 📋 Prerequisites

* AWS EC2 instance running **Ubuntu**
* SSH access to your instance
* Your own fork of this repository on GitHub

> **First:** Fork this repository to your own GitHub account before proceeding.

---

# STEP 1 — Launch & Prepare Your AWS Instance

SSH into your EC2 instance and run:

```bash
# Update package manager
sudo apt update

# Clone the repository
git clone https://github.com/NI-Shourav/3-Tier-App-on-AWS.git

# Enter project directory
cd 3-Tier-App-on-AWS

# Move database setup script outside the project folder
# (MongoDB should be installed outside the app directory)
mv db-setup.sh ..
```

---

# STEP 2 — Set Up MongoDB with Dummy Data

```bash
# Go to home directory
cd ~

# Make script executable
sudo chmod 700 db-setup.sh

# Run setup script (installs MongoDB + seeds data)
sudo ./db-setup.sh
```

---

# STEP 3 — Install Node.js via NVM

Reference:
https://nodejs.org/en/download/package-manager
Choose **Current → Linux → nvm**

---

## 3.1 — Install NVM

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
```

---

## 3.2 — Load NVM Into Your Shell

Choose ONE:

### Option A — Load immediately

```bash
\. "$HOME/.nvm/nvm.sh"
```

### Option B — Restart your SSH session

---

## 3.3 — Install Node.js

```bash
# Install Node
nvm install 25

# Some Ubuntu systems require this dependency
sudo apt-get update
sudo apt-get install -y libatomic1

# Verify installation
node -v
npm -v
```

---

# STEP 4 — Set Up the Back-End

```bash
cd ~/3-Tier-App-on-AWS/backend/

# Install dependencies
npm ci

# Start the server (foreground test)
node server.js
```

---

## 🔓 IMPORTANT — AWS Security Group

Allow inbound traffic for your backend port.

Example:

| Type       | Protocol | Port | Source    |
| ---------- | -------- | ---- | --------- |
| Custom TCP | TCP      | 5000 | 0.0.0.0/0 |

---

## ✅ Test Backend

Open:

```
http://<your-aws-instance-ip>:<port>/test
```

You should see:

```
hi
```

---



## Run Backend in Background

Stop the test server (`Ctrl + C`) then:

```bash
nohup node server.js &
```

---

# STEP 5 — Set Up the Front-End

```bash
cd ~/3-Tier-App-on-AWS/frontend/

npm ci
```

---

## 5.1 — Update API URL

Edit:

```bash
nano .env
```

Replace:

```env
VITE_BASE_URL=http://localhost:<backend-port>/api
```

with:

```env
VITE_BASE_URL=http://<your-aws-instance-ip>:<backend-port>/api
```

---

## 5.2 — Start Frontend Dev Server

```bash
npm run dev -- --host
```

---


## Run Frontend in Background

```bash
nohup npm run dev -- --host &
```

---

## 🔓 Allow Frontend Port in AWS Security Group

Example for Vite:

| Type       | Protocol | Port | Source    |
| ---------- | -------- | ---- | --------- |
| Custom TCP | TCP      | 3000 | 0.0.0.0/0 |

---


## ✅ Test Frontend

Open:

```
http://<your-aws-instance-ip>:<frontend-port>
```

---

# STEP 6 — Serve Frontend Using Nginx (Production Mode)

```bash
cd ~

sudo apt install nginx -y
```

---

## Build Production Bundle

```bash
cd ~/3-Tier-App-on-AWS/frontend/

npm run build
```

---

## Copy Build to Nginx Root

(Vite outputs to **dist/**)

```bash
sudo cp -r dist/* /var/www/html/
```

---

## Restart Nginx

```bash
sudo systemctl restart nginx
```

---

# 🎉 DONE — Your App Is Live

Open:

```
http://<your-aws-instance-ip>
```
---

# ⚡ Quick Deployment (Automated)

If you want to deploy the entire stack automatically, you can use the `project_runner_script.sh`. This script handles everything:
* Updates system packages
* Installs dependencies (Nginx, libatomic)
* Installs Node.js via NVM
* Clones the repository
* Sets up MongoDB with sample data
* Configures and starts the Backend
* Builds and deploys the Frontend via Nginx

### To use the script:

1. **Make it executable:**
   ```bash
   chmod 700 project_runner_script.sh
   ```

2. **Run the script:**
   ```bash
   ./project_runner_script.sh
   ```

---

# 🏗️ Architecture Overview

```
User Browser
     │
     ▼
 Nginx :80        → React static files
     │
     ▼
 Node.js API      → Backend server
     │
     ▼
 MongoDB          → Database
```

---

# ⚠️ Common Issues & Fixes

| Problem                              | Solution                                         |
| ------------------------------------ | ------------------------------------------------ |
| nvm not found                        | restart SSH or run `. "$HOME/.nvm/nvm.sh"`       |
| Node fails with shared library error | install `libatomic1`                             |
| Browser cannot reach backend         | open AWS Security Group port                     |
| Nginx default page shows             | copy files to `/var/www/html/` and restart nginx |
| API calls fail                       | ensure `.env` uses EC2 public IP, not localhost  |

---