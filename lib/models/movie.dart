class Movie {
  final String title;
  final String year;
  final String imdbID;
  final String type;
  final String poster;
  final String? plot;
  final String? director;
  final String? actors;
  final String? genre;
  final String? runtime;
  final String? imdbRating;
  final String? released;

  Movie({
    required this.title,
    required this.year,
    required this.imdbID,
    required this.type,
    required this.poster,
    this.plot,
    this.director,
    this.actors,
    this.genre,
    this.runtime,
    this.imdbRating,
    this.released,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      title: json['Title'] ?? 'Unknown Title',
      year: json['Year'] ?? 'Unknown Year',
      imdbID: json['imdbID'] ?? '',
      type: json['Type'] ?? 'movie',
      poster: json['Poster'] ?? 'https://via.placeholder.com/300x450',
      plot: json['Plot'],
      director: json['Director'],
      actors: json['Actors'],
      genre: json['Genre'],
      runtime: json['Runtime'],
      imdbRating: json['imdbRating'],
      released: json['Released'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Title': title,
      'Year': year,
      'imdbID': imdbID,
      'Type': type,
      'Poster': poster,
      'Plot': plot,
      'Director': director,
      'Actors': actors,
      'Genre': genre,
      'Runtime': runtime,
      'imdbRating': imdbRating,
      'Released': released,
    };
  }
}

class MovieSearchResponse {
  final List<Movie> movies;
  final int totalResults;
  final bool response;

  MovieSearchResponse({
    required this.movies,
    required this.totalResults,
    required this.response,
  });

  factory MovieSearchResponse.fromJson(Map<String, dynamic> json) {
    return MovieSearchResponse(
      movies: json['Search'] != null
          ? (json['Search'] as List)
          .map((movieJson) => Movie.fromJson(movieJson))
          .toList()
          : [],
      totalResults: int.tryParse(json['totalResults'] ?? '0') ?? 0,
      response: json['Response'] == 'True',
    );
  }
}
