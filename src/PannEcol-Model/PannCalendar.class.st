"
I am the calendar of a Pann simulation. I know the current date and answer questions about the time of the year, such as whether fishing is allowed today.

## Responsibility:

- I know the current day of the month, the current month and the number of days since the start of the simulation.
- I move forward one day at a time.
- I know the periods that matter for the fishery: the biological rest, the mbissa, the recruitment day and the first day of the year.

## Collaborators: 

- `PannModel` creates me, moves me forward at every step and gives me to the entities that need me.
- `PannFisher` asks me whether it can fish today, and dates its records with me.
- `PannShellfishPopulation` asks me whether today is the recruitment day, and dates its records with me.
- `PannPlot` receives me as an argument when it collects data.

## Public API and Key Messages

- `updateDate` moves me forward one day. Only the model sends it.
- `isFishingPeriod`, `isMbissa`, `isRecruitDay` and `isFirstDayOfYear` answer questions about today.
- `currentDayOfMonth`, `currentMonth` and `dayCounter` give the date.

```
calendar := PannCalendar new.
calendar updateDate.
calendar currentDayOfMonth. ""2""
calendar isFirstDayOfYear. ""false""
```

## Internal Representation

- `currentDayOfMonth`: from 1 to 31.
- `currentMonth`: from 1 to 12. A simulation starts in November.
- `dayCounter`: the number of days since the start of the simulation.

### Implementation Points

I am a `CMAgent` so that the biological rest and the mbissa can be parameters of the simulation.
"
Class {
	#name : 'PannCalendar',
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
PannCalendar class >> biologicalRestDuration [
    <parameterIntegerDefault: 4>
    ^ biologicalRestDuration
]

{ #category : 'accessing' }
PannCalendar class >> biologicalRestDuration: anObject [

	biologicalRestDuration := anObject
]

{ #category : 'management - biological resting period' }
PannCalendar class >> biologicalRestEndMonth [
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
PannCalendar class >> biologicalRestStartMonth [
    <parameterIntegerDefault: 7>
    ^ biologicalRestStartMonth
]

{ #category : 'accessing' }
PannCalendar class >> biologicalRestStartMonth: anObject [

	biologicalRestStartMonth := anObject
]

{ #category : 'accessing' }
PannCalendar class >> numberOfFishingDaysPerMbissa [
	<parameterIntegerDefault: 10>

	^ numberOfFishingDaysPerMbissa
]

{ #category : 'accessing' }
PannCalendar class >> numberOfFishingDaysPerMbissa: anObject [

	numberOfFishingDaysPerMbissa := anObject
]

{ #category : 'accessing' }
PannCalendar >> currentDayOfMonth [

	^ currentDayOfMonth
]

{ #category : 'accessing' }
PannCalendar >> currentMonth [

	^ currentMonth
]

{ #category : 'accessing' }
PannCalendar >> dayCounter [

	^ dayCounter
]

{ #category : 'initialization' }
PannCalendar >> initialize [

	super initialize.
	currentDayOfMonth := 1.
	currentMonth := 11. "simulation starts in nov"
	dayCounter  := 0.
]

{ #category : 'testing' }
PannCalendar >> isFirstDayOfYear [

	^ currentMonth = 1 and: [ currentDayOfMonth = 1 ]
]

{ #category : 'testing' }
PannCalendar >> isFishingPeriod [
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
PannCalendar >> isMbissa [
    "Return true if the current day is within a mbissa"
 
	| cycleLength mbissaLength cycleDay |
	mbissaLength := self class numberOfFishingDaysPerMbissa.
	cycleLength := 15.
	cycleDay := (dayCounter - 1 \\ cycleLength) + 1.
	^ cycleDay <= mbissaLength
]

{ #category : 'testing' }
PannCalendar >> isRecruitDay [
"send true if its first of december"

	^ (currentDayOfMonth = 1) and: [ currentMonth = 12 ]
]

{ #category : 'time   ' }
PannCalendar >> updateDate [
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
