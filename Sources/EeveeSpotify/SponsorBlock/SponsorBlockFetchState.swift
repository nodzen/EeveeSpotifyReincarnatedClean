import Foundation

// Owned by the skipper queue. An empty result is valid only for this exact
// episode and selection. Object identity also rejects a late A → B → A reply.
struct SponsorBlockFetchState {
    final class Request {
        let episode: String
        let server: String
        let categories: [String]

        init(_ episode: String, _ options: SponsorBlockOptions) {
            self.episode = episode
            server = options.serverURL
            categories = options.enabledCategoriesArray()
        }

        func matches(_ episode: String, _ options: SponsorBlockOptions) -> Bool {
            options.enabled && self.episode == episode && server == options.serverURL
                && categories == options.enabledCategoriesArray()
        }
    }

    private var current: Request?
    private var retryAfter: TimeInterval?

    mutating func begin(_ episode: String, options: SponsorBlockOptions, now: TimeInterval) -> Request? {
        guard options.enabled else { self = Self(); return nil }
        if current?.matches(episode, options) == true {
            guard let retryAfter, now >= retryAfter else { return nil }
        }
        let request = Request(episode, options)
        current = request
        retryAfter = nil
        return request
    }

    mutating func accept(_ request: Request, episode: String?, options: SponsorBlockOptions,
                         failed: Bool, now: TimeInterval) -> Bool {
        guard current === request, let episode, request.matches(episode, options) else { return false }
        retryAfter = failed ? now + 30 : nil
        return true
    }
}
