  
// swift-tools-version:5.4
import PackageDescription

let package = Package(
    name: "DaonFACE",
    products: [
        .library(
            name: "DaonFaceSDK",
            targets: [
                "DaonFaceSDK"
            ]
        ),
        .library(
            name: "DaonFaceQuality",
            targets: [
                "DaonFaceQuality"
            ]
        ),
        .library(
            name: "DaonFaceCapture",
            targets: [
                "DaonFaceCapture", 
                "DaonFaceSDK",
                "DaonFaceQuality",
                "IDLiveFaceCamera",
                "IDLiveFaceIAD"
            ]
        ),
        .library(
            name: "DaonFaceLivenessBlink",
            targets: [
                "DaonFaceLivenessBlink"
            ]
        ),        
        .library(
            name: "DaonFacePassiveLiveness",
            targets: [
                "DaonFacePassiveLiveness",
                "DaonFaceMatcher",
                "DaonFaceDetector",
                "DaonFaceQuality"
            ]
        ),
        .library(
            name: "DaonFaceMaskDetector",
            targets: [
                "DaonFaceMaskDetector"
            ]
        ),
        .library(
            name: "DaonFaceMatcher",
            targets: [
                "DaonFaceMatcher",
                "DaonFaceDetector"
            ]
        ),                   
    ],
    targets: [
         .binaryTarget(
            name: "DaonFaceCapture",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceCapture.xcframework.zip",
            checksum: "3e16571299557c09efc181fe70c858f0e2cb4e345c3b1a3c8c78ec8f6d34c879"
         ),
         .binaryTarget(
            name: "DaonFaceDetector",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceDetector.xcframework.zip",
            checksum: "eaed7bccf3e9b70899cb1f462b0cdd1e0432329cf1301143ec49b16fd6000d17"
         ),
         .binaryTarget(
            name: "DaonFaceLivenessBlink",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceLivenessBlink.xcframework.zip",
            checksum: "69e9b4407c79c8ac76a5c01b3475f42b0b501e92a452ea53705ca9698f8da4b5"
         ),
         .binaryTarget(
            name: "DaonFaceMaskDetector",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceMaskDetector.xcframework.zip",
            checksum: "6aa205e66d95fd1d762211aa782bab5ab3bda11379f9d77fed558bee65b717b4"
         ),
         .binaryTarget(
            name: "DaonFaceMatcher",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceMatcher.xcframework.zip",
            checksum: "8a096d57d17ec77c9c6bfa48f22fc8063d7757f56a14dcd2c34a37e631849005"
         ),
         .binaryTarget(
            name: "DaonFacePassiveLiveness",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFacePassiveLiveness.xcframework.zip",
            checksum: "f87dbcca196d3700b7094e39a3a618a5bf1692d5ff6e45176dbca1e1992ebcb5"
         ),
         .binaryTarget(
            name: "DaonFaceQuality",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceQuality.xcframework.zip",
            checksum: "043fc2b27cdae8d69ca01df0a82748fa8727272af14a0e60306be5cbadd15397"
         ),
         .binaryTarget(
            name: "DaonFaceSDK",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/DaonFaceSDK.xcframework.zip",
            checksum: "b5a523e134b9585bb358b0717ecdee1eb467205f9970a6f2541f0018ffa1181f"
         ),
         .binaryTarget(
            name: "IDLiveFaceCamera",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/IDLiveFaceCamera.xcframework.zip",
            checksum: "16218461c0a1c95c53358fbd8ff61d51cb7e02fed2307ec02670c24700897dde"
         ),
         .binaryTarget(
            name: "IDLiveFaceIAD",
            url: "https://github.com/daoninc/face-sdk-ios/releases/download/5.4.17/IDLiveFaceIAD.xcframework.zip",
            checksum: "e70c2e2f1accfb071b5628bf2a161f7849d76ab305016af220c75213f0d5290c"
         ),
    ]
)
