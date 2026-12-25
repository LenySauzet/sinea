#!/bin/zsh
set -euo pipefail

root=${0:A:h:h}
app="$root/build/Sinea.app"
model="$root/Resources/Flow/language-fr.glm"

if [[ ! -f $model ]]; then
    echo "error: $model is missing; it is not in git, rebuild it as described in Training/README.md" >&2
    exit 1
fi
if ! (cd "${model:h}" && shasum -a 256 --check --status "${model:t}.sha256"); then
    echo "error: $model does not match ${model:t}.sha256; rebuild it or update the checksum after retraining" >&2
    exit 1
fi

swift build --package-path "$root" --configuration release --product Sinea

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Frameworks"
cp "$root/.build/release/Sinea" "$app/Contents/MacOS/Sinea"
install_name_tool -add_rpath @executable_path/../Frameworks "$app/Contents/MacOS/Sinea"
ditto "$root/.build/release/Sparkle.framework" "$app/Contents/Frameworks/Sparkle.framework"
rm -rf "$app/Contents/Frameworks/Sparkle.framework/XPCServices" "$app/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices"
cp "$root/Support/Info.plist" "$app/Contents/Info.plist"
for key variable in SineaPolarOrganizationID SINEA_POLAR_ORGANIZATION_ID SineaTrialDays SINEA_TRIAL_DAYS SineaPurchaseURL SINEA_PURCHASE_URL SineaCustomerPortalURL SINEA_CUSTOMER_PORTAL_URL SineaPolarSandbox SINEA_POLAR_SANDBOX \
    SUFeedURL SINEA_UPDATE_FEED_URL SUPublicEDKey SINEA_UPDATE_PUBLIC_KEY SineaFeedbackURL SINEA_FEEDBACK_URL; do
    if [[ -n "${(P)variable:-}" ]]; then
        /usr/libexec/PlistBuddy -c "Add :$key string ${(P)variable}" "$app/Contents/Info.plist"
    fi
done
xcrun actool "$root/Support/AppIcon.icon" "$root/Support/Assets.xcassets" --compile "$app/Contents/Resources" --platform macosx --minimum-deployment-target 26.0 --app-icon AppIcon --accent-color AccentColor --output-partial-info-plist "$root/.build/AppIcon.plist" >/dev/null
cp -R "$root/Resources/Lexicons" "$app/Contents/Resources/Lexicons"
cp -R "$root/Resources/Phrases" "$app/Contents/Resources/Phrases"
cp -R "$root/Resources/MenuBar" "$app/Contents/Resources/MenuBar"
cp -R "$root/Resources/Brand" "$app/Contents/Resources/Brand"
cp -R "$root/Resources/Fonts" "$app/Contents/Resources/Fonts"
cp "$root/Resources/WhatsNew.md" "$app/Contents/Resources/WhatsNew.md"
if [ -d "$root/Resources/Plates" ]; then cp -R "$root/Resources/Plates" "$app/Contents/Resources/Plates"; fi
mkdir -p "$app/Contents/Resources/Flow"
xcrun coremlcompiler compile "$root/Resources/Flow/FlowDecoder.mlpackage" "$app/Contents/Resources/Flow" >/dev/null
cp "$model" "$root/Resources/Flow/weights.json" "$app/Contents/Resources/Flow/"
if [[ -n "${SINEA_SIGNING_IDENTITY:-}" ]]; then
    signing=(--sign "$SINEA_SIGNING_IDENTITY")
    entitlements=()
else
    keychain=$("$root/Scripts/signing-identity.sh")
    signing=(--keychain "$keychain" --sign "Sinea Local Signing")
    entitlements=(--entitlements "$root/Support/LocalSigning.entitlements")
fi
sparkle="$app/Contents/Frameworks/Sparkle.framework"
codesign --force --options runtime "${signing[@]}" "$sparkle/Versions/B/Autoupdate" "$sparkle/Versions/B/Updater.app"
codesign --force --options runtime "${signing[@]}" "$sparkle"
codesign --force --options runtime "${entitlements[@]}" "${signing[@]}" "$app"

echo "$app"
