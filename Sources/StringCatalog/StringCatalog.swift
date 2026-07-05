import Foundation

public struct StringCatalog: Codable {
    public var sourceLanguage: Locale.Language
    public var strings: [Swift.String : String]
    public var version: Version
    
    public init(
        sourceLanguage: Locale.Language = Locale.current.language,
        strings: [Swift.String : String] = [:],
        version: Version = .v1_3
    ) {
        self.sourceLanguage = sourceLanguage
        self.strings = strings
        self.version = version
    }
    
    public struct String: Codable {
        public var shouldTranslate: Bool
        public var comment: Swift.String?
        public var extractionState: ExtractionState
        public var localizations: [Locale.Language : Localization]
        
        public init(
            shouldTranslate: Bool = true,
            comment: Swift.String? = nil,
            extractionState: ExtractionState = .manual,
            localizations: [Locale.Language : Localization] = [:]
        ) {
            self.shouldTranslate = shouldTranslate
            self.comment = comment
            self.extractionState = extractionState
            self.localizations = localizations
        }
        
        public enum ExtractionState: Swift.String, Codable {
            case extractedWithValue = "extracted_with_value"
            case manual
            case stale
            case migrated
        }
        
        public struct Localization: Codable {
            public var stringUnit: StringUnit
            
            public init(stringUnit: StringUnit) {
                self.stringUnit = stringUnit
            }
            
            public struct StringUnit: Codable {
                public var state: State
                public var value: Swift.String
                
                public init(
                    state: State = .translated,
                    value: Swift.String
                ) {
                    self.state = state
                    self.value = value
                }
                
                public enum State: Swift.String, Codable {
                    case translated
                    case needsReview = "needs_review"
                    case new
                }
            }
        }
        
        enum CodingKeys: Swift.String, CodingKey {
            case shouldTranslate
            case comment
            case extractionState
            case localizations
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            shouldTranslate = try container.decodeIfPresent(Bool.self, forKey: .shouldTranslate) ?? true
            comment = try container.decodeIfPresent(Swift.String.self, forKey: .comment)
            extractionState = try container.decode(ExtractionState.self, forKey: .extractionState)
            localizations = try container.decode([Locale.Language : Localization].self, forKey: .localizations)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            if !shouldTranslate {
                try container.encode(shouldTranslate, forKey: .shouldTranslate)
            }
            
            if let comment {
                try container.encode(comment, forKey: .comment)
            }
            
            try container.encode(extractionState, forKey: .extractionState)
            try container.encode(localizations, forKey: .localizations)
        }
    }
    
    public enum Version: Swift.String, Codable {
        case v1_0 = "1.0"
        case v1_1 = "1.1"
        case v1_3 = "1.3"
    }

    enum CodingKeys: Swift.String, CodingKey {
        case sourceLanguage
        case strings
        case version
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        sourceLanguage = .init(identifier: try container.decode(Swift.String.self, forKey: .sourceLanguage))
        strings = try container.decode([Swift.String : String].self, forKey: .strings)
        version = try container.decode(Version.self, forKey: .version)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sourceLanguage.minimalIdentifier, forKey: .sourceLanguage)
        try container.encode(strings, forKey: .strings)
        try container.encode(version, forKey: .version)
    }
}

extension Locale.Language: @retroactive RawRepresentable, @retroactive CodingKeyRepresentable {
    public init(rawValue: String) {
        self.init(identifier: rawValue)
    }
    
    public var rawValue: String {
        minimalIdentifier
    }
}
