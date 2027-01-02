#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
{
    echo 'import Foundation'
    sed -n '/^+private struct MealItem: Codable {/,/^+private final class MealSession:/{ /^+private final class MealSession:/d; s/^+//; p; }' Customizations/FoodFinder.patch
    cat <<'SWIFT'

private func runTests() throws {
    var count = 0
    func check(_ ok: Bool, _ name: String) {
        precondition(ok, name)
        count += 1
        print("PASS", name)
    }
    let item = MealItem(name: "Sample", portion: "one", carbs: 12, fat: 8, protein: 7, fiber: 1, calories: 150)
    var row = MealReview(item)
    check(item.fpu == 1, "FPU reference value")
    row.servings = "0.5"
    let meal = MealReview.total([row, MealReview(item)])!
    check(meal.fpu == 1.5 && meal.carbs == 18, "multiple items and fractional portion")
    row.protein = "14"
    row.fat = "16"
    check(MealReview.total([row])!.fpu == 1 && MealReview.total([row])!.copyable(limit: 6) == 6, "edited macros never add carbs")
    row.carbs = "15"
    check(MealReview.total([row])!.copyable(limit: 7) == nil, "limit rejection")
    row.carbs = "0"
    check(MealReview.total([row])!.copyable(limit: 100) == nil, "zero carbs")
    row.servings = ""
    check(MealReview.total([row]) == nil, "missing barcode serving")
    check(MealReview.number("2,5",locale: Locale(identifier:"fr_FR")) == 2.5, "decimal comma")
    check(["nan","-1","1e3","1.2.3",""].allSatisfy { MealReview.number($0) == nil }, "invalid amounts")
    func data(_ content: String, finish: String = "stop") throws -> Data {
        try JSONSerialization.data(withJSONObject:["choices":[["finish_reason":finish, "message":["content":content]]]])
    }
    let json = String(decoding: try JSONEncoder().encode([item]), as: UTF8.self)
    let good = try data("{\"items\":" + json + "}")
    let parsed = try MealLookup.decode(good, status:200, barcode:false)
    check(parsed.count == 1 && parsed[0].fpu == 1, "synthetic AI result")
    check((try? MealLookup.decode(good, status:429, barcode:false)) == nil, "HTTP failure")
    for invalid in ["null","{}","{\"items\":[]}","malformed", "{\"items\":" + json.replacingOccurrences(of:"\"fat\":8",with:"\"fat\":-8") + "}"] {
        check((try? MealLookup.decode(data(invalid),status:200,barcode:false)) == nil, "invalid AI result " + String(count))
    }
    check((try? MealLookup.decode(data("{\"items\":" + json + "}",finish:"length"),status:200,barcode:false)) == nil, "truncated response")
    let label = Data(#"{"product":{"product_name":"Test","nutriments":{"carbohydrates_100g":22,"fat_100g":8,"proteins_100g":7}}}"#.utf8)
    let result = try MealLookup.decode(label,status:200,barcode:true)
    check(result[0].carbs == 22 && result[0].fpu == 1, "barcode")
    check((try? MealLookup.decode(Data("{}".utf8),status:200,barcode:true)) == nil,"unknown barcode")
    let request = try MealLookup.request(food:"synthetic",image:Data([1,2,3]),key:"dummy")
    let body = String(decoding:request.httpBody!,as:UTF8.self)
    check(body.contains("image_url") && !body.contains("dummy"), "photo payload excludes key")
    check(!String(decoding:try MealLookup.request(food:"sample",image:nil,key:"dummy").httpBody!,as:UTF8.self).contains("image_url"), "text-only payload")
    print("\(count) passed")
}
try runTests()
SWIFT
} > "$tmp/Tests.swift"
swiftc -module-cache-path "$tmp/cache" "$tmp/Tests.swift" -o "$tmp/test"
"$tmp/test"
