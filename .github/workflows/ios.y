name: Build IPA
on: [push, workflow_dispatch]
jobs:
  build:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: 20 }
      - run: |
          mkdir www
          cp 23go_5.html www/index.html
          echo '{"name":"go23","version":"1.0.0"}' > package.json
          echo '{"appId":"com.example.go23","appName":"23 GO","webDir":"www"}' > capacitor.config.json
          npm install @capacitor/core@6.1.2 @capacitor/ios@6.1.2 @capacitor/cli@6.1.2
          npx cap add ios
          npx cap sync ios
          cd ios/App
          xcodebuild -workspace App.xcworkspace -scheme App -configuration Release -sdk iphoneos -derivedDataPath build CODE_SIGNING_ALLOWED=NO
          mkdir Payload
          cp -R build/Build/Products/Release-iphoneos/App.app Payload/
          zip -r ../../23go.ipa Payload
      - uses: actions/upload-artifact@v4
        with: { name: 23go-ipa, path: 23go.ipa }
