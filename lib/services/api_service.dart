import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  static const String _baseUrl = 'http://www.omdbapi.com/';
  static const String _apiKey = '92715ed7'; // Replace with your OMDb API key

  // Vidsrc base URL for streaming
  static const String _vidsrcBaseUrl = 'https://vidsrc.to/embed';

  Future<MovieSearchResponse> searchMovies(String query, {int page = 1, int? year, String? type}) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&s=$query&page=$page&y=$year${type != null ? '&type=$type' : ''}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return MovieSearchResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load movies: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Movie> getMovieDetails(String imdbId) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&i=$imdbId&plot=full');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['Response'] == 'True') {
          return Movie.fromJson(jsonData);
        } else {
          throw Exception(jsonData['Error'] ?? 'Movie not found');
        }
      } else {
        throw Exception('Failed to get movie details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Movie>> getPopularMovies() async {
    try {
      // Since OMDb doesn't have a "popular" endpoint, we'll search for some popular terms
      final popularTerms = ['Marvel', 'Batman', 'Star Wars', 'Harry Potter'];
      List<Movie> allMovies = [];

      for (String term in popularTerms) {
        final response = await searchMovies(term);
        allMovies.addAll(response.movies.take(5)); // Take first 5 from each search
      }

      return allMovies.take(20).toList(); // Return top 20
    } catch (e) {
      throw Exception('Failed to get popular movies: $e');
    }
  }

  Future<List<Movie>> getTrendingMovies() async {
    try {
      final response = await searchMovies('Action', page: 1);
      return response.movies.take(10).toList();
    } catch (e) {
      throw Exception('Failed to get trending movies: $e');
    }
  }

  String getStreamUrl(String imdbId, {String type = 'movie'}) {
    // Generate Vidsrc URL based on IMDb ID
    if (type == 'movie') {
      return '$_vidsrcBaseUrl/movie/$imdbId';
    } else {
      return '$_vidsrcBaseUrl/tv/$imdbId';
    }
  }

  // For direct video URL (if available)
  Future<String?> getDirectVideoUrl(String imdbId) async {
    try {
      // This is a placeholder - you would implement actual logic
      // to extract video URLs from Vidsrc or similar services
      final streamUrl = getStreamUrl(imdbId);

      // In a real implementation, you might need to:
      // 1. Make a request to the streaming service
      // 2. Parse the response to extract direct video URLs
      // 3. Handle different video qualities

      return streamUrl;
    } catch (e) {
      return null;
    }
  }

  // NEW METHOD: Fetch Top 10 IMDb Movies This Week
  Future<List<Movie>> getTopTenImdbMovies() async {
    try {
      final response = await searchMovies('', year: 2025);
      return response.movies.take(10).toList();
    } catch (e) {
      throw Exception('Failed to get trending movies: $e');
    }
  }

  // Example of how to use the modified method for "latest movies"
  /*Future<List<Movie>> getLatestMovies() async {
    // Search for an empty string and filter by the current year
    // This is a workaround, not an official OMDb feature
    final currentYear = DateTime.now().year;
    // final response = await searchMovies('', year: currentYear, type: 'movies');
    // return response.movies.take(10).toList();

    // final latestTerms = ['Marvel', 'Batman', 'Star Wars', 'Harry Potter'];
    // List<Movie> allMovies = [];
    //
    // for (String term in latestTerms) {
    //   final response = await searchMovies(term, year: currentYear, type: 'movies');
    //   allMovies.addAll(response.movies.take(5)); // Take first 5 from each search
    // }

    try {
      // Since OMDb doesn't have a "popular" endpoint, we'll search for some popular terms
      final popularTerms = ['Action', 'Adventure', 'Fantasy', 'Horror'];
      List<Movie> allMovies = [];

      for (String term in popularTerms) {
        final response = await searchMovies(term, year: currentYear, type: 'movie');
        allMovies.addAll(response.movies.take(5)); // Take first 5 from each search
      }

      return allMovies.take(20).toList(); // Return top 20
    } catch (e) {
      throw Exception('Failed to get popular movies: $e');
    }
  }*/


  Future<List<Movie>> getLatestMovies() async {
    // final currentYear = DateTime.now().year;
    final popularTerms = ['Action', 'Adventure', 'Fantasy', 'Horror'];
    List<Movie> filteredMovies = [];
    try {
      for (String term in popularTerms) {
        final response = await searchMovies(term);
        for (final summaryMovie in response.movies.take(5)) {
          // Fetch movie details to get the IMDb rating
          try {
            final detailedMovie = await getMovieDetails(summaryMovie.imdbID);
            // Parse the rating string to double (be careful of "N/A")
            final rating = double.tryParse(detailedMovie.imdbRating ?? '');
            if (rating != null && rating > 6.0) {
              filteredMovies.add(detailedMovie);
            }
          } catch (_) {
            // Handle movies not found or details fetch issue
            continue;
          }
        }
      }
      return filteredMovies.take(20).toList(); // Return top 20 (if you want to limit)
    } catch (e) {
      throw Exception('Failed to get movies with rating above 6: $e');
    }
  }


  // Example of how to use the modified method for "latest TV shows"
  Future<List<Movie>> getLatestTvShows() async {
    // Search for an empty string, filter by the current year, and set type to 'series'
    final currentYear = DateTime.now().year;
    final response = await searchMovies('', year: currentYear, type: 'series');
    return response.movies.take(10).toList();
  }

}
