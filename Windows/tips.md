# Get WiFi profiles
```
netsh wlan show profiles
```

# Get password of WiFi
```
netsh wlan show profile  name="mySSID" key=clear | grep Key
```

# Delete WiFi Profile
```
netsh wlan delete profile name="mySSID"
```

# List all Services
```
tasklist /svc
```

# Get Startup time
```
systeminfo | grep Time
```

#
