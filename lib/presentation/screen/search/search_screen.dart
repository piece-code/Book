import 'package:book/presentation/screen/now_playing/now_playing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/colors.dart';
import 'bloc/search_bloc.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchBloc()..add(Init()),
      child: Builder(
          builder: (context) {
            return BlocListener<SearchBloc, SearchState>(
              listener: (context, state) {
                if (state.toBook != null) {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => NowPlayingPage(book: state.toBook!)));
                }
                if (state.query != null) {
                  _controller.text = state.query!;
                }
              },
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Search field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: _controller,
                          onChanged: (value) {
                            context.read<SearchBloc>().add(OnChanged(value));
                          },
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 16,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'search books',
                            hintStyle: TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 16,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        )
                    ),
                  ),

                  const SizedBox(height: 14),

                  BlocBuilder<SearchBloc, SearchState>(builder: (context, state) {
                    if (_controller.text.isEmpty) {
                      if (state.history.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 64),
                          child: Text('No search history',
                            style: TextStyle(
                              color: AppColors.onBackgroundVariant,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      } else {
                        return ListView.builder(
                            shrinkWrap: true,
                            itemCount: state.history.length,
                            itemBuilder: (context, index) {
                              final item = state.history[index];
                              return InkWell(
                                onTap: (){
                                  _controller.text = item;
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        color: Color(0xFF858585),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 17),

                                      Expanded(
                                        child: Text(
                                          item,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            color: Color(0xFF555555),
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),

                                      const Icon(
                                        Icons.north_west,
                                        color: Color(0xFF858585),
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                        );
                      }
                    } else {
                      if (state.books.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 64),
                          child: Text('No books found',
                            style: TextStyle(
                              color: AppColors.onBackgroundVariant,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      } else {
                        return ListView.builder(
                            shrinkWrap: true,
                            itemCount: state.books.length,
                            itemBuilder: (context, index) {
                              return _highlightText(
                                text: state.books[index].name,
                                query: _controller.text,
                                onTap: () {
                                  context.read<SearchBloc>().add(Book(state.books[index], _controller.text));
                                },
                              );
                            }
                        );
                      }
                    }
                  }),
                ],
              ),
            );
          }
      ),
    );
  }

  Widget _highlightText({
    required String text,
    required String query,
    required Function() onTap,
  }) {
    if (query.isEmpty) {
      return Text(text);
    }

    final index = text.toLowerCase().indexOf(query.toLowerCase());

    if (index == -1) {
      return Text(text);
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 50,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
            ),
            children: [
              TextSpan(text: text.substring(0, index)),

              TextSpan(
                text: text.substring(index, index + query.length),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),

              TextSpan(text: text.substring(index + query.length)),
            ],
          ),
        ),
      ),
    );
  }
}
