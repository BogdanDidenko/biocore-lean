# Read this before any work on the site notation

These are the author's design rules. They stand above `SPEC.md` wherever the two disagree, and above any idea of yours.

## How it works, in the author's words (2 January 2027)

> в матриці не може бути жодного значення окрім того як наш constraint network та interval constraint propagation (те що ми до цього називали поліедр) може робити з комірками
>
> комірки в нас всюди однакові
>
> constraint network працює контініумом многочленів (частним випадком є раціональні і цілі числа)
> вона може для кожної комірки створювати N параметризованих інтервалів (всі парметри пов'язані на рівні типу даних (стовпчики (об'єкти) + матриця пар електронів + матриця геометрії)
> ці інтервали можуть обтискати континиум до констант формуючи множини дискретних значень

## The same as rules

1. The template is three things: the columns (objects), the matrix of electron pairs, the matrix of geometry. Nothing beside them: no wrapper, no second structure, no separate list of knowledge.
2. Every cell everywhere is of one type: N parametrised intervals over the continuum of polynomials. Rational and whole numbers are a special case, not another kind. An interval may be squeezed to a constant; several such give a discrete set.
   - A value is **one polynomial**, the same data type as for shared pairs, never a tuple of numbers. In the author's words: "комірка це обтиснуті інтервали на континіумі поліномів / значення це поліном, той тип даних який у нас використовувався при описі пар що ділять електрон / якщо цього математичної множини не достатньо можемо піднятися на більш загальний математичний тип". So where polynomials are not enough, the one type is made more general for all cells; no second type is added.
3. Parameters are shared across the whole data type. The same letter in a column and in both matrices is what ties them together.
4. Nothing else may stand in a cell: no words, no "nearest", no "at least one", no named shape, no flag. If something seems to need that, the design is not understood yet: stop and ask.
5. The geometry matrix is not symmetric. The row is who looks, the column is at whom. The two opposite cells are filled independently, and the evidence in one may be stronger.
6. Template and apparatus are two levels. The template says what is written about this molecule. The laws (paths add up, places in a shell, what the two opposite cells imply for each other) belong to the constraint network, later in Lean.
7. Three levels not to be confused: a value (a polynomial), the intervals a cell may take, the rules that cut them.

8. **The length of a path, not the size of the group.** A bound `b * n` on how far a group of n atoms reaches may be written only when it is known that the group is in one piece and bonded to the atom that looks. Otherwise the path may run through other groups, R included, and the bound is the whole possible path: `b * (n + m)`. Writing `b * n` without that knowledge can give a false "impossible". The author: "оце дуже важливо не втратити". The usual case in proteins: the site is interrupted, the chain leaves into R and comes back.
9. **A group looks as a whole.** In the author's words: "в R нема щоб ми в комірці дивились з атома / ми повинні якось дивитися з усієї R одночасно". A cell of a group holds for all of its atoms at once: a place is allowed for A only if it is allowed from every atom of R. What R sees is therefore the common part of what its atoms see, less the space they all take up, and it is not a ball.
10. **Atoms are taken out of a group, never put into one.** In the author's words: "немає сенсу зливати атоми, ми навпаки можемо витягти з групи якщо в нас відома кількість і тип (з точністю до ізотопа)". As soon as the number and the kind (to the isotope) of some atoms are known, they become columns of their own.
11. **One molecule, one site, one data point.** "хімічна взаємодія буде описана окремо - 2 молекули = 2 сайти і 2 датапоінти". A site of two molecules is not a gap of the format. Do not propose columns from two molecules. Two chains with no shared pair between them are two molecules.
12. **"Impossible" is exact or is not said.** "неможливість не випливає з запасів, ми так не доводитимемо неможливість використовуючи трешхолди, це буде або точно неможливість або ми не будемо декларувати це як неможливість". No margin, no least-to-greatest range gathered from structures, may stand behind the word. A number that is not a law stays a letter, and the answer is stated as a condition on that letter.
13. **Impossibility comes from everything at once.** "неможливість може не виникнути з чистої геометрії, а наприклад разом з зв'язками електронів геометрія може обмежити кількість в групі A якимсь пределом, це буде працювати для обох матриць і об'єктів нотацій одночасно". Columns, pairs and geometry are one network through shared letters; never test or explain the geometry matrix alone as if it were the whole.

## Before you answer or write

- Check every example you show against rules 2 and 4. A table with words in its cells is wrong.
- Say which of the author's constructions a proposal comes from; mark your own additions.
- Go step by step. Tests and predictions before code. Do not build what the author has not read.
