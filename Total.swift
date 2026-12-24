xcodebuild build -scheme Shop -destination 'generic/platform=iOS Simulator' 2>&1 | tee build.log | xcbeautify --quiet || { grep -E 'error:' build.log | sort -u; exit 1; }
