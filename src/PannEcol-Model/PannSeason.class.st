Class {
	#name : 'PannSeason',
	#superclass : 'CMAgent',
	#instVars : [
		'currentDayOfMonth',
		'currentMonth',
		'dayCounter'
	],
	#classInstVars : [
		'biologicalRestDuration',
		'biologicalRestStartMonth',
		'numberOfFishingDaysPerMbissa'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannSeason class >> biologicalRestDuration [
    <parameterIntegerDefault: 4>
    ^ biologicalRestDuration
]

{ #category : 'accessing' }
PannSeason class >> biologicalRestDuration: anObject [

	biologicalRestDuration := anObject
]

{ #category : 'management - biological resting period' }
PannSeason class >> biologicalRestEndMonth [
    | endMonth |

    endMonth :=
        self biologicalRestStartMonth
            + self biologicalRestDuration
            - 1.

    ^ endMonth > 12
        ifTrue: [ endMonth - 12 ]
        ifFalse: [ endMonth ]
]

{ #category : 'accessing' }
PannSeason class >> biologicalRestStartMonth [
    <parameterIntegerDefault: 7>
    ^ biologicalRestStartMonth
]

{ #category : 'accessing' }
PannSeason class >> biologicalRestStartMonth: anObject [

	biologicalRestStartMonth := anObject
]

{ #category : 'accessing' }
PannSeason class >> numberOfFishingDaysPerMbissa [
	<parameterIntegerDefault: 10>

	^ numberOfFishingDaysPerMbissa
]

{ #category : 'accessing' }
PannSeason class >> numberOfFishingDaysPerMbissa: anObject [

	numberOfFishingDaysPerMbissa := anObject
]

{ #category : 'accessing' }
PannSeason >> currentDayOfMonth [

	^ currentDayOfMonth
]

{ #category : 'accessing' }
PannSeason >> currentMonth [

	^ currentMonth
]

{ #category : 'accessing' }
PannSeason >> dayCounter [

	^ dayCounter
]

{ #category : 'initialization' }
PannSeason >> initialize [

	super initialize.
	currentDayOfMonth := 1.
	currentMonth := 11. "simulation starts in nov"
	dayCounter  := 0.
]

{ #category : 'testing' }
PannSeason >> isFishingPeriod [
    | restStart restEnd |

    restStart := self class biologicalRestStartMonth.
    restEnd := self class biologicalRestEndMonth.

    restStart <= restEnd
        ifTrue: [
            ^ (currentMonth < restStart)
                or: [ currentMonth > restEnd ]
        ]
        ifFalse: [
            ^ (currentMonth > restEnd)
                and: [ currentMonth < restStart ]
        ]
]

{ #category : 'testing' }
PannSeason >> isMbissa [
    "Return true if the current day is within a mbissa"
 
	| cycleLength mbissaLength cycleDay |
	mbissaLength := self class numberOfFishingDaysPerMbissa.
	cycleLength := 15.
	cycleDay := (dayCounter - 1 \\ cycleLength) + 1.
	^ cycleDay <= mbissaLength
]

{ #category : 'testing' }
PannSeason >> isRecruitDay [
"send true if its first of december"

	^ (currentDayOfMonth = 1) and: [ currentMonth = 12 ]
]

{ #category : 'testing' }
PannSeason >> shouldApplyAnnualPopulationGrowth [

	^ currentMonth = 1 and: [ currentDayOfMonth = 1 ]
]

{ #category : 'time   ' }
PannSeason >> updateDate [
    "Move forward one day and update the month accordingly"
    | daysInMonth |

	daysInMonth := #(31 28 31 30 31 30 31 31 30 31 30 31).  "Number of day per month"

   currentDayOfMonth := currentDayOfMonth + 1.
	dayCounter := dayCounter + 1.

   (currentDayOfMonth > (daysInMonth at: currentMonth)) ifTrue: [
		currentDayOfMonth := 1.
		currentMonth := (currentMonth \\ 12) + 1.
    ].
]
