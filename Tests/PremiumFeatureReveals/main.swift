// Guards the hand-maintained Premium config lists: an entry without a scope and
// name can never be appended to the 9.2 remote configuration, a duplicate
// would apply twice, and blockers must force their flag off.
var seen = Set<String>()
for list in [PremiumFeatureReveals.replacements, UpsellFeatureBlockers.replacements] {
    for reveal in list {
        guard let scope = reveal.scope, let name = reveal.name else {
            fatalError("replacement without scope and name")
        }
        guard !name.contains("."), !scope.contains(".") else {
            fatalError("scope and name must be separate: \(scope).\(name)")
        }
        let key = "\(scope).\(name)"
        guard seen.insert(key).inserted else { fatalError("duplicate replacement: \(key)") }
    }
}

let gate = PremiumFeatureReveals.replacements.first {
    $0.scope == "ios-endless-djmusic-impl" && $0.name == "is_premium_only"
}
guard case .forceBool(let enabled)? = gate?.modification, enabled == false else {
    fatalError("AI DJ gate must be forceBool(false)")
}

for blocker in UpsellFeatureBlockers.replacements {
    guard case .forceBool(let enabled) = blocker.modification, enabled == false else {
        fatalError("blocker must be forceBool(false): \(blocker.name ?? "?")")
    }
}

print(
    "PremiumFeatureReveals: \(PremiumFeatureReveals.replacements.count) gates, "
    + "UpsellFeatureBlockers: \(UpsellFeatureBlockers.replacements.count) blocked"
)
