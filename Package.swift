// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "wavefront-obj",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Wavefront OBJ", targets: ["Wavefront OBJ"])
    ],
    traits: [
        .trait(name: "Mesh", description: "Conversion to and from Mesh")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/mesh", branch: "main"),
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/polygon", branch: "main"),
        .package(url: "https://github.com/rule-codes/wavefront-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Wavefront OBJ",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Mesh", package: "mesh", condition: .when(traits: ["Mesh"])),
                .product(name: "Point", package: "point", condition: .when(traits: ["Mesh"])),
                .product(name: "Polygon", package: "polygon"),
                .product(name: "Wavefront", package: "wavefront-publications"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .testTarget(
            name: "Wavefront OBJ Tests",
            dependencies: [
                .product(name: "Mesh", package: "mesh", condition: .when(traits: ["Mesh"])),
                .product(name: "Point", package: "point", condition: .when(traits: ["Mesh"])),
                .target(name: "Wavefront OBJ"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            exclude: ["Fixtures"]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
