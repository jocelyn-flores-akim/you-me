import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:you/themes/theme_provider.dart';

class ChatBuble extends StatelessWidget {
  final String message;
  final bool isCurrentUser;
  final String? attachmentUrl;
  final String? attachmentType;
  final String? attachmentName;
  const ChatBuble({
    super.key,
    required this.isCurrentUser,
    required this.message,
    this.attachmentUrl,
    this.attachmentType,
    this.attachmentName,
  });

  @override
  Widget build(BuildContext context) {
    // light vs dark for buble
    bool isDarkMode = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: isCurrentUser 
            ? (isDarkMode ?  Colors.green.shade600 : Colors.purple)
            : (isDarkMode ? const Color.fromARGB(255, 170, 23, 23) : Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 2.5, horizontal: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.isNotEmpty)
            Text(
              message,
              style: TextStyle(
                color: isCurrentUser
                    ? Colors.white
                    : (isDarkMode ? Colors.white : Colors.black),
              ),
            ),
          if (attachmentUrl != null && attachmentUrl!.isNotEmpty) ...
            [
              const SizedBox(height: 8),
              if (attachmentType == 'image')
                (attachmentUrl!.startsWith('http')
                    ? Image.network(attachmentUrl!, width: 150, height: 150, fit: BoxFit.cover)
                    : Image.file(File(attachmentUrl!), width: 150, height: 150, fit: BoxFit.cover))
              else if (attachmentType == 'video')
                Row(
                  children: [
                    const Icon(Icons.videocam, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        attachmentName ?? 'Video',
                        style: const TextStyle(color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              else if (attachmentType == 'audio')
                Row(
                  children: [
                    const Icon(Icons.audiotrack, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        attachmentName ?? 'Audio',
                        style: const TextStyle(color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    const Icon(Icons.insert_drive_file, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        attachmentName ?? 'File',
                        style: const TextStyle(color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
            ],
        ],
      ),
    );
  }
}