import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/course_details/presentation/cubits/pdf_viewer_cubit.dart';

/// Android WebView does not render raw `application/pdf`. pdf.js can, and
/// Cloudinary certificate files send `Access-Control-Allow-Origin: *`.
@visibleForTesting
Uri inAppPdfLoadUri(Uri source) {
  if (source.scheme != 'http' && source.scheme != 'https') return source;
  if (!source.path.toLowerCase().endsWith('.pdf')) return source;
  return Uri.parse(
    'https://mozilla.github.io/pdf.js/web/viewer.html?file=${Uri.encodeComponent(source.toString())}#zoom=page-width&pagemode=none',
  );
}

const _pdfJsLandscapeScript = r'''
(function () {
  function hideChrome() {
    var toolbar = document.getElementById('toolbarContainer');
    if (toolbar) toolbar.style.display = 'none';
    var secondary = document.getElementById('secondaryToolbar');
    if (secondary) secondary.style.display = 'none';
    var sidebar = document.getElementById('sidebarContainer');
    if (sidebar) sidebar.style.display = 'none';
    var viewer = document.getElementById('viewerContainer');
    if (viewer) {
      viewer.style.top = '0px';
      viewer.style.bottom = '0px';
      viewer.style.left = '0px';
      viewer.style.right = '0px';
    }
  }
  function applyView() {
    hideChrome();
    var app = window.PDFViewerApplication;
    if (!app || !app.pdfViewer) return;
    try {
      app.pdfViewer.scrollMode = 0;
      app.pdfViewer.spreadMode = 0;
      app.pdfViewer.currentScaleValue = 'page-width';
    } catch (e) {}
  }
  hideChrome();
  var tries = 0;
  var timer = setInterval(function () {
    tries += 1;
    applyView();
    if ((window.PDFViewerApplication && window.PDFViewerApplication.pdfDocument) || tries > 40) {
      clearInterval(timer);
    }
  }, 200);
})();
''';

class PdfViewerView extends StatelessWidget {
  const PdfViewerView({
    super.key,
    this.fileNameKey = 'course_details_lesson_3',
    this.totalPages = 23,
    this.fileUrl,
    this.localPath,
  });

  static const String routeName = '/pdf-viewer';

  final String fileNameKey;
  final int totalPages;
  /// Remote PDF opened inside this viewer (no download / no external app).
  final String? fileUrl;
  final String? localPath;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfViewerCubit(
        fileNameKey: fileNameKey,
        totalPages: totalPages,
      ),
      child: _PdfViewerBody(
        fileUrl: fileUrl,
        localPath: localPath,
      ),
    );
  }
}

class _PdfViewerBody extends StatelessWidget {
  const _PdfViewerBody({this.fileUrl, this.localPath});

  final String? fileUrl;
  final String? localPath;

  static const Color _pageCanvasLight = Color(0xFFF3F3F3);

  static String _displayTitle(String raw) {
    final trimmed = raw.trim();
    if (trimmed.toLowerCase().endsWith('.pdf')) {
      return trimmed.substring(0, trimmed.length - 4);
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final cubit = context.watch<PdfViewerCubit>();
    final state = cubit.state;
    final pageCanvas = isDark ? colors.surface : _pageCanvasLight;
    final hasRemotePdf = (fileUrl != null && fileUrl!.trim().isNotEmpty) ||
        (localPath != null && localPath!.trim().isNotEmpty);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      body: Column(
        children: [
          ColoredBox(
            color: colors.scaffoldBackground,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: AppSizes.h(56),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  child: Row(
                    children: [
                      _PdfBackButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                          child: Text(
                          hasRemotePdf
                              ? _displayTitle(state.fileNameKey)
                              : _displayTitle(context.tr(state.fileNameKey)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: StylesManager.subtitleRegular(
                            ColorsManager.white,
                          ).copyWith(
                            fontSize: AppSizes.sp13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(width: AppSizes.w40),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.sheet,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.r32),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSizes.p16,
                        AppSizes.h16,
                        AppSizes.p16,
                        state.isFullscreen ? AppSizes.h16 : AppSizes.h8,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: pageCanvas,
                          borderRadius: BorderRadius.circular(AppSizes.r16),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.r16),
                                child: hasRemotePdf
                                    ? _InAppPdfWebView(
                                        fileUrl: fileUrl,
                                        localPath: localPath,
                                      )
                                    : LayoutBuilder(
                                  builder: (context, constraints) {
                                    return InteractiveViewer(
                                      minScale: 0.5,
                                      maxScale: 3,
                                      child: SizedBox(
                                        width: constraints.maxWidth,
                                        height: constraints.maxHeight,
                                        child: Transform.scale(
                                          scale: state.zoom,
                                          child: Image.asset(
                                            state.currentPageAsset,
                                            fit: BoxFit.contain,
                                            width: constraints.maxWidth,
                                            height: constraints.maxHeight,
                                            matchTextDirection: false,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            if (!hasRemotePdf)
                              Positioned(
                              top: AppSizes.h(28),
                              right: AppSizes.p6,
                              child: _VerticalPageBadge(
                                page: state.pageNumber,
                                total: state.totalPages,
                              ),
                            ),
                            if (!hasRemotePdf && !state.isFullscreen)
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(bottom: AppSizes.h12),
                                  child: _PdfToolbar(cubit: cubit),
                                ),
                              )
                            else if (!hasRemotePdf)
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(bottom: AppSizes.h12),
                                  child: Material(
                                    color: ColorsManager.primary,
                                    shape: const CircleBorder(),
                                    elevation: 4,
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: cubit.toggleFullscreen,
                                      child: Padding(
                                        padding: EdgeInsets.all(AppSizes.p10),
                                        child: AppIcon(
                                          Icons.fullscreen_exit_rounded,
                                          size: AppSizes.sp22,
                                          color: ColorsManager.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalPageBadge extends StatelessWidget {
  const _VerticalPageBadge({
    required this.page,
    required this.total,
  });

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p8,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: ColorsManager.primary,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
      ),
      child: RotatedBox(
        quarterTurns: 3,
        child: Text(
          context.tr(
            'pdf_viewer_page_of',
            args: ['$page', '$total'],
          ),
          style: StylesManager.subtitleRegular(ColorsManager.white).copyWith(
            fontSize: AppSizes.sp11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PdfToolbar extends StatelessWidget {
  const _PdfToolbar({required this.cubit});

  final PdfViewerCubit cubit;

  @override
  Widget build(BuildContext context) {
    final state = cubit.state;
    return Material(
      color: ColorsManager.primary,
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p14,
          vertical: AppSizes.p8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ToolIcon(icon: Icons.remove_rounded, onTap: cubit.zoomOut),
            SizedBox(width: AppSizes.p6),
            Text(
              '${state.zoomPercent} %',
              style: StylesManager.subtitleRegular(ColorsManager.white)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
            SizedBox(width: AppSizes.p6),
            _ToolIcon(icon: Icons.add_rounded, onTap: cubit.zoomIn),
            const _ToolbarDivider(),
            Text(
              '${state.pageNumber}/${state.totalPages}',
              style: StylesManager.subtitleRegular(ColorsManager.white)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
            const _ToolbarDivider(),
            _ToolIcon(
              icon: Icons.fullscreen_rounded,
              onTap: cubit.toggleFullscreen,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSizes.p10),
      width: 1,
      height: AppSizes.h(16),
      color: ColorsManager.white.withValues(alpha: 0.35),
    );
  }
}

class _ToolIcon extends StatelessWidget {
  const _ToolIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      child: Padding(
        padding: EdgeInsets.all(AppSizes.p4),
        child: AppIcon(
          icon,
          size: AppSizes.sp18,
          color: ColorsManager.white,
        ),
      ),
    );
  }
}

class _PdfBackButton extends StatelessWidget {
  const _PdfBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark
          ? colors.surface
          : colors.buttonBackground.withValues(alpha: 0.9),
      shape: CircleBorder(
        side: BorderSide(
          color: ColorsManager.white.withValues(alpha: 0.35),
          width: AppSizes.w(1),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: AppSizes.w40,
          height: AppSizes.w40,
          child: AppBackIcon(
            color: ColorsManager.white,
            size: AppSizes.sp22,
          ),
        ),
      ),
    );
  }
}

class _InAppPdfWebView extends StatefulWidget {
  const _InAppPdfWebView({this.fileUrl, this.localPath});

  final String? fileUrl;
  final String? localPath;

  @override
  State<_InAppPdfWebView> createState() => _InAppPdfWebViewState();
}

class _InAppPdfWebViewState extends State<_InAppPdfWebView> {
  WebViewController? _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final local = widget.localPath;
    Uri? uri;
    if (local != null && File(local).existsSync()) {
      uri = Uri.file(local);
    } else if (widget.fileUrl != null && widget.fileUrl!.trim().isNotEmpty) {
      uri = Uri.tryParse(widget.fileUrl!.trim());
    }
    if (uri == null) return;

    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params);
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      await platform.setMediaPlaybackRequiresUserGesture(false);
    }
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) async {
          await controller.runJavaScript(_pdfJsLandscapeScript);
          if (mounted) setState(() => _loading = false);
        },
        onNavigationRequest: (request) {
          final scheme = Uri.tryParse(request.url)?.scheme ?? '';
          if (scheme == 'http' ||
              scheme == 'https' ||
              scheme == 'file' ||
              scheme == 'data' ||
              scheme == 'blob') {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
      ),
    );
    await controller.loadRequest(inAppPdfLoadUri(uri));
    if (!mounted) return;
    setState(() => _controller = controller);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_controller != null) WebViewWidget(controller: _controller!),
        if (_loading)
          const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      ],
    );
  }
}
