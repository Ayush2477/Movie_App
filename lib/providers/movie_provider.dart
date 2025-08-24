import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class MovieProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Movie> _movies = [];
  List<Movie> _popularMovies = [];
  List<Movie> _trendingMovies = [];
  List<Movie> _topTenMovies = [];
  List<Movie> _latestMovies = [];
  List<Movie> _latestTvShows = [];
  Movie? _selectedMovie;

  bool _isLoading = false;
  bool _isLoadingPopular = false;
  bool _isLoadingTrending = false;
  bool _isLoadingTopTen = false;
  bool _isLoadingLatestMovies = false;
  bool _isLoadingLatestTvShows = false;
  String? _error;

  String _searchQuery = '';
  int _currentPage = 1;
  bool _hasMorePages = true;

  // Getters
  List<Movie> get movies => _movies;
  List<Movie> get popularMovies => _popularMovies;
  List<Movie> get trendingMovies => _trendingMovies;
  List<Movie> get topTenMovies => _topTenMovies;
  List<Movie> get latestMovies => _latestMovies;
  List<Movie> get latestTvShows => _latestTvShows;
  Movie? get selectedMovie => _selectedMovie;
  bool get isLoading => _isLoading;
  bool get isLoadingPopular => _isLoadingPopular;
  bool get isLoadingTrending => _isLoadingTrending;
  bool get isLoadingTopTen => _isLoadingTopTen;
  bool get isLoadingLatestMovies => _isLoadingLatestMovies;
  bool get isLoadingLatestTvShows => _isLoadingLatestTvShows;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  bool get hasMorePages => _hasMorePages;

  // Search movies
  Future<void> searchMovies(String query, {bool loadMore = false}) async {
    if (query.isEmpty) return;

    if (!loadMore) {
      _currentPage = 1;
      _movies.clear();
      _hasMorePages = true;
    }

    if (!_hasMorePages) return;

    _isLoading = true;
    _error = null;
    _searchQuery = query;
    notifyListeners();

    try {
      final response = await _apiService.searchMovies(query, page: _currentPage);

      if (loadMore) {
        _movies.addAll(response.movies);
      } else {
        _movies = response.movies;
      }

      _hasMorePages = response.movies.isNotEmpty && _movies.length < response.totalResults;
      _currentPage++;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load popular movies
  Future<void> loadPopularMovies() async {
    _isLoadingPopular = true;
    notifyListeners();

    try {
      _popularMovies = await _apiService.getPopularMovies();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingPopular = false;
      notifyListeners();
    }
  }

  // Load trending movies
  Future<void> loadTrendingMovies() async {
    _isLoadingTrending = true;
    notifyListeners();

    try {
      _trendingMovies = await _apiService.getTrendingMovies();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingTrending = false;
      notifyListeners();
    }
  }

  // Load top 10 IMDb movies
  Future<void> loadTopTenMovies() async {
    _isLoadingTopTen = true;
    notifyListeners();

    try {
      _topTenMovies = await _apiService.getTopTenImdbMovies();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingTopTen = false;
      notifyListeners();
    }
  }

  Future<void> loadLatestMovies() async {
    _isLoadingLatestMovies = true;
    notifyListeners();

    try {
      _latestMovies = await _apiService.getLatestMovies();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingLatestMovies = false;
      notifyListeners();
    }
  }

  Future<void> loadLatestTvShows() async {
    _isLoadingLatestTvShows = true;
    notifyListeners();

    try {
      _latestTvShows = await _apiService.getLatestTvShows();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingLatestTvShows = false;
      notifyListeners();
    }
  }

  // Get movie details
  Future<void> getMovieDetails(String imdbId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedMovie = await _apiService.getMovieDetails(imdbId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear search
  void clearSearch() {
    _movies.clear();
    _searchQuery = '';
    _currentPage = 1;
    _hasMorePages = true;
    _error = null;
    notifyListeners();
  }

  // Load more movies
  Future<void> loadMoreMovies() async {
    if (_searchQuery.isNotEmpty && _hasMorePages && !_isLoading) {
      await searchMovies(_searchQuery, loadMore: true);
    }
  }
}
