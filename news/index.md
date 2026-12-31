# Changelog

## pima 1.3.0

### Bug fixes

This version fixes two bugs. If you installed pima from GitHub between 2
June and 30 December 2026, please update it.

- **Results assigned to the wrong model or coefficient.**
  [`pima()`](https://livioivil.github.io/pima/reference/pima.md) sorted
  the rows of `summary_table` by name, while the sign-flip statistics
  kept the original order. With names such as `model1`, `model2`, …,
  `model10`, the two orders differ, and the functions that use both
  returned p-values for the wrong rows. The rows now keep the order of
  the models and coefficients
  ([\#26](https://github.com/livioivil/pima/issues/26)).
  - Affected:
    [`p.adjust()`](https://livioivil.github.io/flipscores/reference/jfs-methods.html)
    called on the output of
    [`pima()`](https://livioivil.github.io/pima/reference/pima.md), and
    [`combine_tests()`](https://livioivil.github.io/flipscores/reference/combine_tests.html)
    with the `by` argument. `global_tests()`, which
    [`combine_tests()`](https://livioivil.github.io/flipscores/reference/combine_tests.html)
    replaced on 30 July 2026, was affected in the same way.
  - Not affected: the estimates, the raw p-values and the adjusted
    p-values computed inside
    [`pima()`](https://livioivil.github.io/pima/reference/pima.md), and
    [`combine_tests()`](https://livioivil.github.io/flipscores/reference/combine_tests.html)
    or `global_tests()` without `by`.
  - What to do: if you used one of the affected calls, update pima and
    run the analysis again.
  - The bug was introduced on 2 June 2026 for the order of the models,
    and on 9 November 2026 for the order of the coefficients. Between
    these two dates, `by = "coefficient"` was correct if the same
    coefficients were tested in all the models, but could be wrong if
    the tested coefficients differed between models.
- **[`pima()`](https://livioivil.github.io/pima/reference/pima.md)
  stopped with an error with `method = "maxT"` (the default) or
  `method = "minP"`** when used with the GitHub version of flipscores
  from 19 December 2026 onwards. No wrong result was returned: the
  function did not run.
