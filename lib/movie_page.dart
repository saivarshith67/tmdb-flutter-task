import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'movie.dart';
import 'tmdb_dio.dart';

class MoviePage extends StatefulWidget {
  const MoviePage({super.key});

  @override
  State<MoviePage> createState() => _MoviePageState();
}

class _MoviePageState extends State<MoviePage> {
  final TextEditingController _controller = TextEditingController();
  List<Movie> movies = [];
  bool isLoading = false;

  late Dio dio;

  // 🔐 Put your TMDB Bearer Token here
  final String bearerToken =
      "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI2MTc2YTU1NjcxM2NkMTY0MjdlYzU2Yjg3NDYwMmQ3ZiIsIm5iZiI6MTc2ODcxNjQyNS4zMzMsInN1YiI6IjY5NmM3ODg5ZjI2NTNiOWY2MTY4OTkxMiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.COSTgIgqRk3Bp2g4JvAwwZPsCJS5QiMqIc-_ZVemu7I";

  @override
  void initState() {
    super.initState();
    dio = TmdbDio.createDio(bearerToken);
  }

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) return;

    setState(() => isLoading = true);

    try {
      final response = await dio.get(
        "/search/movie",
        queryParameters: {
          "query": query,
          "include_adult": false,
          "language": "en-US",
          "page": 1,
        },
      );

      final List results = response.data['results'];

      setState(() {
        movies = results.map((e) => Movie.fromJson(e)).toList();
        isLoading = false;
      });
    } on DioException catch (e) {
      setState(() => isLoading = false);
      debugPrint("Dio error: ${e.response?.data}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("DCS & GDG Flutter Task")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Search movie...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => searchMovies(_controller.text),
                ),
              ],
            ),

            const SizedBox(height: 20),

            if (isLoading) const CircularProgressIndicator(),

            if (!isLoading)
              Expanded(
                child: ListView.builder(
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🎞 Poster
                            if (movie.posterPath != null)
                              Image.network(
                                "https://image.tmdb.org/t/p/w200${movie.posterPath}",
                                width: 80,
                              )
                            else
                              Container(
                                width: 80,
                                height: 120,
                                color: Colors.grey,
                                child: const Icon(Icons.movie),
                              ),

                            const SizedBox(width: 12),

                            // 📝 Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movie.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    movie.overview,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text("⭐ ${movie.rating}"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
