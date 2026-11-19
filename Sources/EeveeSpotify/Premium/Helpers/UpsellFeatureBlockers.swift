// Premium-advertising surfaces only: Jam upsells for free hosts, the capped
// Premium queue banner, the free-tier NPV suggestions upsell, the referrals
// row, and the "your Premium benefits" entry point. None of them unlock a
// feature, so forcing them off costs nothing; the real Premium gates stay in
// PremiumFeatureReveals.
enum UpsellFeatureBlockers {
    static let replacements: [EeveePropertyReplacement] = [
        EeveePropertyReplacement(name: "free_hosted_jams_upsell_enabled", scope: "ios-jam-freehostedjamsupsell-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "free_user_shuffle_upsell_sheet_enabled", scope: "ios-jam-freeusershuffleupsellsheetpage-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "free_user_skip_upsell_sheet_enabled", scope: "ios-jam-freeuserskipupsellpage-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "enable_jam_capped_premium_queue_banner", scope: "ios-jam-queueintegrationimpl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "enable_message_reinvent_free_n_p_v_suggestions_upsell", scope: "ios-messaging-reduceinterventions-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "premium_referrals_settings_item_enabled", scope: "ios-account-common", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "your_premium_benefits_entry_point", scope: "ios-feature-unboxingentrypointavailability", modification: .forceBool(false)),
    ]
}
