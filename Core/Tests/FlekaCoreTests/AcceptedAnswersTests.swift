import Foundation
import XCTest
@testable import FlekaCore

/// Right answers that aren't the one on file. Each line is a sentence of the course and other ways a learner might say its
/// English. Refusing one of these teaches the wrong thing.
final class AcceptedAnswersTests: XCTestCase {
    private static let variants = """
    Vidim te svaki dan. > Svaki dan te vidim.
    Kuham ju svaki dan. > Svaki dan ju kuham.
    Danas sam umoran. > Umoran sam danas.
    Danas sam u Splitu. > U Splitu sam danas.
    Goran više nije na poslu. > Goran nije više na poslu.
    Goran daje Ani knjigu. > Goran daje knjigu Ani.
    Šaljem Goranu poruku. > Šaljem poruku Goranu.
    Goran dobro govori njemački. > Goran govori dobro njemački.
    U Hrvatskoj je vruće. > Vruće je u Hrvatskoj.
    U mom stanu je toplo. > Toplo je u mom stanu.
    Večeras je hladno. > Hladno je večeras.
    Jutros je Ana umorna. > Ana je jutros umorna. | Ana je umorna jutros.
    Ovaj film je dobar. > Ovaj je film dobar.
    Još jednu kavu, molim. > Molim još jednu kavu.
    Kako se zove tvoj pas? > Kako se tvoj pas zove?
    U našem gradu je hladno. > Hladno je u našem gradu.
    Zbog kiše smo doma. > Doma smo zbog kiše.
    Večeras smo kod Ivana. > Kod Ivana smo večeras.
    Iz Berlina sam. > Ja sam iz Berlina.
    Poslije škole idemo na plažu. > Idemo na plažu poslije škole. | Nakon škole idemo na plažu.
    Poslije ručka spavam. > Spavam poslije ručka.
    Danas je nema. > Nema je danas.
    Ti mi uvijek pomažeš. > Uvijek mi pomažeš.
    U gradu nema snijega. > Nema snijega u gradu.
    Danas nema škole. > Nema škole danas.
    Danas joj je hladno. > Hladno joj je danas.
    Osjećam se dobro. > Dobro se osjećam.
    Danas se osjećam loše. > Danas se loše osjećam. | Osjećam se loše danas.
    Nedostaje mi Ana. > Ana mi nedostaje.
    Jučer sam radio. > Radio sam jučer.
    Ana je jučer radila. > Jučer je Ana radila. | Ana je radila jučer.
    Sinoć sam čitao. > Čitao sam sinoć.
    Spavala sam cijeli dan. > Cijeli dan sam spavala.
    Jučer sam vidio Anu. > Vidio sam Anu jučer.
    Sinoć smo išli u kino. > Išli smo u kino sinoć. | Išli smo sinoć u kino.
    Kiša je padala cijeli dan. > Cijeli dan je padala kiša.
    Jučer nije bilo snijega. > Nije bilo snijega jučer.
    Na poslu mi je bilo dosadno. > Bilo mi je dosadno na poslu.
    Nikad nisam bila u Zagrebu. > Nisam nikad bila u Zagrebu.
    Danas idu na plažu. > Idu na plažu danas. | Idu danas na plažu.
    Sinoć su vrata bila zatvorena. > Vrata su sinoć bila zatvorena. | Vrata su bila zatvorena sinoć.
    Naše mačke su gladne. > Naše su mačke gladne.
    Boli me glava. > Glava me boli.
    Poslije posla me bole leđa. > Bole me leđa poslije posla.
    Što se ovdje događa? > Što se događa ovdje?
    Moji prijatelji su iz Splita. > Moji su prijatelji iz Splita.
    Dvije kave, molim. > Molim dvije kave.
    Dva psa su spavala. > Dva su psa spavala.
    Boljela me je glava. > Glava me je boljela.
    Sutra idemo u Rijeku. > Idemo sutra u Rijeku. | Idemo u Rijeku sutra.
    Jučer sam bio kod zubara. > Bio sam kod zubara jučer. | Bio sam jučer kod zubara.
    Tražim mog psa. > Tražim svog psa.
    Idem kući. > Idem doma.
    Tata se vraća kući. > Tata se vraća doma.
    Kasno je, idemo kući. > Kasno je, idemo doma.
    Kod kuće sam. > Doma sam.
    Treba mi novi telefon. > Trebam novi telefon.
    Tražim svoj telefon. > Tražim moj telefon.
    Gdje je moj telefon? > Gdje mi je telefon?
    Ivan nije bio doma. > Ivana nije bilo doma.
    Nema ga doma. > Nije doma. | On nije doma.
    Kosa ti je mokra. > Tvoja kosa je mokra.
    Jesi li doma? > Jesi doma?
    Voliš li kavu? > Voliš kavu? | Da li voliš kavu?
    Kome pomažeš? > Komu pomažeš?
    Zbog čega plačeš? > Zašto plačeš?
    Idem zubaru. > Idem kod zubara.
    Goran je išao na posao. > Goran je otišao na posao.
    Ana je išla na plažu. > Ana je otišla na plažu.
    Gladna sam. > Ja sam gladna.
    Čekao sam te. > Ja sam te čekao.
    Danas sam umoran jer puno radim. > Danas sam umoran jer radim puno. | Umoran sam danas jer puno radim. | Danas sam umoran zato što puno radim.
    Idem kući jer sam jako umoran. > Idem doma jer sam jako umoran. | Ja idem kući jer sam vrlo umoran.
    Pivo je hladno, ali kava je topla. > Pivo je hladno, ali je kava topla. | Pivo je hladno, a kava je topla.
    Ana me čeka, ali ne vidim ju. > Ana me čeka, ali ju ne vidim. | Ana me čeka, ali je ne vidim.
    Goran dobro kuha, ali loše vozi. > Goran kuha dobro, ali vozi loše.
    Razumijem hrvatski, ali ga ne govorim dobro. > Razumijem hrvatski, ali ne govorim ga dobro.
    Želite li kavu ili čaj? > Želite li čaj ili kavu? | Da li želite kavu ili čaj?
    """

    /// The order of the little words is a rule, not a matter of taste.
    private static let mistakes = """
    Čekao sam te. > Ja sam čekao te. | Te sam čekao. | Čekao te sam.
    Vidim te svaki dan. > Svaki dan vidim te. | Te vidim svaki dan.
    Idem kući jer sam jako umoran. > Idem kući jer jako umoran sam. | Idem kući jer jako sam umoran. | Jer sam jako umoran idem kući.
    Goran dobro kuha, ali loše vozi. > Goran dobro vozi, ali loše kuha. | Ali loše vozi, Goran dobro kuha.
    Pivo je hladno, ali kava je topla. > Pivo je hladno, a je kava topla. | Kava je hladna, ali pivo je toplo.
    Želite li kavu ili čaj? > Želite li ili kavu čaj?
    Ne idem na posao jer mi je loše. > Ne idem na posao jer loše mi je. | Ne idem na posao jer je mi loše.
    """

    private func each(_ list: String, _ check: (_ answer: String, _ result: CheckResult) -> Void) throws {
        let chapters = try ContentTests.loadChapters()
        let lexicon = FormLexicon(chapters: chapters)
        var items: [String: Exercise] = [:]
        for chapter in chapters {
            for item in chapter.exercises where item.type == .translate { items[chapter.sentence(item.sentence)?.hr ?? ""] = item }
        }
        for line in list.split(separator: "\n") {
            let parts = line.components(separatedBy: " > ")
            guard parts.count == 2 else { continue }
            let item = try XCTUnwrap(items[parts[0]], "\(parts[0]) isn't in the course any more")
            for answer in parts[1].components(separatedBy: " | ") {
                check(answer, AnswerChecker.check(answer, accepted: item.acceptedAnswers, lexicon: lexicon))
            }
        }
    }

    func testOtherRightAnswersCount() throws {
        try each(Self.variants) { XCTAssertTrue($1.accepted, "\($0) is right") }
    }

    func testWrongOrdersDoNot() throws {
        try each(Self.mistakes) { XCTAssertFalse($1.accepted, "\($0) is wrong") }
    }

    /// Eating and baking to the end takes pojeo and ispekla, which come in EC 37. Until then, the English is about the doing.
    func testNothingIsFinishedBeforeItsVerbs() throws {
        for chapter in try ContentTests.loadChapters() where chapter.number < 37 {
            for sentence in chapter.sentences {
                let words = Set(Normalizer.foldedTokens(sentence.hr))
                if !words.isDisjoint(with: ["jeo", "jela", "jeli", "pekao", "pekla", "pekli"]) {
                    XCTAssertTrue(sentence.en.contains("eating") || sentence.en.contains("baking"), "\(sentence.id): \(sentence.en)")
                }
            }
        }
    }

    func testTheHintNamesWhatComesFirst() {
        func hint(_ typed: String, _ answer: String) -> String? { AnswerChecker.check(typed, accepted: [answer]).orderHint }
        XCTAssertEqual(hint("Svaki dan vidim te.", "Svaki dan te vidim."), "Right words, wrong order. **te** comes right after **Svaki dan**.")
        XCTAssertEqual(hint("Idem kući jer umoran sam.", "Idem kući jer sam umoran."), "Right words, wrong order. **sam** comes right after **jer**.")
    }
}
