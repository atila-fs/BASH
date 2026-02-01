#!/bin/bash

# Check if output file is provided
if [ $# -ne 1 ]; then
    echo "Usage: $0 outputfile.html"
    exit 1
fi

OUTPUT=$1

# Function to start the HTML file
html_start() {
echo '<html>'
echo '    <head>'
echo '        <title>Top 30 CPU Usage by Process</title>'
echo '        <style>'
echo '            table {'
echo '                width: 100%;'
echo '                border-collapse: collapse;'
echo '            }'
echo '            th, td {'
echo '                border: 1px solid black;'
echo '                padding: 8px;'
echo '                text-align: left;'
echo '            }'
echo '            th {'
echo '                background-color: #f2f2f2;'
echo '            }'
echo '        </style>'
echo '    </head>'
echo '    <body>'
echo '        <h1>Top 30 CPU Usage by Process</h1>'
echo '        <table>'
echo '            <tr><th>PID</th><th>User</th><th>PR</th><th>NI</th><th>VIRT</th><th>RES</th><th>SHR</th><th>S</th><th>%CPU</th><th>%MEM</th><th>TIME+</th><th>COMMAND</th></tr>'
}

# Function to end the HTML file
html_end() {
echo '        </table>'
echo '    </body>'
echo '</html>'
}

# Function to extract CPU usage by process from top command and output as table rows
cpu_usage_by_process() {
top -b -n 1 | awk 'NR>7 && NR<=37 {printf "            <tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>\n", $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12}'
}

# Main script execution
{
html_start
cpu_usage_by_process
html_end
} > "$OUTPUT"

