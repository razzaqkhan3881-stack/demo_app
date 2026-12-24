import 'package:flutter/material.dart';

class ChessBoard extends StatelessWidget {
  const ChessBoard({super.key});

  static const _lightSquare = Color(0xFFF0D9B5);
  static const _darkSquare = Color(0xFF779556);
  static const _files = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
  static const _blackBackRank = ['♜', '♞', '♝', '♛', '♚', '♝', '♞', '♜'];
  static const _whiteBackRank = ['♖', '♘', '♗', '♕', '♔', '♗', '♘', '♖'];

  String? _pieceAt(int row, int column) {
    if (row == 0) return _blackBackRank[column];
    if (row == 1) return '♟';
    if (row == 6) return '♙';
    if (row == 7) return _whiteBackRank[column];
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F2),
      appBar: AppBar(
        title: const Text(
          'Chess Board',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF354D32),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = (constraints.maxWidth - 40).clamp(0.0, 520.0);
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Center(
                child: SizedBox(
                  width: boardSize,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Color(0xFFEAF1E3),
                              child: Icon(
                                Icons.grid_4x4_rounded,
                                color: Color(0xFF49683D),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Classic starting position',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'White pieces at the bottom',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF354D32),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: 64,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 8,
                                ),
                            itemBuilder: (context, index) {
                              final row = index ~/ 8;
                              final column = index % 8;
                              final isLight = (row + column).isEven;
                              final piece = _pieceAt(row, column);
                              final isWhitePiece = row >= 6;

                              return Container(
                                color: isLight ? _lightSquare : _darkSquare,
                                alignment: Alignment.center,
                                child: piece == null
                                    ? null
                                    : FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          piece,
                                          style: TextStyle(
                                            fontSize: boardSize / 9,
                                            height: 1,
                                            color: isWhitePiece
                                                ? const Color(0xFFFFFEF7)
                                                : const Color(0xFF20251D),
                                            shadows: [
                                              Shadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.35,
                                                ),
                                                blurRadius: 2,
                                                offset: const Offset(1, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: _files
                            .map(
                              (file) => Expanded(
                                child: Text(
                                  file,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'A classic chessboard ready for play',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
