# ParkShare

A Flutter app for finding parking around Ontario Tech University. Select one of eight Oshawa parking locations to see its photograph, browse listings, or get driving directions from the device's location.

<p>
  <img src="docs/screenshots/campus-map.png" width="230" alt="Campus map with parking markers and a search box">
  <img src="docs/screenshots/select-lot.png" width="230" alt="Founders Lot 1 with its photo and buttons for directions and listings">
</p>

*Original Android emulator captures from the 2021 project. Map imagery &copy; Mapbox and &copy; OpenStreetMap contributors.*

## My contribution

I’m Mathieu Alexander Alvarez-Grekoff. I proposed ParkShare and led our five-person team in CSCI 4100U at Ontario Tech in 2021. I built the map workflow, configured Android location permissions, and integrated the Mapbox Directions API. I also worked on the app’s bottom navigation.

The map sends the driver’s coordinates and the selected lot to Mapbox. It uses the returned route geometry to draw the path and the maneuver instructions to display turn-by-turn directions. The team also built account screens, parking listings, a simulated checkout, and QR-code passes.

| Explore the implementation | Source |
| --- | --- |
| Map, search, markers, and route display | [Map builder](lib/Parking_map/map_builder.dart) |
| Request driving directions and decode the route | [Mapbox client](lib/Parking_map/http_helper.dart) |
| Campus locations, addresses, and photos | [Parking locations](lib/Parking_map/parking_location.dart) |
| Switch between the app’s main screens | [Bottom navigation](lib/Bottom_Navigation_Bar/bottom_navigation_bar.dart) |

## Run the historical Android demo

The original project metadata points to Flutter 2.5.0. The source uses Dart 2 and the Android project targets SDK 31 for compilation. A recent Flutter installation requires a migration. Start an Android emulator and install the [Firebase CLI and Local Emulator Suite](https://firebase.google.com/docs/emulator-suite/install_and_configure).

1. From the repository root, restore the 13 original app images (about 30 MiB). The Python 3 script downloads them from the team's public copy at a pinned commit, verifies each file against its original Git blob, and places it in the `images/` directory used by Flutter.

   ```sh
   python tools/fetch_images.py
   ```

2. Start the local services in a terminal.

   ```sh
   firebase emulators:start --project demo-parkshare --only firestore,storage
   ```

3. In another terminal, fetch dependencies and launch the app in debug mode. Replace the placeholder with a Mapbox public access token for map tiles and directions.

   ```sh
   flutter pub get
   flutter test
   flutter run --debug --dart-define=MAPBOX_ACCESS_TOKEN=YOUR_PUBLIC_MAPBOX_TOKEN
   ```

4. Register a fictional account. Search for a campus lot and choose **Get Directions**. The Android emulator’s location controls let you set a starting point in Oshawa.

The demo uses local Firestore and Storage emulators. Its historical account flow stores entered passwords directly in the demo database, so use made-up credentials and test values throughout, including the checkout. The team simulated purchases in Firestore. The app has no payment processor.

## Credits and provenance

The original team’s GitHub contributors are [math-alex](https://github.com/math-alex), [Atharva93](https://github.com/Atharva93), [Hanan0110](https://github.com/Hanan0110), [xGarry](https://github.com/xGarry), and [Yong-Joon](https://github.com/Yong-Joon). Atharva preserved [a public copy of the team project and its original screenshots](https://github.com/Atharva93/Park-Share-Mobile-App).

The December 2026 portfolio edition moves the demo services to local Firebase emulators, accepts a developer-supplied Mapbox token, and tests the route parser's coordinate order, maneuver instructions and duration. The screenshots show the original 2021 build. The archived app has not been run on a current Android toolchain for this edition.

The project retains the original [GNU General Public License v3.0](LICENSE).
