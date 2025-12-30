#!/bin/bash

echo "===== SERVER PERFORMANCE STATS ====="
echo

# OS and uptime
echo "OS Version:"
cat /etc/os-release | grep PRETTY_NAME | cut -d= -f2 | tr -d '"'
echo

echo "Uptime:"
uptime -p
echo

# CPU usage
echo "Total CPU Usage:"
CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}')
CPU_USAGE=$(awk "BEGIN {print 100 - $CPU_IDLE}")
printf "%.2f%%\n" "$CPU_USAGE"
echo

# Memory usage
echo "Memory Usage:"
free -m | awk 'NR==2{
  used=$3;
  free=$4;
  total=$2;
  printf "Used: %dMB (%.2f%%), Free: %dMB (%.2f%%)\n",
  used, used/total*100, free, free/total*100
}'
echo

# Disk usage
echo "Disk Usage:"
df -h / | awk 'NR==2{
  printf "Used: %s (%s), Free: %s\n", $3, $5, $4
}'
echo

# Top 5 CPU-consuming processes
echo "Top 5 Processes by CPU Usage:"
ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6
echo

# Top 5 memory-consuming processes
echo "Top 5 Processes by Memory Usage:"
ps -eo pid,comm,%mem --sort=-%mem | head -n 6
echo

# Load average
echo "Load Average:"
uptime | awk -F'load average:' '{ print $2 }'
echo

# Logged-in users
echo "Logged-in Users:"
who | wc -l
echo

# Failed login attempts, requires auth log
if [ -f /var/log/auth.log ]; then
  echo "Failed Login Attempts:"
  grep -i "failed password" /var/log/auth.log | wc -l
else
  echo "Failed Login Attempts: Not available"
fi

echo
echo "===== END OF REPORT ====="
