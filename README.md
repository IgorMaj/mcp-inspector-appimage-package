# MCP Inspector AppImage

 This project packages the [MCP Inspector WEB Client](<https://github.com/modelcontextprotocol/inspector>) as a self-contained Linux AppImage.

 The build scripts download the required components, build the upstream MCP Inspector project, assemble an AppDir, and package it into an AppImage.

 ## Build process

 The complete build is run with:

```
./run-all.sh
```

The individual scripts handle the following steps:

1. Download the latest **Bun** binary from GitHub and place it in the AppDir.
2. Clone the latest **MCP Inspector** source.
3. Install its dependencies and build the JavaScript application using Node to ensure maximum compatibility.
4. Copy the required application files, runtime and metadata into the AppDir.
5. Download the latest **appimagetool**.
6. Use `appimagetool` to create the final AppImage.

 The resulting AppImage contains the required runtime and application files, so Bun does not need to be installed separately on the target system.

 ## Automated releases

 A GitHub Actions workflow runs the complete build **once a month**.

 Each run rebuilds the AppImage using the latest available Bun, Node, MCP Inspector source and `appimagetool`, then publishes the resulting AppImage as a GitHub release.

 ## Why this project?

 The purpose of this repository is to provide a convenient, portable AppImage build of MCP Inspector without maintaining a fork of the upstream project.

 For documentation and information about MCP Inspector itself, see the [upstream repository](<https://github.com/modelcontextprotocol/inspector>).

 ## License

 This repository contains packaging and build scripts. MCP Inspector and its dependencies remain subject to their respective upstream licenses.
