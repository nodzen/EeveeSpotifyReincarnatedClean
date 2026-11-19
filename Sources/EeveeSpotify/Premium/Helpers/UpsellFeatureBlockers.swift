// Premium-advertising surfaces only: Jam upsells for free hosts, the capped
// Premium queue banner, the free-tier NPV suggestions upsell, the referrals
// row, the "your Premium benefits" entry point, the plans row in settings and
// the sponsorship labels. None of them unlock a feature, so forcing them off
// costs nothing.
//
// The 9.2 remote-config path skips the cohort sweep in modifyAssignedValues,
// so upsell-named flags have to be listed here explicitly; the free dump of
// the same build carries every one of them.
enum UpsellFeatureBlockers {
    static let replacements: [EeveePropertyReplacement] = [
        EeveePropertyReplacement(name: "free_hosted_jams_upsell_enabled", scope: "ios-jam-freehostedjamsupsell-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "free_user_shuffle_upsell_sheet_enabled", scope: "ios-jam-freeusershuffleupsellsheetpage-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "free_user_skip_upsell_sheet_enabled", scope: "ios-jam-freeuserskipupsellpage-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "enable_jam_capped_premium_queue_banner", scope: "ios-jam-queueintegrationimpl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "enable_message_reinvent_free_n_p_v_suggestions_upsell", scope: "ios-messaging-reduceinterventions-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "premium_referrals_settings_item_enabled", scope: "ios-account-common", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "your_premium_benefits_entry_point", scope: "ios-feature-unboxingentrypointavailability", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "premium_plans_entry_point_row_enabled", scope: "ios-account-common", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "use_compact_upsell", scope: "ios-settings-rootpage-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "video_first_skip_limit_upsell", scope: "ios-feature-nowplaying-modes", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "route_search_upsell_to_track_selected", scope: "ios-reinventfree-controllerui-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "referrals_jam_queue_enabled", scope: "ios-referrals-jamqueueentrypointimpl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "sponsorship_label_enabled", scope: "ios-feature-search", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "sponsorship_label_enabled", scope: "ios-home-evopage-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "recents_sponsorship_label_enabled", scope: "ios-recents-datasource-impl", modification: .forceBool(false)),
    ]
}
