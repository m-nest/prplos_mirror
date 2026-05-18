Create R alias:

  $ alias R="${CRAM_REMOTE_COMMAND:-}"

Install scapy with pip:

  $ pip install scapy >/dev/null 2>&1

Verify python can import scapy:

  $ python3 -c "import scapy.all" >/dev/null 2>&1

Pick test constants:

  $ TAG=42
  $ VALUE_HEX=74657374
  $ REQ_WITHOUT_TAG=1,3,6,15
  $ REQ_WITH_TAG=1,3,6,15,42
  $ PROBE_TIMEOUT=12

Ensure clean state (remove old option alias if present):

  $ R "ba-cli 'Device.DHCPv4.Server.Pool.lan.Option.cpe-force-opt.-'" >/dev/null 2>&1 || true

Create pool option with Force=true:

  $ R "ba-cli 'Device.DHCPv4.Server.Pool.lan.Option.+{Alias=\"cpe-force-opt\",Enable=1,Tag=${TAG},Value=\"${VALUE_HEX}\",X_PRPLWARE-COM_Force=1}'" | grep -Ev '^>|^$'
  Device.DHCPv4.Server.Pool.1.Option.[0-9]+. (re)
  Device.DHCPv4.Server.Pool.1.Option.[0-9]+.Alias="cpe-force-opt" (re)

Force=true, tag 42 absent from DHCPREQUEST PRL -> tag must be present in final DHCPACK:

  $ sudo -E python3 "$TESTDIR/dhcpv4_option_probe.py" --iface "$TESTBED_LAN_INTERFACE" --request-options "$REQ_WITHOUT_TAG" --timeout "$PROBE_TIMEOUT" --debug 2>/dev/null
  DEBUG_DHCPREQUEST_PRL=1,3,6,15
  RECEIVED_TAGS=.*42.* (re)

Temporary tcpdump debug (remove later): print first PRL line seen on wire:

  $ if command -v tcpdump >/dev/null 2>&1; then (sudo -E timeout 15 tcpdump -ni "$TESTBED_LAN_INTERFACE" -vv -l -c 20 'udp and (port 67 or port 68)' 2>/dev/null | grep -m 1 'Parameter-Request Option' & TCPDUMP_PID=$!; sleep 1; sudo -E python3 "$TESTDIR/dhcpv4_option_probe.py" --iface "$TESTBED_LAN_INTERFACE" --request-options "$REQ_WITHOUT_TAG" --timeout "$PROBE_TIMEOUT" >/dev/null 2>/dev/null; wait "$TCPDUMP_PID" || true); else echo "DEBUG_TCPDUMP_UNAVAILABLE"; fi
  .*Parameter-Request Option.*|DEBUG_TCPDUMP_UNAVAILABLE.* (re)

Set Force=false:

  $ R "ba-cli 'Device.DHCPv4.Server.Pool.lan.Option.cpe-force-opt.Force=0'" | grep -Ev '^>|^$'
  Device.DHCPv4.Server.Pool.1.Option.[0-9]+. (re)
  Device.DHCPv4.Server.Pool.1.Option.[0-9]+.Force=0 (re)

Force=false, tag 42 absent from DHCPREQUEST PRL -> tag must be absent from final DHCPACK:

  $ sudo -E python3 "$TESTDIR/dhcpv4_option_probe.py" --iface "$TESTBED_LAN_INTERFACE" --request-options "$REQ_WITHOUT_TAG" --timeout "$PROBE_TIMEOUT" 2>/dev/null
  RECEIVED_TAGS=(?!.*42).* (re)

Force=false, tag 42 present in DHCPREQUEST PRL -> tag must be present in final DHCPACK:

  $ sudo -E python3 "$TESTDIR/dhcpv4_option_probe.py" --iface "$TESTBED_LAN_INTERFACE" --request-options "$REQ_WITH_TAG" --timeout "$PROBE_TIMEOUT" 2>/dev/null
  RECEIVED_TAGS=.*42.* (re)

Cleanup:

  $ R "ba-cli 'Device.DHCPv4.Server.Pool.lan.Option.cpe-force-opt.-'" | grep -Ev '^>|^$'
  Device.DHCPv4.Server.Pool.1.Option.[0-9]+. (re)
