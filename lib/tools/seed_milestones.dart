// lib/tools/seed_milestones.dart
//
// Full CDC-style milestone seeding file (2m → 60m)
// Writes to collection: "milestones_details"
//
// UI inspiration (not used programmatically): /mnt/data/c1f953dd-9fd2-434b-892e-ffdd41af356e.png

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Run this function once (from a debug button) to seed Firestore:
///   await seedMilestones();
///
/// After seeding, remove or comment out the debug seed button to avoid accidental resends.
Future<void> seedMilestones() async {
  final firestore = FirebaseFirestore.instance;

  // ---------------------------
  // AGE GROUP: 2 MONTHS
  // ---------------------------
  final Map<String, dynamic> twoMonths = {
    "social": [
      {
        "title": "Smiles at people",
        "description":
            "Your baby starts responding to people with social smiles and enjoys simple face-to-face interaction.",
        "tips": [
          "Smile often during feeding and play.",
          "Talk gently and wait for your baby to react."
        ],
        "actEarly": [
          "Does not smile at people by 2 months.",
          "Shows little to no interest in faces."
        ]
      }
    ],
    "language": [
      {
        "title": "Makes cooing and gurgling sounds",
        "description":
            "Begins producing soft vowel-like sounds during calm and interactive moments.",
        "tips": [
          "Imitate your baby’s coos to encourage turn-taking.",
          "Speak slowly and clearly during routines."
        ],
        "actEarly": [
          "No vocal sounds by 2 months.",
          "Lack of response to voices."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Pays attention to faces",
        "description":
            "Your baby focuses on faces and watches them closely, especially when you talk.",
        "tips": [
          "Hold your baby close during conversation.",
          "Use high-contrast books and toys."
        ],
        "actEarly": [
          "Does not follow moving objects.",
          "Does not visually track caregivers."
        ]
      }
    ],
    "physical": [
      {
        "title": "Lifts head briefly during tummy time",
        "description":
            "Shows early head control and can raise their head while lying on their stomach.",
        "tips": [
          "Give 3–5 short tummy time sessions daily.",
          "Place a toy or your face at eye level."
        ],
        "actEarly": [
          "Very stiff or very floppy movements.",
          "Cannot lift head at all."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Shows early feeding readiness",
        "description":
            "Baby calms when fed and shows hunger cues like rooting or sucking motions.",
        "tips": [
          "Respond quickly to early hunger cues.",
          "Keep feeding time calm and predictable."
        ],
        "actEarly": [
          "Poor feeding or difficulty sucking.",
          "Concerns about weight gain."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 4 MONTHS
  // ---------------------------
  final Map<String, dynamic> fourMonths = {
    "social": [
      {
        "title": "Smiles spontaneously",
        "description":
            "Baby smiles often and enjoys playful interaction with familiar people.",
        "tips": [
          "Play peek-a-boo to encourage engagement.",
          "Respond warmly to your baby’s expressions."
        ],
        "actEarly": [
          "Shows almost no smiling.",
          "Does not engage with caregivers."
        ]
      }
    ],
    "language": [
      {
        "title": "Copies sounds and babbles",
        "description":
            "Begins to combine sounds and experiment with tone, pitch, and rhythm.",
        "tips": [
          "Imitate your baby’s sounds to build connection.",
          "Read simple books with clear pictures."
        ],
        "actEarly": [
          "Makes no sounds by 4 months.",
          "Does not react to loud or familiar voices."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Shows emotions clearly",
        "description":
            "Baby expresses happiness, frustration, and curiosity through facial expressions and movement.",
        "tips": [
          "Mirror your baby’s emotions.",
          "Use calm routines to help regulate feelings."
        ],
        "actEarly": [
          "Shows little interest in surroundings.",
          "Does not respond to playful interactions."
        ]
      }
    ],
    "physical": [
      {
        "title": "Holds head steady & pushes up on elbows",
        "description":
            "Baby develops better neck control and can push up during tummy time.",
        "tips": [
          "Increase tummy time gradually.",
          "Place toys in front to encourage pushing."
        ],
        "actEarly": [
          "Cannot hold head steady.",
          "Shows major stiffness or floppiness."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Brings hands to mouth",
        "description":
            "Begins exploring hands for soothing and self-regulation.",
        "tips": [
          "Offer soft textured toys.",
          "Let baby explore safe items during play."
        ],
        "actEarly": [
          "Makes little use of hands.",
          "Shows no interest in self-soothing."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 6 MONTHS
  // ---------------------------
  final Map<String, dynamic> sixMonths = {
    "social": [
      {
        "title": "Knows familiar faces",
        "description":
            "Baby recognizes familiar people and may show excitement when they appear.",
        "tips": [
          "Play responsive games like peek-a-boo.",
          "Greet your baby with warm expressions."
        ],
        "actEarly": [
          "No affection for caregivers.",
          "Does not respond to familiar voices."
        ]
      }
    ],
    "language": [
      {
        "title": "Babbling with vowel sounds",
        "description":
            "Baby strings sounds together and experiments with voice tone.",
        "tips": [
          "Reply to babbles as if having a conversation.",
          "Sing simple nursery songs daily."
        ],
        "actEarly": [
          "No vocal sounds.",
          "Loss of previous sounds."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Explores surroundings with eyes & hands",
        "description":
            "Shows curiosity by reaching for objects and visually exploring.",
        "tips": [
          "Provide sensory toys within reach.",
          "Encourage reaching during seated play."
        ],
        "actEarly": [
          "Does not reach for things.",
          "Shows little curiosity."
        ]
      }
    ],
    "physical": [
      {
        "title": "Rolls over & sits with support",
        "description":
            "Baby becomes more mobile and maintains balance with help.",
        "tips": [
          "Offer daily floor play.",
          "Give safe space to practice rolling."
        ],
        "actEarly": [
          "Cannot sit with support.",
          "Very limited movement."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Shows interest in self-feeding",
        "description":
            "Baby reaches toward foods and explores spoons or bottles.",
        "tips": [
          "Introduce soft finger foods when appropriate.",
          "Allow supervised spoon exploration."
        ],
        "actEarly": [
          "No interest in food textures.",
          "Difficulty swallowing or chewing."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 9 MONTHS
  // ---------------------------
  final Map<String, dynamic> nineMonths = {
    "social": [
      {
        "title": "Shows stranger anxiety",
        "description":
            "Your baby may become shy or nervous around unfamiliar people, showing a preference for familiar caregivers.",
        "tips": [
          "Introduce new people slowly and calmly.",
          "Offer comfort and stay close during transitions."
        ],
        "actEarly": [
          "Shows no reaction to strangers.",
          "Does not seem to recognize caregivers."
        ]
      }
    ],
    "language": [
      {
        "title": "Babbles with varied sounds",
        "description":
            "Makes sounds like 'mamama' or 'bababa' and uses expressive tones.",
        "tips": [
          "Name objects your baby touches.",
          "Use playful voice tones while interacting."
        ],
        "actEarly": [
          "No babbling by 9 months.",
          "Does not respond to name being called."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Looks for hidden objects",
        "description":
            "Your baby understands object permanence and tries to find toys you partially hide.",
        "tips": [
          "Play simple hide-and-seek with small toys.",
          "Hide toys under cups and let baby search."
        ],
        "actEarly": [
          "Shows no searching behavior.",
          "Loses interest quickly in objects."
        ]
      }
    ],
    "physical": [
      {
        "title": "Stands holding on",
        "description":
            "Baby pulls to stand and holds onto furniture while exploring balance.",
        "tips": [
          "Provide safe furniture for cruising.",
          "Encourage baby to move from sitting to standing."
        ],
        "actEarly": [
          "Cannot bear weight on legs.",
          "Significant stiffness or floppiness."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Finger-feeds small pieces",
        "description":
            "Baby picks up food using fingers and practices early self-feeding.",
        "tips": [
          "Offer soft, bite-sized foods like banana.",
          "Let baby practice eating independently."
        ],
        "actEarly": [
          "Does not attempt to self-feed.",
          "Unable to grasp small objects."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 12 MONTHS
  // ---------------------------
  final Map<String, dynamic> twelveMonths = {
    "social": [
      {
        "title": "Prefers familiar people",
        "description":
            "Baby shows attachment to caregivers and may be cautious with strangers.",
        "tips": [
          "Offer predictable routines to provide security.",
          "Allow short separations and positive reunions."
        ],
        "actEarly": [
          "Shows no interest in caregivers.",
          "Excessive detachment or blank affect."
        ]
      }
    ],
    "language": [
      {
        "title": "Says simple words like 'mama' or 'dada'",
        "description":
            "Begins saying meaningful words and uses gestures to communicate.",
        "tips": [
          "Repeat words and expand them into short phrases.",
          "Use gestures along with words to reinforce meaning."
        ],
        "actEarly": [
          "Says no simple words by 12 months.",
          "Does not use gestures like pointing or waving."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Finds hidden toys",
        "description":
            "Demonstrates early problem-solving by retrieving partially hidden objects.",
        "tips": [
          "Play simple problem-solving games like hide-and-seek with toys.",
          "Encourage exploration of cause-and-effect toys."
        ],
        "actEarly": [
          "Does not search for hidden toys.",
          "Shows limited curiosity."
        ]
      }
    ],
    "physical": [
      {
        "title": "Pulls to stand and cruises",
        "description":
            "Uses furniture to pull up and moves along while holding on; may take first steps.",
        "tips": [
          "Provide push toys for balance support.",
          "Practice safe cruising and short assisted walks."
        ],
        "actEarly": [
          "Cannot stand with support.",
          "Unusual asymmetry in limb use."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Drinks from a cup with help",
        "description":
            "Begins practicing drinking from an open cup with caregiver assistance.",
        "tips": [
          "Offer small open cups during meals.",
          "Guide baby’s hands gently while drinking."
        ],
        "actEarly": [
          "Refuses to try a cup.",
          "Difficulty coordinating mouth and hands."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 15 MONTHS
  // ---------------------------
  final Map<String, dynamic> fifteenMonths = {
    "social": [
      {
        "title": "Shows affection",
        "description":
            "Toddler shows affection and seeks comfort from familiar people.",
        "tips": [
          "Encourage gentle physical affection and shared play.",
          "Praise positive social behavior."
        ],
        "actEarly": [
          "Does not show affection or interest in familiar people.",
          "Extreme withdrawal from social contact."
        ]
      }
    ],
    "language": [
      {
        "title": "Uses several single words",
        "description":
            "Speaks multiple single words and begins to use language intentionally.",
        "tips": [
          "Name objects and expand simple words into short phrases.",
          "Read short picture books regularly."
        ],
        "actEarly": [
          "No words by 15 months.",
          "Loss of previously acquired words."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Points to request or indicate",
        "description":
            "Uses pointing and gestures to communicate wants and notice objects.",
        "tips": [
          "Play pointing games and name the objects your child points to.",
          "Encourage imitation of simple actions."
        ],
        "actEarly": [
          "Does not point to items.",
          "Limited responsiveness to simple directions."
        ]
      }
    ],
    "physical": [
      {
        "title": "Walks independently",
        "description":
            "Many toddlers walk alone and begin exploring more confidently.",
        "tips": [
          "Provide safe spaces for walking and supervised outdoor play.",
          "Encourage walking over low obstacles."
        ],
        "actEarly": [
          "Cannot walk by 18 months.",
          "Persistent balance problems."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Attempts self-feeding with a spoon",
        "description":
            "Shows interest in using a spoon and feeding independently.",
        "tips": [
          "Provide child-safe spoons and let child practice during meals.",
          "Accept mess and give positive feedback."
        ],
        "actEarly": [
          "No interest in self-feeding.",
          "Difficulty coordinating spoon-to-mouth motion."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 18 MONTHS
  // ---------------------------
  final Map<String, dynamic> eighteenMonths = {
    "social": [
      {
        "title": "Shows more independence",
        "description":
            "Toddler may show a growing desire to do things alone and may test boundaries.",
        "tips": [
          "Offer simple choices to promote independence.",
          "Use consistent routines and gentle limits."
        ],
        "actEarly": [
          "Extreme withdrawal or persistent aggression.",
          "No interest in social interaction."
        ]
      }
    ],
    "language": [
      {
        "title": "Uses several words and points to body parts",
        "description":
            "Vocabulary increases and child can follow simple instructions related to body parts.",
        "tips": [
          "Practice naming body parts during play.",
          "Use short, clear phrases to give directions."
        ],
        "actEarly": [
          "Very limited vocabulary by 18 months.",
          "No ability to point to familiar body parts."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Begins pretend play",
        "description":
            "Engages in simple pretend actions such as feeding a doll or pretending to talk on a phone.",
        "tips": [
          "Provide simple props for pretend play (cups, dolls).",
          "Join in and model pretend scenarios."
        ],
        "actEarly": [
          "No interest in pretend play.",
          "Limited imitation skills."
        ]
      }
    ],
    "physical": [
      {
        "title": "Climbs and kicks a ball",
        "description":
            "Improved coordination enables climbing onto low furniture and kicking a ball.",
        "tips": [
          "Provide safe climbing opportunities and soft balls for kicking.",
          "Supervise active play and practice balance."
        ],
        "actEarly": [
          "Poor gross-motor coordination.",
          "Refusal to move or try new activities."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Begins to remove simple clothing",
        "description":
            "Shows interest in dressing/undressing and can pull off loose items like socks.",
        "tips": [
          "Encourage dressing practice with easy clothing (elastic waists).",
          "Praise attempts to help during dressing."
        ],
        "actEarly": [
          "No interest in self-help routines.",
          "Resists all attempts to participate in dressing or feeding."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 24 MONTHS (2 YEARS)
  // ---------------------------
  final Map<String, dynamic> twentyFourMonths = {
    "social": [
      {
        "title": "Plays near other children (parallel play)",
        "description":
            "Shows interest in other children but may not play cooperatively yet.",
        "tips": [
          "Arrange short playdates and model sharing.",
          "Encourage simple turn-taking games."
        ],
        "actEarly": [
          "No interest in other children.",
          "Extreme social withdrawal."
        ]
      }
    ],
    "language": [
      {
        "title": "Combines words into short phrases",
        "description":
            "Uses two- to four-word phrases and can name many familiar items.",
        "tips": [
          "Expand on your child's phrases (child: 'ball' → adult: 'red ball').",
          "Read books and ask simple questions."
        ],
        "actEarly": [
          "Very limited phrase use by age 2.",
          "Speech that is mostly unintelligible to familiar adults."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Sorts shapes and follows simple instructions",
        "description":
            "Can sort by shape or color and follow two-step directions.",
        "tips": [
          "Play sorting and simple puzzle games.",
          "Ask for simple 2-step tasks (e.g., 'Pick up the toy and give it to me')."
        ],
        "actEarly": [
          "Difficulty with simple problem solving.",
          "Cannot follow two-step instructions."
        ]
      }
    ],
    "physical": [
      {
        "title": "Runs, kicks a ball, and climbs",
        "description":
            "Improved gross motor skills allow running, kicking, and basic climbing.",
        "tips": [
          "Provide outdoor play time for running and ball play.",
          "Encourage climbing with supervision."
        ],
        "actEarly": [
          "Persistent clumsiness or inability to run.",
          "Refusal to use gross motor skills."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Starts toilet learning signs",
        "description":
            "Shows interest in toilet routines and may stay dry for short periods.",
        "tips": [
          "Introduce potty routines gently and celebrate attempts.",
          "Watch for readiness signs (stays dry, expresses discomfort)."
        ],
        "actEarly": [
          "No signs of toileting readiness by age 3.",
          "Signs of pain or difficulty during toilet attempts."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 30 MONTHS (2.5 YEARS)
  // ---------------------------
  final Map<String, dynamic> thirtyMonths = {
    "social": [
      {
        "title": "Engages more with peers",
        "description":
            "Begins playing with other children more often and shows emerging cooperative play.",
        "tips": [
          "Organize short supervised group activities.",
          "Model sharing and turn-taking."
        ],
        "actEarly": [
          "No interest in peers.",
          "Persistent social avoidance."
        ]
      }
    ],
    "language": [
      {
        "title": "Uses 3–4 word sentences",
        "description":
            "Speech becomes more complex and understandable to familiar adults.",
        "tips": [
          "Encourage storytelling and ask 'what' and 'where' questions.",
          "Read slightly longer picture books and ask the child to point to items."
        ],
        "actEarly": [
          "Speech hard to understand most of the time.",
          "Very limited vocabulary."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Follows 2–3 step instructions",
        "description":
            "Can complete short sequences of tasks (e.g., 'Pick up the toy, then bring it to me').",
        "tips": [
          "Give multi-step instructions during play.",
          "Use visual cues to reinforce steps."
        ],
        "actEarly": [
          "Cannot follow short multi-step instructions.",
          "Difficulty with basic sequencing."
        ]
      }
    ],
    "physical": [
      {
        "title": "Jumps forward and kicks accurately",
        "description":
            "Improved coordination includes jumping and more precise kicking.",
        "tips": [
          "Play hopping and kicking games.",
          "Create safe obstacle paths to practice balance."
        ],
        "actEarly": [
          "Poor balance for age.",
          "Avoids active play."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Feeds self with utensils",
        "description":
            "Uses spoon or fork with increasing skill and begins to help remove clothing.",
        "tips": [
          "Encourage self-feeding at meals with manageable utensils.",
          "Provide simple dressing tasks to build independence."
        ],
        "actEarly": [
          "No attempts at self-feeding.",
          "Unable to cooperate with basic dressing tasks."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 36 MONTHS (3 YEARS)
  // ---------------------------
  final Map<String, dynamic> thirtySixMonths = {
    "social": [
      {
        "title": "Plays cooperatively",
        "description":
            "Engages in cooperative play with other children and can share and take turns.",
        "tips": [
          "Arrange group play and reinforce taking turns.",
          "Model conflict resolution and sharing."
        ],
        "actEarly": [
          "Severe difficulty interacting with peers.",
          "Persistent aggressive or withdrawn behaviour."
        ]
      }
    ],
    "language": [
      {
        "title": "Speech mostly understandable",
        "description":
            "Most speech is clear to both family and strangers; uses multi-word sentences.",
        "tips": [
          "Encourage conversation and ask the child to describe events.",
          "Read storybooks and ask the child to retell parts."
        ],
        "actEarly": [
          "Speech is unintelligible to strangers.",
          "Limited sentence complexity."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Solves simple problems and follows rules",
        "description":
            "Can complete simple puzzles and understands basic rules of games.",
        "tips": [
          "Offer age-appropriate puzzles and board games.",
          "Practice following simple game rules."
        ],
        "actEarly": [
          "Difficulty with basic problem solving.",
          "No interest in pretend or imaginative play."
        ]
      }
    ],
    "physical": [
      {
        "title": "Pedals a tricycle and balances",
        "description":
            "Improved coordination allows pedalling a tricycle and brief single-leg balance.",
        "tips": [
          "Provide tricycle or balance-bike practice.",
          "Play catching and balance games."
        ],
        "actEarly": [
          "Poor coordination relative to peers.",
          "Regression in motor skills."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Mostly independent with dressing",
        "description":
            "Can dress and undress with some help and takes part in grooming routines.",
        "tips": [
          "Use step-by-step visuals for dressing and teeth brushing.",
          "Encourage child to complete small parts of routines."
        ],
        "actEarly": [
          "Little participation in self-care tasks.",
          "Significant difficulty following simple routines."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 48 MONTHS (4 YEARS)
  // ---------------------------
  final Map<String, dynamic> fortyEightMonths = {
    "social": [
      {
        "title": "Enjoys group play",
        "description":
            "Plays cooperatively in groups, understands rules, and shows growing empathy.",
        "tips": [
          "Organize group activities and model fair play.",
          "Discuss feelings and how actions affect others."
        ],
        "actEarly": [
          "Severe social withdrawal or aggression.",
          "Unable to follow simple group rules."
        ]
      }
    ],
    "language": [
      {
        "title": "Tells stories and asks many questions",
        "description":
            "Uses longer sentences, asks why/how questions, and can tell simple stories.",
        "tips": [
          "Encourage storytelling and draw story maps together.",
          "Answer questions and expand on the child's ideas."
        ],
        "actEarly": [
          "Speech still mostly unintelligible.",
          "Very limited language complexity for age."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Recognizes letters and basic counting",
        "description":
            "Shows interest in letters/numbers and solves simple puzzles.",
        "tips": [
          "Play letter and counting games.",
          "Use interactive activities to reinforce early literacy and numeracy."
        ],
        "actEarly": [
          "No interest in symbolic learning.",
          "Difficulty solving very simple problems."
        ]
      }
    ],
    "physical": [
      {
        "title": "Hops, catches and throws",
        "description":
            "Improved agility and coordination for playground play and team activities.",
        "tips": [
          "Encourage playground activities, ball games, and gentle sports.",
          "Provide varied physical challenges."
        ],
        "actEarly": [
          "Marked motor delays.",
          "Avoidance of active play."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Independent with daily self-care",
        "description":
            "Handles dressing, toileting, and basic grooming with minimal help.",
        "tips": [
          "Create checklists for routines and use visual reminders.",
          "Encourage independence with praise and simple responsibilities."
        ],
        "actEarly": [
          "Ongoing toileting accidents with regression.",
          "Unable to complete basic self-care."
        ]
      }
    ]
  };

  // ---------------------------
  // AGE GROUP: 60 MONTHS (5 YEARS)
  // ---------------------------
  final Map<String, dynamic> sixtyMonths = {
    "social": [
      {
        "title": "Wants to be like friends",
        "description":
            "Shows strong interest in peer relationships and cooperative group activities.",
        "tips": [
          "Foster teamwork through group games and projects.",
          "Encourage friendships and social problem solving."
        ],
        "actEarly": [
          "Persistent social isolation.",
          "Difficulty forming basic peer relationships."
        ]
      }
    ],
    "language": [
      {
        "title": "Speaks clearly and uses complex sentences",
        "description":
            "Uses full sentences to describe events, asks complex questions, and can hold longer conversations.",
        "tips": [
          "Read chapter books and ask for summaries.",
          "Engage in deeper conversations and encourage descriptive language."
        ],
        "actEarly": [
          "Speech not clear to unfamiliar listeners.",
          "Limited vocabulary for age."
        ]
      }
    ],
    "cognitive": [
      {
        "title": "Counts and recognizes letters",
        "description":
            "Can count to 10 or higher, recognizes many letters, and solves more complex puzzles.",
        "tips": [
          "Play number and letter games and encourage early writing.",
          "Introduce simple problem-solving tasks."
        ],
        "actEarly": [
          "Limited interest or ability in early literacy/numeracy.",
          "Significant difficulty with age-appropriate puzzles."
        ]
      }
    ],
    "physical": [
      {
        "title": "Skips, hops and enjoys ball games",
        "description":
            "Good coordination and stamina for active play and playground games.",
        "tips": [
          "Encourage team sports and varied physical activities.",
          "Provide opportunities for structured physical play."
        ],
        "actEarly": [
          "Marked motor delay relative to peers.",
          "Avoids active playground play."
        ]
      }
    ],
    "self_help": [
      {
        "title": "Independent with self-care and routines",
        "description":
            "Performs dressing, toileting, and basic meal routines independently and reliably.",
        "tips": [
          "Assign small daily responsibilities and reinforce routines.",
          "Use visual schedules to support consistency."
        ],
        "actEarly": [
          "Unable to manage basic self-care for age.",
          "Persistent regression in routines."
        ]
      }
    ]
  };

  // ---------------------------
  // Final data map (all ages)
  // ---------------------------
  final Map<String, dynamic> data = {
    "2_months": twoMonths,
    "4_months": fourMonths,
    "6_months": sixMonths,
    "9_months": nineMonths,
    "12_months": twelveMonths,
    "15_months": fifteenMonths,
    "18_months": eighteenMonths,
    "24_months": twentyFourMonths,
    "30_months": thirtyMonths,
    "36_months": thirtySixMonths,
    "48_months": fortyEightMonths,
    "60_months": sixtyMonths,
  };

  // ---------------------------
  // Write to Firestore
  // ---------------------------
  try {
    for (final age in data.keys) {
      final Map<String, dynamic> docData =
          Map<String, dynamic>.from(data[age] as Map);
      await firestore.collection("milestones_details").doc(age).set(docData);
      debugPrint("Seeded: $age");
    }
    debugPrint("✨ All milestones seeded into 'milestones_details' successfully!");
  } catch (e, st) {
    debugPrint("Error seeding milestones: $e");
    debugPrint(st.toString());
    rethrow;
  }
}
