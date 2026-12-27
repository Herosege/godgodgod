extends Node

enum Enums {MayorSpokenToWithHint,HorseHaluShown,FakeHallEndCutscene,LPassageOpen,RPassageOpen,
	FTFlowerFields,FTCurseWorld,FTCollapsedBridge,FTTheGreatTower,FTTheVillage,FTTheConstruct,FTTheTempleOfHania,FTRottingFields,
	FTTheGreatRotting,FTFirmamentWaters,FTVoid,FTHouseInstance,
	SmallHorseKilled
	}

var EventArray = []


enum GlobalEnums {FTHall}

var GlobalEventArray = []


var OneTimeJammers = []


enum RombLoc {FF_Morela,FF_TreeUnder,FF_MidBridge,
	CW_SecretRight,
	IP_Tavern,
	TOH_Outside,TOH_Inside,TOH_CWEntrance,
	V_Start,
	H_FF_Wall,
	H_CW_Right,
	FF_UnderBridge
	}

### ROMB LOCATIONS 
#Main - Morela, tree, mid bridge, under bridge - 4
#Curse - Secret right - 1
#Village - 0
#fake hall - 0
#Inside places - Tavern - 1
#Temple - Outside,Inside,FarFarRight - 3
#Void - Void start - 1
## Hard mode 
#Main - next to wall - 1
#Curse - full right - 1
### TOTAL - 11

const ROMBS_TOTAL_AMOUNT := 12

var RombsGotten = []

func GetRombScene(RombPath):
	print(RombPath)

#Speedrun times - 10 minutes

enum ACHIEVEMENT {
	BEAT_THE_GAME_1,
	BEAT_THE_GAME_2,
	BEAT_THE_GAME_3,
	LEAST_DEATH_1,
	LEAST_DEATH_2,
	LEAST_DEATH_3,
	SPEEDRUN_1,
	SPEEDRUN_2,
	SPEEDRUN_3,
	ROMBS_1, # 6 rombs
	ROMBS_2,  # all rombs
	HM_BEAT_GAME_1,
	HM_BEAT_GAME_2,
	HM_LEAST_DEATH_1,
	HM_LEAST_DEATH_2,
	HM_SPEEDRUN_1,
	HM_SPEEDRUN_2,
	}

var Achievements = [
	load("res://Resources/Achievements/beat_game_1.tres"),
	load("res://Resources/Achievements/beat_game_2.tres"),
	load("res://Resources/Achievements/beat_game_3.tres"),
	load("res://Resources/Achievements/least_death_1.tres"),
	load("res://Resources/Achievements/least_death_2.tres"),
	load("res://Resources/Achievements/least_death_3.tres"),
	load("res://Resources/Achievements/speedrun_time_1.tres"),
	load("res://Resources/Achievements/speedrun_time_2.tres"),
	load("res://Resources/Achievements/speedrun_time_3.tres"),
	load("res://Resources/Achievements/rombs_1.tres"),
	load("res://Resources/Achievements/rombs_2.tres"),
	load("res://Resources/Achievements/hm_beat_game_1.tres"),
	load("res://Resources/Achievements/hm_beat_game_2.tres"),
	load("res://Resources/Achievements/hm_least_death_1.tres"),
	load("res://Resources/Achievements/hm_least_death_2.tres"),
	load("res://Resources/Achievements/hm_speedrun_1.tres"),
	load("res://Resources/Achievements/hm_speedrun_2.tres")
	
]

# Achievement reqs


const NUMTIMESBEATGAME = [1,2,30]
const DEATH_AMNT = [100,20,0]
const SPEEDRUNTIMES = [60*20,60*13,60*8]
const ROMB_AMNT = [6,ROMBS_TOTAL_AMOUNT]

const HM_NUMTIMESBEATGAME = [1,15]
const HM_DEATH_AMNT = [66,0]
const HM_SPEEDRUNTIMES = [60*14,60*7]

var Achiev_complete = [] : 
	get():
		if Achiev_complete.size() == 0:
			for i in Achievements:
				Achiev_complete.append(i.Achieved)
			return Achiev_complete
		
		for i in Achievements.size():
			Achiev_complete[i] = Achievements[i].Achieved
		return Achiev_complete

func GetRombCAmnt()->int:
	var Amnt := 0
	for i in RombsGotten.size():
		if RombsGotten[i]:
			Amnt += 1
	return Amnt


func _enter_tree():
	
	for i in Enums:
		EventArray.append(false)
	
	for i in GlobalEnums:
		GlobalEventArray.append(false)
	
	for i in Achievements.size():
		Achievements[i].ID = i
	
	for i in RombLoc:
		RombsGotten.append(false)

func _ready():
	await get_tree().process_frame
	UpdateAchievements()

func UpdateAchievements():
	if Globals.BestTime > 0.0:
		Achievements[ACHIEVEMENT.SPEEDRUN_1].Achieved = Globals.BestTime <= SPEEDRUNTIMES[0]
		Achievements[ACHIEVEMENT.SPEEDRUN_2].Achieved = Globals.BestTime <= SPEEDRUNTIMES[1]
		Achievements[ACHIEVEMENT.SPEEDRUN_3].Achieved = Globals.BestTime <= SPEEDRUNTIMES[2]
	
	if Globals.LDeaths != -1:
		Achievements[ACHIEVEMENT.LEAST_DEATH_1].Achieved = Globals.LDeaths <= DEATH_AMNT[0]
		Achievements[ACHIEVEMENT.LEAST_DEATH_2].Achieved = Globals.LDeaths <= DEATH_AMNT[1]
		Achievements[ACHIEVEMENT.LEAST_DEATH_3].Achieved = Globals.LDeaths <= DEATH_AMNT[2]
	
	Achievements[ACHIEVEMENT.BEAT_THE_GAME_1].Achieved = Globals.NumTimesBeatGame >= NUMTIMESBEATGAME[0]
	Achievements[ACHIEVEMENT.BEAT_THE_GAME_2].Achieved = Globals.NumTimesBeatGame >= NUMTIMESBEATGAME[1]
	Achievements[ACHIEVEMENT.BEAT_THE_GAME_3].Achieved = Globals.NumTimesBeatGame >= NUMTIMESBEATGAME[2]
	
	Achievements[ACHIEVEMENT.ROMBS_1].Achieved = GetRombCAmnt() >= ROMB_AMNT[0]
	Achievements[ACHIEVEMENT.ROMBS_2].Achieved = GetRombCAmnt() >= ROMB_AMNT[1]
	
	
	
	for i in Globals.ExStatesRecords:
		Achievements[ACHIEVEMENT.HM_BEAT_GAME_1].Achieved = i[Globals.StateRec.NumTimesBeat] >= HM_NUMTIMESBEATGAME[0]
		Achievements[ACHIEVEMENT.HM_BEAT_GAME_2].Achieved = i[Globals.StateRec.NumTimesBeat] >= HM_NUMTIMESBEATGAME[1]
		
		if i[Globals.StateRec.BTime] > 0.0:
			Achievements[ACHIEVEMENT.HM_SPEEDRUN_1].Achieved = i[Globals.StateRec.BTime] <= HM_SPEEDRUNTIMES[0]
			Achievements[ACHIEVEMENT.HM_SPEEDRUN_2].Achieved = i[Globals.StateRec.BTime] <= HM_SPEEDRUNTIMES[1]
		
		if i[Globals.StateRec.BDeath] != -1:
			Achievements[ACHIEVEMENT.HM_LEAST_DEATH_1].Achieved = i[Globals.StateRec.BDeath] <= HM_DEATH_AMNT[0]
			Achievements[ACHIEVEMENT.HM_LEAST_DEATH_2].Achieved = i[Globals.StateRec.BDeath] <= HM_DEATH_AMNT[1]
		
		
