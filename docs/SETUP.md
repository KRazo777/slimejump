# Setting up Slimejump in Xcode

Do these steps on **each** MacBook. Both Macs use the same Apple developer account.

## 1. Sign in to the developer account in Xcode

1. Open Xcode, then **Xcode > Settings > Accounts**.
2. If the developer account isn't listed, click **+**, choose **Apple Account**, and sign in.
3. Select the account and confirm the team shows up on the right. Each Mac creates its own development certificate automatically the first time you build, so the two Macs don't interfere with each other.

## 2. Clone the repo

In Terminal:

```sh
cd ~/Developer        # or wherever you keep projects
git clone https://github.com/KRazo777/slimejump.git
cd slimejump
open Slimejump.xcodeproj
```

You can also use **Xcode > Integrate > Clone...** and paste the repo URL.

## 3. Set the signing team (once, by one person)

1. In the left sidebar, click the blue **Slimejump** project icon, then the **Slimejump** target.
2. Open the **Signing & Capabilities** tab.
3. Leave **Automatically manage signing** checked and pick the developer account's team under **Team**.
4. If Xcode complains that the bundle ID `com.krazo777.slimejump` is taken, change it to something unique, such as `com.<yourname>.slimejump`.

Because you share one account, commit this change (it edits `project.pbxproj`) so the other Mac gets the same team and doesn't have to repeat it.

## 4. Get your iPhone ready

1. Connect the iPhone to the Mac with a cable and tap **Trust** on the phone.
2. On the iPhone, turn on **Settings > Privacy & Security > Developer Mode** and restart when asked. (The option appears after the phone has been connected to Xcode once.)
3. In Xcode, pick your iPhone from the run destination menu at the top of the window. Xcode registers the device with the account automatically.
4. Press **Cmd+R**. The first build can take a minute.
5. If the phone says the developer is untrusted, go to **Settings > General > VPN & Device Management**, tap the developer profile, and trust it.

After the first cable run you can turn on **Connect via network** in **Window > Devices and Simulators** to run wirelessly.

## 5. What you should see

A green block (the slime placeholder) running along scrolling ground, in landscape. Tap anywhere to jump. The distance counter goes up in the top left, and the background changes biome every so often. Real art, obstacles and game over come next.

## Running in the Simulator

Pick any iPhone simulator from the run destination menu and press **Cmd+R**. Rotate it to landscape with **Cmd+Right Arrow** if needed. Use real phones for checking feel and performance.

## Troubleshooting

- **"No account for team" or signing errors:** redo step 1, then pick the team again in step 3.
- **"Untrusted Developer" on the phone:** see step 4.5.
- **The project file won't open after a pull:** someone's merge broke `project.pbxproj`. Run `git log -- Slimejump.xcodeproj` to find the change and fix the conflict markers (`<<<<<<<`), or ask the other person.
