# wavefront-obj

OBJ, the text format of polygon models, read and written.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/wavefront-obj", branch: "main")`
- `.product(name: "Wavefront OBJ", package: "wavefront-obj")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Wavefront OBJ` (library)

## Traits

- `Mesh`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Wavefront_OBJ

- `Wavefront.OBJ` (enum)
- `Wavefront.OBJ.Corner` (struct)
- `Wavefront.OBJ.Face` (struct)
- `Wavefront.OBJ.Face.Error` (enum)
- `Wavefront.OBJ.File` (struct)
- `Wavefront.OBJ.File.Element` (struct)
- `Wavefront.OBJ.File.Error` (struct)
- `Wavefront.OBJ.File.Error.Reason` (enum)
- `Wavefront.OBJ.Normal` (struct)
- `Wavefront.OBJ.Smoothing` (struct)
- `Wavefront.OBJ.Statement` (enum)
- `Wavefront.OBJ.Texture` (struct)
- `Wavefront.OBJ.Vertex` (struct)
- `Wavefront.OBJ.Vertex.Color` (struct)

## Notice

The format is described in Appendix B1, "Object Files (.obj)", of the manual of The Advanced Visualizer by Wavefront Technologies, about 1992. This package was written from general knowledge of the format, without a copy of that document at hand; its title page was not seen. The colour of a vertex is a later custom of other programs, not part of that description. Points, lines, curves and surfaces are kept as text.
