Class {
	#name : 'PannFisher',
	#superclass : 'CMAgent',
	#instVars : [
		'villageCells',
		'sares',
		'dailyEarnings',
		'fishedAreaPerHour',
		'numberOfExtractedShellfishToday',
		'freshBiomassOfExtractedShellfishToday',
		'driedFleshOfExtractedShellfishToday',
		'numberOfBasketsFishedPerHour',
		'profile',
		'calendar',
		'totalEarnings',
		'daysWorked'
	],
	#classInstVars : [
		'minShellfishSize',
		'maxShellfishSize',
		'numberOfFishingDayPerMbissa',
		'fishingHoursPerDay',
		'fishedAreaPerHour',
		'probabilityOfMangroveMudflatProfile',
		'probabilityOfVillageMudflatProfile',
		'probabilityOfAdaptativeProfile',
		'probabilityOfUniqueProfile'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'charts' }
PannFisher class >> earningsColor [
	"The color of earnings in every chart"

	^ Color fromHexString: 'C58B00'
]

{ #category : 'accessing' }
PannFisher class >> fishedAreaPerHour [
	<parameterIntegerDefault: 56> "m²/h"

	^ fishedAreaPerHour
]

{ #category : 'accessing' }
PannFisher class >> fishedAreaPerHour: anObject [

	fishedAreaPerHour := anObject
]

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
    self aspectImageFisher: look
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
    | imageName |

    super aspectDefault: look.

    imageName := self cell state = #mudflat
        ifTrue: [ 'fishing' ]
        ifFalse: [ 'workingInVillage' ].

    look
        image: (CMImage named: imageName);
        size: 0.15.
]

{ #category : 'pov' }
PannFisher >> aspectProfile: look [
    <aspect>

    look
		shape: #triangle;
		color: profile color;
		size: 0.15;
		borderThickness: 0.005;
		borderColor: Color black.
]

{ #category : 'pov' }
PannFisher >> aspectWhiteTriangle: look [
    <aspect>
    
	look
		shape: #triangle;
		color: Color white;
		size: 0.15;
		borderThickness: 0.005;
		borderColor: Color black.
]

{ #category : 'probes' }
PannFisher >> averageEarnings [
	"What I earned per day, on average since my first day"

	<probe>
	daysWorked = 0 ifTrue: [ ^ 0 ].
	^ totalEarnings / daysWorked
]

{ #category : 'probes' }
PannFisher >> basketsPerHour [
	"The baskets that I fished per hour today"

	<probe>
	^ numberOfBasketsFishedPerHour
]

{ #category : 'accessing' }
PannFisher >> calendar: aCalendar [

	calendar := aCalendar
]

{ #category : 'charts' }
PannFisher >> chartBaskets [
	"How many baskets do I fish per hour each day?"

	<chart>
	^ CMChart new
		  title: 'Évolution du nombre de bassines pêchées par heure';
		  lineX: #currentTimeStep y: #basketsPerHour;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Bassines / heure';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannFisher >> chartEarnings [
	"How much do I earn each day?"

	<chart>
	^ CMChart new
		  title: 'Évolution des revenus';
		  lineX: #currentTimeStep y: #earnings;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Revenu (FCFA)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannFisher >> chartEarningsAmongOthers [
	"Do I earn more or less than the other fishers?"

	<chart>
	| others me |
	others := CMLineSeries new
		          x: #currentTimeStep y: #averageEarnings ofAll: PannFisher;
		          color: (Color fromHexString: 'DDD8CE');
		          yourself.
	me := CMLineSeries new
		      x: #currentTimeStep y: #averageEarnings;
		      color: self class earningsColor;
		      yourself.
	^ CMChart new
		  title: 'Mon revenu moyen parmi celui des autres';
		  add: others;
		  add: me;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Revenu moyen par jour (FCFA)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannFisher >> chartEarningsByPlace [
	"Where do I earn the most in a day?"

	<chart>
	| days |
	days := CMBoxSeries new
		        x: #place y: #earnings;
		        color: self class earningsColor;
		        yourself.
	^ CMChart new
		  title: 'Ce que me rapporte une journée selon le lieu';
		  add: days;
		  yTitle: 'Revenu d''une journée (FCFA)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannFisher >> chartTotalEarnings [
	"When does my money come in?"

	<chart>
	| total |
	total := CMAreaSeries new
		         x: #currentTimeStep y: #totalEarnings;
		         color: self class earningsColor;
		         yourself.
	^ CMChart new
		  title: 'Revenus cumulés';
		  add: total;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Revenu total (FCFA)';
		  hideLegend;
		  yourself
]

{ #category : 'fishing activity - fishing' }
PannFisher >> chooseSareToFishOn [
    | openSares |

    openSares := sares select: [ :sare |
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

{ #category : 'probes' }
PannFisher >> earnings [
	"What I earned today. 0 at the init, before my first day"

	<probe>
	self currentTimeStep = 0 ifTrue: [ ^ 0 ].
	^ dailyEarnings
]

{ #category : 'fishing activity - fishing' }
PannFisher >> extractShellfish [ 
	"Remove the shellfishes that the fisher catches in a day from the cell. Answer the catch as a collection of associations: cohort -> number of shellfishes"

    | cohorts selectedCohorts numberOfSquareMetersToFish numberOfShellfishToExtractFromThatCohort catch |

	cohorts := self cell shellfishPopulation cohorts.     

	numberOfSquareMetersToFish := self class numberOfFishingHoursPerDay * self class fishedAreaPerHour.
	
	catch := OrderedCollection new.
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
		catch add: cohort -> numberOfShellfishToExtractFromThatCohort.
		].

    numberOfExtractedShellfishToday := numberOfExtractedShellfishToday rounded.

    ^ catch
]

{ #category : 'fishing activity - fishing' }
PannFisher >> fish [
	self goToFishingSpot.
	self cell isVillage ifTrue: [ ^ self ].
	
	self extractShellfish.
	self updateFishingIndicators.
	self earnMoneyOutOfFishing
]

{ #category : 'accessing' }
PannFisher >> freshBiomassOfExtractedShellfishToday [

	^ freshBiomassOfExtractedShellfishToday
]

{ #category : 'fishing activity - fishing' }
PannFisher >> goToFishingSpot [
	<action>
	
	 | openSare fishingSpot |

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
	numberOfBasketsFishedPerHour := 0.
	numberOfExtractedShellfishToday := 0.
	totalEarnings := 0.
	daysWorked := 0.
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

{ #category : 'probes' }
PannFisher >> place [
	"Where I spent the day: in the village, or on one of the mudflats"

	<probe>
	self cell isVillage ifTrue: [ ^ 'Village' ].
	^ self cell sare printString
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

{ #category : 'probes' }
PannFisher >> profileName [

	<probe>
	^ profile name
]

{ #category : 'fishing activity - earn money' }
PannFisher >> recordEarnings [
	"Keep what my average earnings are computed from"

	totalEarnings := totalEarnings + dailyEarnings.
	daysWorked := daysWorked + 1
]

{ #category : 'accessing' }
PannFisher >> sares: aCollection [

	sares := aCollection 
]

{ #category : 'fishing activity - fishing' }
PannFisher >> seedFrom: sourceSare to: destinationSare [
	"Fish on the source mudflat and transfer the catch to the destination mudflat, without earning money"

	| catch |
	dailyEarnings := 0.

	self moveTo: (self selectRandomlyFrom: sourceSare plots).
	catch := self extractShellfish.
	self updateFishingIndicators.

	catch do: [ :cohortAndNumber |
		(self selectRandomlyFrom: destinationSare plots) shellfishPopulation
			addShellfish: cohortAndNumber value
			fromCohort: cohortAndNumber key ].

	self recordEarnings
]

{ #category : 'fishing activity - fishing' }
PannFisher >> selectWeightedSare: openSares [
    | totalProbability randomValue cumulativeProbability |

    totalProbability := openSares
        sum: [ :sare | self probabilityOfChoosing: sare ].

    totalProbability = 0 ifTrue: [ ^ nil ].

    randomValue := self random * totalProbability.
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

	calendar isFishingPeriod ifFalse: [ ^ false ].
	calendar isMbissa ifFalse: [ ^ false ].
	
	"Generate a random number between 0 and 1, then compare it to my probability of fishing which is defined by my profile"
	^ self random < profile probabilityOfFishing
]

{ #category : 'step      ' }
PannFisher >> step [
    freshBiomassOfExtractedShellfishToday := 0.
    driedFleshOfExtractedShellfishToday := 0.
    numberOfExtractedShellfishToday := 0.
    numberOfBasketsFishedPerHour := 0.
    dailyEarnings := 0.

    self shouldFish
        ifTrue: [ self fish ]
        ifFalse: [ self workInVillage ].

    self recordEarnings.
]

{ #category : 'probes' }
PannFisher >> totalEarnings [
	"What I earned since my first day"

	<probe>
	^ totalEarnings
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

{ #category : 'accessing' }
PannFisher >> villageCells: aCollection [

	villageCells := aCollection
]

{ #category : 'village activity' }
PannFisher >> workInVillage [
	"The fisher go to the fishing spot where she think she will earn the most"
	
	<action>
	| village |
	
	village := self selectRandomlyFrom: villageCells.
	
	self moveTo: village.
	dailyEarnings := 500. "earning from a working day in village"
	

]
