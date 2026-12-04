
mkdir -p ~/day04-practice
cd ~/day04-practice

{
echo "# Day 04 – Linux Practice: Processes and Services"
echo
echo "Date: $(date +%F)"
echo
echo "Environment: Ubuntu 24.04 LTS (WSL2)"
echo
echo "## 1. Process Checks"

echo '### Command: ps aux'
echo '```text'
ps aux | head -n 10
echo '```'

echo '### Command: pgrep -a -x cron'
echo '```text'
pgrep -a -x cron
echo '```'

echo "## 2. Service Checks"

echo '### Command: systemctl status cron'
echo '```text'
systemctl status cron --no-pager
echo '```'

echo '### Command: systemctl is-active cron'
echo '```text'
systemctl is-active cron
echo '```'

echo "## 3. Log Checks"

echo '### Command: journalctl -u cron -n 10'
echo '```text'
sudo journalctl -u cron -n 10 --no-pager
echo '```'

echo '### Command: journalctl -u cron --since today'
echo '```text'
sudo journalctl -u cron --since today --no-pager
echo '```'

echo "## 4. Mini Troubleshooting"
echo
echo "- Simulated a service interruption using sudo systemctl stop cron."
echo "- Checked service status using systemctl status cron."
echo "- Checked the cron process using pgrep."
echo "- Investigated service logs using journalctl."
echo "- Restored the service using sudo systemctl start cron."
echo "- Verified the current service state."

echo '```text'
systemctl is-active cron
pgrep -a -x cron
echo '```'

echo "## 5. Key Learnings"
echo
echo "- Identified running Linux processes."
echo "- Inspected systemd services."
echo "- Analyzed service logs."
echo "- Practiced service troubleshooting and recovery."
echo "- Understood the importance of verifying service status after recovery."

} > linux-practice.md
