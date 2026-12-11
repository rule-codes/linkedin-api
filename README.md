# linkedin-api

Use rule-codes/linkedin instead. It holds LinkedIn's REST API as `LinkedIn.API`: consent, tokens, the Pages a member administers, the upload of a video, posts and the list of a Page's posts, each call as one typed value. Its product `LinkedIn HTTP Client`, with the trait `HTTPClient`, builds the client.

The product `LinkedIn API` of this package only re-exports `LinkedIn` and `LinkedIn HTTP Client`. The package holds no code of its own and is to be retired.
