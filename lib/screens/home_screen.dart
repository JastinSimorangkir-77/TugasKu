import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../providers/filter_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/interactive_ambient_background.dart';
import '../widgets/productivity_chart.dart';
import '../widgets/stat_header.dart';
import '../widgets/subject_filter_bar.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final tasks = ref.watch(filteredSortedTasksProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedSubject = ref.watch(selectedSubjectProvider);

    // Build section title based on active filter
    final String sectionTitle;
    if (selectedSubject != null) {
      sectionTitle = 'Tugas $selectedSubject';
    } else if (selectedCategory != 'Semua') {
      sectionTitle = 'Tugas ${selectedCategory == 'Produktif Kejuruan' ? 'Produktif' : 'Mapel Umum'}';
    } else {
      sectionTitle = 'Daftar Tugas Cerdas';
    }

    return InteractiveAmbientBackground(
      isDark: isDark,
      scrollController: _scrollController,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryEmerald,
                      AppColors.primaryEmeraldDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryEmerald.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                  children: const [
                    TextSpan(text: 'Tugas'),
                    TextSpan(
                      text: 'Ku',
                      style: TextStyle(color: AppColors.primaryEmerald),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.darkSurface : AppColors.lightSurface)
                    .withValues(alpha: isDark ? 0.85 : 0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primaryEmerald.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: AppColors.primaryEmerald,
                    size: 14,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'SMK Hebat',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primaryEmerald,
            onRefresh: () async {
              HapticFeedback.selectionClick();
              await Future.delayed(const Duration(milliseconds: 300));
            },
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // 1. Stat Header (Profile, Theme switch, Statistics counter)
                const SliverToBoxAdapter(
                  child: StatHeader(),
                ),

                // 2. Weekly Productivity Chart
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 18),
                    child: RepaintBoundary(
                      child: ProductivityChart(),
                    ),
                  ),
                ),

                // 3. Subject Horizontal Filters
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: SubjectFilterBar(),
                  ),
                ),

                // 4. Section Header: Smart Sorted Task List
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sectionTitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Prioritas: Mendesak > Sedang > Rendah',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 11,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: (isDark ? AppColors.darkSurface : AppColors.lightSurface)
                                .withValues(alpha: isDark ? 0.85 : 0.92),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                          ),
                          child: Text(
                            '${tasks.length} Tugas',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 5. Dynamic Task List or Empty State
                if (tasks.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateView(
                      currentFilter: selectedSubject ?? selectedCategory,
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final task = tasks[index];
                        return TaskCard(
                          task: task,
                          onEdit: () {
                            TaskFormSheet.show(context, taskToEdit: task);
                          },
                        );
                      },
                      childCount: tasks.length,
                    ),
                  ),

                // Bottom padding for FAB space
                const SliverToBoxAdapter(
                  child: SizedBox(height: 96),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [
                AppColors.primaryEmerald,
                AppColors.primaryEmeraldDark,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryEmerald.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            onPressed: () {
              HapticFeedback.lightImpact();
              TaskFormSheet.show(context);
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            icon: const Icon(Icons.add_rounded, size: 22, color: Colors.white),
            label: const Text(
              'Tambah Tugas',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

