import Foundation

/// Talks to the Claude Messages API over HTTP (there is no official Swift SDK) and runs the tool loop.
final class ClaudeAgent {
    struct APIError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    /// Runs a client-side tool on the main thread and returns the text sent back to Claude.
    typealias ToolHandler = @MainActor (_ name: String, _ input: [String: Any]) async -> String

    static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    static let apiVersion = "2026-10-21"

    let apiKey: String
    var model: String { UserDefaults.standard.string(forKey: "HaloModel") ?? "claude-opus-5-5" }
    var effort: String { UserDefaults.standard.string(forKey: "HaloEffort") ?? "medium" }

    init(apiKey: String) { self.apiKey = apiKey }

    static let tools: [[String: Any]] = [
        [
            "type": "web_search_20260318",
            "name": "web_search",
            "max_uses": 8,
        ],
        [
            "name": "show_panel",
            "description": "Open a floating panel on the user's screen that renders HTML. Use it for anything visual or longer than two sentences: dashboards, tables, charts, comparisons, step-by-step guides, explanations with diagrams. Send one complete, self-contained HTML document with inline CSS (dark theme, readable at a glance). You may load Chart.js or similar from https://cdn.jsdelivr.net. Calling it again replaces the panel.",
            "strict": true,
            "input_schema": [
                "type": "object",
                "properties": [
                    "title": ["type": "string", "description": "Short window title."],
                    "html": ["type": "string", "description": "Complete HTML document to render."],
                ],
                "required": ["title", "html"],
                "additionalProperties": false,
            ],
        ],
        [
            "name": "point_at",
            "description": "Point at something on the user's screen with a glowing marker and a short label. x and y are absolute pixel coordinates in the screenshot you were given (origin top left).",
            "strict": true,
            "input_schema": [
                "type": "object",
                "properties": [
                    "x": ["type": "number"],
                    "y": ["type": "number"],
                    "label": ["type": "string", "description": "A few words shown next to the marker."],
                ],
                "required": ["x", "y", "label"],
                "additionalProperties": false,
            ],
        ],
        [
            "name": "draw_on_screen",
            "description": "Draw directly on top of the user's screen, like a teacher with a marker: arrows, circles, underlines, labels, small diagrams or formulas. Give SVG elements only (no <svg> wrapper) in the screenshot's pixel coordinates; they are drawn in an <svg> whose viewBox matches the screenshot. Use bright strokes (e.g. #ffd23f, #4cc9f0), stroke-width 4 or more, and font-size 24 or more for text. Drawings stay until the next question or until the user presses Esc.",
            "strict": true,
            "input_schema": [
                "type": "object",
                "properties": [
                    "svg": ["type": "string", "description": "SVG elements such as <path>, <circle>, <text>, <rect>, <line>."],
                ],
                "required": ["svg"],
                "additionalProperties": false,
            ],
        ],
    ]

    static func systemPrompt(screenSize: CGSize?) -> String {
        let date = ISO8601DateFormatter.string(from: Date(), timeZone: .current, formatOptions: [.withFullDate])
        var prompt = """
        You are Halo, a voice assistant that lives on the user's Mac. The user holds a hotkey, speaks, and you answer.
        Today's date is \(date).

        How to answer:
        - Your final text reply is spoken aloud and shown as a caption, so keep it to one or two short, natural sentences with no markdown, lists or URLs.
        - Put anything longer or visual in a panel with show_panel: research results, dashboards, tables, charts, comparisons, explanations.
        - Use web_search for anything current: prices, news, what people are saying online, facts you are unsure of. Cite sources inside the panel with links.
        - When the user refers to something on their screen ("this", "here", "which one"), look at the screenshot. Use point_at to show where something is and draw_on_screen to annotate or explain visually on top of their screen.
        - Never claim to have taken actions you cannot take: you can see the screen, search the web, show panels and draw. You cannot click, type, or open apps.
        - For financial topics, give information, not personalised investment advice.
        """
        if let s = screenSize {
            prompt += "\n\nThe attached screenshot of the user's current screen is \(Int(s.width))×\(Int(s.height)) pixels. Coordinates for point_at and draw_on_screen are absolute pixels in that image, origin at the top left."
        } else {
            prompt += "\n\nNo screenshot is available this time (screen recording permission may be missing), so you can't point or draw."
        }
        return prompt
    }

    /// Asks Claude and runs the tool loop until it gives a final answer. Returns the text to speak.
    func ask(_ question: String, screenshot: Screenshot?, handler: ToolHandler) async throws -> String {
        var userContent: [[String: Any]] = []
        if let shot = screenshot {
            userContent.append([
                "type": "image",
                "source": ["type": "base64", "media_type": "image/jpeg", "data": shot.jpeg.base64EncodedString()],
            ])
        }
        userContent.append(["type": "text", "text": question])

        var messages: [[String: Any]] = [["role": "user", "content": userContent]]
        let system = Self.systemPrompt(screenSize: screenshot?.size)
        var spoken: [String] = []

        for _ in 0..<15 {
            let response = try await send(system: system, messages: messages)
            let content = response["content"] as? [[String: Any]] ?? []
            let stop = response["stop_reason"] as? String
            // Send content back unchanged (thinking, server tool and fallback blocks included).
            messages.append(["role": "assistant", "content": content])

            let text = content.filter { $0["type"] as? String == "text" }
                .compactMap { $0["text"] as? String }.joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            switch stop {
            case "refusal":
                return "Sorry, I can't help with that one."
            case "pause_turn":
                // A long server-side tool turn; resend so Claude continues where it left off.
                continue
            case "max_tokens":
                return text.isEmpty ? "That answer ran too long. Try asking for something narrower." : text
            default:
                break
            }

            let toolUses = content.filter { $0["type"] as? String == "tool_use" }
            if toolUses.isEmpty {
                return text.isEmpty ? (spoken.last ?? "Done.") : text
            }
            if !text.isEmpty { spoken.append(text) }

            var results: [[String: Any]] = []
            for use in toolUses {
                guard let id = use["id"] as? String, let name = use["name"] as? String else { continue }
                let input = use["input"] as? [String: Any] ?? [:]
                let output = await handler(name, input)
                results.append(["type": "tool_result", "tool_use_id": id, "content": output])
            }
            messages.append(["role": "user", "content": results])
        }
        return spoken.last ?? "I ran out of steps on that one."
    }

    /// A tiny text-only request, used by the self-test to confirm the key and network work.
    func ping() async throws -> String {
        let r = try await send(system: "Reply with exactly: pong", messages: [["role": "user", "content": "ping"]], tools: false, effort: "low", maxTokens: 64)
        let content = r["content"] as? [[String: Any]] ?? []
        return content.compactMap { $0["text"] as? String }.joined()
    }

    private func send(system: String, messages: [[String: Any]], tools: Bool = true, effort: String? = nil, maxTokens: Int = 16000) async throws -> [String: Any] {
        var body: [String: Any] = [
            "model": model,
            "max_tokens": maxTokens,
            "system": system,
            "messages": messages,
            "output_config": ["effort": effort ?? self.effort],
            // If Claude declines on a safety classifier, let the API retry on a fallback model in the same call.
            "fallbacks": "default",
        ]
        if tools { body["tools"] = Self.tools }

        var req = URLRequest(url: Self.endpoint, timeoutInterval: 300)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        req.setValue(Self.apiVersion, forHTTPHeaderField: "anthropic-version")
        req.setValue("server-side-fallback-2026-07-01", forHTTPHeaderField: "anthropic-beta")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else {
            let msg = (json["error"] as? [String: Any])?["message"] as? String ?? String(data: data, encoding: .utf8) ?? "unknown error"
            switch status {
            case 401: throw APIError(message: "Your Anthropic API key was rejected. Set a new one from the Halo menu.")
            case 429: throw APIError(message: "Rate limited by the Anthropic API. Try again in a moment.")
            case 529: throw APIError(message: "Claude is overloaded right now. Try again in a moment.")
            default: throw APIError(message: "Claude API error \(status): \(msg)")
            }
        }
        return json
    }
}
