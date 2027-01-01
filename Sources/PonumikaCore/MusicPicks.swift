import Foundation

/// The music for each mood: albums chosen by hand on archive.org, whose artists publish
/// them as public domain, CC0 or CC BY. Checked on 1 January 2027: licence, songs, sound.
///
/// A fixed list, not a search: a search by mood returns audiobooks and old radio shows, and
/// uploads marked free by people who do not own them.
public enum MusicPicks {
    private static let by3 = "https://creativecommons.org/licenses/by/3.0/"
    private static let by4 = "https://creativecommons.org/licenses/by/4.0/"
    private static let cc0 = "https://creativecommons.org/publicdomain/zero/1.0/"
    private static let publicDomain = "https://creativecommons.org/publicdomain/mark/1.0/"

    private static func album(_ id: String, _ title: String, _ artist: String, _ license: String) -> IATrack {
        IATrack(id: id, title: title, creator: artist, licenseURL: URL(string: license))
    }

    public static func albums(_ style: MusicStyle) -> [IATrack] {
        switch style {
        case .gentle: gentle
        case .upbeat: upbeat
        case .focus: focus
        }
    }

    private static let gentle = [
        album("ChrisZabriskieReappear", "Reappear", "Chris Zabriskie", by3),
        album("ChrisZabriskieThoughtless", "Thoughtless", "Chris Zabriskie", by3),
        album("ChrisZabriskieDirectToVideo", "Direct to Video", "Chris Zabriskie", by3),
        album("ChrisZabriskieIAmAManWhoWillFightForYourHonor", "I Am a Man Who Will Fight for Your Honor", "Chris Zabriskie", by3),
        album("sb_insearchofsolitude", "In Search of Solitude", "Scott Buckley", by4),
        album("Scott_Buckley-permafrost", "Permafrost", "Scott Buckley", by4),
        album("Scott_Buckley-moonlight", "Moonlight", "Scott Buckley", by4),
        album("sb_reverie", "Reverie", "Scott Buckley", by4),
        album("sb_decoherence", "Decoherence", "Scott Buckley", by4)
    ]

    private static let upbeat = [
        album("Audionautix_Tech_Urban_Dance-9869", "Tech, Urban, Dance", "Jason Shaw", "https://creativecommons.org/licenses/by/3.0/us/"),
        album("Funk_Sampler-9613", "Funk Sampler", "Kevin MacLeod", by3),
        album("Disco_High-7879", "Disco High", "UltraCat", by3),
        album("Directionless_EP-8295", "Directionless", "Broke For Free", by3),
        album("BrokeForFreeLayers", "Layers", "Broke For Free", by3),
        album("Resistor_Anthems-9016", "Resistor Anthems", "Eric Skiff", by3),
        album("The_Politics_of_Desire-7876", "The Politics of Desire", "Revolution Void", by3),
        album("Effects_of_Elevation-7872", "Effects of Elevation", "Revolution Void", by3),
        album("Enthusiast-12325", "Enthusiast", "Tours", by3)
    ]

    private static let focus = [
        album("Classical_Sampler-9615", "Classical Sampler", "Kevin MacLeod", by3),
        album("The_Open_Goldberg_Variations-11823", "The Open Goldberg Variations", "J. S. Bach, Kimiko Ishizaka", cc0),
        album("bach-well-tempered-clavier-book-1", "Well-Tempered Clavier, Book 1", "J. S. Bach, Kimiko Ishizaka", publicDomain),
        album("15_Etudes-11839", "15 Etudes", "Peter Rudenko", by3),
        album("Beethovens_Sonata_No_7_in_D_Major-2791", "Sonata No. 7", "Beethoven, Daniel Veesey", publicDomain),
        album("Jazz_Sampler-9619", "Jazz Sampler", "Kevin MacLeod", by3),
        album("Audionautix_Acoustic-9870", "Acoustic", "Jason Shaw", "https://creativecommons.org/licenses/by/3.0/us/")
    ]

    /// Jingles and fragments are left out of a mood's queue.
    public static func isFullSong(_ song: Song) -> Bool { song.seconds == 0 || song.seconds >= 45 }
}
