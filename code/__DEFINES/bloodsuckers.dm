/// Blood level above which regeneration stops improving.
#define BLOODSUCKER_MAX_REGEN_BLOOD 700
/// Blood level below which a bloodsucker enters Frenzy.
#define BLOODSUCKER_FRENZY_ENTER 25
/// Blood level at which a bloodsucker leaves Frenzy.
#define BLOODSUCKER_FRENZY_EXIT 250
/// Blood spent on each of the three torture steps.
#define TORTURE_BLOOD_COST 16
/// Blood spent to turn a fully tortured victim into a vassal.
#define TORTURE_CONVERSION_COST 50

/// Vassalization results.
#define VASSALIZATION_ALLOWED 0
#define VASSALIZATION_VOLUNTARY 1
#define VASSALIZATION_BANNED 2

/// Sol cycle stages, see SSsun.
#define SOL_STAGE_NIGHT 0
#define SOL_STAGE_WARNING 1
#define SOL_STAGE_FINAL_WARNING 2
#define SOL_STAGE_DAY 3

#define HUD_BLOODSUCKER_RANK "bloodsucker_rank"
#define HUD_BLOODSUCKER_SUNLIGHT "bloodsucker_sunlight"

#define IS_BLOODSUCKER(mob) (mob?.mind?.has_antag_datum(/datum/antagonist/bloodsucker))
#define IS_VASSAL(mob) (mob?.mind?.has_antag_datum(/datum/antagonist/vassal))
#define IS_FAVORITE_VASSAL(mob) (mob?.mind?.has_antag_datum(/datum/antagonist/vassal/favorite))
/// Whether a mob is resting inside a coffin. Being inside a closet means it is closed.
#define IN_COFFIN(mob) istype(mob.loc, /obj/structure/closet/crate/coffin)
