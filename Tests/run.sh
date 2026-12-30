#!/usr/bin/env bash
# Focused test suites. Used by both build-debs-local.sh and CI so the list
# lives in exactly one place.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/eevee-tests.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

# control is the source of truth for the version; the two places that still
# carry it by hand must not drift away from it.
CONTROL_VERSION="$(sed -n 's/^Version:[[:space:]]*//p' control)"
if [ -z "$CONTROL_VERSION" ]; then
    echo "FAIL: control has no Version: line" >&2
    exit 1
fi
if ! grep -Fq "**Release:** \`$CONTROL_VERSION\`" README.md; then
    echo "FAIL: README release badge does not say $CONTROL_VERSION" >&2
    exit 1
fi
if ! grep -Fq "default: \"v$CONTROL_VERSION\"" .github/workflows/builddeb.yml; then
    echo "FAIL: builddeb.yml tag default is not v$CONTROL_VERSION" >&2
    exit 1
fi

compile_and_run() {
    local name="$1"
    shift
    swiftc "$@" -o "$TMP_DIR/$name"
    "$TMP_DIR/$name"
}

compile_and_run settings-backup \
    Sources/EeveeSpotify/Settings/Models/SettingsBackup.swift \
    Sources/EeveeSpotify/Shared/Models/Extensions/UserDefaults+Extension.swift \
    Sources/EeveeSpotify/Premium/Models/EeveePatchType.swift \
    Sources/EeveeSpotify/Pages/HomePreferences.swift \
    Sources/EeveeSpotify/Pages/HomeShelfPolicy.swift \
    Sources/EeveeSpotify/Lyrics/Models/Settings/KaraokeOptions{,+UserDefaults}.swift \
    Tests/SettingsBackup/main.swift

compile_and_run lyrics-retry-limit \
    Sources/EeveeSpotify/Lyrics/LyricsRetryLimit.swift \
    Sources/EeveeSpotify/Lyrics/Models/{LyricsSearchQuery,LyricsError}.swift \
    Sources/EeveeSpotify/Lyrics/Models/Settings/{LyricsSource,LyricsOptions}.swift \
    Tests/LyricsRetryLimit/main.swift

compile_and_run karaoke-timing \
    Sources/EeveeSpotify/Shared/Models/UserDefaultPropertyWrapper.swift \
    Sources/EeveeSpotify/Karaoke/KaraokeTiming.swift \
    Tests/KaraokeTiming/main.swift

compile_and_run settings-search \
    Sources/EeveeSpotify/Shared/Models/VersionHookTarget.swift \
    Sources/EeveeSpotify/Settings/SettingsSearch.swift \
    Tests/SettingsSearch/main.swift

compile_and_run sponsorblock-fetch \
    Sources/EeveeSpotify/SponsorBlock/Models/SponsorBlockOptions.swift \
    Sources/EeveeSpotify/SponsorBlock/SponsorBlockFetchState.swift \
    Tests/SponsorBlockFetchState/main.swift

compile_and_run home-feed-filter \
    Sources/EeveeSpotify/Pages/HomeShelfPolicy.swift \
    Sources/EeveeSpotify/Pages/HomeFeedFilter.swift \
    Sources/EeveeSpotify/Pages/HomeFeedCapture.swift \
    Tests/HomeFeedFilter/main.swift

compile_and_run home-recommendation-matcher \
    Sources/EeveeSpotify/Pages/HomeRecommendationMatcher.swift \
    Tests/HomeRecommendationMatcher/main.swift

compile_and_run browsita-section-stripper \
    Sources/EeveeSpotify/Premium/Helpers/BrowsitaSectionStripper.swift \
    Tests/BrowsitaSectionStripper/main.swift

compile_and_run scrollsita-lyrics-card-patcher \
    Sources/EeveeSpotify/Lyrics/ScrollsitaLyricsCardPatcher.swift \
    Tests/ScrollsitaLyricsCardPatcher/main.swift

compile_and_run url-ad-classification \
    Sources/EeveeSpotify/Shared/Models/Extensions/URL+Extension.swift \
    Tests/URLAdClassification/main.swift

compile_and_run server-sided-feature-policy \
    Sources/EeveeSpotify/Premium/Helpers/ServerSidedFeaturePolicy.swift \
    Tests/ServerSidedFeaturePolicy/main.swift

compile_and_run bundled-configuration-policy \
    Sources/EeveeSpotify/Premium/Helpers/BundledConfigurationPolicy.swift \
    Tests/BundledConfigurationPolicy/main.swift

compile_and_run premium-feature-reveals \
    Sources/EeveeSpotify/Premium/Models/EeveePropertyReplacement.swift \
    Sources/EeveeSpotify/Premium/Helpers/PremiumFeatureReveals.swift \
    Sources/EeveeSpotify/Premium/Helpers/UpsellFeatureBlockers.swift \
    Tests/PremiumFeatureReveals/main.swift

compile_and_run synthetic-lyrics-task-tracker \
    Sources/EeveeSpotify/Shared/Helpers/SyntheticLyricsTaskTracker.swift \
    Tests/SyntheticLyricsTaskTracker/main.swift

compile_and_run lyrics-response-gate \
    Sources/EeveeSpotify/Shared/Helpers/LyricsResponseGate.swift \
    Tests/LyricsResponseGate/main.swift

compile_and_run lyrics-dto \
    Sources/EeveeSpotify/Lyrics/Models/LyricsDto.swift \
    Sources/EeveeSpotify/Lyrics/Models/LyricsLineDto.swift \
    Sources/EeveeSpotify/Lyrics/Models/LyricsTranslationDto.swift \
    Sources/EeveeSpotify/Lyrics/Models/LyricsRomanizationStatus.swift \
    Tests/LyricsDto/main.swift

compile_and_run hook-source-audit \
    Tests/HookSourceAudit/main.swift

compile_and_run version-hook-target \
    Sources/EeveeSpotify/Shared/Models/VersionHookTarget.swift \
    Tests/VersionHookTarget/main.swift

python3 Tests/ResolveConfigurationSnapshot/test.py
