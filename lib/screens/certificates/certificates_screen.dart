import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';
import 'package:internee_lms/widgets/widgets.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cp = context.watch<CourseProvider>();
    final user = auth.user!;
    final pad = R.hPad(context);

    final certified = cp.all.where((c) => user.hasCertificate(c.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Certificates')),
      body: certified.isEmpty
          ? EmptyState(
              icon: Icons.workspace_premium_outlined,
              title: 'No certificates yet',
              subtitle:
                  'Complete 100% of a course to earn your certificate.\nMark all lessons as watched to complete a course!',
              buttonLabel: 'Browse Courses',
              onButton: () => context.go('/courses'),
            )
          : ListView.separated(
              padding: pad.copyWith(top: 20, bottom: 100),
              itemCount: certified.length,
              separatorBuilder: (_, __) => const SizedBox(height: 20),
              itemBuilder: (_, i) => _CertCard(
                course: certified[i],
                user: user,
                index: i,
              )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: 80 * i))
                  .slideY(begin: 0.2),
            ),
    );
  }
}

// ─── Certificate Card ─────────────────────────────────────────────────────────
class _CertCard extends StatelessWidget {
  final Course course;
  final AppUser user;
  final int index;
  const _CertCard(
      {required this.course, required this.user, required this.index});

  String _formatDate() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  String _buildCertHtml() {
    final color = Color(course.colorValue);
    final colorHex =
        '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Certificate - ${course.title}</title>
<style>
  @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700;800&display=swap');
  * { margin:0; padding:0; box-sizing:border-box; }
  body { font-family:'Poppins',sans-serif; background:#f8f9fa;
         display:flex; justify-content:center; align-items:flex-start;
         min-height:100vh; padding:16px; margin:0; }
  .cert { background:white; width:100%; max-width:680px; padding:32px 28px;
          border:3px solid $colorHex; border-radius:20px;
          box-shadow:0 20px 60px rgba(0,0,0,0.1); text-align:center;
          position:relative; }
  .cert::before { content:''; position:absolute; top:10px; left:10px;
                  right:10px; bottom:10px;
                  border:1.5px solid ${colorHex}44; border-radius:14px; }
  .badge { font-size:52px; margin-bottom:20px; }
  .org { font-size:12px; font-weight:600; color:#64748B;
         letter-spacing:2px; text-transform:uppercase; margin-bottom:6px; }
  h1 { font-size:32px; font-weight:800; color:$colorHex; margin-bottom:14px; }
  .sub { font-size:14px; color:#64748B; margin-bottom:10px; }
  .name { font-size:28px; font-weight:800; color:#1E293B;
          border-bottom:3px solid $colorHex; display:inline-block;
          padding-bottom:6px; margin-bottom:10px; }
  .course { font-size:18px; font-weight:700; color:$colorHex;
            margin:14px 0 6px; }
  .course-sub { font-size:13px; color:#64748B; margin-bottom:24px; }
  .meta { font-size:12px; color:#64748B; margin-bottom:4px; }
  .footer { display:flex; justify-content:space-between; align-items:flex-end;
            margin-top:28px; padding-top:16px;
            border-top:1px solid #E2E8F0; flex-wrap:nowrap; gap:8px; }
  .sig { text-align:center; flex:1; min-width:0; }
  .sig-line { width:90px; border-top:2px solid #1E293B;
              margin:0 auto 6px; }
  .sig-name { font-size:11px; font-weight:700; color:#1E293B; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .sig-title { font-size:9px; color:#64748B; }
  .brand { text-align:center; flex:0 0 auto; padding:0 4px; }
  .brand { text-align:center; color:#94A3B8; font-size:11px; }
  .brand-i { font-size:28px; font-weight:900; color:$colorHex; }
  .brand-name { font-weight:700; color:#1E293B; font-size:13px; }
  @media print {
    body { background:white; padding:0; }
    .cert { box-shadow:none; border-width:2px; }
  }
</style>
</head>
<body>
<div class="cert">
  <div class="badge">🏆</div>
  <div class="org">Internee.pk Learning Management System</div>
  <h1>Certificate of Completion</h1>
  <div class="sub">This certifies that</div>
  <div class="name">${user.fullName}</div>
  <div class="sub">has successfully completed</div>
  <div class="course">${course.title}</div>
  <div class="course-sub">${course.category} &nbsp;•&nbsp; ${course.level} &nbsp;•&nbsp; ${course.totalLessons} Lessons</div>
  <div class="meta">Instructor: <strong>${course.instructor}</strong></div>
  <div class="meta">Completed on: <strong>${_formatDate()}</strong></div>
  <div class="footer">
    <div class="sig">
      <div class="sig-line"></div>
      <div class="sig-name">${course.instructor}</div>
      <div class="sig-title">Course Instructor</div>
    </div>
    <div class="brand">
      <div class="brand-i">I</div>
      <div class="brand-name">Internee LMS</div>
      <div>learn.internee.pk</div>
    </div>
    <div class="sig">
      <div class="sig-line"></div>
      <div class="sig-name">Internee.pk</div>
      <div class="sig-title">Platform Director</div>
    </div>
  </div>
</div>
</body>
</html>''';
  }

  // Preview certificate in-app using WebView (mobile) or new tab (web)
  void _preview(BuildContext context) {
    final html = _buildCertHtml();
    // Both mobile and web: show in-app WebView bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CertPreviewSheet(html: html, title: course.title),
    );
  }

  // Download = open in browser for printing / saving as PDF
  Future<void> _download(BuildContext context) async {
    final html = _buildCertHtml();

    if (kIsWeb) {
      // Web: open in new tab → Ctrl+P to save as PDF
      final encoded = Uri.encodeComponent(html);
      await launchUrl(
        Uri.parse('data:text/html;charset=utf-8,$encoded'),
        mode: LaunchMode.externalApplication,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Press Ctrl+P to save as PDF'),
          backgroundColor: AppTheme.secondary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 3),
        ));
      }
    } else {
      // Mobile: save HTML to temp file → share sheet → user can print/save
      try {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/certificate_${course.id}.html');
        await file.writeAsString(html);
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/html')],
          subject: 'Certificate — ${course.title}',
          text: 'My certificate for completing ${course.title} on Internee LMS',
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(course.colorValue);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.cardDark
            : Colors.white,
        border: Border.all(color: Colors.amber.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.amber.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(children: [
            const Icon(Icons.workspace_premium, color: Colors.amber, size: 26),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Certificate of Completion',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('✓ Verified',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ),

        // Body
        Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('This certifies that',
                style: TextStyle(fontSize: 12, color: Colors.amber.shade700)),
            const SizedBox(height: 4),
            Text(user.fullName,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            Text('has successfully completed',
                style: TextStyle(fontSize: 12, color: Colors.amber.shade700)),
            const SizedBox(height: 4),
            Text(course.title,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 4),
            Text(
                '${course.category}  •  ${course.level}  •  ${course.totalLessons} lessons',
                style: TextStyle(fontSize: 12, color: Colors.amber.shade600)),
            const SizedBox(height: 10),
            Row(children: [
              Icon(Icons.person_outline,
                  size: 13, color: Colors.amber.shade600),
              const SizedBox(width: 4),
              Text('Instructor: ${course.instructor}',
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.amber.shade700,
                      fontWeight: FontWeight.w500)),
              const Spacer(),
              Icon(Icons.calendar_today_outlined,
                  size: 13, color: Colors.amber.shade600),
              const SizedBox(width: 4),
              Text(_formatDate(),
                  style: TextStyle(fontSize: 12, color: Colors.amber.shade700)),
            ]),
            const SizedBox(height: 16),

            // ── 2 separate buttons (same size, same style) ───────────────
            Row(children: [
              // Preview button (like "View Course")
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _preview(context),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Preview'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Download button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _download(context),
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: const Text('Download'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

// ─── In-App Certificate Preview Sheet (Mobile) ───────────────────────────────
class _CertPreviewSheet extends StatefulWidget {
  final String html, title;
  const _CertPreviewSheet({required this.html, required this.title});
  @override
  State<_CertPreviewSheet> createState() => _CertPreviewSheetState();
}

class _CertPreviewSheetState extends State<_CertPreviewSheet> {
  late final WebViewController _ctrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => setState(() => _loading = false),
      ))
      ..loadHtmlString(widget.html);
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    return Container(
      height: screenH * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(children: [
        // Handle bar
        Container(
          margin: const EdgeInsets.only(top: 12, bottom: 4),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2)),
        ),
        // Title bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Expanded(
              child: Text(
                widget.title,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
        ),
        const Divider(height: 1),
        // WebView
        Expanded(
          child: Stack(children: [
            WebViewWidget(controller: _ctrl),
            if (_loading) const Center(child: CircularProgressIndicator()),
          ]),
        ),
      ]),
    );
  }
}
