import 'package:book/presentation/screen/library/bloc/library_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/colors.dart';
import '../../widget/book_mark_item.dart';
import '../../widget/book_recent_item.dart';
import '../now_playing/now_playing.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      LibraryBloc()
        ..add(Init()),
      child: BlocConsumer<LibraryBloc, LibraryState>(
          listener: (context, state) {
            if (state.toBook != null) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => NowPlayingPage(book: state.toBook!)));
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    height: 60,
                    alignment: Alignment.center,
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Library',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ]
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 20, vertical: 12),
                    child: Text(
                        'Recently Played',
                        style: TextStyle(
                          color: AppColors.onBackground,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        )
                    ),
                  ),
                  StreamBuilder(stream: state.recent, builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Container(
                          height: 100,
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            color: AppColors.primary,
                          )
                      );
                    }

                    final books = snapshot.data ?? [];

                    return books.isEmpty ?
                    Container(
                      height: 100,
                      alignment: Alignment.center,
                      child: Text(
                          'There is no recently played books',
                          style: TextStyle(
                            color: AppColors.onBackgroundVariant,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )
                      ),
                    ) : SizedBox(
                      height: 220,
                      child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            return BookRecentItem(
                              book: books[index],
                              onTap: () {context.read<LibraryBloc>().add(Book(books[index]));},
                            );
                          }
                      ),
                    );
                  }),
                  Padding(
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 20, vertical: 24),
                    child: Text(
                        'Bookmarks',
                        style: TextStyle(
                          color: AppColors.onBackground,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        )
                    ),
                  ),
                  StreamBuilder(stream: state.mark, builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Container(
                          height: 100,
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            color: AppColors.primary,
                          )
                      );
                    }

                    final books = snapshot.data ?? [];

                    return books.isEmpty ?
                    Container(
                      height: 100,
                      alignment: Alignment.center,
                      child: Text(
                          'There is no bookmarks yet',
                          style: TextStyle(
                            color: AppColors.onBackgroundVariant,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )
                      ),
                    ) : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        scrollDirection: Axis.vertical,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          return BookMarkItem(
                            book: books[index],
                            onTap: () {context.read<LibraryBloc>().add(Book(books[index]));},
                          );
                        }
                    );
                  }),
                ],
              ),
            );
          }
      ),
    );
  }
}