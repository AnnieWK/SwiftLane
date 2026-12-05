# Starting the SwiftLane backend

The backend lets the customer and rider screens share delivery progress and in-app notifications.

## Every time you want to use SwiftLane

1. Open the `swiftlane` project folder.
2. Double-click `START_SWIFTLANE_BACKEND.bat`.
3. A black window will open. Do not close it while using SwiftLane.
4. Wait until the window says **Ready**.
5. Run the Flutter app as usual.

That is all you need for browser testing. No Supabase, Firebase, Google account, API key, or database setup is required.

## If it says Node.js is unavailable

1. Restart your computer once.
2. Double-click `START_SWIFTLANE_BACKEND.bat` again.

## Checking that it works

1. Open http://localhost:3000 in Chrome.
2. Look for the words **Backend running**.
3. Keep that browser page or the black backend window open.

## Testing customer and rider synchronization

1. Open SwiftLane in two browser tabs.
2. Sign in as the customer in the first tab.
3. Sign in as the rider in the second tab.
4. Create a delivery in the customer tab.
5. Accept and update it in the rider tab.
6. Wait up to four seconds. The customer tab will update automatically.
7. After the rider submits the delivery picture, the customer submits their own confirmation picture. The delivery then becomes **Delivered** for both users.

## Later, when SwiftLane goes online

I will guide you through choosing a website address and hosting provider. At that stage the local data file will be replaced with a production database. You do not need either of those now.
