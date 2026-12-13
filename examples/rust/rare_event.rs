//! Enumerate importance-sampling moments for a toy majority voter.
fn moments(p: f64, q: f64) -> Result<(f64, f64), &'static str> {
    if ![p, q].iter().all(|x| (1e-6..=1.0 - 1e-6).contains(x)) {
        return Err("rates must be in [1e-6, 1 - 1e-6]");
    }
    let outcomes = (0_u8..8).map(|mask| {
        let k = mask.count_ones() as i32;
        let proposal = q.powi(k) * (1.0 - q).powi(3 - k);
        let target = p.powi(k) * (1.0 - p).powi(3 - k);
        let score = if k >= 2 { target / proposal } else { 0.0 };
        (proposal, score)
    });
    let mean: f64 = outcomes.clone().map(|(prob, score)| prob * score).sum();
    let variance = outcomes.map(|(prob, score)| prob * (score - mean).powi(2)).sum();
    Ok((mean, variance))
}

fn main() {
    let p = 0.001;
    let (mean, tilted) = moments(p, 0.5).unwrap();
    let (_, naive) = moments(p, p).unwrap();
    println!("failure_probability={:.9}", mean);
    println!("variance_ratio={:.2}", naive / tilted);
    let zero = (100_000.0 * (-mean).ln_1p()).exp();
    println!("naive_zero_hit_chance_100000={:.6}", zero);
}

#[cfg(test)]
mod tests {
    use super::moments;

    fn close(got: f64, want: f64) {
        assert!((got - want).abs() <= 1e-12 * want.abs().max(1e-15), "{got} != {want}");
    }

    #[test]
    fn grid_matches_closed_form() {
        for i in 1..20 {
            let p = i as f64 / 20.0;
            let mean = 3.0 * p.powi(2) * (1.0 - p) + p.powi(3);
            for j in 1..20 {
                let q = j as f64 / 20.0;
                let score_two = p.powi(2) * (1.0 - p) / (q.powi(2) * (1.0 - q));
                let score_three = p.powi(3) / q.powi(3);
                let variance = ((1.0 - q).powi(3) + 3.0 * q * (1.0 - q).powi(2)) * mean.powi(2)
                    + 3.0 * q.powi(2) * (1.0 - q) * (score_two - mean).powi(2)
                    + q.powi(3) * (score_three - mean).powi(2);
                let (got_mean, got_var) = moments(p, q).unwrap();
                close(got_mean, mean);
                close(got_var, variance);
            }
        }
    }

    #[test]
    fn naive_and_rare_proposal() {
        for p in [0.001, 0.5, 0.999] {
            let (mean, var) = moments(p, p).unwrap();
            let ok_mass = (1.0 - p).powi(3) + 3.0 * p * (1.0 - p).powi(2);
            close(var, mean * ok_mass);
        }
        assert!(moments(0.001, 0.001).unwrap().1 / moments(0.001, 0.5).unwrap().1 > 200_000.0);
        for invalid in [0.0, 1.0, f64::NAN, f64::INFINITY] {
            assert!(moments(0.5, invalid).is_err());
        }
    }
}
