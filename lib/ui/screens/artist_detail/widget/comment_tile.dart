import 'package:flutter/material.dart';
import '../../../../model/comment/comment.dart';

class CommentTile extends StatelessWidget {
  final Comment comment;

  const CommentTile({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.comment),
        title: Text(comment.text),
      ),
    );
  }
}