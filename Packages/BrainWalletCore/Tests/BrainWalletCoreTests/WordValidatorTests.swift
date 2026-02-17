import Testing
@testable import BrainWalletCore

@Suite("WordValidator Tests")
struct WordValidatorTests {
    let validator: WordValidator
    let provider = BundledWordListProvider()

    init() {
        validator = WordValidator(wordListProvider: provider)
    }

    // MARK: - Validation

    @Test("Valid English BIP-39 word is accepted")
    func validEnglishWord() {
        #expect(validator.validate(word: "abandon", language: .english))
    }

    @Test("Valid English word with whitespace is accepted")
    func validWordWithWhitespace() {
        #expect(validator.validate(word: "  abandon  ", language: .english))
    }

    @Test("Valid English word with uppercase is accepted")
    func validWordCaseInsensitive() {
        #expect(validator.validate(word: "Abandon", language: .english))
    }

    @Test("Invalid word is rejected")
    func invalidWord() {
        #expect(!validator.validate(word: "notaword", language: .english))
    }

    @Test("Empty string is rejected")
    func emptyString() {
        #expect(!validator.validate(word: "", language: .english))
    }

    @Test("Whitespace only is rejected")
    func whitespaceOnly() {
        #expect(!validator.validate(word: "   ", language: .english))
    }

    @Test("Valid Korean BIP-39 word is accepted")
    func validKoreanWord() {
        let koreanWords = provider.loadWordList(for: .korean)
        guard let firstWord = koreanWords.first else {
            Issue.record("Korean wordlist is empty")
            return
        }
        #expect(validator.validate(word: firstWord, language: .korean))
    }

    @Test("Valid Japanese BIP-39 word is accepted")
    func validJapaneseWord() {
        let japaneseWords = provider.loadWordList(for: .japanese)
        guard let firstWord = japaneseWords.first else {
            Issue.record("Japanese wordlist is empty")
            return
        }
        #expect(validator.validate(word: firstWord, language: .japanese))
    }

    @Test("English word rejected for Korean language")
    func crossLanguageRejection() {
        #expect(!validator.validate(word: "abandon", language: .korean))
    }

    // MARK: - Validate All

    @Test("12 valid words passes validation")
    func validateAllValid() {
        let words = provider.loadWordList(for: .english)
        let twelve = Array(words.prefix(12))
        #expect(validator.validateAll(words: twelve, language: .english))
    }

    @Test("11 words fails validation")
    func validateAllWrongCount() {
        let words = provider.loadWordList(for: .english)
        let eleven = Array(words.prefix(11))
        #expect(!validator.validateAll(words: eleven, language: .english))
    }

    @Test("12 words with one invalid fails validation")
    func validateAllOneInvalid() {
        var words = Array(provider.loadWordList(for: .english).prefix(12))
        words[5] = "notavalidword"
        #expect(!validator.validateAll(words: words, language: .english))
    }

    // MARK: - Autocomplete

    @Test("Autocomplete returns matching words")
    func autocompleteMatches() {
        let results = validator.autocomplete(prefix: "aban", language: .english)
        #expect(results.contains("abandon"))
        #expect(!results.isEmpty)
    }

    @Test("Autocomplete respects limit")
    func autocompleteLimit() {
        let results = validator.autocomplete(prefix: "a", language: .english, limit: 3)
        #expect(results.count <= 3)
    }

    @Test("Autocomplete with empty prefix returns empty")
    func autocompleteEmpty() {
        let results = validator.autocomplete(prefix: "", language: .english)
        #expect(results.isEmpty)
    }

    @Test("Autocomplete is case insensitive")
    func autocompleteCaseInsensitive() {
        let results = validator.autocomplete(prefix: "Aban", language: .english)
        #expect(results.contains("abandon"))
    }

    // MARK: - Wordlist Loading

    @Test("All 10 languages load 2048 words each",
          arguments: BIP39Language.allCases)
    func allLanguagesLoad(language: BIP39Language) {
        let words = provider.loadWordList(for: language)
        #expect(words.count == 2048, "Expected 2048 words for \(language.displayName), got \(words.count)")
    }
}
