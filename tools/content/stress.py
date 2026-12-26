"""Words that aren't stressed on the first syllable, with the stressed letter as a capital.

As marked in Easy Croatian (easy-croatian.com), which follows the standard. Word cards underline that letter; for every
other word the rule from chapter 1 holds: stress the first syllable. Around Zagreb, some words are stressed later than here.
"""
LATER = """
adrEsa amErika autObus četrdEset četRnaest četvRtak devEtnaest dogAđati govOriti izglEdati jedAnaest nedOstajati oblAčiti
obItelj otvArati pedEset planIna pomAgati ponEdjeljak poznAvati profesOrica putOvati razUmjeti restOran salAta šezdEset
telEfon televIzija večEras
""".split()

STRESSED = {word.lower(): next(i for i, letter in enumerate(word) if letter.isupper()) for word in LATER}
