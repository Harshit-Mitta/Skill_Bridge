import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_model.dart';
import '../widgets/skill_card.dart';
import 'home_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final List<String> popularSkills = [
    'Flutter', 'Python', 'React', 'DSA',
    'UI/UX', 'Machine Learning', 'Node.js', 'Figma',
  ];

  @override
  void initState() {
    super.initState();
    // Load top teachers when screen opens
    context.read<HomeBloc>().add(LoadTopTeachersEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SkillBridge'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search skills (e.g. Flutter, Python)',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () {
                      if (_searchController.text.isNotEmpty) {
                        context.read<HomeBloc>().add(
                          SearchTeachersEvent(_searchController.text.trim()),
                        );
                      }
                    },
                  ),
                ),
                onSubmitted: (value) {
                  context.read<HomeBloc>().add(SearchTeachersEvent(value));
                },
              ),
            ),
          ),

          // Popular skill chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: popularSkills.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(popularSkills[index]),
                      onSelected: (_) {
                        context.read<HomeBloc>().add(
                          SearchTeachersEvent(popularSkills[index]),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Section title
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Top teachers',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Teacher list — BlocBuilder rebuilds when HomeBloc emits new state
          BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              if (state is HomeLoadingState) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is HomeErrorState) {
                return SliverFillRemaining(
                  child: Center(child: Text(state.message)),
                );
              }
              if (state is HomeLoadedState) {
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => SkillCard(
                      user: state.teachers[index],
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/profile',
                        arguments: state.teachers[index],
                      ),
                    ),
                    childCount: state.teachers.length,
                  ),
                );
              }
              return const SliverToBoxAdapter();
            },
          ),
        ],
      ),
    );
  }
}