// Compile with SnapRule.swift outside the simulator target.
let cases: [(Double, Double, Double, Bool, Bool)] = [
    (0.30, 150, 68, false, false),
    (0.70, -80, 159, false, true),
    (0.50, 0, 114, false, false),
    (0.50, 0, -114, true, true),
    (0.22, 820, 50, false, true),
    (0.83, -820, -39, true, false),
    (0.04, 650, 9, false, false),
    (1.2, 0, 275, false, true),
    (-0.3, 0, -300, true, false)
]
for (share, speed, distance, initial, expected) in cases {
    let result = SnapRule.selectsLight(share: share, velocity: speed, travel: distance, startedLight: initial)
    precondition(result == expected, "Unexpected endpoint for share \(share), speed \(speed)")
}
