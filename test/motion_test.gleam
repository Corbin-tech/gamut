import gamut/motion
import gleeunit/should

pub fn clock_starts_measures_and_starves_test() {
  // A pending animation counts as active: the clock needs one frame to start.
  let started = motion.play(motion.new(), "fade", 1.0)
  should.be_true(motion.is_active(started))
  should.equal(motion.progress(started, "fade"), 0.0)

  let a = motion.tick(started, 1000.0)
  should.equal(motion.progress(a, "fade"), 0.0)

  let a = motion.tick(a, 1500.0)
  should.equal(motion.progress(a, "fade"), 0.5)

  // Past the duration the entry is dropped and the clock starves.
  let a = motion.tick(a, 2001.0)
  should.be_false(motion.is_active(a))
  should.equal(motion.progress(a, "fade"), 0.0)
}

pub fn replay_replaces_the_entry_test() {
  let a = motion.tick(motion.play(motion.new(), "slide", 1.0), 0.0)
  let a = motion.tick(a, 400.0)
  should.equal(motion.progress(a, "slide"), 0.4)

  let a = motion.play(a, "slide", 1.0)
  should.equal(motion.progress(a, "slide"), 0.0)
  should.be_true(motion.is_active(a))
}

pub fn cancel_removes_the_entry_test() {
  let a = motion.cancel(motion.play(motion.new(), "fade", 1.0), "fade")
  should.be_false(motion.is_active(a))
}

pub fn instant_animations_complete_on_first_tick_test() {
  let a = motion.tick(motion.play(motion.new(), "instant", 0.0), 0.0)
  should.be_false(motion.is_active(a))
}

pub fn easing_maps_unit_interval_test() {
  should.equal(motion.ease_out(0.0), 0.0)
  should.equal(motion.ease_out(1.0), 1.0)
  should.be_true(motion.ease_out(0.5) >. 0.5)
}
