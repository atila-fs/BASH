#!/bin/bash

# Get process IDs and CPU usage
process_info=$(ps -eo pid,pcpu,comm --sort=-pcpu --no-headers | head -n 10)

# Start JSON output
echo "{"
echo '  "processes": ['

# Loop through each process and format output as JSON
first=true
while read -r pid cpu comm; do
    if [ "$first" = false ]; then
        echo ","
    else
        first=false
    fi
    echo -n '    {'
    echo -n "\"pid\": $pid, "
    echo -n "\"cpu\": \"$cpu%\", "
    echo "\"command\": \"$comm\""
    echo -n '  }'
done <<< "$process_info"

# End JSON output
echo ""
echo '  ]'
echo "}"