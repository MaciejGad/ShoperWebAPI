import Foundation
import ShoperWebAPI
import Testing

private func decodeTranslation(_ fields: [String: Any]) throws -> Translation {
    var json: [String: Any] = [
        "translation_id": 1, "product_id": 2, "name": "Test",
        "short_description": "", "description": "", "active": true,
        "isdefault": true, "lang_id": 1, "seo_title": "",
        "seo_description": "", "seo_keywords": "", "permalink": "", "order": 0
    ]
    json.merge(fields) { _, value in value }
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return try decoder.decode(Translation.self, from: JSONSerialization.data(withJSONObject: json))
}

@Test(arguments: [
    ([:], false, 0),
    (["main_page_order": "5"], false, 5),
    (["main_page": "1"], true, 0),
    (["main_page": "1", "main_page_order": "5"], true, 5),
    (["main_page": "0", "main_page_order": "0"], false, 0)
])
func testTranslationMainPageFields(fields: [String: String], mainPage: Bool, order: Int) throws {
    let translation = try decodeTranslation(fields)
    #expect(translation.mainPage == mainPage)
    #expect(translation.mainPageOrder == order)
}

@Test func testTranslationNullMainPageFields() throws {
    let translation = try decodeTranslation(["main_page": NSNull(), "main_page_order": NSNull()])
    #expect(translation.mainPage == false)
    #expect(translation.mainPageOrder == 0)
}

@Test(arguments: [("invalid", "5"), ("1", "invalid")])
func testTranslationRejectsInvalidMainPageField(mainPage: String, order: String) {
    #expect(throws: DecodingError.self) {
        try decodeTranslation(["main_page": mainPage, "main_page_order": order])
    }
}
