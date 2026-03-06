Bash script to send a Slack message if CPU usage rises above 85%
for over 3 minutes straight.

Generate a webhook from making a custom app in the Slack admin panel.
Add this token to the cpu_alert script.

```
chmod +x cpu_alert.sh
sudo nano /etc/crontab
```
Insert:

```
* * * * * /absolute/path/to/cpu_alert.sh >> /path/to/log/cpu_alert.log 2>&1
```

Test script:

```
bash cpu_alert.sh
```

