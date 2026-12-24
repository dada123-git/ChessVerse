{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // Direkt auf den Bildschirm zeichnen, ohne jedes Bild erst zu kopieren.
    canvasKitForceMultiSurfaceRasterizer: true,
    // Ersatz-Schriften (Emojis, Symbole) liegen bei der App, nicht bei Google.
    fontFallbackBaseUrl: new URL('fonts/', document.baseURI).href,
  },
});
