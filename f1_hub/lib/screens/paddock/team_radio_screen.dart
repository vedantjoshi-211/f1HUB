// =============================================================================
// BOX BOX — Team Radio Custom Message Generator Screen
// =============================================================================
// Renders an F1 TV style team radio broadcast overlay card.
// Updates concurrently as the user types and changes drivers.
// =============================================================================

import 'dart:async';

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';

class TeamRadioScreen extends StatefulWidget {
  const TeamRadioScreen({super.key});

  @override
  State<TeamRadioScreen> createState() => _TeamRadioScreenState();
}

class _TeamRadioScreenState extends State<TeamRadioScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _msgController = TextEditingController();
  final TextEditingController _customNameController = TextEditingController();
  final TextEditingController _customTeamNameController = TextEditingController();
  final GlobalKey _repaintKey = GlobalKey();
  
  String _selectedCustomColorKey = 'RED';
  String _customTeamName = 'MY TEAM';
  
  final Map<String, Color> _customTeamColors = {
    'RED': const Color(0xFFE8002D),
    'ORANGE': const Color(0xFFFF8000),
    'YELLOW': const Color(0xFFFFD500),
    'GREEN': const Color(0xFF00B050),
    'TEAL': const Color(0xFF00D2BE),
    'BLUE': const Color(0xFF0070C0),
    'PURPLE': const Color(0xFF7030A0),
    'PINK': const Color(0xFFFF33CC),
    'WHITE': Colors.white,
  };
  
  String _selectedDriver = 'VER';
  String _selectedTeam = 'RED BULL';
  String _message = 'SIMPLY LOVELY.';
  String _driverName = 'MAX VERSTAPPEN';
  String _driverSurname = 'VERSTAPPEN';

  bool _isPlaying = false;
  bool _isSharing = false;
  bool _isCompiling = false;
  int _compilingProgress = 0;
  String _compilingTitle = '';
  late AnimationController _waveController;
  Timer? _stopTimer;

  // 2026/2027 F1 Roster mapping provided by the user
  final Map<String, Map<String, dynamic>> _driversMap = {
    // Mercedes
    'RUS': {'surname': 'RUSSELL', 'fullname': 'GEORGE RUSSELL', 'team': 'MERCEDES', 'number': '63'},
    'ANT': {'surname': 'ANTONELLI', 'fullname': 'KIMI ANTONELLI', 'team': 'MERCEDES', 'number': '12'},
    // Ferrari
    'LEC': {'surname': 'LECLERC', 'fullname': 'CHARLES LECLERC', 'team': 'FERRARI', 'number': '16'},
    'HAM': {'surname': 'HAMILTON', 'fullname': 'LEWIS HAMILTON', 'team': 'FERRARI', 'number': '44'},
    // McLaren
    'NOR': {'surname': 'NORRIS', 'fullname': 'LANDO NORRIS', 'team': 'MCLAREN', 'number': '4'},
    'PIA': {'surname': 'PIASTRI', 'fullname': 'OSCAR PIASTRI', 'team': 'MCLAREN', 'number': '81'},
    // Red Bull
    'VER': {'surname': 'VERSTAPPEN', 'fullname': 'MAX VERSTAPPEN', 'team': 'RED BULL', 'number': '1'},
    'HAD': {'surname': 'HADJAR', 'fullname': 'ISACK HADJAR', 'team': 'RED BULL', 'number': '6'},
    // Racing Bulls
    'LAW': {'surname': 'LAWSON', 'fullname': 'LIAM LAWSON', 'team': 'RACING BULLS', 'number': '30'},
    'LIN': {'surname': 'LINDBLAD', 'fullname': 'ARVID LINDBLAD', 'team': 'RACING BULLS', 'number': '15'},
    // Williams
    'SAI': {'surname': 'SAINZ', 'fullname': 'CARLOS SAINZ', 'team': 'WILLIAMS', 'number': '55'},
    'ALB': {'surname': 'ALBON', 'fullname': 'ALEXANDER ALBON', 'team': 'WILLIAMS', 'number': '23'},
    // Aston Martin
    'ALO': {'surname': 'ALONSO', 'fullname': 'FERNANDO ALONSO', 'team': 'ASTON MARTIN', 'number': '14'},
    'STR': {'surname': 'STRALL', 'fullname': 'LANCE STROLL', 'team': 'ASTON MARTIN', 'number': '18'},
    // Alpine
    'GAS': {'surname': 'GASLY', 'fullname': 'PIERRE GASLY', 'team': 'ALPINE', 'number': '10'},
    'COL': {'surname': 'COLAPINTO', 'fullname': 'FRANCO COLAPINTO', 'team': 'ALPINE', 'number': '43'},
    // Audi
    'HUL': {'surname': 'HULKENBERG', 'fullname': 'NICO HULKENBERG', 'team': 'AUDI', 'number': '27'},
    'BOR': {'surname': 'BORTOLETO', 'fullname': 'GABRIEL BORTOLETO', 'team': 'AUDI', 'number': '5'},
    // Haas
    'OCO': {'surname': 'OCON', 'fullname': 'ESTEBAN OCON', 'team': 'HAAS', 'number': '31'},
    'BEA': {'surname': 'BEARMAN', 'fullname': 'OLIVER BEARMAN', 'team': 'HAAS', 'number': '87'},
    // Cadillac
    'PER': {'surname': 'PEREZ', 'fullname': 'SERGIO PEREZ', 'team': 'CADILLAC', 'number': '11'},
    'BOT': {'surname': 'BOTTAS', 'fullname': 'VALTTERI BOTTAS', 'team': 'CADILLAC', 'number': '77'},
    // Custom
    'CUSTOM': {'surname': 'DRIVER', 'fullname': 'CUSTOM DRIVER', 'team': 'CUSTOM', 'number': '99'},
  };

  // Accurate team color mappings
  final Map<String, Color> _teamColors = {
    'MERCEDES': const Color(0xFF00D2BE),
    'FERRARI': const Color(0xFFE8002D),
    'MCLAREN': const Color(0xFFFF8000),
    'RED BULL': const Color(0xFF1E41FF),
    'RACING BULLS': const Color(0xFF6692FF),
    'WILLIAMS': const Color(0xFF005AFF),
    'ASTON MARTIN': const Color(0xFF006F62),
    'ALPINE': const Color(0xFF0090FF),
    'AUDI': const Color(0xFFC40028),
    'HAAS': const Color(0xFFE10600), // Red Accent color
    'CADILLAC': const Color(0xFF003A70),
    'CUSTOM': AppColors.f1Red,
  };

  // Cloudinary official logo urls
  final Map<String, String> _teamLogosMap = {
    'MERCEDES': 'https://res.cloudinary.com/vx2yuyap/image/upload/mercedes.png',
    'FERRARI': 'https://res.cloudinary.com/vx2yuyap/image/upload/ferrari.png',
    'MCLAREN': 'https://res.cloudinary.com/vx2yuyap/image/upload/mclaren.png',
    'RED BULL': 'https://res.cloudinary.com/vx2yuyap/image/upload/redbull.png',
    'RACING BULLS': 'https://res.cloudinary.com/vx2yuyap/image/upload/racing_bulls.png',
    'WILLIAMS': 'https://res.cloudinary.com/vx2yuyap/image/upload/williams.png',
    'ASTON MARTIN': 'https://res.cloudinary.com/vx2yuyap/image/upload/Aston-Martin.png',
    'ALPINE': 'https://res.cloudinary.com/vx2yuyap/image/upload/alpine.png',
    'AUDI': 'https://res.cloudinary.com/vx2yuyap/image/upload/audi.png',
    'HAAS': 'https://res.cloudinary.com/vx2yuyap/image/upload/haas.png',
    'CADILLAC': 'https://res.cloudinary.com/vx2yuyap/image/upload/cadilac.png',
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-cache Cloudinary logos to avoid rendering glitches on RepaintBoundary capture
    for (final url in _teamLogosMap.values) {
      precacheImage(NetworkImage(url), context);
    }
  }

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
    
    _msgController.text = _message;
    // Note: _message is already initialised as 'SIMPLY LOVELY.' above
    _customTeamNameController.text = _customTeamName;

    // Listeners to trigger concurrent updates inside the card as the user types
    _msgController.addListener(_syncMessageText);
    _customNameController.addListener(_syncCustomDriverName);
    _customTeamNameController.addListener(_syncCustomTeamName);
  }

  @override
  void dispose() {
    _msgController.removeListener(_syncMessageText);
    _customNameController.removeListener(_syncCustomDriverName);
    _customTeamNameController.removeListener(_syncCustomTeamName);
    _msgController.dispose();
    _customNameController.dispose();
    _customTeamNameController.dispose();
    _waveController.dispose();
    _stopTimer?.cancel();
    super.dispose();
  }

  void _syncMessageText() {
    setState(() {
      _message = _msgController.text.trim();
    });
  }

  void _syncCustomDriverName() {
    if (_selectedDriver == 'CUSTOM') {
      setState(() {
        final rawName = _customNameController.text.trim().toUpperCase();
        _driverName = rawName.isEmpty ? 'CUSTOM DRIVER' : rawName;
        final parts = _driverName.split(' ');
        _driverSurname = parts.last;
      });
    }
  }

  void _syncCustomTeamName() {
    if (_selectedDriver == 'CUSTOM' && _selectedTeam == 'CUSTOM') {
      setState(() {
        final rawTeam = _customTeamNameController.text.trim().toUpperCase();
        _customTeamName = rawTeam.isEmpty ? 'MY TEAM' : rawTeam;
      });
    }
  }

  String _getTeamMonogram(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (name.length >= 2) {
      return name.substring(0, 2).toUpperCase();
    }
    return name.toUpperCase();
  }

  void _triggerRadio() {
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.click);

    setState(() {
      _isPlaying = true;
    });

    _stopTimer?.cancel();
    _stopTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  /// Capture a single PNG frame. Must be called from the UI thread.
  Future<Uint8List?> _captureFrame({double pixelRatio = 2.0}) async {
    // Wait for the current frame to fully paint before capturing
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  /// Captures [frameCount] frames of the waveform animation and encodes a GIF.
  Future<Uint8List?> _buildAnimatedGif(int frameCount) async {
    final List<Uint8List> frames = [];

    // Force the waveform to animate during capture
    final wasPlaying = _isPlaying;
    setState(() => _isPlaying = true);

    for (int i = 0; i < frameCount; i++) {
      // Set wave to this frame position
      _waveController.value = i / frameCount;
      // Wait for Flutter to finish painting this frame
      await WidgetsBinding.instance.endOfFrame;
      // Small extra settle time for sub-frame animations
      await Future.delayed(const Duration(milliseconds: 40));
      final frame = await _captureFrame(pixelRatio: 2.0);
      if (frame != null) frames.add(frame);
      if (mounted) {
        setState(() {
          _compilingProgress = ((i + 1) / frameCount * 70).round();
        });
      }
    }

    // Restore animation state
    _waveController.repeat();
    if (!wasPlaying && mounted) setState(() => _isPlaying = false);

    if (frames.isEmpty) return null;

    if (mounted) {
      setState(() {
        _compilingTitle = 'ENCODING GIF...';
        _compilingProgress = 75;
      });
    }

    final gifBytes = await compute(_encodeGifFrames, frames);
    if (mounted) setState(() => _compilingProgress = 100);
    await Future.delayed(const Duration(milliseconds: 300));
    return gifBytes;
  }

  /// Encodes PNG frames into an animated GIF using image 4.8.0 API.
  static Uint8List _encodeGifFrames(List<Uint8List> frames) {
    img.Image? root;
    for (final pngBytes in frames) {
      final decoded = img.decodePng(pngBytes);
      if (decoded == null) continue;
      decoded.frameDuration = 80; // 80ms per frame ≈ 12.5fps
      if (root == null) {
        root = decoded;
      } else {
        root.addFrame(decoded);
      }
    }
    if (root == null) return Uint8List(0);
    return Uint8List.fromList(img.encodeGif(root));
  }

  /// Resizes PNG bytes to 512×512 for WhatsApp sticker format.
  static Uint8List _encodeWebpSticker(Uint8List pngBytes) {
    final src = img.decodePng(pngBytes);
    if (src == null) return pngBytes;
    final resized = img.copyResize(src, width: 512, height: 512);
    return Uint8List.fromList(img.encodePng(resized));
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.f1Red),
    );
  }

  Future<void> _shareRadioCard(String type) async {
    if (_isSharing) return;
    try {
      HapticFeedback.lightImpact();

      if (type == 'IMAGE') {
        // ── Static PNG: simple capture + share, no overlay ──
        setState(() => _isSharing = true);
        await WidgetsBinding.instance.endOfFrame;
        final pngBytes = await _captureFrame(pixelRatio: 3.0);
        if (pngBytes == null || !mounted) {
          _showError('Could not capture card. Try again.');
          return;
        }
        final file = XFile.fromData(pngBytes, mimeType: 'image/png', name: 'f1_team_radio.png');
        await Share.shareXFiles(
          [file],
          text: '📻 Live Team Radio Overlay generated using BOX BOX!\n\n'
              '📱 Download BOX BOX on Android:\n'
              'https://play.google.com/store/apps/details?id=com.vedant.boxbox',
        );
        return;
      }

      if (type == 'GIF') {
        // ── Animated GIF: show overlay AFTER card is still visible ──
        setState(() {
          _isSharing = true;
          _isCompiling = true;
          _compilingProgress = 0;
          _compilingTitle = 'CAPTURING ANIMATION FRAMES...';
        });

        final gifBytes = await _buildAnimatedGif(12);
        if (gifBytes == null || gifBytes.isEmpty || !mounted) {
          _showError('GIF generation failed. Try again.');
          return;
        }

        setState(() => _isCompiling = false);
        final file = XFile.fromData(gifBytes, mimeType: 'image/gif', name: 'f1_team_radio.gif');
        await Share.shareXFiles(
          [file],
          text: '📻 Animated Team Radio generated using BOX BOX!\n\n'
              '📱 Download BOX BOX on Android:\n'
              'https://play.google.com/store/apps/details?id=com.vedant.boxbox',
        );
        return;
      }

      if (type == 'STICKER') {
        // ── Sticker: capture FIRST before any overlay, then resize ──
        setState(() => _isSharing = true);
        // Wait for current frame to render cleanly
        await WidgetsBinding.instance.endOfFrame;
        await Future.delayed(const Duration(milliseconds: 100));

        final pngBytes = await _captureFrame(pixelRatio: 2.0);
        if (pngBytes == null || !mounted) {
          _showError('Could not capture card. Try again.');
          return;
        }

        // Now show progress overlay while resizing
        setState(() {
          _isCompiling = true;
          _compilingProgress = 30;
          _compilingTitle = 'RESIZING TO 512×512...';
        });

        final stickerBytes = await compute(_encodeWebpSticker, pngBytes);
        if (!mounted) return;

        setState(() {
          _compilingProgress = 100;
          _compilingTitle = 'READY!';
        });
        await Future.delayed(const Duration(milliseconds: 300));
        setState(() => _isCompiling = false);

        final file = XFile.fromData(stickerBytes, mimeType: 'image/png', name: 'f1_sticker_512x512.png');
        await Share.shareXFiles(
          [file],
          text: '🏎 Pit Radio Sticker — save to WhatsApp stickers!\n\n'
              '📱 Download BOX BOX on Android:\n'
              'https://play.google.com/store/apps/details?id=com.vedant.boxbox',
        );
        return;
      }
    } catch (e) {
      debugPrint('Share error [$type]: $e');
      _showError('Share failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
          _isCompiling = false;
        });
      }
    }
  }



  Color _getCurrentTeamColor() {
    if (_selectedTeam == 'CUSTOM') {
      return _customTeamColors[_selectedCustomColorKey] ?? AppColors.f1Red;
    }
    return _teamColors[_selectedTeam] ?? AppColors.f1Red;
  }

  @override
  Widget build(BuildContext context) {
    final teamColor = _getCurrentTeamColor();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.backgroundPrimary,
          appBar: AppBar(
            backgroundColor: AppColors.backgroundPrimary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'TEAM RADIO GENERATOR',
              style: GoogleFonts.titilliumWeb(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.divider),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Preview label
                Text(
                  'LIVE OVERLAY CARD',
                  style: GoogleFonts.titilliumWeb(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),

                // Exact layout copy wrapped in Repaint Boundary
                RepaintBoundary(
                  key: _repaintKey,
                  child: _buildRealF1RadioCard(teamColor),
                ),

                const SizedBox(height: 24),

                // Share/Broadcast actions row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.f1Red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.podcasts, size: 20),
                          label: Text(
                            _isPlaying ? 'TRANSMITTING...' : 'BROADCAST RADIO',
                            style: GoogleFonts.titilliumWeb(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          onPressed: _triggerRadio,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF141414),
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.borderHighlight, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _isSharing
                              ? const SizedBox(
                                  width: 16, height: 16,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.share_rounded, size: 18),
                          label: Text(
                            'SHARE CARD',
                            style: GoogleFonts.titilliumWeb(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          onPressed: _isSharing ? null : () => _shareRadioCard('IMAGE'),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),
                const Divider(color: AppColors.divider),
                const SizedBox(height: 16),

                // Settings section
                Text(
                  'RADIO SETTINGS',
                  style: GoogleFonts.titilliumWeb(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.f1Red,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 16),

                // Driver Selector Dropdown (Changing it instantly updates card)
                _buildDropdown<String>(
                  label: 'SELECT DRIVER',
                  value: _selectedDriver,
                  items: _driversMap.entries.map((e) {
                    return DropdownMenuItem<String>(
                      value: e.key,
                      child: Text(e.key == 'CUSTOM' ? 'Custom Driver Name' : '${e.key} - ${e.value['fullname']} (${e.value['team']})'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedDriver = val;
                        if (val != 'CUSTOM') {
                          _selectedTeam = _driversMap[val]!['team'];
                          _driverName = _driversMap[val]!['fullname'];
                          _driverSurname = _driversMap[val]!['surname'];
                        } else {
                          _selectedTeam = 'FERRARI';
                          final rawName = _customNameController.text.trim().toUpperCase();
                          _driverName = rawName.isEmpty ? 'CUSTOM DRIVER' : rawName;
                          final parts = _driverName.split(' ');
                          _driverSurname = parts.last;
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Custom Name Field (Only if Custom Driver is selected)
                if (_selectedDriver == 'CUSTOM') ...[
                  _buildTextField(
                    label: 'CUSTOM DRIVER NAME',
                    controller: _customNameController,
                    hint: 'E.g. V. JOSHI',
                  ),
                  const SizedBox(height: 16),
                  // Team Selector for Custom Driver
                  _buildDropdown<String>(
                    label: 'SELECT TEAM FOR CUSTOM DRIVER',
                    value: _selectedTeam,
                    items: [
                      ..._teamColors.keys.where((t) => t != 'CUSTOM').map((team) {
                        return DropdownMenuItem<String>(
                          value: team,
                          child: Text(team),
                        );
                      }),
                      const DropdownMenuItem<String>(
                        value: 'CUSTOM',
                        child: Text('CUSTOM TEAM (DESIGN YOUR OWN)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedTeam = val;
                          if (val == 'CUSTOM') {
                            final rawTeam = _customTeamNameController.text.trim().toUpperCase();
                            _customTeamName = rawTeam.isEmpty ? 'MY TEAM' : rawTeam;
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // If CUSTOM team is selected, ask for name and color
                  if (_selectedTeam == 'CUSTOM') ...[
                    _buildTextField(
                      label: 'CUSTOM TEAM NAME (LIMIT: 20 CHARS)',
                      controller: _customTeamNameController,
                      hint: 'E.g. VEE RACING',
                      maxLength: 20,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown<String>(
                      label: 'SELECT CUSTOM TEAM COLOR',
                      value: _selectedCustomColorKey,
                      items: _customTeamColors.keys.map((colorKey) {
                        return DropdownMenuItem<String>(
                          value: colorKey,
                          child: Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: _customTeamColors[colorKey],
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(colorKey),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCustomColorKey = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ],

                // Message text field
                _buildTextField(
                  label: 'RADIO MESSAGE (LIMIT: 90 CHARS)',
                  controller: _msgController,
                  hint: 'E.g. BOX BOX, BOX NOW!',
                  maxLines: 2,
                  maxLength: 90,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        if (_isCompiling)
          Positioned.fill(
            child: Container(
              color: Colors.black87,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101316),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderHighlight, width: 1.5),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: teamColor,
                        value: _compilingProgress / 100.0,
                        backgroundColor: Colors.white10,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _compilingTitle,
                        style: GoogleFonts.titilliumWeb(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_compilingProgress%',
                        style: GoogleFonts.titilliumWeb(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: teamColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRealF1RadioCard(Color teamColor) {
    // Add F1 quotes around the message for authentic display
    final String cleanMsg = _message.isEmpty ? 'BOX BOX BOX!' : _message;
    final String displayMsg = cleanMsg.startsWith('"') && cleanMsg.endsWith('"')
        ? cleanMsg.toUpperCase()
        : '"$cleanMsg"'.toUpperCase();

    return AspectRatio(
      aspectRatio: 1.0, // Perfect square aspect ratio
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101316), // Deep Broadcast Charcoal Background (Uniform)
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1B1D1F), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header: Surname on line 1, RADIO on line 2 (Left), Team logo on the right
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left side: Text Column
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Line 1: Surname in team color, bold, uppercase, italicized
                      Text(
                        _driverSurname.toUpperCase(),
                        textAlign: TextAlign.left,
                        style: GoogleFonts.titilliumWeb(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: teamColor,
                          letterSpacing: 2.0,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Line 2: RADIO in italic bold white
                      Text(
                        'RADIO',
                        style: GoogleFonts.titilliumWeb(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  // Right side: Official Cloudinary Logo or Custom Monogram Badge
                  if (_selectedTeam == 'CUSTOM')
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: teamColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: teamColor, width: 2),
                      ),
                      child: Text(
                        _getTeamMonogram(_customTeamName),
                        style: GoogleFonts.titilliumWeb(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: teamColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  else if (_teamLogosMap.containsKey(_selectedTeam))
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      child: Image.network(
                        _teamLogosMap[_selectedTeam]!,
                        width: 52,
                        height: 52,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.podcasts_rounded,
                            color: Colors.white24,
                            size: 32,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            // 2. Audio Waveform Display (Transmitting animation in the middle)
            Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(28, (index) {
                  return _buildWaveBar(index, teamColor);
                }),
              ),
            ),

            // 3. Thick solid team-colored separator line
            Container(
              height: 8,
              width: double.infinity,
              color: teamColor,
            ),

            // 4. Message display block - expanded and right-aligned to fill remaining space
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(right: 24, left: 32, top: 16, bottom: 20),
                alignment: Alignment.centerRight, // Align the block contents to the right
                child: Text(
                  displayMsg,
                  textAlign: TextAlign.right, // Right aligned text
                  style: GoogleFonts.titilliumWeb(
                    fontSize: 28, // Sized larger to match screenshot
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic, // Italic style
                    color: teamColor, // Message text fully colored in team color!
                    height: 1.25,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaveBar(int index, Color teamColor) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        double amplitude = 2.0;
        if (_isPlaying) {
          amplitude = 3 + 18 * math.sin((_waveController.value * 2 * math.pi) + (index * 0.4)).abs();
        } else {
          amplitude = 3.0; // Flat line when not transmitting
        }

        return Container(
          width: 2.5,
          height: amplitude,
          decoration: BoxDecoration(
            color: _isPlaying 
                ? teamColor.withValues(alpha: 0.8) 
                : teamColor.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(1.5),
          ),
        );
      },
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.titilliumWeb(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              items: items,
              onChanged: onChanged,
              dropdownColor: AppColors.backgroundCard,
              icon: const Icon(Icons.arrow_drop_down, color: AppColors.f1Red),
              style: AppTypography.bodyMedium.copyWith(color: Colors.white),
              isExpanded: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.titilliumWeb(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          textCapitalization: TextCapitalization.characters,
          style: AppTypography.bodyMedium.copyWith(color: Colors.white),
          buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
            return Text(
              '$currentLength / $maxLength',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            );
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
            fillColor: AppColors.backgroundCard,
            filled: true,
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.f1Red),
            ),
          ),
        ),
      ],
    );
  }
}
