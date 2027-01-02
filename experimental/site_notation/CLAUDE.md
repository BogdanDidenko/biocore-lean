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

## Before you answer or write

- Check every example you show against rules 2 and 4. A table with words in its cells is wrong.
- Say which of the author's constructions a proposal comes from; mark your own additions.
- Go step by step. Tests and predictions before code. Do not build what the author has not read.
