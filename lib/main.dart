import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Genre Browser',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MovieBrowsingScreen(),
    );
  }
}

// ==================== DATA MODEL ====================

/// Movie class representing a movie with its properties
class Movie {
  final String title;
  final int year;
  final List<String> genres;
  final String posterUrl;
  final double rating;

  const Movie({
    required this.title,
    required this.year,
    required this.genres,
    required this.posterUrl,
    required this.rating,
  });
}

// ==================== SAMPLE DATA ====================

/// Sample list of movies for demonstration
const List<Movie> sampleMovies = [
  Movie(
    title: 'The Dark Knight',
    year: 2008,
    genres: ['Action', 'Crime', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/darkknight/200/300',
    rating: 9.0,
  ),
  Movie(
    title: 'Inception',
    year: 2010,
    genres: ['Action', 'Sci-Fi', 'Thriller'],
    posterUrl: 'https://picsum.photos/seed/inception/200/300',
    rating: 8.8,
  ),
  Movie(
    title: 'The Shawshank Redemption',
    year: 1994,
    genres: ['Drama'],
    posterUrl: 'https://picsum.photos/seed/shawshank/200/300',
    rating: 9.3,
  ),
  Movie(
    title: 'Pulp Fiction',
    year: 1994,
    genres: ['Crime', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/pulpfiction/200/300',
    rating: 8.9,
  ),
  Movie(
    title: 'Interstellar',
    year: 2014,
    genres: ['Adventure', 'Drama', 'Sci-Fi'],
    posterUrl: 'https://picsum.photos/seed/interstellar/200/300',
    rating: 8.6,
  ),
  Movie(
    title: 'The Matrix',
    year: 1999,
    genres: ['Action', 'Sci-Fi'],
    posterUrl: 'https://picsum.photos/seed/matrix/200/300',
    rating: 8.7,
  ),
];

/// All available genres extracted from movies
const List<String> allGenres = [
  'Action',
  'Adventure',
  'Crime',
  'Drama',
  'Sci-Fi',
  'Thriller',
];

// ==================== SORT OPTIONS ====================

/// Enum for sort options
enum SortOption {
  aToZ('A–Z'),
  zToA('Z–A'),
  year('Year'),
  rating('Rating');

  final String label;
  const SortOption(this.label);
}

// ==================== MAIN SCREEN ====================

class MovieBrowsingScreen extends StatefulWidget {
  const MovieBrowsingScreen({super.key});

  @override
  State<MovieBrowsingScreen> createState() => _MovieBrowsingScreenState();
}

class _MovieBrowsingScreenState extends State<MovieBrowsingScreen> {
  // Search text controller
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Selected genres for filtering
  final Set<String> _selectedGenres = {};

  // Current sort option
  SortOption _currentSort = SortOption.aToZ;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==================== FILTER & SORT LOGIC ====================

  /// Filters and sorts movies based on current criteria
  /// Does NOT mutate the original list
  List<Movie> get _filteredAndSortedMovies {
    // Step 1: Filter by search text (case-insensitive)
    List<Movie> result = sampleMovies.where((movie) {
      return movie.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    // Step 2: Filter by selected genres (if any selected)
    if (_selectedGenres.isNotEmpty) {
      result = result.where((movie) {
        // Show movie if it contains ANY of the selected genres
        return movie.genres.any((genre) => _selectedGenres.contains(genre));
      }).toList();
    }

    // Step 3: Apply sorting
    switch (_currentSort) {
      case SortOption.aToZ:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortOption.zToA:
        result.sort((a, b) => b.title.compareTo(a.title));
        break;
      case SortOption.year:
        result.sort((a, b) => b.year.compareTo(a.year)); // Newest first
        break;
      case SortOption.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating)); // Highest first
        break;
    }

    return result;
  }

  /// Toggles a genre selection
  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  /// Updates search query
  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  /// Updates sort option
  void _onSortChanged(SortOption? option) {
    if (option != null) {
      setState(() {
        _currentSort = option;
      });
    }
  }

  // ==================== BUILD METHOD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heading
              const Text(
                'Find a Movie',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Search bar
              _buildSearchBar(),
              const SizedBox(height: 16),

              // Genre filter chips
              _buildGenreChips(),
              const SizedBox(height: 16),

              // Sort dropdown
              _buildSortDropdown(),
              const SizedBox(height: 16),

              // Movie list with responsive layout
              Expanded(
                child: _buildMovieList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== UI COMPONENTS ====================

  /// Builds the search bar widget
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search movies by title...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
    );
  }

  /// Builds the genre filter chips using Wrap for auto-wrapping
  Widget _buildGenreChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Genres:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, // Horizontal spacing between chips
          runSpacing: 8, // Vertical spacing between rows
          children: allGenres.map((genre) {
            final isSelected = _selectedGenres.contains(genre);
            return FilterChip(
              label: Text(genre),
              selected: isSelected,
              onSelected: (_) => _toggleGenre(genre),
              selectedColor: Colors.deepPurple.shade100,
              checkmarkColor: Colors.deepPurple,
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Builds the sort dropdown widget
  Widget _buildSortDropdown() {
    return Row(
      children: [
        const Text(
          'Sort by:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        DropdownButton<SortOption>(
          value: _currentSort,
          onChanged: _onSortChanged,
          items: SortOption.values.map((option) {
            return DropdownMenuItem(
              value: option,
              child: Text(option.label),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Builds the responsive movie list using LayoutBuilder
  Widget _buildMovieList() {
    final movies = _filteredAndSortedMovies;

    // Show message if no movies match filters
    if (movies.isEmpty) {
      return const Center(
        child: Text(
          'No movies found matching your criteria.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // Use LayoutBuilder for responsive layout
    return LayoutBuilder(
      builder: (context, constraints) {
        // Breakpoint: width >= 800px uses grid, otherwise list
        if (constraints.maxWidth >= 800) {
          // Grid layout for wider screens (2 columns)
          return GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: movies.map((movie) => _buildMovieCard(movie)).toList(),
          );
        } else {
          // List layout for narrower screens (single column)
          return ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMovieCard(movies[index]),
              );
            },
          );
        }
      },
    );
  }

  /// Builds a single movie card widget
  Widget _buildMovieCard(Movie movie) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Movie poster image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                movie.posterUrl,
                width: 80,
                height: 120,
                fit: BoxFit.cover,
                // Placeholder while loading
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: 80,
                    height: 120,
                    color: Colors.grey.shade300,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                },
                // Error placeholder
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 120,
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.movie,
                      size: 40,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),

            // Movie details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    movie.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Year
                  Text(
                    'Year: ${movie.year}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Rating
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Genres
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: movie.genres.map((genre) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          genre,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.deepPurple.shade700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
