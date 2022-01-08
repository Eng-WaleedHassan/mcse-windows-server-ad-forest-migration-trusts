# AD Forest Migration & Cutover SOP

1. Backup System State on both source and target PDC Emulators.
2. Establish Two-Way Forest Trust with Selective Authentication and validate DNS Conditional Forwarders.
3. Migrate Global/Universal Security Groups first (ADMT), then pilot 15 IT user accounts with SIDHistory.
4. Run Security Translation Wizard on File Servers (Add mode first, Replace mode after 14-day soak).
5. Verify `repadmin /replsummary`, remove SIDHistory after stabilization, and decommission source forest.
