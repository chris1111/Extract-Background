# Extract-Background

Double-click to build.tool, to compile. It simply uses `swiftc` from the Command Line Tools.

Usage, once compiled:

    ./Extract-Background image.png                 -> image-Extract-Background.png (subject only, transparent background)
    ./Extract-Background image.png out.png         -> out.png
    ./Extract-Background --background image.png    -> image-bg.png     (background only, subject transparent)


How it works: Extract-Background uses VNGenerateForegroundInstanceMaskRequest. This is the same subject-detection technology found in the "Remove Background" feature in Preview and Photos. It requires macOS 14 Sonoma or later. On older systems, the API does not exist, and compilation will fail. The tool works well with photos that feature a clear subject—such as a person, an object, or an animal. If the image is a logo or an icon on a solid background, the detection process may fail to find anything; in such cases, the tool will display "No subject detected."

