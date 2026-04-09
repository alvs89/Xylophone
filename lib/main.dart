/*
 * NAME: Alvin J. Guillermo
 * PROGRAM & SECTION: BSCS / CS32S3
 * COURSE: TE 010A - Human Computer Interaction
 * PROFESSOR: Ms. Elizzette Joy Mationg
 * LABORATORY ACTIVITY NAME: Laboratory Activity 5.1 Xylophone App
 * DESCRIPTION: This laboratory activity focuses on developing an interactive mobile 
 * Xylophone application using Flutter and Dart. It demonstrates key Human-Computer 
 * Interaction (HCI) principles by integrating external audio assets for auditory feedback, 
 * utilizing state management for touch-responsive visual animations, and constructing 
 * a modern, aesthetically enhanced graphical user interface (GUI).
 */

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

/// Helper function to apply exact opacity to a specific Color object.
/// This calculates the RGBA values to ensure smooth color gradients across the UI.
Color _rgba(Color color, double opacity) {
  final int red = (color.r * 255.0).round() & 0xff;
  final int green = (color.g * 255.0).round() & 0xff;
  final int blue = (color.b * 255.0).round() & 0xff;

  return Color.fromRGBO(red, green, blue, opacity);
}

void main() {
  // Entry point of the application
  runApp(const XylophoneApp());
}

/// The root widget of the application.
/// Sets up the overarching theme, turning off the debug banner and defining
/// a custom dark-mode color scheme for a sleek interface.
class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Xylophone',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF102542),
          brightness: Brightness.dark,
        ),
      ),
      home: const XylophonePage(),
    );
  }
}

/// A StatefulWidget is used here because the UI needs to dynamically update
/// (animate the keys) whenever a user taps a note.
class XylophonePage extends StatefulWidget {
  const XylophonePage({super.key});

  @override
  State<XylophonePage> createState() => _XylophonePageState();
}

class _XylophonePageState extends State<XylophonePage> {
  // Instantiates the audio player responsible for outputting sound.
  final AudioPlayer _player = AudioPlayer();

  // Tracks which key is currently being pressed to trigger the visual shrink/glow animation.
  int? _pressedIndex;

  // A constant list mapping all the xylophone notes to their respective labels,
  // musical details, audio files, colors, and relative widths for a staggered look.
  final List<_XylophoneNote> _notes = const [
    _XylophoneNote(
      label: 'Do',
      detail: 'C',
      assetPath: 'notes/note1.wav',
      color: Color(0xFFFF6B6B), // Red
      widthFactor: 1.0, // Full width
    ),
    _XylophoneNote(
      label: 'Re',
      detail: 'D',
      assetPath: 'notes/note2.wav',
      color: Color(0xFFFF8E3C), // Orange
      widthFactor: 0.96,
    ),
    _XylophoneNote(
      label: 'Mi',
      detail: 'E',
      assetPath: 'notes/note3.wav',
      color: Color(0xFFF9C74F), // Yellow
      widthFactor: 0.92,
    ),
    _XylophoneNote(
      label: 'Fa',
      detail: 'F',
      assetPath: 'notes/note4.wav',
      color: Color(0xFF90BE6D), // Light Green
      widthFactor: 0.88,
    ),
    _XylophoneNote(
      label: 'Sol',
      detail: 'G',
      assetPath: 'notes/note5.wav',
      color: Color(0xFF43AA8B), // Teal
      widthFactor: 0.84,
    ),
    _XylophoneNote(
      label: 'La',
      detail: 'A',
      assetPath: 'notes/note6.wav',
      color: Color(0xFF4D96FF), // Blue
      widthFactor: 0.80,
    ),
    _XylophoneNote(
      label: 'Ti',
      detail: 'B',
      assetPath: 'notes/note7.wav',
      color: Color(0xFF8E7DFF), // Purple
      widthFactor: 0.76, // Shortest width
    ),
  ];

  /// Asynchronously loads and plays the audio file from the assets folder.
  Future<void> _playNote(String assetPath) async {
    await _player.play(AssetSource(assetPath));
  }

  /// Handles the complex interaction of tapping a note.
  /// It updates the state to show the key as "pressed", plays the sound,
  /// and sets a timer to release the visual press state after 140ms.
  void _handleNoteTap(int index) {
    setState(() {
      _pressedIndex = index;
    });

    _playNote(_notes[index].assetPath);

    // Creates the brief visual "bounce" effect by resetting the pressed state
    Future.delayed(const Duration(milliseconds: 140), () {
      if (!mounted) {
        return; // Prevents memory leaks if the widget is closed mid-tap
      }

      if (_pressedIndex == index) {
        setState(() {
          _pressedIndex = null;
        });
      }
    });
  }

  @override
  void dispose() {
    // Crucial for performance: Disposes of the audio player when the app closes
    // to free up device resources.
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Main background gradient defining the dark, premium aesthetic
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF07111F), Color(0xFF102542), Color(0xFF1B4B66)],
          ),
        ),
        child: Stack(
          children: [
            // Decorative background glowing orb (Top Right)
            const Positioned(
              top: -70,
              right: -40,
              child: _GlowOrb(color: Color(0x33FF8E3C), size: 180),
            ),
            // Decorative background glowing orb (Bottom Left)
            const Positioned(
              bottom: -80,
              left: -50,
              child: _GlowOrb(color: Color(0x334D96FF), size: 220),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  // Keeps the UI from stretching too wide on tablets or larger screens
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // The title and description header section
                        _HeaderCard(noteCount: _notes.length),
                        const SizedBox(height: 14),
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                // The main interactive section housing the xylophone keys
                                child: _InstrumentPanel(
                                  notes: _notes,
                                  pressedIndex: _pressedIndex,
                                  onTapNote: _handleNoteTap,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Footer with student and section details
                              Padding(
                                padding: const EdgeInsets.only(bottom: 0),
                                child: Text(
                                  'Alvin J. Guillermo | BSCS / CS32S3',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: Colors.white38,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0.2,
                                        fontStyle: FontStyle.italic,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A stateless widget that displays the title, description, and an icon.
/// Built with glassmorphism effects (semi-transparent backgrounds with borders).
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.noteCount});

  final int noteCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.10), // Glass effect
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.14)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Custom gradient icon container
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD166), Color(0xFFFF6B6B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(255, 107, 107, 0.35),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.music_note_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xylophone Studio',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Turn your screen into an instrument! Tap the bars and let the music play.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The container that holds all the playable xylophone keys.
class _InstrumentPanel extends StatelessWidget {
  const _InstrumentPanel({
    required this.notes,
    required this.pressedIndex,
    required this.onTapNote,
  });

  final List<_XylophoneNote> notes;
  final int? pressedIndex;
  final ValueChanged<int> onTapNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color.fromRGBO(255, 255, 255, 0.08),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.24),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sub-header showing "Playable Notes" and a dynamic badge counter
          Row(
            children: [
              Text(
                'Playable Notes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 0.12),
                  borderRadius: BorderRadius.circular(999), // Pill shape
                  border: Border.all(
                    color: const Color.fromRGBO(255, 255, 255, 0.10),
                  ),
                ),
                child: Text(
                  '${notes.length} notes',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Dynamically generating the list of xylophone bars
          Expanded(
            child: Column(
              children: List.generate(notes.length, (index) {
                // Reversing index so highest note (shortest bar) is at the top or bottom as needed
                final int noteIndex = notes.length - 1 - index;
                final note = notes[noteIndex];
                final isPressed = pressedIndex == noteIndex;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: _XylophoneKey(
                      note: note,
                      isPressed: isPressed,
                      onTap: () => onTapNote(noteIndex),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single interactive xylophone key that handles its own animations.
class _XylophoneKey extends StatelessWidget {
  const _XylophoneKey({
    required this.note,
    required this.isPressed,
    required this.onTap,
  });

  final _XylophoneNote note;
  final bool isPressed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder provides the parent constraints so we can calculate exact widths
    return LayoutBuilder(
      builder: (context, constraints) {
        // Multiplies max width by the staggered factor (e.g., 1.0, 0.96)
        final double barWidth = constraints.maxWidth * note.widthFactor;
        final double barHeight = constraints.maxHeight;

        return GestureDetector(
          // Ensures taps are registered even on the transparent parts of the widget bounds
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          // AnimatedScale provides the "shrinking" bounce effect when tapped
          child: AnimatedScale(
            scale: isPressed ? 0.97 : 1,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: barWidth,
                height: barHeight,
                // AnimatedContainer handles the color/shadow changes upon tap
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _rgba(note.color, isPressed ? 0.85 : 1),
                        _rgba(note.color, isPressed ? 0.68 : 0.92),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.zero,
                    boxShadow: [
                      BoxShadow(
                        color: _rgba(note.color, isPressed ? 0.25 : 0.42),
                        blurRadius: isPressed ? 10 : 18,
                        spreadRadius: isPressed ? 0 : 1,
                        offset: Offset(
                          0,
                          isPressed ? 5 : 10,
                        ), // Shadow drops when pressed
                      ),
                    ],
                  ),
                  child: ClipRect(
                    child: Stack(
                      children: [
                        // Simulates a metallic reflection/highlight on the top edge of the bar
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color.fromRGBO(255, 255, 255, 0.18),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        // Left mounting screw/peg
                        Positioned(
                          left: 14,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _NoteCircle(isPressed: isPressed),
                          ),
                        ),
                        // Right mounting screw/peg
                        Positioned(
                          right: 14,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _NoteCircle(isPressed: isPressed),
                          ),
                        ),
                        // The text labels for the note (e.g., Do / C)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 56),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    note.label,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    note.detail,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color.fromRGBO(
                                        255,
                                        255,
                                        255,
                                        0.82,
                                      ),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A visual representation of the metallic pegs/screws holding the xylophone bars.
/// Also animates its opacity and shadow slightly when the bar is pressed.
class _NoteCircle extends StatelessWidget {
  const _NoteCircle({required this.isPressed});

  final bool isPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.fromRGBO(255, 255, 255, isPressed ? 0.98 : 0.92),
        border: Border.all(
          color: Color.fromRGBO(255, 255, 255, isPressed ? 0.55 : 0.42),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(255, 255, 255, isPressed ? 0.30 : 0.18),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
    );
  }
}

/// A purely decorative widget used to create soft, glowing ambient lights
/// in the background of the app.
class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 60, spreadRadius: 14)],
      ),
    );
  }
}

/// A data model representing the properties of a single xylophone note.
class _XylophoneNote {
  const _XylophoneNote({
    required this.label, // The main text (e.g., 'Do')
    required this.detail, // The sub-text/chord (e.g., 'C')
    required this.assetPath, // The path to the specific audio file
    required this.color, // The primary color of the bar
    required this.widthFactor, // Used to create the staggered/pyramid shape of the keys
  });

  final String label;
  final String detail;
  final String assetPath;
  final Color color;
  final double widthFactor;
}
