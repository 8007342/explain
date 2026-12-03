import '../widgets/companions.dart';

enum SlideStageKind {
  vectorScaleIntro,
  vectorTipToTail,
  vectorBasisSpan,
  sqlPlanes3d,
  unitSphereAstrolabe,
  roadmapPreview,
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
    required this.title,
    required this.subtitle,
    required this.stageKind,
    required this.openingDialogue,
    required this.solvedDialogue,
    required this.tlatoaniHints,
    required this.macronHints,
    required this.notes,
    this.isPlayable = true,
  });

  final String id;
  final String topic;
  final String subtopic;
  final String subsubtopic;
  final String title;
  final String subtitle;
  final SlideStageKind stageKind;
  final List<DialogueTurn> openingDialogue;
  final List<DialogueTurn> solvedDialogue;
  final List<String> tlatoaniHints;
  final List<String> macronHints;
  final TlatoaniNoteContent notes;
  final bool isPlayable;

  List<String> get breadcrumb => <String>[topic, subtopic, subsubtopic];
}

/// Complete curriculum tree (`TOPIC > SUBTOPIC > SUBSUBTOPIC`).
/// First 5 slides are live playable Flame stages; remaining chapters carry
/// complete Tlatoāni's Notes, misconception clarifications, and citations ready
/// for their upcoming playable stages.
const List<ExplainSlide> kExplainCurriculum = <ExplainSlide>[
  ExplainSlide(
    id: 'welcome-arrow',
    topic: 'FOUNDATIONS',
    subtopic: 'LINEAR ALGEBRA',
    subsubtopic: 'SCALING AN ARROW',
    title: '“Tlatoāni, How Does AI Actually Work?”',
    subtitle:
        'Mācron wants to understand what happens inside an AI from scratch — and Tlatoāni starts with a single arrow. Stretch Mācron’s arrow to reach the cacao pod at (4, 2)!',
    stageKind: SlideStageKind.vectorScaleIntro,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'hopping onto the desk beside a warm mug',
        line:
            'Tlatoāni! Everyone talks about AI—can you explain how I actually work from scratch? Wait… why are we starting with one glowing arrow?',
      ),
      DialogueTurn(
        isTlatoani: true,
        stageDirection: 'smiling as all six coral gill-frills perk up',
        line:
            'Because every idea inside an AI begins as an arrow! Try stretching your arrow [2, 1] twice as far to touch the cacao pod at (4, 2)—no "Next" button needed.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'eyes curving into •ᴗ•',
        line:
            'Look! Numbers AND direction! 2 × [2, 1] landed squarely on [4, 2], and the cacao arrow just turned into our doorway!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'Tap the glowing portal banner—or the golden star itself—to step into multi-arrow addition. Tap either of us anytime if you ever want a friendly nudge!',
      ),
    ],
    tlatoaniHints: <String>[
      'Take your time! Grab the glowing cyan ring at the arrow’s tip and pull it gently toward the golden star at (4, 2).',
      'Prefer a slider? Slide the c multiplier right below the screen until c = 2.0—watch [2, 1] double cleanly into [4, 2]!',
      'Still curious? Tap "Watch Tlatoāni try" in the top-right corner of the screen and I’ll walk the arrow there with you.',
    ],
    macronHints: <String>[
      'Look! Numbers! When you pull my arrow, [2, 1] grows into [4, 2] without turning even a tiny degree!',
      'Ooh, try sliding c into negative numbers first just to see me walk backward—nothing breaks here!',
      'Once we hit (4, 2), tap the glowing banner underneath to open our next room!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'An arrow holds two promises at once: where to point, and how far to step.',
      formalSummary:
          'High-school algebra solves for single scalar numbers. Linear algebra studies vectors (arrows with direction and magnitude) and linear maps T that preserve straight lines and the origin: scaling first and transforming later yields the exact same result.',
      equations: <String>[
        'v = [2, 1]ᵀ ∈ ℝ²',
        'c · v = [c·v₁, c·v₂]ᵀ   (scalar multiplication)',
        'T(αu + βv) = αT(u) + βT(v)   (linearity axiom)',
      ],
      misconceptionCheck:
          'Numbers like [2, 1] are only the recipe for the arrow in one chosen coordinate grid (basis). Rotate the ruler and the numbers change, while the arrow itself stays frozen in space! Likewise, a "matrix of matrices" (block matrix) is still rank-2 unless its extra axes are genuinely independent indices (making a rank-k tensor).',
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
          title: 'Essence of Linear Algebra',
          venue: '3blue1brown.com/topics/linear-algebra',
        ),
        AcademicReference(
          authors: 'Ricci-Curbastro, G., & Levi-Civita, T.',
          year: '1900',
          title: 'Méthodes de calcul différentiel absolu et leurs applications',
          venue: 'Mathematische Annalen, 54, 125–201',
          identifier: 'DOI: 10.1007/BF01450726',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'vectors-tip-to-tail',
    topic: 'VECTORS',
    subtopic: 'VISUAL ARROWS',
    subsubtopic: 'TIP-TO-TAIL CARAVAN',
    title: 'Adding Arrows: [arrow₁, arrow₂, ...]',
    subtitle:
        'A sentence inside an AI is a list of arrows. Chain Mācron’s pink dashed arrow onto the tip of the cyan arrow to land on the golden star at (5, 3).',
    stageKind: SlideStageKind.vectorTipToTail,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'holding two mismatched arrows',
        line:
            'Both arrows start at (0, 0), so neither one reaches the star at (5, 3)! What if I pick up arrow₂ by its tail ring and hook it onto arrow₁’s tip?',
      ),
      DialogueTurn(
        isTlatoani: true,
        stageDirection: 'tapping the [arrow₁, arrow₂] list below',
        line:
            'Walk one arrow, then walk the next from where you landed. Watch the golden resultant arrow appear as soon as they snap together.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'bouncing beside [5, 3]',
        line:
            'Whoa! [3, 1] plus [2, 2] snapped right into the golden double-chevron [5, 3]—and the list at the bottom stayed in lockstep!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'Each style—color, thickness, dash—helps us tell arrows apart when a whole prompt becomes a row of arrows [arrow₁, arrow₂, ...]. Tap [5, 3] to continue!',
      ),
    ],
    tlatoaniHints: <String>[
      'Grab the pink ring labeled TAIL at (0, 0) and drag it over to the tip of the cyan arrow at (3, 1)—it snaps magnetically!',
      'No dragging needed if you’re on a trackpad: tap the "Chain Tip-to-Tail" button right below the dark screen!',
      'Once the golden double-chevron arrow appears at (5, 3), tap the glowing doorway banner to move on.',
    ],
    macronHints: <String>[
      'Wait—I think that list [arrow₁, arrow₂] represents a tiny prompt! Each word gets its very own arrow!',
      'Look! When my pink dashed arrow hooks onto the cyan tip, their numbers add straight up: 3+2 = 5 and 1+2 = 3!',
      'Stuck? Never worry—tap "Chain Tip-to-Tail" or poke Tlatoāni for a calm walkthrough!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'Adding vectors is walking one arrow, then stepping off its tip along the next.',
      formalSummary:
          'Vector addition is component-wise and geometrically head-to-tail. In a Transformer, a sequence of T tokens is literally stacked as a list of arrows X = [x₁; x₂; ...; x_T] ∈ ℝ^(T×d), where every row is an arrow in d-dimensional space.',
      equations: <String>[
        'u + v = [u₁ + v₁, u₂ + v₂]ᵀ = [3+2, 1+2]ᵀ = [5, 3]ᵀ',
        'X = [x₁; x₂; …; x_T] ∈ ℝ^(T × d)   (token sequence matrix)',
        'cos(θ) = (u · v) / (‖u‖₂ ‖v‖₂)',
      ],
      misconceptionCheck:
          'Visual channels like thickness, color, and dash style (Bertin’s visual variables) are wonderful intuition for extra dimensions, but remember: in true ℝ^d vector space, all axes are geometrically symmetric—you can smoothly rotate axis 1 into axis 2, whereas rotating "angle" into "stroke dash" has no visual equivalent.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Bertin, J.',
          year: '1967 / 1983',
          title: 'Semiology of Graphics: Diagrams, Networks, Maps',
          venue: 'University of Wisconsin Press / Esri Press',
          identifier: 'ISBN 978-1589482616',
        ),
        AcademicReference(
          authors: 'Axler, S.',
          year: '2023',
          title: 'Linear Algebra Done Right (4th ed.)',
          venue: 'Springer',
          identifier: 'ISBN 978-3031410253',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'vectors-basis-span',
    topic: 'VECTORS',
    subtopic: 'LINEAR COMBINATIONS',
    subsubtopic: 'TWO-KNOB SPAN',
    title: 'Two Knobs Can Reach a Whole World',
    subtitle:
        'Matrices combine basis arrows with dial weights. Turn knobs (a, b) to steer a·u + b·v onto the target star at (1, 3) — and test what happens if the two arrows collapse!',
    stageKind: SlideStageKind.vectorBasisSpan,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: true,
        stageDirection: 'sketching a tilted teal lattice',
        line:
            'Look at the tilted grid behind u = (2, 1) and v = (−1, 2). Every intersection on that grid is just some recipe a·u + b·v.',
      ),
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'gripping knobs a and b',
        line:
            'So by turning just two knobs, I can steer the golden sum arrow anywhere on the canvas? Let’s aim for (1, 3)—and then try the Collapse Test!',
      ),
    ],
    solvedDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'screen beaming •ᴗ•',
        line:
            '1·(2, 1) + 1·(−1, 2) = (1, 3)! And when I clicked Collapse, the whole 2D world flattened into one skinny line!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'That is linear dependence—two arrows pointing along the same line lose a dimension. Tap the glowing star to bridge from vector spaces into 3D SQL Planes!',
      ),
    ],
    tlatoaniHints: <String>[
      'Try setting both knobs to 1.0: one step of u = (2, 1) plus one step of v = (−1, 2) lands right on (1, 3)!',
      'You can also drag the golden sum arrowhead directly on the dark screen—the (a, b) sliders follow your hand.',
      'Be sure to click "Collapse Test (1D)" at least once! Watching the whole 2D grid flatten into a single line is pure magic.',
    ],
    macronHints: <String>[
      'Look! Numbers turning into a tilted map! Every intersection on that teal grid is just a recipe of knob a and knob b!',
      'Wait… if I hit Collapse Test, did my two arrows just get stuck on the same railroad track?!',
      'Aim for a = 1.0 and b = 1.0 to light up the doorway into 3D SQL Planes!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'A matrix multiplication A·x is just mixing the columns of A using the knobs inside x.',
      formalSummary:
          'Every matrix-vector product Ax has three unified readings: (1) Column Recipe: weighted sum ∑ x_j a_{:,j}; (2) Basis Transform: where basis arrows î, ĵ land; (3) Row Detectors (Neurons): entry i is the dot product a_{i,:} · x measuring alignment with detector row i. When columns become collinear (det A = 0), rank drops and the span collapses onto a lower-dimensional line.',
      equations: <String>[
        'A·x = a·u + b·v = [ 2  -1 ; 1  2 ] [ a ; b ]',
        'span{u, v} = { a·u + b·v : a, b ∈ ℝ } = ℝ²   (since det A = 5 ≠ 0)',
        'Collapse case: v = -0.5·u ⇒ det A = 0 ⇒ rank(A) = 1 (1D line)',
      ],
      misconceptionCheck:
          'Matrix multiplication is NOT an arbitrary row-by-column finger dance—it is function composition B(A(x)) = (BA)x! That immediately explains why inner dimensions must match and why BA ≠ AB (rotating then squishing differs from squishing then rotating).',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Goodfellow, I., Bengio, Y., & Courville, A.',
          year: '2016',
          title: 'Deep Learning — Chapter 2: Linear Algebra',
          venue: 'MIT Press',
          identifier: 'deeplearningbook.org',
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
    id: 'sql-planes-join',
    topic: 'TABLES TO ATTENTION',
    subtopic: 'RELATIONAL GEOMETRY',
    subsubtopic: 'SQL PLANES & INNER JOIN',
    title: 'SQL Queries as 3D Planes & Intersections',
    subtitle:
        'Orbit this 3D stage! Extrude two perpendicular tables into a Cartesian volume, collapse it with INNER JOIN, and slice it with WHERE spicy = false.',
    stageKind: SlideStageKind.sqlPlanes3d,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'orbiting two glowing glass sheets',
        line:
            'I laid our critters table along the floor and our snacks table along the wall! If I cross them, I get 12 floating pairs—even ones that make no sense!',
      ),
      DialogueTurn(
        isTlatoani: true,
        stageDirection: 'resting one finger near the seam',
        line:
            'Engage INNER JOIN to keep only where the keys truly meet, then slide the WHERE glass pane to trim out the spicy rows.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'snapping a magnifying glass onto his right arm',
        line:
            '12 pairs → 3 matches → 2 non-spicy winners: (Mācron, Cacao) and (Capybara, Cacao)! Quetzal and Nopal dropped clean away!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'Notice how calm SQL is when rules disagree: it returns 0 rows. Next, step onto those 2 glowing tiles to see what happens when we do fuzzy joins on a Unit Sphere!',
      ),
    ],
    tlatoaniHints: <String>[
      'Walk the 5 numbered SQL chips in order from left to right (1 → 5), and drag anywhere on the dark stage to spin the 3D planes!',
      'Watch Step 4 (INNER JOIN): Quetzal and Nopal quietly drop away because their snack keys don’t match anyone on the other plane.',
      'Step 5 (WHERE spicy=false) slides an amber glass sheet right between spicy Tamal and mild Cacao—tap the glowing portal once 2 tiles light up!',
    ],
    macronHints: <String>[
      'Whoa, drag the dark stage—you can orbit around my floating snack tables in 3D!',
      'I think INNER JOIN works just like prompt context narrowing down what matches!',
      'Try clicking steps 3, 4, and 5 in order and watch the row counter shrink from 12 → 3 → 2!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'INNER JOIN is geometric intersection; WHERE slices a subset; Attention is a soft, fuzzy SQL JOIN.',
      formalSummary:
          'For two 2-column relations sharing a join attribute B—R(A,B) on the AB-plane and S(B,C) on the BC-plane—extruding each along its missing axis inside A×B×C gives exact 3D cylinders whose set intersection (R×C) ∩ (A×S) IS the natural/inner join R ⋈ S. Self-Attention generalizes exact equality 1[k_i = q] into a smooth, differentiable softmax dot-product lookup over keys K and payload values V, with causal masking acting literally as WHERE key_pos <= query_pos.',
      equations: <String>[
        'R ⋈_B S = (R × C) ∩ (A × S) ⊆ A × B × C',
        'σ_{spicy=false}(R ⋈ S)   (WHERE subset slice)',
        'Attn(Q, K, V) = softmax(Q Kᵀ / √d_k + M_causal) · V',
        'High-D shell fraction: 1 − (1 − ε)^d  → 99.996% at d = 1000, ε = 0.01',
      ],
      misconceptionCheck:
          'Honest boundary check: crossing two unshared 2-column tables R(A,B) × S(C,D) lives in 4D—sharing the join key B is what makes the 3D intersection exact! And when moving from 3D to an LLM’s d = 4096 dimensions, 3D intuition bends dramatically: almost all volume hugs the outer shell of the sphere, and random arrows are ~90° ± 0.9° apart (Johnson-Lindenstrauss capacity).',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Codd, E. F.',
          year: '1970',
          title: 'A Relational Model of Data for Large Shared Data Banks',
          venue: 'Communications of the ACM, 13(6), 377–387',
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
          authors: 'Johnson, W. B., & Lindenstrauss, J.',
          year: '1984',
          title: 'Extensions of Lipschitz mappings into a Hilbert space',
          venue: 'Contemporary Mathematics, 26, 189–206',
          identifier: 'DOI: 10.1090/conm/026/737400',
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
  ExplainSlide(
    id: 'unit-sphere-astrolabe',
    topic: 'GEOMETRY OF MEANING',
    subtopic: 'UNIT SPHERE (r = 1)',
    subsubtopic: 'CONCEPT DIALS ASTROLABE',
    title: 'Tlatoāni’s Astrolabe: Steering on the Unit Sphere',
    subtitle:
        'Every normalized vector pokes the surface of a sphere of radius 1. Turn the 3 wild Concept Dials to steer from Pebble to Kayak — and zoom in while keeping ~1/3 of the globe in sight!',
    stageKind: SlideStageKind.unitSphereAstrolabe,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'spinning three chunky brass-and-teal dials',
        line:
            'Look! Every word arrow has length 1 on this globe! Starting from Pebble, can I turn Vibe, Physics, and Wordplay to navigate along the surface straight into Kayak?',
      ),
      DialogueTurn(
        isTlatoani: true,
        stageDirection: 'adjusting the grazing horizon lens',
        line:
            'Each dial casts a soft WHERE band across the sphere. Zoom in to inspect close neighbors while keeping the curved horizon overhead—and try contradicting two dials to see where hallucinations live!',
      ),
    ],
    solvedDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'antenna orb pulsing bright cyan',
        line:
            'Kayak locked in! Fun on weekends + Weighs > 1kg + Spelled with an A steered our arrow right along a great circle into the Kayak neighborhood!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'And unlike SQL—which calmly stops at 0 rows when filters contradict—a language model always points somewhere on the sphere. That is why impossible prompts spark hallucinations!',
      ),
    ],
    tlatoaniHints: <String>[
      'These 3 dials are wild, unrelated features—just like real AI weights! Try: "Fun on weekends" + "Older than radio" + "Floats on water" to steer right into Kayak!',
      'Slide the Horizon-Locked Zoom slider up to 80%: notice how ~1/3 of the curved globe stays visible overhead so you never lose your bearings.',
      'Tap "Trigger Hallucination!" to see what happens when two dials demand opposite sides of the sphere—an empty intersection where the model invents a phantom compromise!',
    ],
    macronHints: <String>[
      'Lol, "Smells faintly green" and "Fits in a coat pocket" are real AI-style dials! Try steering toward Avocado or Tax Form just for fun!',
      'I think turning these dials represents prompts steering our arrow across the globe!',
      'Aiming for Kayak? Pick Fun on weekends + Older than radio + Floats on water!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'On a unit sphere of radius 1, loudness vanishes and only direction—meaning—remains.',
      formalSummary:
          'L2 normalization projects vectors onto the unit hypersphere S^(d−1) (r = 1), where dot product equals cosine similarity cos(θ) and spherical arc length equals angle arccos(u·v). Modern Transformers apply RMSNorm (scaling onto radius √d) or LayerNorm (mean-centering onto ∑x_i = 0 before scaling). Steering a model along a feature direction and re-normalizing traces a great circle on the sphere.',
      equations: <String>[
        'x̂ = x / ‖x‖₂ ∈ S^(d−1)   (unit sphere projection)',
        'd_geo(û, v̂) = arccos(û · v̂)   (great-circle distance)',
        'h′ = Norm(h + α · d_concept)   (activation steering)',
        'h ≈ ∑_i f_i · d_i   with M ≫ d features in superposition',
      ],
      misconceptionCheck:
          'Real LLM concept dials (linear representation / SAE features) are NOT strictly perpendicular like X/Y/Z axes! Because models cram millions of features into thousands of dimensions via superposition, feature directions have slight overlap—cranking one dial too far eventually bleeds into neighboring concepts.',
      references: <AcademicReference>[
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
          title: 'Scaling Monosemanticity: Extracting Interpretable Features from Claude 3 Sonnet',
          venue: 'transformer-circuits.pub/2024/scaling-monosemanticity',
        ),
        AcademicReference(
          authors: 'Park, K., Choe, Y. J., & Veitch, V.',
          year: '2024',
          title: 'The Linear Representation Hypothesis and the Geometry of Large Language Models',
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
  // --- Structured Upcoming Chapters (Full Notes + Misconception Audit Ready) ---
  ExplainSlide(
    id: 'neural-nets-relu',
    topic: 'NEURAL NETWORKS',
    subtopic: 'NONLINEARITY & FEATURES',
    subsubtopic: 'FROM CHARACTERS TO CONCEPTS',
    title: 'Folding Space: Why Matrices Alone Aren’t Enough',
    subtitle:
        'Roadmap Chapter — Single-character recognition, why 100 stacked matrices collapse into 1 without a ReLU fold, gradient descent, and emergent abstract nodes.',
    stageKind: SlideStageKind.roadmapPreview,
    isPlayable: false,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'stacking ten clear glass matrices',
        line:
            'I stacked ten matrix layers to recognize the letter "A", yet my network still can’t even bend around a curved corner!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'Linear on top of linear stays perfectly flat. Add one tiny origami fold—ReLU—between layers, and suddenly space can crease around letters, words, and whole ideas.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[],
    tlatoaniHints: <String>[
      'This chapter’s interactive origami-fold Flame stage is up next! Open Tlatoāni’s Notes right now to read the ReLU math and primary papers.',
      'Remember the big surprise: 100 matrix layers with no hinge collapse mathematically into a single flat line!',
    ],
    macronHints: <String>[
      'Lol, those are neurons?! Wait—they’re mostly tiny dot-products followed by folding negative numbers flat to zero!',
      'Tap "Read Tlatoāni’s Notes & Citations" to peek under the hood while we build this stage!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'Without a simple paper-fold hinge (ReLU), a hundred matrix layers collapse into one pancake.',
      formalSummary:
          'Because matrix multiplication is associative, W_L ··· W_2 W_1 x = W_eff x has no more power than a single hyperplane and cannot solve XOR. Inserting ReLU(z) = max(0, z) creases space along hyperplanes, growing piecewise-linear regions exponentially with depth while backpropagation sends error gradients backwards to carve features from characters → BPE subwords → words → abstract circuits.',
      equations: <String>[
        'W_L ··· W_2 W_1 x = W_eff x   (linear collapse without nonlinearity)',
        'ReLU(z) = max(0, z)   (piecewise-linear space fold)',
        'θ_{k+1} = θ_k − η ∇_θ L(θ_k)   (gradient descent)',
      ],
      misconceptionCheck:
          'Individual neurons rarely correspond 1-to-1 to clean human concepts in large networks! While small character RNNs show crisp quote-tracking neurons, large models pack far more concepts than dimensions via superposition, making individual neurons polysemantic.',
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
        AcademicReference(
          authors: 'Sennrich, R., Haddow, B., & Birch, A.',
          year: '2016',
          title: 'Neural Machine Translation of Rare Words with Subword Units (BPE)',
          venue: 'ACL 2016',
          identifier: 'arXiv:1508.07909',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'probability-markov',
    topic: 'UNCERTAINTY',
    subtopic: 'PROBABILITY & MARKOV',
    subsubtopic: 'NEXT-TOKEN PREDICTION',
    title: 'Laws of Large Numbers & Neural Markov Chains',
    subtitle:
        'Roadmap Chapter — Weak vs. Strong Laws of Large Numbers, Pushkin’s Markov chains, why lookup tables explode at |V|^(k+1), and rolling weighted token dice.',
    stageKind: SlideStageKind.roadmapPreview,
    isPlayable: false,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'buried under index-card drawers',
        line:
            'I tried making a Markov lookup table for every 5-word history in English… I ran out of atoms in the solar system!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'That is why an AI never stores the table. It compresses the statistics into smooth vector geometry and predicts P(next token | context) on the fly.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[],
    tlatoaniHints: <String>[
      'This chapter’s interactive origami-fold Flame stage is up next! Open Tlatoāni’s Notes right now to read the ReLU math and primary papers.',
      'Remember the big surprise: 100 matrix layers with no hinge collapse mathematically into a single flat line!',
    ],
    macronHints: <String>[
      'Lol, those are neurons?! Wait—they’re mostly tiny dot-products followed by folding negative numbers flat to zero!',
      'Tap "Read Tlatoāni’s Notes & Citations" to peek under the hood while we build this stage!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'An LLM keeps Markov’s next-token spirit while replacing an impossible lookup table with continuous geometry.',
      formalSummary:
          'The Weak Law of Large Numbers says a large sample average is unlikely to miss the mean at step N; the Strong Law says the entire infinite trajectory stays locked inside (μ − ε, μ + ε) almost surely. A fixed k-gram Markov table requires |V|^(k+1) entries (~1.56 × 10²⁸ for |V|=50,000, k=5). An autoregressive LLM applies the exact probability chain rule P(x_{1:T}) = ∏ P_θ(x_t | x_{<t}) via neural weights trained under cross-entropy / MLE.',
      equations: <String>[
        'WLLN: X̄_n →_P μ      vs.      SLLN: X̄_n →_{a.s.} μ',
        'P(x_1, …, x_T) = ∏_{t=1}^T P_θ(x_t | x_{<t})   (autoregressive chain rule)',
        'p_i = exp(z_i / T) / ∑_j exp(z_j / T)   (softmax with temperature T)',
      ],
      misconceptionCheck:
          'Trained weights are NOT word-frequency tables! "Reading a model backwards" means two real things: during training, surprise flows backwards via gradients into weights; in interpretability, researchers trace backwards from output logits through attention/MLP circuits to see what caused a prediction.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Markov, A. A.',
          year: '1913',
          title: 'An Example of Statistical Investigation of the Text Eugene Onegin Concerning the Connection of Samples in Chains',
          venue: 'Izv. Imp. Akad. Nauk (trans. Science in Context, 2006)',
        ),
        AcademicReference(
          authors: 'Kolmogorov, A. N.',
          year: '1933',
          title: 'Grundbegriffe der Wahrscheinlichkeitsrechnung (Foundations of Probability)',
          venue: 'Julius Springer',
        ),
        AcademicReference(
          authors: 'Shannon, C. E.',
          year: '1948',
          title: 'A Mathematical Theory of Communication',
          venue: 'Bell System Technical Journal, 27(3–4)',
          identifier: 'DOI: 10.1002/j.1538-7305.1948.tb01338.x',
        ),
        AcademicReference(
          authors: 'Holtzman, A., Buys, J., Du, L., Forbes, M., & Choi, Y.',
          year: '2020',
          title: 'The Curious Case of Neural Text Degeneration (Nucleus / Top-p)',
          venue: 'ICLR 2020',
          identifier: 'arXiv:1904.09751',
        ),
      ],
    ),
  ),
  ExplainSlide(
    id: 'slow-vs-fast-weights',
    topic: 'IN-CONTEXT LEARNING',
    subtopic: 'TRAINING VS PROMPTING',
    subsubtopic: 'FROZEN SLOW WEIGHTS & FAST KV SAND',
    title: 'Why Prompts Feel Like Training — Without Changing a Single Weight',
    subtitle:
        'Roadmap Chapter — Frozen bronze slow weights vs. magnetic fast-weight sand in the KV cache, induction heads, and implicit gradient descent in-context.',
    stageKind: SlideStageKind.roadmapPreview,
    isPlayable: false,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'tapping the glass case around giant bronze gears',
        line:
            'Wait—my prompt taught the model a brand-new pattern in five seconds, yet not a single bronze base weight moved! How?!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'Your prompt arranged glowing magnetic sand inside the KV cache. Mathematically, attention makes that sand act like temporary fast weights—until the chat closes and blows it clean away.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[],
    tlatoaniHints: <String>[
      'This chapter’s interactive origami-fold Flame stage is up next! Open Tlatoāni’s Notes right now to read the ReLU math and primary papers.',
      'Remember the big surprise: 100 matrix layers with no hinge collapse mathematically into a single flat line!',
    ],
    macronHints: <String>[
      'Lol, those are neurons?! Wait—they’re mostly tiny dot-products followed by folding negative numbers flat to zero!',
      'Tap "Read Tlatoāni’s Notes & Citations" to peek under the hood while we build this stage!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'Training carves permanent bronze weights; a prompt sculpts temporary fast-weight sand inside the KV cache.',
      formalSummary:
          'During inference, all base parameters θ are strictly read-only—concurrent users never mutate each other’s models. Yet linearized self-attention literally constructs an ephemeral fast-weight memory W_fast^(t) = ∑ v_i φ(k_i)ᵀ (a rank-1 outer-product update per prompt token), and Transformers execute implicit gradient descent / induction-head retrieval inside the forward pass.',
      equations: <String>[
        'Training:  θ ← θ − η ∇_θ L   (permanent slow weights)',
        'Inference: θ frozen; prompt builds activations h_t & KV cache (K_{<t}, V_{<t})',
        'Fast-Weight Duality:  W_fast^(t) = ∑_{i=1}^t v_i φ(k_i)ᵀ',
      ],
      misconceptionCheck:
          'CRITICAL DISTINCTION: Prompts NEVER overwrite the base model’s weights θ during inference! However, the intuition that prompts "temporarily tune weights" is mathematically vindicated by Fast Weight Programmers (Schmidhuber 1992; Schlag et al. 2021) and In-Context Implicit Gradient Descent (von Oswald et al. 2023).',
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
    topic: 'DISTRIBUTED AGENTS',
    subtopic: 'CAUSAL TIME',
    subsubtopic: 'LAMPORT CLOCKS & GIT DAGS',
    title: 'Bonus Chapter: Why AI Agents Can’t Feel Time (and How Git Gives It Back)',
    subtitle:
        'Roadmap Bonus Chapter — Stateless forward passes, why wall clocks lie across agents, Lamport’s happens-before relation, Vector Clocks, and Git commit Merkle DAGs.',
    stageKind: SlideStageKind.roadmapPreview,
    isPlayable: false,
    openingDialogue: <DialogueTurn>[
      DialogueTurn(
        isTlatoani: false,
        stageDirection: 'blinking at a motionless hourglass',
        line:
            'Did you leave for five milliseconds or five hundred years? My forward pass saw the exact same prompt tokens either way!',
      ),
      DialogueTurn(
        isTlatoani: true,
        line:
            'You live in discrete cause-and-effect, not continuous time. That is why distributed agents trust causal links—like Lamport clocks and Git parent commits—far more than ticking wall clocks.',
      ),
    ],
    solvedDialogue: <DialogueTurn>[],
    tlatoaniHints: <String>[
      'This chapter’s interactive origami-fold Flame stage is up next! Open Tlatoāni’s Notes right now to read the ReLU math and primary papers.',
      'Remember the big surprise: 100 matrix layers with no hinge collapse mathematically into a single flat line!',
    ],
    macronHints: <String>[
      'Lol, those are neurons?! Wait—they’re mostly tiny dot-products followed by folding negative numbers flat to zero!',
      'Tap "Read Tlatoāni’s Notes & Citations" to peek under the hood while we build this stage!',
    ],
    notes: TlatoaniNoteContent(
      slogan: 'An LLM experiences sequence order, not elapsed time; causal parent links beat drifting wall clocks.',
      formalSummary:
          'An LLM forward pass y = f_θ(x_1,…,x_T) is a stateless pure function of token positions, with zero intrinsic awareness of elapsed seconds. Across parallel agents, wall clocks skew; Leslie Lamport (1978) formalized causal "happens-before" (a → b) using logical counters. Git commit parent SHAs create an authentic cryptographic Merkle DAG of happens-before edges, while merge commits unify concurrent branches.',
      equations: <String>[
        'Lamport Clock:  a → b  ⇒  C(a) < C(b)   (converse is FALSE!)',
        'Vector Clock:   a → b  ⇔  V(a) < V(b)   (detects concurrency a ∥ b)',
        'Git Commit DAG:  parent_hash ∈ commit ⇒ parent → commit',
      ],
      misconceptionCheck:
          'Two subtle precision points: (1) Scalar Lamport clocks satisfy a → b ⇒ C(a) < C(b), NOT the reverse—two concurrent events can have C(a) < C(b) without causal connection (you need Vector Clocks for ⇔). (2) Git commit parent hashes give true cryptographic causality, whereas GitHub webhook/issue timestamps are still central-server wall-clock estimates.',
      references: <AcademicReference>[
        AcademicReference(
          authors: 'Lamport, L.',
          year: '1978',
          title: 'Time, Clocks, and the Ordering of Events in a Distributed System',
          venue: 'Communications of the ACM, 21(7), 558–565',
          identifier: 'DOI: 10.1145/359545.359563',
        ),
        AcademicReference(
          authors: 'Fidge, C. J. (1988) & Mattern, F. (1989)',
          title: 'Timestamps in Message-Passing Systems / Virtual Time and Global States (Vector Clocks)',
          year: '1988–1989',
          venue: 'ACSC 1988 / Parallel and Distributed Algorithms 1989',
        ),
        AcademicReference(
          authors: 'Merkle, R. C.',
          year: '1987',
          title: 'A Digital Signature Based on a Conventional Encryption Function',
          venue: 'CRYPTO ’87, LNCS 293, 369–378',
          identifier: 'DOI: 10.1007/3-540-48184-2_32',
        ),
      ],
    ),
  ),
];
