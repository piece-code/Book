import 'package:flutter/material.dart';

import '../../data/model/book_data.dart';
import '../theme/colors.dart';

class BookRecentItem extends StatelessWidget {
  const BookRecentItem({super.key, required this.book, required this.onTap});
  final BookData book;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () { onTap(); },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 200,
        width: 160,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                book.imgUrl,
                width: 160,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      )
    );
  }
}
