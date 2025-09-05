#!/bin/bash

# Get GPU index from argument, default to 0 if not provided
GPU_INDEX=${1:-0}

# Function to convert MiB to appropriate unit
convert_size() {
    local size=$1
    local value
    local unit

    if [ $size -ge 1024 ]; then  # >= 1 GiB
        value=$(echo "scale=1; $size/1024" | bc)
        unit="GiB"
    elif [ $size -ge 1 ]; then   # MiB
        value=$size
        unit="MiB"
    else                        # KiB
        value=$(echo "scale=1; $size*1024" | bc)
        unit="KiB"
    fi

    # Remove trailing .0 if present
    value=${value%.0}
    echo "${value}${unit}"
}

# Check if the device exists by trying to query its name
if nvidia-smi -i "$GPU_INDEX" --query-gpu=gpu_name --format=csv,noheader 2>&1 | grep -q "No devices were found"; then
    echo "Invalid device"
    exit 0
fi

# Get GPU utilization percentage
GPU_UTIL=$(nvidia-smi -i "$GPU_INDEX" --query-gpu=utilization.gpu --format=csv,noheader,nounits)

# Get memory utilization in MiB
VRAM_USED=$(nvidia-smi -i "$GPU_INDEX" --query-gpu=memory.used --format=csv,noheader,nounits)
VRAM_TOTAL=$(nvidia-smi -i "$GPU_INDEX" --query-gpu=memory.total --format=csv,noheader,nounits)

# Convert memory values to appropriate units
VRAM_USED_CONV=$(convert_size "$VRAM_USED")
VRAM_TOTAL_CONV=$(convert_size "$VRAM_TOTAL")

# Calculate memory percentage
VRAM_PERCENT=$(awk "BEGIN {print int(($VRAM_USED/$VRAM_TOTAL)*100)}")

# Output format: GPU_UTIL%|VRAM_USED/VRAM_TOTAL|VRAM_PERCENT%
echo "${GPU_UTIL}% - ${VRAM_USED_CONV}/${VRAM_TOTAL_CONV}"
