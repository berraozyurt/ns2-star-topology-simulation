from pathlib import Path
import matplotlib.pyplot as plt

BASE_DIR = Path(__file__).resolve().parent.parent
trace_file = BASE_DIR / "simulation" / "star_topology.tr"
source_node = "1"  
interval = 0.5  

times = []
throughputs = []

current_time = 0.0
bytes_sent = 0

with open(trace_file, 'r') as f:
    for line in f:
        fields = line.strip().split()
        if len(fields) < 6:
            continue

        event = fields[0]
        time = float(fields[1])
        src = fields[2]
        pkt_size = int(fields[5])

        if event == '+' and src == source_node:
            if time - current_time <= interval:
                bytes_sent += pkt_size
            else:
                throughput_kbps = (bytes_sent * 8) / (interval * 1000) 
                times.append(current_time)
                throughputs.append(throughput_kbps)
                current_time += interval
                bytes_sent = pkt_size

throughput_kbps = (bytes_sent * 8) / (interval * 1000)
times.append(current_time)
throughputs.append(throughput_kbps)

plt.plot(times, throughputs, marker='o', color='blue', label='Output of node n1')
plt.xlabel("Time (seconds)")
plt.ylabel("Throughput (kbps)")
plt.title("Output Throughput of Node n1")
plt.legend()
plt.grid(True)
plt.tight_layout()
output_path = BASE_DIR / "assets" / "throughput_n1.png"
plt.savefig(output_path, dpi=300)
plt.show()

