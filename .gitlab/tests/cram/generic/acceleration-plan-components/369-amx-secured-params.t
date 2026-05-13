Create R alias:

  $ alias R="${CRAM_REMOTE_COMMAND:-}"

Get secured parameter attributes with gsdm

  $ R "ba-cli 'gsdm -pl Device.ManagementServer.' | grep 'Password'"
  RWH (cstring_t   ) Device.ManagementServer.Password
  RWH (cstring_t   ) Device.ManagementServer.ConnectionRequestPassword

Get empty strings for secured parameters with public access

  $ R "ba-cli 'Device.ManagementServer.Password?' | grep -v '>'"
  Device.ManagementServer.Password=""
  
Get parameter values for secured parameters with secured access
  $ R "ba-cli 'secured; Device.ManagementServer.Password?' | grep -v '>'"
  Device.ManagementServer.Password="cdrouter"
  