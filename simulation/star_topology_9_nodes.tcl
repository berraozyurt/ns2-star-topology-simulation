# NS2 - Star Topolojisi - 9 Düğüm, 4 Trafik (2 TCP, 2 UDP)
set ns [new Simulator]

# Trace ve NAM dosyaları
set tracefile [open star_topology.tr w]
$ns trace-all $tracefile

set namfile [open star_topology.nam w]
$ns namtrace-all $namfile

# Düğüm oluştur
for {set i 0} {$i < 9} {incr i} {
    set n($i) [$ns node]
}

# Star topolojisi (n0 merkez)
for {set i 1} {$i < 9} {incr i} {
    $ns duplex-link $n(0) $n($i) 100Mb 2ms DropTail
}

# -------------------- TCP TRAFİĞİ 1: n1 → n5 --------------------
set tcp0 [new Agent/TCP]
$tcp0 set fid_ 1
$ns attach-agent $n(1) $tcp0

set sink0 [new Agent/TCPSink]
$sink0 set fid_ 1
$ns attach-agent $n(5) $sink0

$ns connect $tcp0 $sink0

set ftp0 [new Application/FTP]
$ftp0 attach-agent $tcp0
$ns at 0.5 "$ftp0 start"

# -------------------- UDP TRAFİĞİ 1: n2 → n6 --------------------
set udp0 [new Agent/UDP]
$ns attach-agent $n(2) $udp0

set null0 [new Agent/Null]
$ns attach-agent $n(6) $null0

$ns connect $udp0 $null0

set cbr0 [new Application/Traffic/CBR]
$cbr0 set packetSize_ 1000
$cbr0 set interval_ 0.005
$cbr0 attach-agent $udp0
$ns at 1.0 "$cbr0 start"

# -------------------- UDP TRAFİĞİ 2: n3 → n7 --------------------
set udp1 [new Agent/UDP]
$ns attach-agent $n(3) $udp1

set null1 [new Agent/Null]
$ns attach-agent $n(7) $null1

$ns connect $udp1 $null1

set cbr1 [new Application/Traffic/CBR]
$cbr1 set packetSize_ 1000
$cbr1 set interval_ 0.003
$cbr1 attach-agent $udp1
$ns at 1.5 "$cbr1 start"

# -------------------- TCP TRAFİĞİ 2: n4 → n8 --------------------
set tcp1 [new Agent/TCP]
$tcp1 set fid_ 2
$ns attach-agent $n(4) $tcp1

set sink1 [new Agent/TCPSink]
$sink1 set fid_ 2
$ns attach-agent $n(8) $sink1

$ns connect $tcp1 $sink1

set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1
$ns at 2.0 "$ftp1 start"

# -------------------- Simülasyon bitişi --------------------
$ns at 20.0 "finish"

proc finish {} {
    global ns tracefile namfile
    $ns flush-trace
    close $tracefile
    close $namfile
    exec nam star_topology.nam &
    exit 0
}

# Simülasyonu başlat
$ns run

