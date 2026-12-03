enum SlideStageKind {
  linearPreservation,
  matrixGridWarp,
  matrixChainOne,
  tensorsLadder,
  vectorScaleIntro,
  vectorTipToTail,
  vectorBasisSpan,
  neuralCharGrid,
  neuralScaleCascade,
  kidsLunchbags,
  spreadsheetsPlanes3d,
  unitSphereAstrolabe,
  llnUniverses,
  markovIslands,
  promptSteeringCapstone,
  lamportGitDag,
}

class AcademicReference {
  const AcademicReference({
    required this.authors,
    required this.year,
    required this.title,
    required this.venue,
    this.identifier,
  });

  final String authors;
  final String year;
  final String title;
  final String venue;
  final String? identifier;
}

class TlatoaniNoteContent {
  const TlatoaniNoteContent({
    required this.slogan,
    required this.formalSummary,
    required this.equations,
    required this.misconceptionCheck,
    required this.references,
  });

  final String slogan;
  final String formalSummary;
  final List<String> equations;
  final String misconceptionCheck;
  final List<AcademicReference> references;
}

class ExplainSlide {
  const ExplainSlide({
    required this.id,
    required this.topic,
    required this.subtopic,
    required this.subsubtopic,
    required this.macronAsk,
    required this.tlatoaniAnswer,
    required this.solvedLine,
    required this.stageKind,
    required this.tlatoaniHints,
    required this.macronHints,
    required this.notes,
    this.isPlayable = true,
  });

  final String id;
  final String topic;
  final String subtopic;
  final String subsubtopic;

  /// Big, simple, kid-friendly opening line from Mācron driving the slide.
  final String macronAsk;

  /// Big, clear guiding response from Tlatoāni right beside/under Mācron.
  final String tlatoaniAnswer;

  /// Celebratory reaction once the learner plays the concept and unlocks the portal.
  final String solvedLine;

  final SlideStageKind stageKind;
  final List<String> tlatoaniHints;
  final List<String> macronHints;
  final TlatoaniNoteContent notes;
  final bool isPlayable;
}

/// The complete 16-slide cohesive storybook curriculum (`TOPIC > SUBTOPIC > SUBSUBTOPIC`).
/// Every slide is driven by Mācron asking Tlatoāni how AI works from scratch —
/// starting at Linear Algebra & Matrix Multiplications, flowing through Colorful Arrows,
/// Neural Networks, 3 Kids × 3 Lunchbags -> Spreadsheets as Planes, the Noisy Arrow-Filled
/// Unit Sphere, Laws of Large Numbers -> Markov Chains -> Prompt Context Steering,
/// and closing with the Bonus Lamport Clocks chapter.
const List<ExplainSlide> kExplainCurriculum = <ExplainSlide>[
  // ===========================================================================
  // ACT 1: LINEAR ALGEBRA ROOTS (Slides 1–4 — ALL PLAYABLE!)
  // ===========================================================================
  ExplainSlide(
    id: 'linear-preservation',
    topic: '1 · LINEAR ALGEBRA',
    subtopic: 'THE GOLDEN RULE',
    subsubtopic: 'STRAIGHT LINES STAY STRAIGHT',
    macronAsk: '“Tlatoāni! How does AI actually work from the very bottom?”',
    tlatoaniAnswer:
        '“It all begins with ONE simple rule: stretch or spin the grid, but keep straight lines straight and pin zero in place! Try Linear Stretch, then try Bendy Warp to spot the difference.”',
    solvedLine:
        '“Aha! In Linear Algebra, lines never bend and zero never moves—that’s the glue holding all of AI together! Tap the glowing doorway!”',
    stageKind: SlideStageKind.linearPreservation,
    tlatoaniHints: <String>[
      'Slide the Stretch/Spin slider first—watch every glowing grid line stay ruler-straight and keep the center dot pinned!',
      'Now tap "Try Bendy Warp" so you can see what BREAKS linearity—the grid curves like jelly!',
      'Switch back to Linear Mode (or tap "Watch Tlatoāni try") after testing Bendy Warp to open the doorway to Matrices!',
    ],
    macronHints: <String>[
      'Whoa! Even when I twist and stretch the whole room, every straight road stays straight!',
      'Hehe—tap "Try Bendy Warp"! Everything wobbles like a funhouse mirror, so that one is NOT linear!',
      'Once you’ve compared Linear vs. Bendy, the golden doorway pops right open!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Linear means straight lines stay straight, evenly spaced dots stay evenly spaced, and zero never moves.',
      formalSummary:
          'A transformation T: V → W is linear if and only if it preserves addition and scalar multiplication: T(αu + βv) = αT(u) + βT(v). Geometrically, that forces T(0) = 0 and maps every straight grid line to a straight line with uniform spacing.',
      equations: <String>[
        'T(u + v) = T(u) + T(v)        (additivity)',
        'T(c · v) = c · T(v)           (homogeneity)',
        'T(0) = 0                      (origin stays pinned)',
      ],
      misconceptionCheck:
          'High-school "linear" lines like y = 2x + 3 are actually AFFINE because shifting by +3 moves zero! In Linear Algebra (and neural-net matrix layers before adding bias +b), true linearity pins 0 → 0 so transformations compose cleanly via pure matrix multiplication.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Strang, G.',
          year: '2023',
          title: 'Introduction to Linear Algebra (6th ed.)',
          venue: 'Wellesley-Cambridge Press',
          identifier: 'ISBN 978-1733146678',
        ),
        AcademicReference(
          authors: 'Sanderson, G. (3Blue1Brown)',
          year: '2016',
          title: 'Essence of Linear Algebra — Linear Transformations & Matrices',
          venue: '3blue1brown.com/topics/linear-algebra',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'matrix-grid-warp',
    topic: '1 · LINEAR ALGEBRA',
    subtopic: 'MATRICES',
    subsubtopic: 'A MATRIX IS A GRID MACHINE',
    macronAsk: '“So a Matrix isn’t just a scary box of 4 numbers?”',
    tlatoaniAnswer:
        '“Nope! Its two columns just tell us where the cyan East arrow and pink North arrow land. Move them onto the golden stencil to build the matrix!”',
    solvedLine:
        '“Look! Those 4 numbers simply record where East and North landed—and the entire grid followed along automatically!”',
    stageKind: SlideStageKind.matrixGridWarp,
    tlatoaniHints: <String>[
      'Drag the cyan East arrowhead to (2, 0) and the pink North arrowhead to (0, 2)—or tap the "Double Size" preset chip!',
      'Watch the 2×2 matrix numbers inside the box update live as you drag each arrow.',
      'Not sure? Tap "Watch Tlatoāni try" in the top-right corner of the screen!',
    ],
    macronHints: <String>[
      'Look! Numbers! Column 1 is literally just my cyan arrow, and Column 2 is my pink arrow!',
      'Stretch the cyan arrow to (2, 0) and the pink arrow to (0, 2) to match the glowing gold square!',
      'Every grid square in the whole universe copies what those two arrows do!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'A matrix is not a spreadsheet—it is a machine whose columns show where the basis arrows land.',
      formalSummary:
          'Once a coordinate basis {ê₁, ê₂} is fixed, every linear map T: ℝ² → ℝ² is uniquely captured by a 2×2 matrix A = [ T(ê₁)  T(ê₂) ]. Multiplying A·x simply combines those two landing columns using the coordinates of x.',
      equations: <String>[
        'A = [ a  b ; c  d ]  where col₁ = T(ê₁) = [a, c]ᵀ, col₂ = T(ê₂) = [b, d]ᵀ',
        'A · [x, y]ᵀ = x · col₁ + y · col₂',
        'det(A) = ad − bc   (area stretch factor of the unit square!)',
      ],
      misconceptionCheck:
          'Don’t memorize matrix-vector multiplication as a mysterious finger dance! Read A·x as "take x copies of Column 1 plus y copies of Column 2"—the geometry immediately explains every number.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Axler, S.',
          year: '2023',
          title: 'Linear Algebra Done Right (4th ed.)',
          venue: 'Springer',
          identifier: 'ISBN 978-3031410253',
        ),
        AcademicReference(
          authors: 'Strang, G.',
          year: '2023',
          title: 'Introduction to Linear Algebra (6th ed.)',
          venue: 'Wellesley-Cambridge Press',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'matrix-chain-one',
    topic: '1 · LINEAR ALGEBRA',
    subtopic: 'MATRIX MULTIPLICATION',
    subsubtopic: 'TWO MACHINES BECOME ONE',
    macronAsk:
        '“What happens if I run TWO linear machines in a row—Rotate, then Stretch?”',
    tlatoaniAnswer:
        '“Watch closely—this is the secret glue of AI! Run Machine A, then Machine B… and then fuse them into ONE combined Matrix (B · A) that does both in a single snap!”',
    solvedLine:
        '“YES! Combining linear moves ALWAYS makes one combined move! Remember this trick—it’s why prompt context can act like a temporary weight tweak later!”',
    stageKind: SlideStageKind.matrixChainOne,
    tlatoaniHints: <String>[
      'Tap "1. Run A (Rotate 90°)", then tap "2. Run B (Stretch ×1.5)" to watch the grid transform in two steps.',
      'Now tap "3. Fuse into ONE Matrix (B·A)!" to see one single matrix leap straight from Start to Finish!',
      'Notice the order matters: try "Flip Order (A·B)" too to see why B·A and A·B can differ!',
    ],
    macronHints: <String>[
      'Wait—I ran two whole machines and ONE single matrix did the exact same trick in one jump?!',
      'Click buttons 1 → 2 → 3 right below the screen to snap both machines into B·A!',
      'Tlatoāni says we’ll reuse this exact "combined move" magic when we talk about AI weights and prompts!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Matrix multiplication is chaining machines: applying A then B is identical to one single matrix B·A.',
      formalSummary:
          'Because the composition of two linear maps is still linear, B(A(x)) = (BA)x is represented by a single matrix product BA. This has two profound consequences for AI: (1) stacking purely linear layers without a nonlinearity collapses to one matrix W_eff; (2) during inference, temporary linear context updates compose seamlessly with frozen base operators.',
      equations: <String>[
        '(B ∘ A)(x) = B(A(x)) = (B · A) x',
        'W_L ··· W_2 W_1 x = W_eff x   (associative linear collapse)',
        'Generally B · A ≠ A · B       (rotate-then-shear ≠ shear-then-rotate)',
      ],
      misconceptionCheck:
          'Remember: matrix multiplication reads right-to-left like function composition B(A(x))—A acts on x first, then B acts on the result! And inner dimensions must match simply because Machine A’s output room must fit Machine B’s input door.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Goodfellow, I., Bengio, Y., & Courville, A.',
          year: '2016',
          title: 'Deep Learning — Chapter 2: Linear Algebra',
          venue: 'MIT Press',
          identifier: 'deeplearningbook.org',
        ),
        AcademicReference(
          authors: 'Sanderson, G. (3Blue1Brown)',
          year: '2016',
          title: 'Matrix Multiplication as Composition',
          venue: '3blue1brown.com/lessons/matrix-multiplication',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'tensors-ladder',
    topic: '1 · LINEAR ALGEBRA',
    subtopic: 'TENSORS',
    subsubtopic: 'MATRICES OF MATRICES → TENSORS',
    macronAsk: '“Okay, I get grids of numbers! Now what on earth is a Tensor?”',
    tlatoaniAnswer:
        '“Just keep climbing the ladder: a Dot → an Arrow → a Grid (Matrix) → a Stack of Grids with extra selector dials! Climb all 4 rungs to unlock Colorful Arrows.”',
    solvedLine:
        '“A Tensor is just a neat family of grids with selector dials (like Layer and Attention Head)—all still powered by the same linear rules!”',
    stageKind: SlideStageKind.tensorsLadder,
    tlatoaniHints: <String>[
      'Tap each rank chip along the bottom: 0D Scalar → 1D Vector → 2D Matrix → 3D/4D Tensor!',
      'Once you reach the 3D/4D Tensor cube, spin the Layer / Head selector to flip through matrices inside the tensor!',
      'Drag anywhere on the dark stage to orbit the glowing tensor cube in 3D!',
    ],
    macronHints: <String>[
      'Look! Numbers stacked into a glowing Rubik’s cube of matrices!',
      'Click through 0D → 1D → 2D → 3D/4D Tensor to watch a single dot grow into a whole AI tensor!',
      'Drag the cube around—each glowing slice is just a regular 2D matrix!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Dot (0D) → Arrow (1D) → Matrix (2D) → Tensor (k independent selector axes).',
      formalSummary:
          'In deep learning frameworks (PyTorch/JAX), a rank-k tensor is a multi-index array with k independent axes: e.g., scalar loss (rank-0), token vector (rank-1), weight matrix (rank-2), sentence batch (B×T×d, rank-3), and multi-head attention scores (B×H×T×T, rank-4).',
      equations: <String>[
        'Rank 0: s ∈ ℝ          Rank 1: v ∈ ℝ^d          Rank 2: W ∈ ℝ^(m×n)',
        'Rank 4 Attention Tensor:  S ∈ ℝ^(Batch × Head × Query × Key)',
        'Basis invariance (math tensor):  A′ = P⁻¹ A P',
      ],
      misconceptionCheck:
          'Precise distinction: a 2×2 "block matrix" of 2×2 matrices is STILL a rank-2 (4×4) matrix if its axes compose as row & column! It becomes a rank-4 tensor only when all 4 axes are independent indices. And in physics/geometry (Ricci-Curbastro & Levi-Civita 1900), true tensors must also transform coherently when you rotate the coordinate basis.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Ricci-Curbastro, G., & Levi-Civita, T.',
          year: '1900',
          title: 'Méthodes de calcul différentiel absolu et leurs applications',
          venue: 'Mathematische Annalen, 54, 125–201',
          identifier: 'DOI: 10.1007/BF01450726',
        ),
        AcademicReference(
          authors: 'Goodfellow, I., Bengio, Y., & Courville, A.',
          year: '2016',
          title: 'Deep Learning — Section 2.1: Scalars, Vectors, Matrices and Tensors',
          venue: 'MIT Press',
        ),
      ],
    ),
  ),

  // ===========================================================================
  // ACT 2: ALGEBRA OF COLORFUL ARROWS (Slides 5–7 — ALL PLAYABLE!)
  // ===========================================================================
  ExplainSlide(
    id: 'welcome-arrow',
    topic: '2 · COLORFUL ARROWS',
    subtopic: 'SCALING',
    subsubtopic: 'STRETCHING AN ARROW',
    macronAsk:
        '“Now let’s turn those numbers into colorful arrows! My arrow points at the cacao pod, just halfway short!”',
    tlatoaniAnswer:
        '“Pull the glowing tip—or slide multiplier c to 2.0. Scaling stretches how far you step without ever turning where you point!”',
    solvedLine:
        '“2 × [2, 1] = [4, 2]! Every arrow carries two promises: direction and length. Tap the golden doorway!”',
    stageKind: SlideStageKind.vectorScaleIntro,
    tlatoaniHints: <String>[
      'Grab the cyan ring at the arrow’s tip and pull it gently onto the golden star at (4, 2).',
      'Or slide the c multiplier below to c = 2.0—watch [2, 1] double cleanly into [4, 2]!',
      'Tap "Watch Tlatoāni try" anytime if you’d like to watch it happen live.',
    ],
    macronHints: <String>[
      'Look! Numbers turning into a bright glowing arrow!',
      'Try sliding c negative for a second just to watch me walk backward along the exact same line!',
      'Touch (4, 2) and tap the glowing doorway banner underneath!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'An arrow holds two promises at once: where to point, and how far to step.',
      formalSummary:
          'Scalar multiplication c·v scales magnitude by |c| while preserving direction (or reversing it when c < 0). Thinking of columns and token rows as colorful arrows makes high-dimensional linear algebra visual.',
      equations: <String>[
        'v = [2, 1]ᵀ ∈ ℝ²',
        'c · v = [c·v₁, c·v₂]ᵀ',
      ],
      misconceptionCheck:
          'Coordinates [2, 1] depend on your ruler (basis), whereas the geometric arrow itself exists independently of any coordinate grid.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Bertin, J.',
          year: '1967 / 1983',
          title: 'Semiology of Graphics: Diagrams, Networks, Maps',
          venue: 'Esri Press',
          identifier: 'ISBN 978-1589482616',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'vectors-tip-to-tail',
    topic: '2 · COLORFUL ARROWS',
    subtopic: 'ARROW LISTS',
    subsubtopic: 'TIP-TO-TAIL CARAVAN',
    macronAsk:
        '“What if I have a whole list of colorful arrows: [arrow₁, arrow₂, …]?”',
    tlatoaniAnswer:
        '“To add them, hook the pink arrow’s TAIL onto the cyan arrow’s TIP! Watch the golden sum arrow appear.”',
    solvedLine:
        '“[3, 1] + [2, 2] = [5, 3]! Inside an AI, an entire sentence is just a list of colorful arrows working together!”',
    stageKind: SlideStageKind.vectorTipToTail,
    tlatoaniHints: <String>[
      'Drag the pink TAIL ring at (0, 0) onto the cyan arrow’s tip at (3, 1)—it snaps magnetically!',
      'Or simply tap the "Chain Tip-to-Tail" button right below the canvas.',
      'Once the golden double-chevron arrow hits (5, 3), tap the glowing portal banner!',
    ],
    macronHints: <String>[
      'I think that list [arrow₁, arrow₂] represents a tiny two-word prompt!',
      'Hook my pink dashed arrow onto the cyan tip—watch 3+2 = 5 and 1+2 = 3 lock in!',
      'Tap "Chain Tip-to-Tail" if you want a one-click snap!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Adding vectors is walking one arrow, then stepping off its tip along the next.',
      formalSummary:
          'In a Transformer, a prompt of T tokens becomes a matrix X = [x₁; x₂; …; x_T] ∈ ℝ^(T×d)—literally a list of T arrows, transformed in parallel by weight matrices.',
      equations: <String>[
        'u + v = [3+2, 1+2]ᵀ = [5, 3]ᵀ',
        'X = [x₁; x₂; …; x_T] ∈ ℝ^(T × d)',
      ],
      misconceptionCheck:
          'Encoding extra dimensions with color, thickness, and dash style is awesome intuition, while true ℝ^d axes are all geometrically symmetric under rotation.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Bertin, J.',
          year: '1967 / 1983',
          title: 'Semiology of Graphics',
          venue: 'Esri Press',
        ),
        AcademicReference(
          authors: 'Strang, G.',
          year: '2023',
          title: 'Introduction to Linear Algebra (6th ed.)',
          venue: 'Wellesley-Cambridge Press',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'vectors-basis-span',
    topic: '2 · COLORFUL ARROWS',
    subtopic: 'LINEAR SPAN',
    subsubtopic: 'TWO KNOBS REACH A WORLD',
    macronAsk:
        '“Can I reach ANY star on the board using just two arrow knobs, a and b?”',
    tlatoaniAnswer:
        '“Turn knobs a and b to steer a·u + b·v onto (1, 3)—and try Collapse Test to see what happens when two arrows line up!”',
    solvedLine:
        '“1·(2,1) + 1·(−1,2) = (1,3)! Two independent arrows span a whole 2D world; line them up and the world squashes to a 1D line!”',
    stageKind: SlideStageKind.vectorBasisSpan,
    tlatoaniHints: <String>[
      'Set knob a = 1.0 and knob b = 1.0—or drag the golden sum arrowhead directly to (1, 3)!',
      'Don’t miss "Collapse Test (1D)"—watch the entire 2D grid crush flat into one line!',
      'Once (1, 3) lights up gold, tap the portal banner to step into Neural Networks & Lunchbags!',
    ],
    macronHints: <String>[
      'Look! Two tiny knobs steering a golden arrow across a whole tilted map!',
      'Try Collapse Test—whoa, my whole 2D playground flattened into a skinny wire!',
      'Aim for a = 1.0 and b = 1.0 to unlock the doorway!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Matrix-vector multiplication A·x is just mixing A’s arrow columns using the knobs inside x.',
      formalSummary:
          'Two linearly independent vectors span all of ℝ². When one becomes a scalar multiple of the other, det(A) = 0, rank drops from 2 to 1, and the reachable space collapses onto a 1D line.',
      equations: <String>[
        'a·u + b·v = [ 2  −1 ; 1  2 ] [ a ; b ]',
        'Collapse: v = −0.5·u ⇒ det(A) = 0 ⇒ rank = 1',
      ],
      misconceptionCheck:
          'Notice all three views of A·x agree: column recipe (mixing arrows), grid warp (moving î, ĵ), and row detectors (dot products—the exact math inside every neuron!).',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Axler, S.',
          year: '2023',
          title: 'Linear Algebra Done Right (4th ed.)',
          venue: 'Springer',
        ),
      ],
    ),
  ),

  // ===========================================================================
  // ACT 3: NEURAL NETWORKS (Slides 8–9 — Playable in Sprint 2; Full Notes Live!)
  // ===========================================================================
  ExplainSlide(
    id: 'neural-nets-char',
    topic: '3 · NEURAL NETWORKS',
    subtopic: 'ONE CHARACTER',
    subsubtopic: 'PIXELS, RELU & WEIGHTS',
    macronAsk:
        '“Okay, we have linear matrices and arrows—how does a Neural Network recognize even ONE letter like ‘A’?”',
    tlatoaniAnswer:
        '“It scores tiny pixel arrows with weights, adds a tiny paper-fold (ReLU) so layers don’t collapse back into one matrix, and nudges weights downhill until ‘A’ wins!”',
    solvedLine:
        '“Look at those 5×5 weight templates sharpen as the loss marble rolled downhill—now the network recognizes ‘A’ cleanly! Tap the golden doorway!”',
    stageKind: SlideStageKind.neuralCharGrid,
    tlatoaniHints: <String>[
      'Tap "Nudge Weights (Gradient Step)" 3 or 4 times and watch the fuzzy weight grids sharpen into real letter shapes while the loss marble rolls downhill!',
      'Try tapping pixels on the left 5×5 board to draw your own messy letter—or toggle ReLU ON/OFF to see why folding negative noise matters!',
      'Once confidence passes 78% after 3 nudges, tap the glowing doorway to scale up to Words & Sentences!',
    ],
    macronHints: <String>[
      'Lol, those are neurons?! Each one is just a dot product of pixel arrows plus a simple ReLU paper-fold!',
      'Click "Nudge Weights" a few times—watch the confidence bar for "A" shoot past 90%!',
      'You can even poke the cyan pixels on the left to test how tolerant my tiny brain is!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Without a simple paper-fold hinge (ReLU), a hundred matrix layers collapse into one flat line.',
      formalSummary:
          'From Slide 3 we know W_L ··· W_1 x = W_eff x collapses completely without nonlinearity (cannot even solve XOR). Inserting ReLU(z) = max(0, z) creases space along hyperplanes, multiplying piecewise-linear regions exponentially with depth while backpropagation nudges weights downhill.',
      equations: <String>[
        'W_L ··· W_2 W_1 x = W_eff x   (why linear layers alone collapse)',
        'h = ReLU(Wx + b) = max(0, Wx + b)',
        'θ_{k+1} = θ_k − η ∇_θ L(θ_k)   (gradient descent)',
      ],
      misconceptionCheck:
          'A single neuron doesn’t "understand" a letter magically—it computes a weighted sum (dot product with a template arrow) and activates when positive. Stacking folded layers builds curves, corners, and full letters!',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Minsky, M., & Papert, S.',
          year: '1969',
          title: 'Perceptrons: An Introduction to Computational Geometry',
          venue: 'MIT Press',
          identifier: 'DOI: 10.7551/mitpress/11301.001.0001',
        ),
        AcademicReference(
          authors: 'Rumelhart, D. E., Hinton, G. E., & Williams, R. J.',
          year: '1986',
          title: 'Learning representations by back-propagating errors',
          venue: 'Nature, 323, 533–536',
          identifier: 'DOI: 10.1038/323533a0',
        ),
        AcademicReference(
          authors: 'Montúfar, G., Pascanu, R., Cho, K., & Bengio, Y.',
          year: '2014',
          title: 'On the Number of Linear Regions of Deep Neural Networks',
          venue: 'NeurIPS 2014',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'neural-nets-scale',
    topic: '3 · NEURAL NETWORKS',
    subtopic: 'SCALING UP',
    subsubtopic: 'WORDS, SENTENCES & ABSTRACT NODES',
    macronAsk:
        '“If tiny layers recognize letters, what happens when we make the network HUGE?”',
    tlatoaniAnswer:
        '“Letters team up into words, words team up into sentences, and deep middle layers grow glowing abstract nodes—like ‘is an animal’ or ‘is near water’!”',
    solvedLine:
        '“Exact same letters b-a-n-k, totally different glowing abstract nodes! Context is what bends word arrows into living meaning!”',
    stageKind: SlideStageKind.neuralScaleCascade,
    tlatoaniHints: <String>[
      'Compare "river bank" and "money bank" using the phrase chips below—watch the exact same word "bank" flip from Water & Nature to Finance & Vaults!',
      'Try "tiny robot" too to see the Helpful Agent concept node light up bright gold!',
      'Once you compare both "bank" phrases, tap the glowing doorway into 3 Kids × 3 Lunchbags!',
    ],
    macronHints: <String>[
      'Whoa—changing ONE neighbor word flipped the whole meaning of "bank" inside layer 4!',
      'Tap "money bank" right below the stage to watch the golden pulses reroute live!',
      'Look at those glowing abstract nodes—nobody even programmed them by hand!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Stack enough folded linear detectors and middle layers discover abstract concepts on their own.',
      formalSummary:
          'Scaling from characters → BPE subwords → word embeddings → Transformer sentences turns static symbols into contextual directions. In wide models, millions of abstract features share thousands of dimensions via superposition.',
      equations: <String>[
        'Characters → BPE Subwords → Token Arrows x_i ∈ ℝ^d → Abstract Features f_j',
        'h ≈ ∑_j f_j · d_j   (M ≫ d features in superposition)',
      ],
      misconceptionCheck:
          'In frontier models, individual neurons are usually polysemantic (responding to several unrelated concepts). Clean monosemantic concepts live as *directions* in activation space, recovered with Sparse Autoencoders (Templeton et al. 2024).',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Sennrich, R., Haddow, B., & Birch, A.',
          year: '2016',
          title: 'Neural Machine Translation of Rare Words with Subword Units (BPE)',
          venue: 'ACL 2016',
          identifier: 'arXiv:1508.07909',
        ),
        AcademicReference(
          authors: 'Elhage, N., Olah, C., et al.',
          year: '2022',
          title: 'Toy Models of Superposition',
          venue: 'Transformer Circuits Thread',
          identifier: 'arXiv:2209.10652',
        ),
        AcademicReference(
          authors: 'Templeton, A., et al. (Anthropic)',
          year: '2024',
          title: 'Scaling Monosemanticity',
          venue: 'transformer-circuits.pub/2024/scaling-monosemanticity',
        ),
      ],
    ),
  ),

  // ===========================================================================
  // ACT 4: 3 KIDS × 3 LUNCHBAGS → SPREADSHEETS AS PLANES (Slides 10–11 — PLAYABLE!)
  // ===========================================================================
  ExplainSlide(
    id: 'kids-lunchbags',
    topic: '4 · SPREADSHEETS & PLANES',
    subtopic: 'WARM-UP',
    subsubtopic: '3 KIDS × 3 LUNCHBAGS',
    macronAsk:
        '“Wait—3 kids and 3 lunchbags got mixed up! How do we know whose bag is whose?”',
    tlatoaniAnswer:
        '“Without clues, 3 kids × 3 bags makes a BIGGER space of 9 possible pairs! Now flip on the Name Tags and watch all 9 collapse straight to the 3 true matches!”',
    solvedLine:
        '“Boom! Name tags collapsed a 9-pair space right onto the 3 matching intersections! Tap the glowing matches to scale up to huge Spreadsheets!”',
    stageKind: SlideStageKind.kidsLunchbags,
    tlatoaniHints: <String>[
      'First tap "Show All 9 Pairs (3 × 3)" to see how crossing 3 kids with 3 bags creates a bigger 2D grid of 9 combinations!',
      'Then tap "Check Name Tags! (Collapse)" to keep ONLY where the kid’s name matches the bag’s tag!',
      'Once the 3 golden matching pairs light up, tap them—or the doorway banner—to see giant Spreadsheets as 3D Planes!',
    ],
    macronHints: <String>[
      '3 kids × 3 lunchbags = 9 possible combos! That’s why crossing two lists jumps up into a bigger space!',
      'Ooh—the lunchbags have name tags! Click "Check Name Tags!" so nobody eats my batteries by mistake!',
      'Only 3 pairs survive! That’s literally how an intersection works!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Crossing two lists creates a bigger space of every pair; matching a shared name collapses it to the intersection.',
      formalSummary:
          'Given a set of 3 kids K and 3 lunchbags L, their Cartesian product K × L has |K|·|L| = 9 ordered pairs in a 2D grid. Applying an equality condition (kid.name = bag.label) selects only the diagonal subset of size 3—the exact foundation of both relational joins and geometric intersections.',
      equations: <String>[
        '|K × L| = 3 × 3 = 9 possible pairings',
        'Matches = { (k, l) ∈ K × L : k.name = l.tag }   (|Matches| = 3)',
      ],
      misconceptionCheck:
          'You don’t need to know a single line of SQL to understand relational algebra! Kids + lunchbags IS a join—scaling from 3 rows to 10,000 spreadsheet rows uses the exact same geometry.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Codd, E. F.',
          year: '1970',
          title: 'A Relational Model of Data for Large Shared Data Banks',
          venue: 'Communications of the ACM, 13(6), 377–387',
          identifier: 'DOI: 10.1145/362384.362685',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'spreadsheets-planes-3d',
    topic: '4 · SPREADSHEETS & PLANES',
    subtopic: '3D PROJECTION',
    subsubtopic: 'SPREADSHEETS AS PLANES',
    macronAsk:
        '“Now imagine two HUGE spreadsheets with hundreds of rows! How do we picture that?”',
    tlatoaniAnswer:
        '“Picture each spreadsheet as a glowing flat plane in 3D! Glide the single Morph Slider from Two Planes → 3D Product Volume → Matching Intersection → Filtered Slice!”',
    solvedLine:
        '“Two spreadsheets → 3D volume → matching intersection → filtered golden slice! Now let’s take this exact filtering power onto the Unit Sphere of ALL vectors!”',
    stageKind: SlideStageKind.spreadsheetsPlanes3d,
    tlatoaniHints: <String>[
      'Drag the single smooth Morph Slider from left to right (0% → 100%)—or click the 4 milestone labels right above it!',
      'Drag anywhere on the dark 3D stage to spin the floating spreadsheet planes around!',
      'Slide all the way to "4. Filtered Slice" to illuminate the 2 winning rows and open the doorway to the Unit Sphere!',
    ],
    macronHints: <String>[
      'Whoa—glide that one slider slowly! Watch two flat spreadsheets puff up into a 3D volume and then snap into the glowing intersection!',
      'Drag the dark screen to orbit around my 3D spreadsheet cube!',
      'Reach stage 4 (Filtered Slice) to unlock the Noisy Unit Sphere!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Spreadsheets are finite areas on planes; crossing them makes a volume; joining intersects them; filtering carves a subset.',
      formalSummary:
          'For two 2-column spreadsheets sharing a key B—R(A,B) on the floor plane and S(B,C) on the upright plane—extruding each along its missing axis inside A×B×C builds cylinders whose exact 3D intersection (R×C) ∩ (A×S) IS the inner join, and a WHERE condition slices a subset. Transformer Attention generalizes this exact lookup into a smooth, fuzzy softmax join.',
      equations: <String>[
        'R ⋈_B S = (R × C) ∩ (A × S) ⊆ A × B × C',
        'σ_{mild}(R ⋈ S)   (filtered subset slice)',
        'Attn(Q, K, V) = softmax(Q Kᵀ / √d_k + M_causal) · V',
      ],
      misconceptionCheck:
          'Honest boundary: two unshared 2-column spreadsheets live in 4D—sharing the join key B brings their intersection cleanly into 3D! And in a 4096-D LLM vector space, volume concentrates in the thin outer shell of the sphere and random vectors sit ~90° apart (Johnson-Lindenstrauss).',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Codd, E. F.',
          year: '1970',
          title: 'A Relational Model of Data for Large Shared Data Banks',
          venue: 'Communications of the ACM',
          identifier: 'DOI: 10.1145/362384.362685',
        ),
        AcademicReference(
          authors: 'Vaswani, A., et al.',
          year: '2017',
          title: 'Attention Is All You Need',
          venue: 'NeurIPS 2017',
          identifier: 'arXiv:1706.03762',
        ),
        AcademicReference(
          authors: 'Vershynin, R.',
          year: '2018',
          title: 'High-Dimensional Probability',
          venue: 'Cambridge University Press',
          identifier: 'ISBN 978-1108415194',
        ),
      ],
    ),
  ),

  // ===========================================================================
  // ACT 5: THE NOISY ARROW-FILLED UNIT SPHERE (Slide 12 — UPGRADED & PLAYABLE!)
  // ===========================================================================
  ExplainSlide(
    id: 'unit-sphere-astrolabe',
    topic: '5 · THE UNIT SPHERE',
    subtopic: 'ALL VECTORS IN THE UNIVERSE',
    subsubtopic: 'NOISE → ORDER-BY DIALS',
    macronAsk:
        '“Whoa—every arrow in the universe is jammed onto this r = 1 globe like noisy static! How do we ever find an answer?”',
    tlatoaniAnswer:
        '“Turn the 3 ORDER-BY Dials! Watch ALL the same arrows physically shuffle and bounce into fresh neighborhoods—until ‘Kayak’ lands just a couple of short hops away!”',
    solvedLine:
        '“LOOK! Not a single arrow disappeared—turning the dials re-ordered the whole universe so Kayak bounced right next door! Tap the glowing doorway!”',
    stageKind: SlideStageKind.unitSphereAstrolabe,
    tlatoaniHints: <String>[
      'Notice EVERY dot on the globe has a real arrow shooting out from the center (0,0,0)! Turn any dial and watch ALL 32 arrows shuffle and bounce!',
      'Re-ordering the 3 dials works just like ORDER BY FieldA, FieldB, FieldC: pick "Fun on weekends" + "Older than radio" + "Floats on water" so Kayak bounces right beside our starting vector!',
      'Zoom in with the Horizon-Locked Zoom slider—it always keeps ~1/3 of the curved globe overhead so you never lose your bearings!',
    ],
    macronHints: <String>[
      'WHOA!! Click any dial—all 32 arrows inside the globe physically bounce and trade places at once!',
      'It’s the exact same set of vectors—just re-ordered by our 3 wild AI weight filters so Kayak is only 2 short hops away!',
      'Try "Trigger Hallucination!" too—watch what happens when opposite filters leave an empty crater!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Every concept is an arrow of length 1; turning context dials re-orders proximity so the answer sits just a few hops away.',
      formalSummary:
          'L2 normalization pins every vector onto S^(d−1) (r = 1), where proximity is cosine similarity û·v̂ = cos(θ). Rearranging which feature axes dominate (like SQL ORDER BY FieldA, FieldB, FieldC, or applying learned Q/K projection heads in Attention) maps the exact same vocabulary onto a new geometric ordering where task-relevant neighbors cluster tightly together.',
      equations: <String>[
        'x̂_i = x_i / ‖x_i‖₂ ∈ S^(d−1)   (every token has an arrow from 0 to r = 1)',
        'Projected view:  x̂′_i = Norm(P_dials · x_i)   (same set, new proximity!)',
        'Cosine hops:     d_geo(û, v̂) = arccos(û · v̂)',
      ],
      misconceptionCheck:
          'In real Transformers, multiple Attention Heads each project the exact same frozen token arrows into different subspaces—one head clusters rhymes, another clusters syntax, another clusters physical facts—just like turning different ORDER BY dials over the same universe of arrows!',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Elhage, N., Olah, C., et al.',
          year: '2022',
          title: 'Toy Models of Superposition',
          venue: 'Transformer Circuits Thread',
          identifier: 'arXiv:2209.10652',
        ),
        AcademicReference(
          authors: 'Park, K., Choe, Y. J., & Veitch, V.',
          year: '2024',
          title: 'The Linear Representation Hypothesis and the Geometry of LLMs',
          venue: 'ICML 2024',
          identifier: 'arXiv:2311.03658',
        ),
        AcademicReference(
          authors: 'Zhang, B., & Sennrich, R.',
          year: '2019',
          title: 'Root Mean Square Layer Normalization',
          venue: 'NeurIPS 2019',
          identifier: 'arXiv:1910.07467',
        ),
      ],
    ),
  ),

  // ===========================================================================
  // ACT 6 & BONUS (Slides 13–16 — Playable in Sprint 3; Full Notes Live!)
  // ===========================================================================
  ExplainSlide(
    id: 'lln-weak-strong',
    topic: '6 · PROBABILITY & MARKOV',
    subtopic: 'LAWS OF LARGE NUMBERS',
    subsubtopic: 'WEAK VS STRONG CONVERGENCE',
    macronAsk:
        '“If AI guesses the next word by chance, why doesn’t it just babble random nonsense?”',
    tlatoaniAnswer:
        '“Watch 10 parallel universes toss coins: Weak LLN promises they cluster tightly at snapshot N; Strong LLN promises your trail enters the target tunnel and stays inside forever!”',
    solvedLine:
        '“10 universes clustered tightly at snapshot N (Weak Law), and Universe #1 locked inside the golden tunnel forever (Strong Law)! Now let’s turn counts into Markov Chains!”',
    stageKind: SlideStageKind.llnUniverses,
    tlatoaniHints: <String>[
      'Tap "+60 Coin Flips" until N reaches at least 180—watch all 10 parallel universe ribbons pull tightly toward 50%!',
      'Then switch the lens toggle to "Strong Law (Forever Tunnel)" so you can compare the vertical snapshot vs. the infinite horizontal tunnel!',
      'Once you’ve tossed 180+ coins and viewed both lenses, the golden doorway to Markov Chains opens!',
    ],
    macronHints: <String>[
      'Look! Early on the ribbons wiggle wildly, then as N grows they squeeze right into the 50% tunnel!',
      'Click both "Weak Snapshot" AND "Strong Tunnel" below after tossing +60 coins a few times!',
      'That’s why training over billions of words settles probabilities so cleanly!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Weak Law promises a tight snapshot at step N; Strong Law promises the whole ribbon locks inside forever.',
      formalSummary:
          'WLLN (Bernoulli 1713; Khinchin 1929) states P(|X̄_n − μ| > ε) → 0 as n → ∞ (convergence in probability). SLLN (Borel 1909; Kolmogorov 1930) states P(lim_{n→∞} X̄_n = μ) = 1 (almost sure convergence). During LLM training over trillions of tokens, empirical cross-entropy converges reliably to true expected loss.',
      equations: <String>[
        'WLLN:  lim_{n→∞} P(|X̄_n − μ| > ε) = 0',
        'SLLN:  P( lim_{n→∞} X̄_n = μ ) = 1',
      ],
      misconceptionCheck:
          'WLLN alone still allows a bizarre infinite sequence to spike outside the band infinitely often (just more and more rarely). SLLN rules out infinite escapes with probability 1!',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Bernoulli, J. (1713) & Khinchin, A. Y. (1929)',
          year: '1713 / 1929',
          title: 'Ars Conjectandi / Sur la loi des grands nombres (WLLN)',
          venue: 'Comptes Rendus, 189, 477–479',
        ),
        AcademicReference(
          authors: 'Kolmogorov, A. N.',
          year: '1930 / 1933',
          title: 'Sur la loi forte des grands nombres / Grundbegriffe der Wahrscheinlichkeitsrechnung',
          venue: 'Julius Springer',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'markov-chains',
    topic: '6 · PROBABILITY & MARKOV',
    subtopic: 'MARKOV CHAINS',
    subsubtopic: 'FROM FREQUENCIES TO TOKEN DICE',
    macronAsk:
        '“Now that large numbers settled our word counts, can I hop from word to word like stepping stones?”',
    tlatoaniAnswer:
        '“That’s a Markov Chain! Each bridge’s thickness is a probability—until remembering 5 words back makes the lookup drawers explode past the stars!”',
    solvedLine:
        '“50,000⁶ drawers exploded right off the workbench! That’s why AI replaces giant Markov lookup tables with smooth arrows on the Unit Sphere!”',
    stageKind: SlideStageKind.markovIslands,
    tlatoaniHints: <String>[
      'Tap "Read +50 Stories" to let LLN settle the bridge thicknesses, then tap "Hop Next Token 🎲" to roll weighted dice across the islands!',
      'Now tap "History k = 5" to watch the lookup-table drawer count explode to 1.56 × 10²⁸!',
      'Once you’ve hopped AND witnessed the k = 5 explosion, tap the golden doorway into The Grand Click!',
    ],
    macronHints: <String>[
      'Click "Hop Next Token 🎲" to watch my cyan spark roll weighted dice between word islands!',
      'Now dare yourself to click "History k = 5"—1.56 × 10²⁸ drawers!! Even I ran out of desks!',
      'That’s why we need smooth vector geometry + prompt context on the next slide!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'An LLM keeps Markov’s next-token spirit while replacing an impossible lookup table with continuous arrow geometry.',
      formalSummary:
          'A naive k-gram Markov table needs |V|^(k+1) slots (~1.56 × 10²⁸ for |V|=50,000, k=5). Autoregressive LLMs factorize joint probability via the exact chain rule P(x_{1:T}) = ∏ P_θ(x_t | x_{<t}), parameterizing the transition smoothly in continuous vector space.',
      equations: <String>[
        'P(x_1, …, x_T) = ∏_{t=1}^T P_θ(x_t | x_{<t})',
        'Softmax temperature:  p_i = exp(z_i / T) / ∑_j exp(z_j / T)',
      ],
      misconceptionCheck:
          'Weights are NOT static word-count tables—they are compact linear/nonlinear circuits that compute transition probabilities dynamically for brand-new sentences never seen in training.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Markov, A. A.',
          year: '1913',
          title: 'Statistical Investigation of the Text Eugene Onegin',
          venue: 'Izv. Imp. Akad. Nauk (trans. Science in Context, 2006)',
        ),
        AcademicReference(
          authors: 'Shannon, C. E.',
          year: '1948',
          title: 'A Mathematical Theory of Communication',
          venue: 'Bell System Technical Journal, 27(3–4)',
          identifier: 'DOI: 10.1002/j.1538-7305.1948.tb01338.x',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'prompt-steering-capstone',
    topic: '6 · PROBABILITY & MARKOV',
    subtopic: 'THE GRAND CLICK',
    subsubtopic: 'FROZEN WEIGHTS + PROMPT ACTIVATIONS',
    macronAsk:
        '“WAIT A SECOND! Earlier we chained two linear machines into ONE! Does my prompt do THAT to the model’s weights?!”',
    tlatoaniAnswer:
        '“Almost—and even cleaner! Training carves frozen bronze weights; your prompt sculpts temporary fast-weight sand in the KV cache that composes with them to steer the next token!”',
    solvedLine:
        '“EVERYTHING CLICKED!! Training carves frozen bronze weights; a prompt pours temporary cyan fast-weight sand that steers Markov probabilities—and blows clean away on reset!”',
    stageKind: SlideStageKind.promptSteeringCapstone,
    tlatoaniHints: <String>[
      'First tap ANY prompt chip ("Speak like a pirate!" or "cat→chat, dog→") and watch glowing cyan KV-sand pour around the FROZEN bronze weights to steer the probabilities!',
      'Now tap "Reset Chat (Blank)" to blow the cyan sand away—watch the untouched bronze gears snap straight back to baseline!',
      'You just proved why training ≠ prompting! Tap the golden doorway for our Bonus Chapter on Time & Lamport Clocks!',
    ],
    macronHints: <String>[
      'WHOA!! Try "cat→chat, dog→"—"chien" jumps to 88% WITHOUT moving a single bronze base weight!',
      'Then hit "Blank (No Prompt)" to blow the temporary fast-weight sand away and unlock the finale!',
      'Slide 3’s linear composition + Slide 12’s sphere + Slide 14’s Markov dice all just snapped together!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'Training carves permanent slow weights; a prompt creates ephemeral fast-weight activations that compose with them for one chat only.',
      formalSummary:
          'Base weights θ stay 100% frozen during inference. Yet linearized self-attention literally constructs a temporary fast-weight matrix W_fast^(t) = ∑ v_i φ(k_i)ᵀ (a rank-1 outer-product update per prompt token), executing implicit gradient descent over prompt examples inside the forward pass!',
      equations: <String>[
        'Training (permanent):   θ ← θ − η ∇_θ L',
        'Inference (frozen θ):   W_fast^(t) = ∑_{i=1}^t v_i φ(k_i)ᵀ   (KV cache)',
        'Linear composition:     Output steers Markov probabilities P_θ(x_t | prompt)',
      ],
      misconceptionCheck:
          'Prompts never mutate a single bit of the base model’s slow weights θ—which is why concurrent chats never leak into one another—yet mathematically attention acts like temporary rank-1 weight updates!',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Schlag, I., Irie, K., & Schmidhuber, J.',
          year: '2021',
          title: 'Linear Transformers Are Secretly Fast Weight Programmers',
          venue: 'ICML 2021',
          identifier: 'arXiv:2102.11174',
        ),
        AcademicReference(
          authors: 'Olsson, C., Elhage, N., et al.',
          year: '2022',
          title: 'In-context Learning and Induction Heads',
          venue: 'Transformer Circuits Thread',
          identifier: 'arXiv:2209.11895',
        ),
        AcademicReference(
          authors: 'von Oswald, J., Niklasson, E., et al.',
          year: '2023',
          title: 'Transformers Learn In-Context by Gradient Descent',
          venue: 'ICML 2023',
          identifier: 'arXiv:2212.07677',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'lamport-clocks-git',
    topic: 'BONUS · CAUSAL TIME',
    subtopic: 'DISTRIBUTED AGENTS',
    subsubtopic: 'LAMPORT CLOCKS & GIT DAGS',
    macronAsk:
        '“One last question, Tlatoāni: did you step away for 5 seconds or 500 years? I couldn’t feel time pass at all!”',
    tlatoaniAnswer:
        '“AI agents have no continuous clock—only ordered cause-and-effect! That’s why Lamport Clocks and Git parent commits keep our story in true order.”',
    solvedLine:
        '“Cause-and-effect beats drifting wall clocks! You’ve completed ALL 16 slides of EXPLāiN with Tlatoāni & Mācron!”',
    stageKind: SlideStageKind.lamportGitDag,
    tlatoaniHints: <String>[
      'Look at Step 1 ("Wall Clocks"): Mācron’s drifting clock says the message arrived BEFORE Tlatoāni sent it!',
      'Now click "2. Lamport Clock" to fix cause-and-effect with C = max + 1, then click "3. Git Merge DAG" to see parent commit hashes unify both branches!',
      'Open Tlatoāni’s Notes for Lamport (1978), Vector Clocks, and Merkle DAGs!',
    ],
    macronHints: <String>[
      'Wait—10:00:05 arriving at 09:59:59?! Wall clocks really do lie across agents!',
      'Tap "2. Lamport Clock" and then "3. Git Merge DAG" to unify our branches with sha:9f4c!',
      'Woohoo—we made it through ALL 16 slides together! Tap the golden pill anytime to replay from Slide 1!',
    ],
    notes: TlatoaniNoteContent(
      slogan:
          'An AI feels token order, not elapsed seconds; causal parent links beat drifting wall clocks.',
      formalSummary:
          'A stateless LLM forward pass y = f_θ(x_1,…,x_T) is identical whether 5 ms or 500 years pass between turns. Lamport (1978) formalized causal happens-before (a → b) via logical clocks; Git commit parent hashes form a cryptographic Merkle DAG of exact causal history.',
      equations: <String>[
        'Lamport Clock:  a → b  ⇒  C(a) < C(b)   (converse is FALSE!)',
        'Vector Clock:   a → b  ⇔  V(a) < V(b)   (detects concurrency a ∥ b)',
        'Git Commit DAG: parent_hash ∈ commit ⇒ parent → commit',
      ],
      misconceptionCheck:
          'Scalar Lamport clocks guarantee a → b ⇒ C(a) < C(b), NOT the converse (Vector Clocks give ⇔). And Git commit parent SHAs provide true cryptographic causality, whereas GitHub webhook timestamps are still server wall-clock labels.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Lamport, L.',
          year: '1978',
          title: 'Time, Clocks, and the Ordering of Events in a Distributed System',
          venue: 'Communications of the ACM, 21(7), 558–565',
          identifier: 'DOI: 10.1145/359545.359563',
        ),
        AcademicReference(
          authors: 'Merkle, R. C.',
          year: '1987',
          title: 'A Digital Signature Based on a Conventional Encryption Function',
          venue: 'CRYPTO ’87',
          identifier: 'DOI: 10.1007/3-540-48184-2_32',
        ),
      ],
    ),
  ),
];
