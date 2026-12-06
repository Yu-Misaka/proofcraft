/-!
# Section 6 (Negative Demo): Heartbeat Limit Exhaustion

Intentionally fails quickly by setting an artificially low `maxHeartbeats` budget.
Run with:
  `lake env lean UnsafeDemos/S06_HeartbeatLimit.lean`
-/

namespace UnsafeDemos.S06

set_option maxHeartbeats 50 in
theorem heartbeat_exhausted (a b c d e f : Nat)
    (h1 : a + b = c + d) (h2 : c + d = e + f) (h3 : e = a) : b = f := by
  omega

end UnsafeDemos.S06
