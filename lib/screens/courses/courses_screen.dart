import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/utils/app_theme.dart';
import 'package:internee_lms/widgets/widgets.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});
  @override State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  late final AnimationController _filterAnim;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _filterAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _filterAnim.dispose();
    super.dispose();
  }

  void _toggleFilters() {
    setState(() => _showFilters = !_showFilters);
    _showFilters ? _filterAnim.forward() : _filterAnim.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CourseProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final courses = cp.filtered;
    final cols = R.gridCols(context);
    final pad = R.hPad(context);
    final hasFilters = cp.filterCat != null || cp.filterLevel != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Courses'),
        actions: [
          Stack(children: [
            IconButton(
              icon: AnimatedRotation(
                turns: _showFilters ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: const Icon(Icons.tune_rounded),
              ),
              onPressed: _toggleFilters,
            ),
            if (hasFilters)
              Positioned(top: 8, right: 8,
                child: Container(width: 8, height: 8,
                    decoration: const BoxDecoration(
                        color: AppTheme.primary, shape: BoxShape.circle))),
          ]),
        ],
      ),
      body: Column(children: [
        // ─── Search bar ──────────────────────────────────────────────────
        Padding(
          padding: pad.copyWith(top: 12, bottom: 0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search by title, category or instructor...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        cp.setSearch('');
                        setState(() {});
                      })
                  : null,
            ),
            onChanged: (q) {
              cp.setSearch(q);
              setState(() {});
            },
          ).animate().fadeIn().slideY(begin: -0.2),
        ),

        // ─── Filter panel ────────────────────────────────────────────────
        SizeTransition(
          sizeFactor: CurvedAnimation(
              parent: _filterAnim, curve: Curves.easeInOut),
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            padding: pad.copyWith(top: 14, bottom: 14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Category
              Text('Category',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _FilterChip(
                      label: 'All',
                      selected: cp.filterCat == null,
                      onTap: () =>
                          cp.setFilter(cat: null, level: cp.filterLevel)),
                  ...cp.categories.map((cat) => _FilterChip(
                      label: cat,
                      selected: cp.filterCat == cat,
                      onTap: () =>
                          cp.setFilter(cat: cat, level: cp.filterLevel))),
                ]),
              ),
              const SizedBox(height: 12),
              // Level
              Text('Level',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                _FilterChip(
                    label: 'All',
                    selected: cp.filterLevel == null,
                    onTap: () =>
                        cp.setFilter(cat: cp.filterCat, level: null)),
                ...cp.levels.map((lvl) => _FilterChip(
                    label: lvl,
                    selected: cp.filterLevel == lvl,
                    onTap: () =>
                        cp.setFilter(cat: cp.filterCat, level: lvl))),
              ]),
              if (hasFilters) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: cp.clearFilters,
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.close, size: 15, color: AppTheme.error),
                    SizedBox(width: 4),
                    Text('Clear all filters',
                        style: TextStyle(
                            color: AppTheme.error,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ]),
                ),
              ],
            ]),
          ),
        ),

        // ─── Results label ───────────────────────────────────────────────
        Padding(
          padding: pad.copyWith(top: 10, bottom: 6),
          child: Row(children: [
            Text(
              '${courses.length} course${courses.length == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.txt2, fontWeight: FontWeight.w600),
            ),
            if (hasFilters) ...[
              const SizedBox(width: 6),
              const Text('(filtered)',
                  style: TextStyle(color: AppTheme.txt2, fontSize: 11)),
            ],
          ]),
        ),

        // ─── Grid ────────────────────────────────────────────────────────
        Expanded(
          child: courses.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No courses found',
                  subtitle: 'Try different search terms or clear filters',
                  buttonLabel: hasFilters ? 'Clear Filters' : null,
                  onButton: cp.clearFilters,
                )
              : GridView.builder(
                  padding: pad.copyWith(top: 4, bottom: 100),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: R.cardRatio(context)),
                  itemCount: courses.length,
                  itemBuilder: (_, i) => CourseCard(
                    course: courses[i],
                    progress: user?.courseProgress[courses[i].id],
                    onTap: () => context.push('/course/${courses[i].id}'),
                  ).animate()
                      .fadeIn(delay: Duration(milliseconds: i * 60))
                      .slideY(begin: 0.15),
                ),
        ),
      ]),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? AppTheme.primary : AppTheme.border),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppTheme.txt2)),
      ),
    );
  }
}
