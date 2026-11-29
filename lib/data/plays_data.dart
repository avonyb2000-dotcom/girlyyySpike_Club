import 'package:flutter/material.dart';

import 'models.dart';

/// Positions are from 0 to 1. x: left to right. y: net (0) to back line (1).
/// The attack line is at y = 0.33.
/// S = setter, MB = middle blocker, OH = outside hitter,
/// OP = opposite, L = libero.
List<Play> buildPlays() {
  return [
    Play(
      name: 'Quick middle (31)',
      category: 'Offense',
      description: 'Fast tempo hit from the middle blocker in front of the setter.',
      steps: const [
        PlayStep(
          title: 'Serve receive',
          text: 'The libero takes the serve and passes high toward the setter, right of center near the net. '
              'The middle blocker stays back, ready to approach.',
          positions: {
            'S': Offset(0.73, 0.15), 'MB': Offset(0.50, 0.43), 'OH': Offset(0.18, 0.58),
            'OP': Offset(0.85, 0.63), 'L': Offset(0.50, 0.78), 'OH2': Offset(0.26, 0.85),
          },
          ball: Offset(0.51, 0.93),
        ),
        PlayStep(
          title: 'Pass to the setter',
          text: 'The ball travels to the setter. At the same moment the middle blocker starts a fast approach.',
          positions: {
            'S': Offset(0.73, 0.15), 'MB': Offset(0.60, 0.32), 'OH': Offset(0.15, 0.50),
            'OP': Offset(0.86, 0.53), 'L': Offset(0.50, 0.73), 'OH2': Offset(0.29, 0.78),
          },
          ball: Offset(0.71, 0.17),
        ),
        PlayStep(
          title: 'Quick set',
          text: 'The setter pushes a low, fast ball just in front of them. The middle is already in the air, '
              'so the block has no time to react.',
          positions: {
            'S': Offset(0.73, 0.15), 'MB': Offset(0.61, 0.13), 'OH': Offset(0.13, 0.37),
            'OP': Offset(0.86, 0.40), 'L': Offset(0.50, 0.67), 'OH2': Offset(0.32, 0.72),
          },
          ball: Offset(0.64, 0.09),
        ),
        PlayStep(
          title: 'Attack & cover',
          text: 'The middle hits down sharply. Everyone else moves in to cover in case the ball is blocked back.',
          positions: {
            'S': Offset(0.70, 0.23), 'MB': Offset(0.58, 0.13), 'OH': Offset(0.38, 0.37),
            'OP': Offset(0.79, 0.38), 'L': Offset(0.57, 0.50), 'OH2': Offset(0.44, 0.63),
          },
          ball: Offset(0.44, 0.02),
        ),
      ],
    ),
    Play(
      name: 'Pipe attack',
      category: 'Offense',
      description: 'Back-row attack from the middle back zone.',
      steps: const [
        PlayStep(
          title: 'Pass',
          text: 'The libero passes to the setter. The back-row hitter waits deep in the middle.',
          positions: {
            'S': Offset(0.73, 0.15), 'MB': Offset(0.50, 0.20), 'OH': Offset(0.15, 0.22),
            'OP': Offset(0.85, 0.22), 'L': Offset(0.22, 0.80), 'OH2': Offset(0.50, 0.78),
          },
          ball: Offset(0.22, 0.86),
        ),
        PlayStep(
          title: 'Set to the back row',
          text: 'The front hitters fake their approach. The setter sets a ball behind the attack line.',
          positions: {
            'S': Offset(0.73, 0.15), 'MB': Offset(0.50, 0.12), 'OH': Offset(0.15, 0.14),
            'OP': Offset(0.85, 0.14), 'L': Offset(0.25, 0.70), 'OH2': Offset(0.50, 0.55),
          },
          ball: Offset(0.71, 0.17),
        ),
        PlayStep(
          title: 'Attack from behind the line',
          text: 'The back-row hitter jumps from behind the attack line and hits in the middle of the court.',
          positions: {
            'S': Offset(0.70, 0.20), 'MB': Offset(0.50, 0.14), 'OH': Offset(0.20, 0.20),
            'OP': Offset(0.82, 0.22), 'L': Offset(0.40, 0.62), 'OH2': Offset(0.50, 0.38),
          },
          ball: Offset(0.50, 0.02),
        ),
      ],
    ),
    Play(
      name: 'W serve receive',
      category: 'Serve receive',
      description: 'Five passers in a W shape to cover the court.',
      steps: const [
        PlayStep(
          title: 'W formation',
          text: 'Three players stand in front and two behind, making a W. The setter waits near the net.',
          positions: {
            'S': Offset(0.75, 0.10), 'OH': Offset(0.15, 0.45), 'MB': Offset(0.50, 0.50),
            'OP': Offset(0.85, 0.45), 'L': Offset(0.33, 0.80), 'OH2': Offset(0.67, 0.80),
          },
          ball: Offset(0.50, 1.00),
        ),
        PlayStep(
          title: 'Pass to the target',
          text: 'The closest passer takes the serve and sends it to the setter.',
          positions: {
            'S': Offset(0.72, 0.14), 'OH': Offset(0.15, 0.40), 'MB': Offset(0.50, 0.40),
            'OP': Offset(0.85, 0.40), 'L': Offset(0.35, 0.78), 'OH2': Offset(0.67, 0.80),
          },
          ball: Offset(0.70, 0.16),
        ),
      ],
    ),
    Play(
      name: 'Perimeter defense',
      category: 'Defense',
      description: 'Back row stays deep on the edges, blockers close the line.',
      steps: const [
        PlayStep(
          title: 'Base position',
          text: 'Before the attack, defenders wait in base: blockers at the net, back row spread out.',
          positions: {
            'MB': Offset(0.50, 0.08), 'OH': Offset(0.18, 0.08), 'OP': Offset(0.82, 0.08),
            'L': Offset(0.50, 0.75), 'OH2': Offset(0.15, 0.65), 'S': Offset(0.85, 0.65),
          },
          ball: Offset(0.20, -0.05),
        ),
        PlayStep(
          title: 'Block and dig',
          text: 'Two blockers close the block. The back row moves to the edges of the court to dig deep balls.',
          positions: {
            'MB': Offset(0.70, 0.06), 'OH': Offset(0.18, 0.20), 'OP': Offset(0.82, 0.06),
            'L': Offset(0.50, 0.85), 'OH2': Offset(0.10, 0.72), 'S': Offset(0.90, 0.72),
          },
          ball: Offset(0.45, 0.60),
        ),
      ],
    ),
    Play(
      name: '5-1 rotation',
      category: 'Rotations',
      description: 'One setter runs the offense in every rotation.',
      steps: const [
        PlayStep(
          title: 'Rotation 1',
          text: 'The setter starts in the right back position. Front row: outside, middle, opposite.',
          positions: {
            'OH': Offset(0.17, 0.20), 'MB': Offset(0.50, 0.20), 'OP': Offset(0.83, 0.20),
            'OH2': Offset(0.17, 0.75), 'L': Offset(0.50, 0.75), 'S': Offset(0.83, 0.75),
          },
          ball: Offset(0.83, 1.00),
        ),
        PlayStep(
          title: 'Setter runs to the net',
          text: 'After the serve, the setter runs forward to set from the front right. Everyone else switches to their spot.',
          positions: {
            'OH': Offset(0.15, 0.25), 'MB': Offset(0.45, 0.22), 'OP': Offset(0.88, 0.30),
            'OH2': Offset(0.20, 0.75), 'L': Offset(0.50, 0.78), 'S': Offset(0.72, 0.12),
          },
          ball: Offset(0.50, 0.50),
        ),
      ],
    ),
  ];
}
