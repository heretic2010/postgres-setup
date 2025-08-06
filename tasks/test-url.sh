#!/bin/bash

# URL to test
URL="https://b2ccrm.myizapps.com:5002/api/HealthCheck/Ping"

# Number of requests to make
REQUESTS=5

echo "Testing response time for $URL"
echo "Making $REQUESTS requests..."
echo "--------------------------------"

success_count=0
sum_of_times=0

for ((i=1; i<=$REQUESTS; i++)); do
    echo -n "Request $i: "
    
    # Get start time in milliseconds (using bash 5.0+ EPOCHREALTIME)
    start_time=${EPOCHREALTIME//.}
    start_time=${start_time:0:13}
    
    # Make the request and capture output
    response=$(curl -skv "$URL" 2>&1)
    
    # Get end time in milliseconds
    end_time=${EPOCHREALTIME//.}
    end_time=${end_time:0:13}
    
    # Calculate duration in milliseconds
    duration_ms=$((end_time - start_time))
    
    # Check if the request was successful (HTTP 200)
    if [[ "$response" == *"HTTP/2 200"* ]] || [[ "$response" == *"HTTP/1.1 200"* ]]; then
        echo "SUCCESS - Response time: ${duration_ms}ms"
        sum_of_times=$((sum_of_times + duration_ms))
        ((success_count++))
    else
        echo "FAILED - Response time: ${duration_ms}ms"
        echo "Response details:"
        echo "$response" | grep -E '< HTTP/|error|fail'
    fi
    
    echo "--------------------------------"
done

# Calculate average if there were successful requests
if [ $success_count -gt 0 ]; then
    average_ms=$((sum_of_times / success_count))
    echo "Summary:"
    echo "Successful requests: $success_count/$REQUESTS"
    echo "Average response time: ${average_ms}ms"
else
    echo "All requests failed. No successful requests to calculate average."
fi