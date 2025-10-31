FinalFit

Build and run: open the project in Xcode and choose the Watch app target. Run it on a 40 mm or 46 mm simulator to test different sizes. On a real Apple Watch, the app will ask for Health and Motion access the first time it runs. On the simulator, it automatically uses demo data so you can still see live heart rate and step changes.
                                                                                                                                                                                        
What it does: FinalFit shows live heart rate and step count on a simple glance screen, with one tap to open each detail view. It’s built for clarity, big touch targets, and smooth updates. The app adapts to small and large watches and runs efficiently in the background.
                                                                                                                                                                                        
Optimizations used:
Sensors automatically pause when the app or screen goes inactive and resume when it’s active again.
No polling for heart rate — HealthKit callbacks handle updates directly.
UI updates are throttled and debounced to stay smooth and power-efficient.
Steps and cadence only update when values actually change.
All timers and data updates stop when navigating away.
                                                                                                                                                                                        
Accessibility: each metric has a clear VoiceOver label and value (like “Heart rate, 92 beats per minute”), and the buttons give short spoken hints about what they do. Text and spacing adjust to fit both 40 mm and 46 mm watches.
