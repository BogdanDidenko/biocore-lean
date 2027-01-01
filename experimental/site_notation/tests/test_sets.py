"""Seventh round, 1 January 2027: the set of a parameter is a list of intervals, or a named constant.
An interval may be one point, so discrete values are intervals that hug them from both sides. There is
no separate flag for "whole"."""
import pytest

from site_notation import NATURALS, NONNEGATIVE, Param, Site, interval, points, steps
from conftest import atom


def _cc(the_set):
    """Two carbons sharing t pairs; t ranges over the given set."""
    from site_notation import aff
    return Site([atom("C"), atom("C")], [[0, aff(0, t=1)], [aff(0, t=1), 0]], parameters={"t": the_set})


def test_two_points_are_two_intervals_of_one_point_each():
    s = _cc(points(1, 2))
    assert s.admits(t=1) and s.admits(t=2)
    assert not s.admits(t=1.5)
    assert s.cell_bounds(0, 1) == (1, 2)


def test_the_points_need_not_be_whole_numbers():
    """One pair, one and a half, or two: what "whole" could not say."""
    s = _cc(points(1, 1.5, 2))
    assert s.admits(t=1.5)
    assert not s.admits(t=1.25)
    assert len(s.solutions()) == 3


def test_one_interval_admits_everything_inside_it():
    s = _cc(interval(1, 3))
    assert s.admits(t=2.5) and s.admits(t=1) and not s.admits(t=3.5)


def test_several_intervals_apart_from_each_other():
    s = _cc(interval(1, 1.5) | interval(2.5, 3))
    assert s.admits(t=1.25) and s.admits(t=2.75)
    assert not s.admits(t=2)
    assert s.cell_bounds(0, 1) == (1, 3)


def test_a_constraint_picks_among_the_intervals():
    from site_notation import Constraint
    s = _cc(interval(1, 1.5) | interval(2.5, 3)).narrow(Constraint({"t": 1}, ">=", 2, "more than a single bond"))
    assert s.cell_bounds(0, 1) == (2.5, 3)


def test_steps_are_points():
    assert steps(0, 4) == points(0, 1, 2, 3, 4)
    assert points(2, 1) == points(1, 2)
    assert interval(0, 1) | interval(1, 2) == interval(0, 2)


def test_there_is_no_flag_for_whole_and_no_open_bound():
    with pytest.raises(TypeError):
        Param(min=0, max=4, whole=True)
    with pytest.raises(TypeError):
        Param(min=0)


def test_the_whole_numbers_from_zero_are_a_named_constant():
    s = _cc(NATURALS)
    assert s.admits(t=7) and not s.admits(t=2.5) and not s.admits(t=-1)
    assert s.cell_bounds(0, 1) == (0, float("inf"))


def test_the_numbers_from_zero_are_a_named_constant():
    s = _cc(NONNEGATIVE)
    assert s.admits(t=2.5) and not s.admits(t=-1)
