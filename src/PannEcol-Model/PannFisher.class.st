Class {
	#name : 'PannFisher',
	#superclass : 'CMAgent',
	#instVars : [
		'dailyEarnings',
		'fishedAreaPerHour',
		'numberOfExtractedShellfishToday',
		'freshBiomassOfExtractedShellfishToday',
		'driedFleshOfExtractedShellfishToday',
		'earningsHistory',
		'numberOfBasketsFishedPerHour',
		'basketsHistory',
		'profile'
	],
	#classInstVars : [
		'minShellfishSize',
		'maxShellfishSize',
		'numberOfFishingDayPerMbissa',
		'fishingHoursPerDay',
		'probabilityOfMangroveMudflatProfile',
		'probabilityOfVillageMudflatProfile',
		'probabilityOfAdaptativeProfile',
		'probabilityOfUniqueProfile'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannFisher class >> maxShellfishSize [
	<parameterIntegerDefault: 1000>

	^ maxShellfishSize
]

{ #category : 'accessing' }
PannFisher class >> maxShellfishSize: anObject [

	maxShellfishSize := anObject
]

{ #category : 'accessing' }
PannFisher class >> minShellfishSize [
	<parameterIntegerDefault: 15> "mm"

	^ minShellfishSize
]

{ #category : 'accessing' }
PannFisher class >> minShellfishSize: anObject [

	minShellfishSize := anObject
]

{ #category : 'accessing' }
PannFisher class >> numberOfFishingDayPerMbissa [
	<parameterIntegerDefault: 10>

	^ numberOfFishingDayPerMbissa
]

{ #category : 'accessing' }
PannFisher class >> numberOfFishingDayPerMbissa: anObject [

	numberOfFishingDayPerMbissa := anObject
]

{ #category : 'accessing' }
PannFisher class >> numberOfFishingHoursPerDay [
	<parameterIntegerDefault: 4>

	^ fishingHoursPerDay
]

{ #category : 'accessing' }
PannFisher class >> numberOfFishingHoursPerDay: anObject [

	fishingHoursPerDay := anObject
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfAdaptativeProfile [
	<parameterFloatMin: 0 max: 1 default: 0.734>
	^ probabilityOfAdaptativeProfile
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfAdaptativeProfile: anObject [

	probabilityOfAdaptativeProfile := anObject
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfMangroveMudflatProfile [
	<parameterFloatMin: 0 max: 1 default: 0.1037>
	^ probabilityOfMangroveMudflatProfile
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfMangroveMudflatProfile: anObject [

	probabilityOfMangroveMudflatProfile := anObject
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfUniqueProfile [
	<parameterFloatMin: 0 max: 1 default: 0.0>
	^ probabilityOfUniqueProfile
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfUniqueProfile: anObject [

	probabilityOfUniqueProfile := anObject
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfVillageMudflatProfile [
	<parameterFloatMin: 0 max: 1 default: 0.1623>
	^ probabilityOfVillageMudflatProfile
]

{ #category : 'accessing' }
PannFisher class >> probabilityOfVillageMudflatProfile: anObject [

	probabilityOfVillageMudflatProfile := anObject
]

{ #category : 'pov' }
PannFisher >> aspectDefault: look [
    <aspect>
    | random image x y |

    super aspectDefault: look.

    random := Random seed: self id.

    x := (random next - 0.5) * 0.4.
    y := (random next - 0.5) * 0.4.

    image := (CMImage named: 'triangle')
        size: 0.1;
        shift: x @ y;
        yourself.

    look
        image: image;
        size: 1.8.
]

{ #category : 'pov' }
PannFisher >> aspectImage: look [ 
	<aspect>
	| image |
	super aspectDefault: look.
		
	image := (numberOfBasketsFishedPerHour > 0.7
			ifTrue: [ (CMImage named: 'full_hands') tint: (CMColor green alpha: 0.3) ]
			ifFalse: [  (CMImage named: 'empty_hands') tint: (CMColor red alpha: 0.3) ]).
		
	look
		image: image;
		shape: #square;
		size: 0.4
]

{ #category : 'pov' }
PannFisher >> aspectImageFisher: look [
    <aspect>
    | random image x y imageName |

    super aspectDefault: look.

    random := Random seed: self id.

    x := (random next - 0.5) * 0.6.
    y := (random next - 0.5) * 0.6.

    imageName := self cell state = #mudflat
        ifTrue: [ 'fishing' ]
        ifFalse: [ 'workingInVillage' ].

    image := (CMImage named: imageName)
        size: 0.15;
        shift: x @ y;
        yourself.

    look
        image: image;
        size: 1.
]

{ #category : 'pov' }
PannFisher >> aspectProfile: look [
    <aspect>
    | random image x y border triangle |

    random := Random seed: self id.

    x := (random next - 0.5) * 0.4.
    y := (random next - 0.5) * 0.4.

    border := (CMImage named: 'triangle')
        tint: Color black;
        size: 0.17;
        shift: x @ y;
        yourself.

    triangle := (CMImage named: 'triangle')
        tint: profile color;
        size: 0.15;
        shift: x @ y;
        yourself.

    image := border + triangle.

    look
        image: image;
        size: 1.8.
]

{ #category : 'charts' }
PannFisher >> buildBasketsChartX: xCollection y: yCollection [
    | x y chart plot |

    x := xCollection ifEmpty: [ #(0) ].
    y := yCollection ifEmpty: [ #(0) ].

    chart := RSCompositeChart new.
    plot := RSLinePlot new x: x y: y.
    plot color: CMColor azure.
    plot width: 1.5.
    chart add: plot.

    chart title: 'Évolution du nombre de bassines pêchées par heure'.
    chart xlabel: 'Temps de simulation'.
    chart ylabel: 'Bassines / heure'.

    ^ chart
]

{ #category : 'charts' }
PannFisher >> buildChartBoxPlotX: xCollection y: yCollection [
	| x y chart plot |

	x := xCollection ifEmpty: [ #(0) ].
	y := yCollection ifEmpty: [ #(0) ].

	chart := RSCompositeChart new.
	plot := RSLinePlot new x: x y: y.
	plot color: CMColor azure.
	plot width: 1.5.
	chart add: plot.

	chart title: 'Évolution des revenus'.
	chart xlabel: 'Temps de simulation'.
	chart ylabel: 'Revenu (FCFA)'.

	^ chart
]

{ #category : 'fishing activity - fishing' }
PannFisher >> chooseSareToFishOn [
    <playableAction>
    | openSares |

    openSares := cormasModel sares select: [ :sare |
        sare isClosed not and: [ sare plots notEmpty ]
    ].

    openSares ifEmpty: [ ^ nil ].

    ^ self selectWeightedSare: openSares
]

{ #category : 'accessing' }
PannFisher >> dailyEarnings [

	^ dailyEarnings
]

{ #category : 'fishing activity - earn money' }
PannFisher >> earnMoneyOutOfFishing [

    | priceOfAKgOfDriedShellfishFlesh |

    priceOfAKgOfDriedShellfishFlesh := 3000.   "FCFA/kg"

    dailyEarnings :=
        ((driedFleshOfExtractedShellfishToday / 1000)    "/1000 to go from g to kg"
            * priceOfAKgOfDriedShellfishFlesh)
            rounded.

    ^ dailyEarnings
]

{ #category : 'fishing activity - earn money' }
PannFisher >> earningsHistory [

	^ earningsHistory
]

{ #category : 'fishing activity - earn money' }
PannFisher >> earningsHistory: anObject [

	earningsHistory := anObject
]

{ #category : 'fishing activity - fishing' }
PannFisher >> extractShellfish [ 

    | cohorts selectedCohorts numberOfSquareMetersToFish numberOfShellfishToExtractFromThatCohort |

	cohorts := self cell shellfishPopulation cohorts.     

	numberOfSquareMetersToFish := self class numberOfFishingHoursPerDay * fishedAreaPerHour.
	
	freshBiomassOfExtractedShellfishToday := 0.
	numberOfExtractedShellfishToday := 0.
	numberOfBasketsFishedPerHour := 0.
	driedFleshOfExtractedShellfishToday := 0.
	
	selectedCohorts := cohorts select: [ :cohort |
		cohort shellfishSize 
			between: self class minShellfishSize
			and: self class maxShellfishSize
	].
	
	selectedCohorts do: [ :cohort | 
		numberOfShellfishToExtractFromThatCohort :=
			(numberOfSquareMetersToFish * cohort shellfishDensity)
           min: cohort numberOfShellfishes.

		freshBiomassOfExtractedShellfishToday := freshBiomassOfExtractedShellfishToday +
			(numberOfShellfishToExtractFromThatCohort * cohort oneIndividualTotalBiomass). "g"
			
		driedFleshOfExtractedShellfishToday :=
            driedFleshOfExtractedShellfishToday +
            (numberOfShellfishToExtractFromThatCohort
                * cohort oneIndividualDryFleshWeight).
		
		numberOfExtractedShellfishToday := numberOfExtractedShellfishToday +
			numberOfShellfishToExtractFromThatCohort.
			
		cohort removeShellfish: numberOfShellfishToExtractFromThatCohort.
		
		self cormasModel seedingActive ifTrue: [
    		self cormasModel
        		transferShellfish: numberOfShellfishToExtractFromThatCohort
        		fromCohort: cohort 
			].
		].

    numberOfExtractedShellfishToday := numberOfExtractedShellfishToday rounded.
]

{ #category : 'fishing activity - fishing' }
PannFisher >> fish [
	self goToFishingSpot.
	self extractShellfish.
	self updateFishingIndicators.

   self cormasModel seedingActive
        ifTrue: [
            dailyEarnings := 0
        ]
        ifFalse: [
            self earnMoneyOutOfFishing
        ].

]

{ #category : 'accessing' }
PannFisher >> freshBiomassOfExtractedShellfishToday [

	^ freshBiomassOfExtractedShellfishToday
]

{ #category : 'fishing activity - fishing' }
PannFisher >> goToFishingSpot [
	<action>
	
	 | openSare fishingSpot |

	"If there is a seeding action planed this day, the fisher goes to the seeding mudflat"
    self cormasModel seedingActive ifTrue: [
        openSare := self cormasModel
            seedingSareForId:
                self cormasModel seedingSourceSareId.

        openSare ifNil: [ ^ self ].

        openSare isClosed ifTrue: [ ^ self ].

        openSare plots isEmpty ifTrue: [ ^ self ].

        fishingSpot := self
            selectRandomlyFrom: openSare plots.

        self moveTo: fishingSpot.
        ^ self
    ].

	"The fisher chooses the mudflat to fish on according to it's profile"
    openSare := self chooseSareToFishOn.

	"If all the mudfalts are closed, the fisher works in the village"
    openSare ifNil: [
        self workInVillage.
        ^ self
    ].

    fishingSpot := self
        selectRandomlyFrom: openSare plots.

    self moveTo: fishingSpot.
]

{ #category : 'initialization' }
PannFisher >> initialize [ 

	super initialize.
	fishedAreaPerHour := 56. "m²/h"
	numberOfBasketsFishedPerHour := 0.
	numberOfExtractedShellfishToday := 0.
	earningsHistory := OrderedCollection new.
	basketsHistory := OrderedCollection new.
	self initializeProfile 
	
]

{ #category : 'profile' }
PannFisher >> initializeProfile [

	| rand cumulativeP1 cumulativeP2 cumulativeP3 |
	
	"Pick a random number between 0 and 1"
	rand := self random.
	
	"---------------------"
	cumulativeP1 := self class probabilityOfVillageMudflatProfile.
	
	rand < cumulativeP1 ifTrue: [ 
		profile := PannFisherVillageMudflatProfile new.
		
		"exit from this method"
		^ self ].
	
	"---------------------"
	cumulativeP2 := cumulativeP1 + self class probabilityOfMangroveMudflatProfile.
	
	rand < cumulativeP2 ifTrue: [ 
		profile := PannFisherMangroveMudflatProfile new.
		^ self ].
	
	"---------------------"
	cumulativeP3 := cumulativeP2 + self class probabilityOfAdaptativeProfile.
	
	rand < cumulativeP3 ifTrue: [ 
		profile := PannFisherAdaptativeProfile new.
		^ self ].
	
	"---------------------"
	profile := PannFisherUniqueProfile new
]

{ #category : 'time    ' }
PannFisher >> isFishingPeriod [

    ^ self cormasModel isFishingPeriod
]

{ #category : 'time    ' }
PannFisher >> isMbissa [
    "Return true if the current day is within a mbissa"
 
	| cycleLength mbissaLength cycleDay |
	mbissaLength := self class numberOfFishingDayPerMbissa.
	cycleLength := 15.
	cycleDay := (self cormasModel dayCounter - 1 \\ cycleLength) + 1.
	^ cycleDay <= mbissaLength
]

{ #category : 'time    ' }
PannFisher >> isNotFishingPeriod [
    "Return true if the current month is within the no-fishing period (Jul–Oct)"
    ^ (self cormasModel currentMonth between: 7 and: 10)
]

{ #category : 'accessing' }
PannFisher >> numberOfBasketsFishedPerHour [

    self class numberOfFishingHoursPerDay = 0
        ifTrue: [ ^ 0 ].

    ^ freshBiomassOfExtractedShellfishToday
        / (40000 * self class numberOfFishingHoursPerDay)     "1 basket = 40 kg"
]

{ #category : 'accessing' }
PannFisher >> numberOfExtractedShellfishToday [

	^ numberOfExtractedShellfishToday
]

{ #category : 'fishing activity - fishing' }
PannFisher >> probabilityOfChoosing: aSare [

    aSare id = 1 ifTrue: [
        ^ profile probabilityOfChoosingMudflat1
    ].

    aSare id = 2 ifTrue: [
        ^ profile probabilityOfChoosingMudflat2
    ].

    aSare id = 3 ifTrue: [
        ^ profile probabilityOfChoosingMudflat3
    ].

    ^ 0
]

{ #category : 'fishing activity - update indicators' }
PannFisher >> recordBaskets [
    | time |

    time := self cormasModel dayCounter.

    basketsHistory add:
        time -> numberOfBasketsFishedPerHour.
]

{ #category : 'fishing activity - earn money' }
PannFisher >> recordEarnings [

    earningsHistory add:
        (self cormasModel dayCounter -> dailyEarnings).
]

{ #category : 'fishing activity - fishing' }
PannFisher >> selectWeightedSare: openSares [
    | totalProbability randomValue cumulativeProbability |

    totalProbability := openSares
        sum: [ :sare | self probabilityOfChoosing: sare ].

    totalProbability = 0 ifTrue: [ ^ nil ].

    randomValue := Random new next * totalProbability.
    cumulativeProbability := 0.

    openSares do: [ :sare |
        cumulativeProbability := cumulativeProbability
            + (self probabilityOfChoosing: sare).

        randomValue < cumulativeProbability ifTrue: [
            ^ sare
        ].
    ].

    ^ openSares last
]

{ #category : 'decisions' }
PannFisher >> shouldFish [
	<playableAction>
	
	self isFishingPeriod ifFalse: [ ^ false ].
	self isMbissa ifFalse: [ ^ false ].
	
	"Generate a random number between 0 and 1, then compare it to my probability of fishing which is defined by my profile"
	^ self random < profile probabilityOfFishing 
]

{ #category : 'charts' }
PannFisher >> showCharts [
	<action>
	
	| chart basketsChart |
	
	chart := self
		buildChartBoxPlotX: (earningsHistory collect: [ :point | point key ] )
		y: (earningsHistory collect: [ :point | point value ] ). 
	
	chart build.
	chart canvas openWithTitle: self asString.
	
	basketsChart := self
        buildBasketsChartX:
            (basketsHistory collect: [ :point | point key ])
        y:
            (basketsHistory collect: [ :point | point value ]).

   basketsChart build.
   basketsChart canvas openWithTitle:
        self asString , ' - Évolution des bassines'.
]

{ #category : 'step      ' }
PannFisher >> step [
    freshBiomassOfExtractedShellfishToday := 0.
    driedFleshOfExtractedShellfishToday := 0.
    numberOfExtractedShellfishToday := 0.
    numberOfBasketsFishedPerHour := 0.
    dailyEarnings := 0.

    (self cormasModel seedingActive)
        ifTrue: [
            self fish
        ]
        ifFalse: [
            self shouldFish
                ifTrue: [ self fish ]
                ifFalse: [ self workInVillage ]
        ].

    self recordEarnings.
    self recordBaskets.
]

{ #category : 'fishing activity - update indicators' }
PannFisher >> updateFishingIndicators [

    self updateNumberOfBasketsFishedPerHour.
]

{ #category : 'fishing activity - update indicators' }
PannFisher >> updateNumberOfBasketsFishedPerHour [

	| weightOfShellfishForOneBasket |

	weightOfShellfishForOneBasket := 20000. "g"

    self class numberOfFishingHoursPerDay = 0
        ifTrue: [
            numberOfBasketsFishedPerHour := 0.
            ^ self
        ].

    numberOfBasketsFishedPerHour :=
        freshBiomassOfExtractedShellfishToday
            / (weightOfShellfishForOneBasket * self class numberOfFishingHoursPerDay).

	freshBiomassOfExtractedShellfishToday := freshBiomassOfExtractedShellfishToday rounded.
]

{ #category : 'village activity' }
PannFisher >> workInVillage [
	"The fisher go to the fishing spot where she think she will earn the most"
	
	<action>
	| village earningFromAWorkingDayInVillage |
	
	earningFromAWorkingDayInVillage := 500.
	
	village := self selectRandomlyFrom: 
		(cormasModel cells select: [ :c | c state = #village ]).
	
	self moveTo: village.
	
	dailyEarnings := earningFromAWorkingDayInVillage.
	

]
