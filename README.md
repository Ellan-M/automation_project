# automation_project


This project demonstrates Infrastructure as Code (IaC) using Bash scripting and Ansible for automated server provisioning. It includes user creation, SSH key distribution, firewall configuration, and automated website deployment.

Project Goals

- Automate server setup with reproducible configurations
- Implement security best practices (firewall, fail2ban, SSH keys)
- Deploy static websites automatically
- Practice Infrastructure as Code principles
- Learn Ansible automation

Technologies Used

- Linux: Ubuntu 22.04 LTS
- Automation: Ansible 2.x
- Web Server: Nginx
- Firewall: UFW (Uncomplicated Firewall)
- Security : Fail2ban
- Version Control: Git

Installed Packages

 Package      Purpose 

nginx          Web server for hosting static websites 
git            Version control system 
ufw            Firewall management 
fail2ban       Intrusion prevention (bans IPs after failed login attempts) 
python3-pip    Python package manager 

Project Structure

devops-automation

 setup-server.sh shows Bash script for manual setup
 ansible-playbook/

 playbook.yml - This is the main Ansible playbook
 inventory.ini - This is the Server inventory
 ansible.cfg - This is the Ansible configuration
 ansible-execution.log- This is the Execution logs
 screenshots - These are theProject screenshots
 README.md - The entire documentation of the project 


Project Architecture

The deployment covers:

- Two EC2 Ubuntu servers configured using Ansible
- NGINX installed and configured automatically
- A Classic Load Balancer routing traffic across both servers
- S3 Static Hosting used to compare hosting performance and cost
- Security Groups, SSH keys, health checks, and automation scripts


Technologies Used

- AWS EC2
- AWS S3
- AWS Classic Load Balancer
- Ubuntu 22.04 LTS
- Ansible
- NGINX
- HTML 

---


#Prerequisites

1. Control Machine (my local machine):
   - Ansible installed
   - SSH key pair generated
   - Access to target servers

2. Target Servers:
   - Ubuntu 22.04 LTS
   - SSH access configured
   - Sudo privileges


1. Configure Inventory

Edit `ansible-playbook/inventory.ini` with your server IPs:
```ini
[webservers]
server-1 ansible_host=YOUR_SERVER_IP_1
server-2 ansible_host=YOUR_SERVER_IP_2
server-3 ansible_host=YOUR_SERVER_IP_3
```

Test Connectivity
```bash
cd ansible-playbook
ansible all -m ping
```

Run the Playbook
```bash
ansible-playbook playbook.yml
```

## 📖 Detailed Usage

### Using the Bash Script


For manual setup on a single server:
```bash
# Copy script to server
scp setup-server.sh user@server-ip:~/

# SSH into server
ssh user@server-ip

# Run script
sudo ./setup-server.sh
```

Using Ansible Playbook

For automated setup on multiple servers:
```bash
# Dry run (check mode)
ansible-playbook playbook.yml --check

# Execute playbook
ansible-playbook playbook.yml

# Execute with verbose output
ansible-playbook playbook.yml -vvv

# Execute on specific servers
ansible-playbook playbook.yml --limit server-1

# Execute specific tasks
ansible-playbook playbook.yml --tags "nginx,firewall"
```

Security Features

User Management
- Creates dedicated deployment user (`deploy`)
- Adds user to sudo group
- Sets up SSH directory with proper permissions

2. SSH Configuration
- SSH key-based authentication
- Distributes public keys to servers
- Disables password authentication (recommended)

3. Firewall (UFW)
- Default deny incoming traffic
- Default allow outgoing traffic
- Allows SSH (port 22)
- Allows HTTP/HTTPS (ports 80/443)

Fail2ban
- Monitors SSH login attempts
- Bans IPs after 3 failed attempts
- Ban duration: 1 hour
- Monitors Nginx authentication failures

Playbook Features

Error Handling
- Retry logic for network operations (3 attempts)
- Graceful failure handling with `ignore_errors`
- Detailed error logging

Logging
- Ansible execution log: `ansible-execution.log`
- Server-side log: `/var/log/ansible-deployment.log`
- Timestamps for all operations

Idempotency
- Safe to run multiple times
- Only makes necessary changes
- Consistent server state

Variables
Customize in `playbook.yml`:
```yaml
vars:
  deploy_user: deploy
  fail2ban_bantime: 3600
  fail2ban_maxretry: 5
  website_title: "Your Custom Title"
```

Deployed Website

After running the playbook, access your servers:
```
http://YOUR_SERVER_IP
```

You'll see a beautiful status page with:
- Server hostname and IP
- Deployment timestamp
- Installed services
- Server information

Verification Commands

Check Service Status
```bash
# On remote servers
ansible webservers -m shell -a "systemctl status nginx" -b
ansible webservers -m shell -a "systemctl status fail2ban" -b
ansible webservers -m shell -a "ufw status" -b
```

Check Firewall Rules
```bash
ansible webservers -m shell -a "ufw status numbered" -b
```

Check Fail2ban Status
```bash
ansible webservers -m shell -a "fail2ban-client status sshd" -b
```

View Logs
```bash
# Ansible execution log (local)
tail -f ansible-playbook/ansible-execution.log

# Deployment log (remote servers)
ansible webservers -m shell -a "tail -20 /var/log/ansible-deployment.log" -b
```

Troubleshooting

SSH Connection Issues
```bash
# Test SSH connectivity
ssh -i ~/.ssh/KEYPAIR ubuntu@YOUR_SERVER_IP

# Check SSH key permissions
ls -l ~/.ssh/KEYPAIR
# Should show: -r--------

# Fix permissions if needed
chmod 400 ~/.ssh/KEY PAIR
```

### Ansible Connection Issues
```bash
# Verbose output for debugging
ansible-playbook playbook.yml -vvv

# Test with ping module
ansible all -m ping
```

Firewall Issues
```bash
# Check if UFW is blocking connections
ansible webservers -m shell -a "ufw status verbose" -b

# Temporarily disable UFW (for testing only!)
ansible webservers -m shell -a "ufw disable" -b
```


Learning Outcomes

-  Infrastructure as Code (IaC) principles
-  Ansible playbook development
-  Linux server administration
-  Security best practices
-  Automated deployments
-  Configuration management
-  Error handling and logging
-  Git version control

 Future Enhancements

- [ ] Add Ansible roles for better organization
- [ ] Implement SSL/TLS certificates with Let's Encrypt
- [ ] Add monitoring with Prometheus/Grafana
- [ ] Implement backup automation
- [ ] Add database server setup (MySQL/PostgreSQL)
- [ ] Create CI/CD pipeline integration
- [ ] Add container orchestration (Docker)
- [ ] Implement configuration drift detection

 Resources

- [Ansible Documentation](https://docs.ansible.com/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [UFW Documentation](https://help.ubuntu.com/community/UFW)
- [Fail2ban Documentation](https://www.fail2ban.org/)


## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.






Note: Replace placeholder values (YOUR_SERVER_IP, YOUR_USERNAME) with actual values before deployment.

