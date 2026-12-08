import XCTest

final class PrivacyManifestTests: XCTestCase {
    private struct Manifest: Decodable {
        struct AccessedAPI: Decodable {
            enum CodingKeys: String, CodingKey {
                case category = "NSPrivacyAccessedAPIType"
            }

            let category: String
        }

        enum CodingKeys: String, CodingKey {
            case accessedAPIs = "NSPrivacyAccessedAPITypes"
        }

        let accessedAPIs: [AccessedAPI]?
    }

    /// The symbols through which code reaches a required-reason API, after Apple's list in
    /// “Describing use of required reason API”. The test only reads the source, so a symbol a
    /// package calls is not seen.
    private static let symbols = [
        "NSPrivacyAccessedAPICategoryActiveKeyboards": ["activeInputModes"],
        "NSPrivacyAccessedAPICategoryDiskSpace": ["attributesOfFileSystem", "statfs", "statvfs", "systemFreeSize", "systemSize", "volumeAvailableCapacity", "volumeTotalCapacity"],
        "NSPrivacyAccessedAPICategoryFileTimestamp": ["addedToDirectoryDateKey", "attributeModificationDateKey", "attributesOfItem", "contentAccessDateKey", "contentModificationDateKey", "creationDateKey", "fstat", "getattrlist", "lstat", "stat"],
        "NSPrivacyAccessedAPICategorySystemBootTime": ["mach_absolute_time", "systemUptime"],
        "NSPrivacyAccessedAPICategoryUserDefaults": ["AppStorage", "UserDefaults"],
    ]

    private static let repository = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    func testTheManifestDeclaresEveryRequiredReasonAPITheAppCalls() throws {
        // The sources lie in the repository alone, so a run that got only the built tests has
        // nothing to read.
        try XCTSkipUnless(FileManager.default.fileExists(atPath: Self.repository.appending(path: "Speedometer").path()))

        let undeclared = try Self.usedCategories(in: "Speedometer").subtracting(Self.declaredCategories(in: "Speedometer/Supporting Files/PrivacyInfo.xcprivacy"))

        XCTAssertEqual(undeclared, [], "Add each category with its reason to Speedometer/Supporting Files/PrivacyInfo.xcprivacy.")
    }

    private static func declaredCategories(in manifest: String) throws -> Set<String> {
        let data = try Data(contentsOf: repository.appending(path: manifest))
        let accessedAPIs = try PropertyListDecoder().decode(Manifest.self, from: data).accessedAPIs ?? []
        return Set(accessedAPIs.map(\.category))
    }

    private static func usedCategories(in folder: String) throws -> Set<String> {
        let files = FileManager.default.enumerator(at: repository.appending(path: folder), includingPropertiesForKeys: nil)?
            .compactMap { $0 as? URL }
            .filter { $0.pathExtension == "swift" } ?? []
        let code = try files.map { try String(contentsOf: $0, encoding: .utf8) }.joined(separator: "\n")
        return try Set(symbols.filter { _, names in
            // Simple boundaries: by Unicode rules `processInfo.systemUptime` is one word.
            try names.contains { try code.contains(Regex("\\b\($0)\\b").wordBoundaryKind(.simple)) }
        }.keys)
    }
}
