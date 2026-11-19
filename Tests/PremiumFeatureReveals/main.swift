// Guards the hand-maintained Premium gate list: a reveal without a scope and
// name can never be appended to the 9.2 remote configuration, and a duplicate
// would apply twice.
var seen = Set<String>()
for reveal in PremiumFeatureReveals.replacements {
    guard let scope = reveal.scope, let name = reveal.name else {
        fatalError("reveal without scope and name")
    }
    guard !name.contains("."), !scope.contains(".") else {
        fatalError("scope and name must be separate: \(scope).\(name)")
    }
    let key = "\(scope).\(name)"
    guard seen.insert(key).inserted else { fatalError("duplicate reveal: \(key)") }
}

let gate = PremiumFeatureReveals.replacements.first {
    $0.scope == "ios-endless-djmusic-impl" && $0.name == "is_premium_only"
}
guard case .forceBool(let enabled)? = gate?.modification, enabled == false else {
    fatalError("AI DJ gate must be forceBool(false)")
}

print("PremiumFeatureReveals: \(PremiumFeatureReveals.replacements.count) gates")
