pub const LIBRARY_UNKNOWN: u8 = 0;
pub const LIBRARY_STUDY: u8 = 1;
pub const LIBRARY_SPORT: u8 = 2;
pub const LIBRARY_SLEEP: u8 = 3;

const SPORT_MORNING_START: u16 = 0;
const SPORT_MORNING_END: u16 = 7 * 60;
const SPORT_EVENING_START: u16 = 17 * 60;
const SPORT_EVENING_END: u16 = 18 * 60;

const STUDY_MASK: u8 = 1 << LIBRARY_STUDY;
const SPORT_MASK: u8 = 1 << LIBRARY_SPORT;
const SLEEP_MASK: u8 = 1 << LIBRARY_SLEEP;

#[no_mangle]
pub extern "C" fn player_is_library_playable(library_type: u8, minutes_of_day: u16) -> u8 {
    can_play(library_type, minutes_of_day) as u8
}

#[no_mangle]
pub extern "C" fn player_allowed_library_mask(minutes_of_day: u16) -> u8 {
    let mut mask = STUDY_MASK | SLEEP_MASK;
    if can_play(LIBRARY_SPORT, minutes_of_day) {
        mask |= SPORT_MASK;
    }
    mask
}

fn can_play(library_type: u8, minutes_of_day: u16) -> bool {
    match library_type {
        LIBRARY_STUDY | LIBRARY_SLEEP => true,
        LIBRARY_SPORT => {
            (SPORT_MORNING_START..SPORT_MORNING_END).contains(&minutes_of_day)
                || (SPORT_EVENING_START..SPORT_EVENING_END).contains(&minutes_of_day)
        }
        _ => false,
    }
}

#[cfg(test)]
mod tests {
    use super::{
        player_allowed_library_mask, player_is_library_playable, LIBRARY_SLEEP, LIBRARY_SPORT,
        LIBRARY_STUDY, SPORT_MASK, STUDY_MASK,
    };

    #[test]
    fn study_is_always_playable() {
        assert_eq!(player_is_library_playable(LIBRARY_STUDY, 23 * 60 + 15), 1);
    }

    #[test]
    fn sleep_is_always_playable() {
        assert_eq!(player_is_library_playable(LIBRARY_SLEEP, 22 * 60), 1);
    }

    #[test]
    fn sport_works_in_allowed_windows() {
        assert_eq!(player_is_library_playable(LIBRARY_SPORT, 6 * 60 + 59), 1);
        assert_eq!(player_is_library_playable(LIBRARY_SPORT, 17 * 60), 1);
        assert_eq!(player_is_library_playable(LIBRARY_SPORT, 17 * 60 + 59), 1);
    }

    #[test]
    fn sport_stops_at_boundaries() {
        assert_eq!(player_is_library_playable(LIBRARY_SPORT, 7 * 60), 0);
        assert_eq!(player_is_library_playable(LIBRARY_SPORT, 18 * 60), 0);
    }

    #[test]
    fn allowed_mask_contains_study_always() {
        let mask = player_allowed_library_mask(8 * 60);
        assert_eq!(mask & STUDY_MASK, STUDY_MASK);
        assert_eq!(mask & SPORT_MASK, 0);
    }
}
