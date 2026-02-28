use std::{f64::consts::PI, io::{self, BufRead, BufReader}, slice::Windows};

fn main() -> io::Result<()> {
    let points = readInp()?;


    // println!("{:?}", windingNumber(points.as_slice(), (4., 4.)));
    // println!("{:?}", windingNumber(points.as_slice(), (2., 7.)));
    // println!("{:?}", windingNumber(points.as_slice(), (2., 5.)));
    // println!("{:?}", windingNumber(points.as_slice(), (2.5, 5.5)));


    let largest_area = largestArea(points.as_slice(), false);

    println!("largest area = {}", largest_area);

    let largestAreaInner = largestArea(points.as_slice(), true);

    println!("largest area = {}", largestAreaInner);

    Ok(())
}

fn rectContainsPoint(p1: (i32, i32), p2: (i32, i32), p: (i32, i32)) -> bool {
    let (lx, rx) = if (p1.0 < p2.0) {
        (p1.0, p2.0)
    } else {
        (p2.0, p1.0)
    };

    let (ly, ry) = if (p1.1 < p2.1) {
        (p1.1, p2.1)
    } else {
        (p2.1, p1.1)
    };

    // println!("{p1:?} {p2:?} {p:?}");

    p.0 < rx && p.0 > lx && p.1 < ry && p.1 > ly
}

fn rectContainsLine(p1: (i32, i32), p2: (i32, i32), l1: (i32, i32), l2: (i32, i32)) -> bool {
    // println!("{p1:?} {p2:?} {l1:?} {l2:?}");

    if l1.0 == l2.0 {
        // vertical line
        let (left_x, right_x) = if p1.0 < p2.0 {
            (p1.0, p2.0)
        } else {
            (p2.0, p1.0)
        };

        let (top_y, bottom_y) = if p1.1 < p2.1 {
            (p1.1, p2.1)
        } else {
            (p2.1, p1.1)
        };

        let (line_start_y, line_end_y) = if l1.1 < l2.1 {
            (l1.1, l2.1)
        } else {
            (l2.1, l1.1)
        };

        left_x < l1.0
            && l1.0 < right_x
            && (
                (top_y < line_start_y && line_start_y < bottom_y)
                    || (top_y < line_end_y && line_end_y < bottom_y)
                    || (line_start_y <= top_y && line_end_y >= bottom_y)
                // || (line_end_y < top_y && line_start_y > bottom_y)
            )
    } else {
        let (top_y, bottom_y) = if p1.1 < p2.1 {
            (p1.1, p2.1)
        } else {
            (p2.1, p1.1)
        };

        let (left_x, right_x) = if p1.0 < p2.0 {
            (p1.0, p2.0)
        } else {
            (p2.0, p1.0)
        };

        let (line_start_x, line_end_x) = if l1.0 < l2.0 {
            (l1.0, l2.0)
        } else {
            (l2.0, l1.0)
        };

        top_y < l1.1
            && l1.1 < bottom_y
            && (
                (left_x < line_start_x && line_start_x < right_x)
                    || (left_x < line_end_x && line_end_x < right_x)
                    || (line_start_x <= left_x && line_end_x >= right_x)
                // || (line_end_x < left_x && line_start_x > right_x)
            )
    }
}

// fn edges(points: &[(i32, i32)]) -> Iterator
// {
//     points
//             .windows(2).into_iter().chain([[points[points.len() - 1], points[0]]].iter())
//
// }

fn windingNumber(points: &[(i32, i32)], p: (f64, f64)) -> f64 {
    let mut angle = 0f64;

    for i in 0..points.len() {
        let p1 = (<i32 as Into<f64>>::into(points[i].0), <i32 as Into<f64>>::into(points[i].1));
        let p2 = (<i32 as Into<f64>>::into(points[(i + 1) % points.len()].0), <i32 as Into<f64>>::into(points[(i + 1) % points.len()].1));

        let a1 = if p1.0 != p.0 {
            let o = p1.1 - p.1;
            let a = p1.0 - p.0;

            let t = (o / a).atan();

            // println!("{o} {a}");

            if o < 0. && a > 0. {
                t.abs()
            } else if o < 0. && a < 0. {
                PI - t.abs()
            } else if o > 0. && a < 0. {
                -(PI - t.abs())
            } else {
                - t.abs()
            }
        } else {
            0.
        };

        let a2 = if p2.0 != p.0 {
            let o = p2.1 - p.1;
            let a = p2.0 - p.0;

            let t = (o / a).atan();

            // println!("{o} {a}");

            if o < 0. && a > 0. {
                t.abs()
            } else if o < 0. && a < 0. {
                PI - t.abs()
            } else if o > 0. && a < 0. {
                -(PI - t.abs())
            } else {
                - t.abs()
            }
        } else {
            0.
        };

        let a = if (a1 < 0. && a2 > 0.) {
            -(2. * PI - (a2 - a1))
        } else {
            a2 - a1
        };

        // println!("{p:?} {p1:?} {p2:?}: {} - {} = {}", a2 * 180. / PI, a1 * 180. / PI, a * 180. / PI);

        angle += a;

        // println!("{}", angle * 180. / PI);
    }

    return angle;
}

fn innerPoints(r1: (i32, i32), r2: (i32, i32)) -> Vec<(f64, f64)> {
    let r1 = (<i32 as Into<f64>>::into(r1.0), <i32 as Into<f64>>::into(r1.1));
    let r2 = (<i32 as Into<f64>>::into(r2.0), <i32 as Into<f64>>::into(r2.1));

    let (x_min, x_max) = if r1.0 < r2.0 {
        (r1.0, r2.0)
    } else {
        (r2.0, r1.0)
    };

    let (y_min, y_max) = if r1.1 < r2.1 {
        (r1.1, r2.1)
    } else {
        (r2.1, r1.1)
    };

    vec![
        (x_min + 0.5, y_min + 0.5),
        (x_max - 0.5, y_min + 0.5),
        (x_min + 0.5, y_max - 0.5),
        (x_max - 0.5, y_max - 0.5),
    ]
}

fn polygonContainsRect(points: &[(i32, i32)], r1: (i32, i32), r2: (i32, i32)) -> bool {
    ! (points
        .iter()
        .filter(|&&p| rectContainsPoint(r1, r2, p))
        .count()
        != 0
        || points
            .windows(2)
            .filter(|ps| match (&&ps) {
                [l1, l2] => rectContainsLine(r1, r2, *l1, *l2),
                [l1] => false,
                _ => false,
            })
            .count()
            != 0
        || rectContainsLine(r1, r2, points[points.len() - 1], points[0])
        || innerPoints(r1, r2).iter().filter(|&&p| windingNumber(points, p) == 0.).count() > 0
    )
}

fn largestArea(points: &[(i32, i32)], inner_only: bool) -> i64 {
    let mut maxArea = 0;

    for (i, &p1) in points.iter().enumerate() {
        for (_j, &p2) in points[i + 1..].iter().enumerate() {
            let area: i64 = <i32 as Into<i64>>::into((p1.0 - p2.0).abs() + 1)
                * <i32 as Into<i64>>::into((p1.1 - p2.1).abs() + 1);

            // println!("{p1:?} {p2:?}: area {area}");

            if inner_only {
                if !polygonContainsRect(points, p1, p2){
                    // println!("skipping");
                    continue;
                }
            }

            if (area > maxArea) {
                maxArea = area;
            }
        }
    }

    return maxArea;
}

fn readInp() -> io::Result<Vec<(i32, i32)>> {
    let mut points = Vec::<(i32, i32)>::new();

    for line_err in BufReader::new(io::stdin()).lines() {
        match line_err {
            Ok(line) => {
                // println!("{:?}", line);

                if line.len() == 0 {
                    break;
                }

                let n = line.trim().split(",").map(|s| s.parse::<i32>().unwrap());

                let v: Vec<i32> = n.collect();
                // println!("{:?}", v);

                if v.len() != 2 {
                    return Err(io::Error::other("abc"));
                }

                points.push((v[0], v[1]));
            }
            Err(e) => {
                return Err(e);
            }
        }
    }

    Ok(points)
}
