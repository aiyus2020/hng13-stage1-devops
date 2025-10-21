
# HNG13 - Stage 1 - DevOps 🚀

**Name:** Aiyudubie Ediagbonya  

**Slack Username:** Ediagbonya Aiyudubie  

---

## 🧩 Project Description

This project is part of the **HNG13 Stage 1 DevOps Challenge**.  
It demonstrates the automation of a **complete deployment workflow** using **Bash scripting**, **Docker**, and **NGINX**.

The goal is to create a **production-grade Bash script (`deploy_aiyus.sh`)** that automates the setup, deployment, and configuration of a Dockerized application on a remote Linux server.  

The script performs:
- SSH connection and validation  
- Repository cloning or update  
- Remote server preparation (Docker + Nginx installation)  
- Docker image build and container deployment  
- Reverse proxy configuration with Nginx  
- Automated health validation and cleanup  

---

## 🧠 Key Features

- ✅ **Automated End-to-End Deployment**
- 🐳 **Dockerized Application Deployment**
- 🌐 **Nginx Reverse Proxy Configuration**
- 🧾 **Comprehensive Logging with Error Handling**
- 🔁 **Idempotent (Safe to Re-run Multiple Times)**
- ⚙️ **Simple Input Prompts for Custom Setup**

---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|------|----------|
| **Bash** | Core scripting for automation |
| **Docker** | Containerization of the application |
| **NGINX** | Reverse proxy and web server |
| **Git** | Repository management |
| **SSH / SCP** | Secure server communication |
| **AWS EC2** | Deployment environment |

---

## 📦 Script Name
**`script-deploy.sh`**

This script will:
1. Collect user parameters (Git repo, branch, SSH details)
2. Validate connectivity and clone repository
3. Set up the remote server with Docker and Nginx
4. Build and deploy a Docker container
5. Configure Nginx reverse proxy for HTTP access
6. Validate and log all deployment actions

---

## 🔧 How to Run

### 🖥️ Prerequisites
- Ubuntu-based remote server (AWS EC2 preferred)
- Git and SSH access configured
- Dockerfile present in your project repository

### ▶️ Steps
1. Clone this repo to your local machine:
   ```bash
   git clone https://github.com/AiyusTech/devops-deploy-project.git
   cd devops-deploy-project
````

2. Make the script executable:

   ```bash
   chmod +x deploy_aiyus.sh
   ```

3. Run the script:

   ```bash
   ./deploy_aiyus.sh
   ```

4. Follow the prompts to provide:

   * Git repository URL
   * Branch name
   * SSH credentials and server IP

---

## 🌍 Live Server

**Server URL:** [http:/54.91.95.64](http://54.91.95.64)

---

## 📁 Repository Structure

```
.
├── deploy_aiyus.sh
├── Dockerfile
├── README.md
└── index.html
```

---

## 🧾 Example Log Output

Example success log snippet:

```
[INFO] SSH connection successful!
[INFO] Repository cloned successfully.
[REMOTE] Building Docker image...
[REMOTE] Container 'aiyusapp' running on port 8080
[REMOTE] Nginx configured and reloaded.
[SUCCESS] Deployment completed successfully!
```

---

## 👨‍💻 Author

**Aiyudubie Ediagbonya**
DevOps Engineer | Cloud Enthusiast | HNG13 Intern
📧 Email: [aiyusboss@gmail.com](mailto:aiyusboss@gmail.com)
🌐 GitHub: [AiyusTech](https://github.com/AiyusTech)

```

