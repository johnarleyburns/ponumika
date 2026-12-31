import Foundation

/// A tip that fires at a fraction of a fixed-length activity (0 = start, 1 = end).
public struct TimedTip: Sendable, Equatable {
    public let fraction: Double
    public let kind: String
    public let tip: Tip

    public init(fraction: Double, kind: String, tip: Tip) {
        self.fraction = fraction
        self.kind = kind
        self.tip = tip
    }
}

/// The built-in tips, ported from the web prototype (`cues` in prototype/src and
/// `CITE`/`SRC` in prototype/src/legacy.js, v6data.js, v7data.js). A tip without a
/// source stays without one: the UI shows "No source yet" (hard rule 4). Tips are
/// never given a source that was not in the prototype.
public enum TipLibrary {
    public static func tips(for activityID: String) -> [TimedTip] {
        rows[activityID] ?? []
    }

    public static let sources: [String: TipSource] = [
        "a": src("ACSM position stand: progression models in resistance training (2009)", nil),
        "b": src("CDC: measuring physical activity intensity (talk test) (web)", nil),
        "c": src("WHO guidelines on physical activity and sedentary behaviour (2020)", nil),
        "d": src("Zaccaro et al.: breath control systematic review, Front Hum Neurosci (2018)", nil),
        "e": src("NIOSH ergonomic guidelines for manual material handling (2007)", nil),
        "f": src("NHTSA: drowsy driving (web)", nil),
        "g": src("American Optometric Association: 20-20-20 rule (web)", nil),
        "h": src("NIOSH: heat stress and hydration (web)", nil),
        "i": src("USDA FSIS: leftovers and food safety (web)", nil),
        "j": src("American Academy of Ophthalmology: 20-20-20 rule for eye strain (web)", "https://www.aao.org/eye-health/tips-prevention/computer-usage"),
        "m": src("Goyal et al.: meditation programs and psychological stress, JAMA Intern Med (2014)", "https://doi.org/10.1001/jamainternmed.2013.13018"),
        "o": src("OSHA: computer workstations eTool (web)", nil),
        "rb": src("British Rowing: technique (legs, body, arms on the drive; reversed on the recovery; recovery about twice the drive) (web)", "https://www.britishrowing.org/indoor-rowing/go-row-indoor/how-to-indoor-row/british-rowing-technique/"),
        "rc": src("Concept2: drive to recovery ratio should be 1:2 (web)", "https://www.concept2.com/indoor-rowers/training/tips-and-general-info/how-to-row-harder"),
        "rs": src("Soper & Hume: towards an ideal rowing technique, Sports Med (2004)", "https://doi.org/10.2165/00007256-200434120-00003"),
        "xa": src("Ainsworth et al.: 2011 Compendium of Physical Activities, Med Sci Sports Exerc (2011)", "https://doi.org/10.1249/MSS.0b013e31821ece12"),
        "xb": src("Chaabène et al.: amateur boxing, physical and physiological attributes, Sports Med (2014)", "https://doi.org/10.1007/s40279-014-0274-7"),
        "xc": src("CDC: laundry guidance (follow the care label; hot water not required for ordinary loads) (web)", "https://www.cdc.gov/mrsa/community/environment/laundry.html"),
        "xd": src("Dunlosky et al.: effective learning techniques, Psychol Sci Public Interest (2013)", "https://doi.org/10.1177/1529100612453266"),
        "xe": src("Cepeda et al.: distributed practice in verbal recall, Psychol Bull (2006)", "https://doi.org/10.1037/0033-2909.132.3.354"),
        "xg": src("Ariga & Lleras: brief and rare mental breaks keep you focused, Cognition (2011)", "https://doi.org/10.1016/j.cognition.2010.12.007"),
        "xh": src("Hanley et al.: washing dishes to wash the dishes (mindfulness, randomized), Mindfulness (2014)", "https://doi.org/10.1007/s12671-014-0360-9"),
        "xi": src("Gibala et al.: low-volume high-intensity interval training, J Physiol (2012)", "https://doi.org/10.1113/jphysiol.2011.224725"),
        "xj": src("Jump rope training and physical fitness in young people (systematic review with meta-analysis), J Sports Sci (2022)", "https://doi.org/10.1080/02640414.2022.2099161"),
        "xk": src("Kämpfe et al.: background music and adult listeners (meta-analysis), Psychol Music (2010)", "https://doi.org/10.1177/0305735610376261"),
        "xl": src("Slimani et al.: performance aspects and physiological responses in male amateur boxing, J Strength Cond Res (2017)", "https://doi.org/10.1519/jsc.0000000000001643"),
        "xm": src("Karageorghis & Priest: music in the exercise domain, Int Rev Sport Exerc Psychol (2012)", "https://doi.org/10.1080/1750984X.2011.631026"),
        "xo": src("Longitudinal associations of housework with frailty and mortality in older adults (observational), BMC Geriatrics (2022)", "https://doi.org/10.1186/s12877-022-03591-6"),
        "xp": src("Cochrane review: listening to music for insomnia in adults (2022)", "https://doi.org/10.1002/14651858.CD010459.pub3"),
        "xr": src("Roediger & Karpicke: test-enhanced learning, Psychol Sci (2006)", "https://doi.org/10.1111/j.1467-9280.2006.01693.x"),
        "xs": src("Saxbe & Repetti: home environment, mood and cortisol, Pers Soc Psychol Bull (2009)", "https://doi.org/10.1177/0146167209352864"),
        "xt": src("Terry et al.: effects of music in exercise and sport (meta-analysis), Psychol Bull (2020)", "https://doi.org/10.1037/bul0000216"),
        "xw": src("Ward et al.: the mere presence of your smartphone and cognitive capacity, JACR (2017)", "https://doi.org/10.1086/691462"),
        "xdn": src("Fong Yan et al.: structured dance interventions compared with structured exercise, physical health outcomes (systematic review), Sports Med (2018)", "https://doi.org/10.1007/s40279-017-0853-5"),
        "xq": src("ACSM position stand (1998): quantity and quality of exercise; recommends an appropriate warm-up and cool-down (web)", nil),
        "xn": src("AHA: warm up, cool down (stopping suddenly can cause light-headedness as heart rate and blood pressure drop quickly) (web)", "https://www.heart.org/healthy-living/fitness/fitness-basics/warm-up-cool-down"),
        "xy": src("Cycling biomechanics optimization: the (R)evolution of bicycle fitting (review; saddle height by the Holmes static method, 25 to 35 degrees of knee flexion) (web)", "https://pubmed.ncbi.nlm.nih.gov/31834181/"),
        "xar": src("Collins, Adamczyk & Kuo: dynamic arm swinging in human walking, Proc R Soc B (2009)", "https://pmc.ncbi.nlm.nih.gov/articles/PMC2817299"),
        "xsw": src("US Masters Swimming: how many strokes should you be taking (stroke count per length as an efficiency measure) (web)", "https://www.usms.org/fitness-and-training/articles-and-videos/articles/how-many-strokes-should-you-be-taking"),
        "xyd": src("Yoga Journal: downward-facing dog (keep the knees bent if hamstrings or low back feel strained) (web)", "https://www.yogajournal.com/poses/downward-facing-dog/"),
        "xyl": src("Be Yogi: low lunge pose (stack the front knee in line with the ankle) (web)", "https://beyogi.com/learn-yoga/poses/low-lunge-pose/"),
        "xsq": src("Lorenzetti et al.: how to squat? Effects of stance width, foot placement angle and experience on knee, hip and trunk motion and loading, BMC Sports Sci Med Rehabil (2018)", "https://doi.org/10.1186/s13102-018-0103-7"),
        "xdr": src("NHTSA: strategies to reduce distracted driving (SHRP2: handheld phone use raised crash risk 3.6 times) (web)", "https://www.nhtsa.gov/book/countermeasures/distracted-driving/strategies-reduce-distracted-driving"),
        "xyg": src("CPSC: lawn and garden safety tips (heavy gloves around blades; check safety devices before starting) (web)", "https://www.cpsc.gov/content/lawn-and-garden-safety-tips-cpsc-urges-care-with-springtime-chores"),
        "xkn": src("MSU Extension: handling knives safely (stable surface, claw grip) (web)", "https://www.canr.msu.edu/news/handling-knives-safely"),
        "xmt": src("Penn State Extension: use dry oven mitts, a damp pot holder against a hot object creates steam and serious burns (web)", "https://extension.psu.edu/preventing-kitchen-accidents-when-preserving-food"),
        "xdy": src("CPSC: clothes dryer fires, clean the lint screen (publication 5022) (web)", "https://www.cpsc.gov/s3fs-public/5022.pdf"),
        "xlr": src("Leroy: tasks interrupted, a ready-to-resume plan reduces attention residue, Organization Science (2018)", "https://ideas.repec.org/a/inm/ororsc/v29y2018i3p380-397.html"),
        "xsl": src("Harvard Health: progressive relaxation techniques for insomnia (web)", "https://www.health.harvard.edu/long_form_articles/progressive-relaxation-techniques-for-insomnia"),
        "xmi": src("Milanovic et al.: effectiveness of high-intensity interval training and continuous endurance training for VO2max, Sports Med (2015)", "https://doi.org/10.1007/s40279-015-0365-0"),
        "xz": src("de Witte et al.: music interventions and stress-related outcomes (meta-analysis), Health Psychol Rev (2019)", "https://doi.org/10.1080/17437199.2019.1627897"),
    ]

    private static func src(_ title: String, _ url: String?) -> TipSource {
        TipSource(title: title, url: url.flatMap { URL(string: $0) })
    }

    private static func cue(_ fraction: Double, _ kind: String, _ text: String, _ key: String?) -> TimedTip {
        TimedTip(fraction: fraction, kind: kind,
                 tip: Tip(text: text, source: key.flatMap { sources[$0] }))
    }

    /// Spoken prompts for guided meditation, ported from the prototype (`GS`). Only the
    /// breath prompt carries the Goyal et al. source, as in the prototype; the rest are
    /// shown as general guidance, without a claim.
    static let meditationPrompts: [TimedTip] = [
        cue(0.03, "settle", "Settle in. Sit or lie comfortably, let your eyes close, and take three slow breaths.", nil),
        cue(0.14, "breath", "Bring your attention to the breath, wherever you feel it most: nostrils, chest or belly. There is nothing to change.", "m"),
        cue(0.32, "return", "When your mind wanders, which is normal, notice it and gently return to the breath.", nil),
        cue(0.5, "body", "Widen your attention to the whole body. Soften your forehead, jaw, shoulders and hands.", nil),
        cue(0.68, "rest", "Rest in the breath. Let thoughts come and go like clouds.", nil),
        cue(0.86, "close", "Begin to deepen your breath. Wiggle your fingers and toes.", nil),
    ]

    static func meditationClosing(fraction: Double) -> TimedTip {
        cue(fraction, "close", "When you are ready, slowly open your eyes.", nil)
    }

    private static let rows: [String: [TimedTip]] = [
        "str": [
            cue(0, "form", "Feet shoulder-width. Brace your trunk before each rep.", "xsq"),
            cue(0.06, "set", "Set 1 starts now. Smooth on the way up, slower on the way down.", "a"),
            cue(0.28, "rest", "Rest. Slow breaths in through the nose. Shake out your legs.", "a"),
            cue(0.36, "set", "Set 2. Keep your knees tracking over your toes.", "xsq"),
            cue(0.58, "rest", "Rest. Sip water. Next set is the last.", nil),
            cue(0.66, "set", "Set 3. Same depth as set 1; quality over speed.", "a"),
            cue(0.9, "form", "Finished. Walk it out and let your heart rate settle.", "xn"),
        ],
        "run": [
            cue(0, "pace", "Easy start. Run at a pace where you can still talk.", "b"),
            cue(0.35, "form", "Relaxed shoulders, quick light steps.", nil),
            cue(0.7, "pace", "Hold your pace and breathe steadily.", "b"),
            cue(0.92, "form", "Slow to a walk for the last minute and let your heart rate drop.", "xn"),
        ],
        "walk": [
            cue(0, "pace", "Easy start. Aim for a pace where you can still talk.", "b"),
            cue(0.25, "form", "Shoulders back, eyes up, let your arms swing naturally.", "xar"),
            cue(0.5, "pace", "Halfway. Pick up your pace slightly for two minutes.", "b"),
            cue(0.7, "pace", "Back to easy pace. Shorten your stride if you feel it in your shins.", nil),
            cue(0.92, "form", "Almost done. Slow down gradually for the last minute.", "xn"),
        ],
        "cyc": [
            cue(0, "form", "Check your saddle height; knees slightly bent at the bottom.", "xy"),
            cue(0.3, "form", "Relax your hands and shoulders; spin smoothly.", nil),
            cue(0.6, "pace", "Pick up the cadence for two minutes.", "xmi"),
            cue(0.9, "pace", "Ease off and spin out your legs.", "xn"),
        ],
        "row": [
            cue(0, "form", "Drive with your legs first, then lean back, then pull the handle to your ribs.", "rb"),
            cue(0.3, "pace", "Aim for a steady stroke rate around 20 to 26 per minute.", nil),
            cue(0.6, "form", "On the way back, arms first, then body, then legs. Keep your chest tall.", "rb"),
            cue(0.9, "pace", "Ease the stroke rate down for the last minute.", "xn"),
        ],
        "swim": [
            cue(0, "form", "Easy first lengths. Long strokes, and breathe out steadily underwater.", nil),
            cue(0.3, "pace", "Count your strokes per length and try to keep the count steady.", "xsw"),
            cue(0.6, "form", "Rotate from the hips, not just the shoulders.", nil),
            cue(0.85, "pace", "Swim easy for the last lengths and let your heart rate settle.", "xn"),
        ],
        "ell": [
            cue(0, "form", "Stand tall with a light grip and let your legs set the rhythm.", nil),
            cue(0.4, "pace", "Adjust the resistance so you can still talk in full sentences.", "b"),
            cue(0.7, "form", "Try a few minutes in reverse to change which muscles work.", nil),
            cue(0.92, "pace", "Lower the resistance and ease off for a minute.", "xn"),
        ],
        "stairs": [
            cue(0, "form", "Step fully onto each stair and keep your hands light on the rails.", nil),
            cue(0.35, "form", "Stand tall with hips under shoulders; avoid leaning on the rails.", nil),
            cue(0.65, "pace", "Hold a pace you can sustain. Slow down if your breathing turns ragged.", "b"),
            cue(0.9, "pace", "Slow the steps for a minute to cool down.", "xn"),
        ],
        "box": [
            cue(0, "plan", "Boxing training runs in timed rounds with short rests, the same rhythm as a fight.", "xb"),
            cue(0.3, "form", "Keep your hands up and your chin down between every punch.", nil),
            cue(0.6, "pace", "Jump rope as a warm-up has small to moderate fitness benefits in young people.", "xj"),
            cue(0.9, "pace", "Round-by-round work and rest is interval training, which improves aerobic fitness in a short time.", "xi"),
        ],
        "dance": [
            cue(0, "form", "Start easy and let the music set the pace.", "xm"),
            cue(0.35, "pace", "Keep moving. Arms and legs together make it a workout.", "xdn"),
            cue(0.7, "pace", "Keep the steps small if you are out of breath.", "b"),
            cue(0.9, "pace", "Slow it down for the last minute.", "xq"),
        ],
        "yoga": [
            cue(0, "breath", "Settle in. Breathe in for four, out for six.", "d"),
            cue(0.2, "pose", "Cat and cow. Move with your breath, never into pain.", nil),
            cue(0.4, "pose", "Downward dog. Bend your knees if your hamstrings are tight.", "xyd"),
            cue(0.6, "pose", "Low lunge, right side. Keep your front knee over your ankle.", "xyl"),
            cue(0.75, "pose", "Switch to the left side.", nil),
            cue(0.9, "breath", "Lie back. Let your whole body get heavy.", "d"),
        ],
        "clean": [
            cue(0, "plan", "Pick one room and clear clutter first. In one home study, a more cluttered home went with a flatter daily cortisol decline.", "xs"),
            cue(0.25, "tip", "Work from top to bottom and dry before wet, so dust falls onto surfaces you have not cleaned yet.", nil),
            cue(0.45, "mind", "Be fully in the task: the warm water, the smell of the soap, the motion. A small randomized trial found mindful dishwashing lowered nervousness.", "xh"),
            cue(0.65, "form", "Use long-handled tools, keep your back straight and lift with your knees.", "e"),
            cue(0.85, "move", "This counts as exercise: sweeping, mopping and vacuuming are rated moderate activity.", "xa"),
            cue(0.95, "plan", "Last two minutes: put things back where they live and call it done.", nil),
        ],
        "laundry": [
            cue(0, "plan", "Sort by colour and fabric, and read the care labels first.", "xc"),
            cue(0.2, "safety", "Wash your hands after handling soiled laundry. Hot water is not needed for ordinary loads, so follow the label.", "xc"),
            cue(0.5, "tip", "While the cycle runs, do a short task nearby so you can move clothes on as soon as it ends.", nil),
            cue(0.7, "move", "Fold and put away in one pass. Folding and putting away is light activity, so stand tall.", "xa"),
            cue(0.92, "plan", "Clear the lint filter and leave the door open so the drum can air out.", "xdy"),
        ],
        "yard": [
            cue(0, "safety", "Gloves on. Check the area for hazards before you start.", "xyg"),
            cue(0.3, "safety", "Water break. Hydrate before you feel thirsty.", "h"),
            cue(0.55, "form", "Lifting: bend your knees, hold the load close, don’t twist.", "e"),
            cue(0.8, "safety", "Switch sides or tasks to spread the load on your back.", "e"),
        ],
        "drive": [
            cue(0, "safety", "Audio is set. Phone stays put while you drive.", "xdr"),
            cue(0.5, "tip", "Halfway there. Take a break soon if you feel drowsy.", "f"),
            cue(0.92, "tip", "Nearly there. Finish your listening when you’ve parked.", "xdr"),
        ],
        "study": [
            cue(0, "focus", "One goal for this block. Say it out loud, and put your phone out of sight: in experiments, a phone on the desk reduced available attention, though later replications are mixed.", "xw"),
            cue(0.2, "method", "Quiz yourself instead of rereading. Practice testing beat restudying for long-term retention.", "xr"),
            cue(0.4, "break", "Short break. Stand up and look far away for twenty seconds. In a lab task, brief breaks kept attention from fading.", "xg"),
            cue(0.55, "focus", "Back in. Start with the hardest item.", nil),
            cue(0.7, "method", "Space it out: revisit yesterday's material before starting new material. Spaced study beat massed study across many experiments.", "xe"),
            cue(0.9, "focus", "Wrap up. Write down where you will resume.", "xlr"),
        ],
        "read": [
            cue(0, "focus", "Silence notifications and pick one thing to read.", nil),
            cue(0.4, "break", "Look up and focus on something far away for twenty seconds.", "j"),
            cue(0.55, "focus", "Jot down one idea you want to keep.", nil),
            cue(0.92, "focus", "Mark where you stopped so you can resume easily.", "xlr"),
        ],
        "tasks": [
            cue(0, "focus", "Pick one task and write its first step. Keep your phone out of reach.", "xw"),
            cue(0.2, "focus", "Start with the hardest part while your energy is high.", nil),
            cue(0.45, "break", "Break. Stand up, stretch your back, and look at something far away for twenty seconds.", "g"),
            cue(0.5, "focus", "Back in. Reopen where you stopped and note the next step.", "xlr"),
            cue(0.75, "posture", "Posture check: feet flat, screen at eye level, shoulders relaxed.", "o"),
            cue(0.92, "wrap", "Wrap up. Write down where you’ll resume and what’s left.", "xlr"),
        ],
        "med": [
            cue(0, "settle", "Settle in.", "m"),
        ],
        "cook": [
            cue(0, "plan", "Read the recipe through and set out your ingredients first.", nil),
            cue(0.3, "safety", "Use a stable cutting board and curl your fingertips when you slice.", "xkn"),
            cue(0.6, "safety", "Check the heat and use dry oven mitts.", "xmt"),
            cue(0.9, "safety", "Wash hands and boards after raw meat, and chill leftovers within two hours.", "i"),
        ],
        "sleep": [
            cue(0, "breath", "Dim the lights. Breathe in for four, out for six.", "d"),
            cue(0.35, "tip", "Let your jaw and shoulders soften.", "xsl"),
            cue(0.7, "tip", "No need to try to sleep. Just rest.", nil),
        ],
    ]
}
