$TTL 3600
@ IN SOA dns01.ericbrazofp23.com. admin.ericbrazofp23.lan. (
    2026120801 3600 900 604800 3600 )
@ IN NS dns01.ericbrazofp23.com.
dns01 IN A 10.5.0.137
websrv IN A 10.5.0.197
