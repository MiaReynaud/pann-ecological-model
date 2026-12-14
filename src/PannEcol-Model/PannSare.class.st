Class {
	#name : 'PannSare',
	#superclass : 'CMSpatialEntityAggregate',
	#instVars : [
		'name',
		'recruitCapacity',
		'naturalDeathRate',
		'growthRate',
		'maxShellfishLength',
		'closed',
		'closureStartDay'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'charts' }
PannSare class >> largeShellfishColor [

	^ Color fromHexString: '0B5E5A'
]

{ #category : 'charts' }
PannSare class >> mediumShellfishColor [

	^ Color fromHexString: '2FA8A2'
]

{ #category : 'charts' }
PannSare class >> smallShellfishColor [

	^ Color fromHexString: 'A8E0DC'
]

{ #category : 'pov' }
PannSare >> aspectDefault: look [
	<aspect>
	
	super aspectDefault: look.
	look borderThickness: 0.01.
	
]

{ #category : 'probes' }
PannSare >> averageShellfishSize [
	"In mm. 0 when I have no shellfish"

	<probe>
	| cohorts total |
	cohorts := self populations flatCollect: [ :each | each cohorts ].
	total := cohorts sum: #numberOfShellfishes.
	total = 0 ifTrue: [ ^ 0 ].
	^ (cohorts sum: [ :each |
		   each shellfishSize * each numberOfShellfishes ]) / total
]

{ #category : 'probes' }
PannSare >> catchInKg [
	"The fresh weight of what the fishers took from me today"

	<probe>
	^ (self fishers sum: #freshBiomassOfExtractedShellfishToday) / 1000
]

{ #category : 'probes' }
PannSare >> catchPerFisherInKg [
	"The fresh weight that a fisher took from me today, on average. 0 when nobody came"

	<probe>
	| fishers |
	fishers := self numberOfFishers.
	fishers = 0 ifTrue: [ ^ 0 ].
	^ self catchInKg / fishers
]

{ #category : 'charts' }
PannSare >> chartCatch [
	"How much do the fishers take from me each day?"

	<chart>
	| catch |
	catch := CMAreaSeries new
		         x: #currentTimeStep y: #catchInKg;
		         color: self class largeShellfishColor;
		         yourself.
	^ CMChart new
		  title: 'Les captures de chaque jour';
		  add: catch;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Poids frais (kg)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannSare >> chartCatchPerFisher [
	"Does a fisher catch more when I am denser? The days when nobody comes are at 0"

	<chart>
	| days |
	days := CMPointSeries new
		        x: #densityOfShellfishes y: #catchPerFisherInKg;
		        color: self class mediumShellfishColor;
		        yourself.
	^ CMChart new
		  title: 'La capture d''une pêcheuse selon la densité';
		  add: days;
		  xTitle: 'Densité (individus/m²)';
		  yTitle: 'Poids frais par pêcheuse (kg/jour)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannSare >> chartFrequentation [
	"How many fishers come on the same day?"

	<chart>
	| days |
	days := CMHistogramSeries new
		        x: #numberOfFishers;
		        color: self class mediumShellfishColor;
		        yourself.
	^ CMChart new
		  title: 'La fréquentation de la vasière';
		  add: days;
		  xTitle: 'Pêcheuses présentes le même jour';
		  yTitle: 'Nombre de jours';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannSare >> chartStock [
	"How does my stock of shellfish change?"

	<chart>
	^ CMChart new
		  title: 'Évolution du stock de coquillages';
		  lineX: #currentTimeStep y: #numberOfShellfishes;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Stock (nombre d''individus)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannSare >> chartStockBySize [
	"Are my shellfish young, or large enough to be fished?"

	<chart>
	| small medium large |
	large := CMAreaSeries new
		         x: #currentTimeStep y: #millionsOfLargeShellfish;
		         label: '25 mm et plus';
		         color: self class largeShellfishColor;
		         yourself.
	medium := CMAreaSeries new
		          x: #currentTimeStep y: #millionsOfMediumShellfish;
		          label: '15 à 24 mm';
		          color: self class mediumShellfishColor;
		          yourself.
	small := CMAreaSeries new
		         x: #currentTimeStep y: #millionsOfSmallShellfish;
		         label: 'Moins de 15 mm';
		         color: self class smallShellfishColor;
		         yourself.
	^ CMChart new
		  title: 'Le stock par taille';
		  add: large;
		  add: medium;
		  add: small;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Millions de coquillages';
		  yourself
]

{ #category : 'charts' }
PannSare >> chartYearlyCycle [
	"Do I come back each year to where I was the year before?"

	<chart>
	| days |
	days := CMPointSeries new
		        x: #averageShellfishSize y: #densityOfShellfishes;
		        color: self class mediumShellfishColor;
		        yourself.
	^ CMChart new
		  title: 'Le cycle annuel de la vasière';
		  add: days;
		  xTitle: 'Taille moyenne des coquillages (mm)';
		  yTitle: 'Densité (individus/m²)';
		  hideLegend;
		  yourself
]

{ #category : 'closure' }
PannSare >> closeAtDay: aDay [
    closed := true.
    closureStartDay := aDay
]

{ #category : 'closure' }
PannSare >> closed: anObject [

	closed := anObject
]

{ #category : 'closure' }
PannSare >> closureStartDay [

	^ closureStartDay
]

{ #category : 'probes' }
PannSare >> densityOfShellfishes [
	"In individuals per square metre"

	<probe>
	^ self numberOfShellfishes / (self plots sum: #area)
]

{ #category : 'probes' }
PannSare >> fishers [

	^ self plots flatCollect: [ :each |
		  each occupantsOfClass: PannFisher ]
]

{ #category : 'accessing' }
PannSare >> growthRate [

	^ growthRate
]

{ #category : 'accessing' }
PannSare >> growthRate: anObject [

	growthRate := anObject
]

{ #category : 'init' }
PannSare >> initialize [ 

	super initialize. 
	
"defining values that will be overwriten"
	name := 'not named'.
	recruitCapacity := 0.
	naturalDeathRate := 0.
	growthRate := 0.
	maxShellfishLength := 0.
	
	"managment init"
	closed := false.
   closureStartDay := 0
]

{ #category : 'closure' }
PannSare >> isClosed [
    ^ closed
]

{ #category : 'accessing' }
PannSare >> maxShellfishLength [

	^ maxShellfishLength
]

{ #category : 'accessing' }
PannSare >> maxShellfishLength: anObject [

	maxShellfishLength := anObject
]

{ #category : 'probes' }
PannSare >> millionsOfLargeShellfish [
	"25 mm and more"

	<probe>
	^ self millionsOfShellfishFrom: 25 to: Float infinity
]

{ #category : 'probes' }
PannSare >> millionsOfMediumShellfish [
	"From 15 to 24 mm"

	<probe>
	^ self millionsOfShellfishFrom: 15 to: 25
]

{ #category : 'probes' }
PannSare >> millionsOfShellfishFrom: aMinimumSize to: aMaximumSize [
	"My shellfish whose size in mm is at least aMinimumSize and less than aMaximumSize"

	| cohorts |
	cohorts := self populations flatCollect: [ :each | each cohorts ].
	^ (cohorts inject: 0 into: [ :sum :each |
			   (each shellfishSize >= aMinimumSize and: [
				    each shellfishSize < aMaximumSize ])
				   ifTrue: [ sum + each numberOfShellfishes ]
				   ifFalse: [ sum ] ]) / 1000000
]

{ #category : 'probes' }
PannSare >> millionsOfSmallShellfish [
	"Under 15 mm"

	<probe>
	^ self millionsOfShellfishFrom: 0 to: 15
]

{ #category : 'accessing' }
PannSare >> name [

	^ name
]

{ #category : 'accessing' }
PannSare >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
PannSare >> naturalDeathRate [

	^ naturalDeathRate
]

{ #category : 'accessing' }
PannSare >> naturalDeathRate: anObject [

	naturalDeathRate := anObject
]

{ #category : 'probes' }
PannSare >> numberOfFishers [

	<probe>
	^ self fishers size
]

{ #category : 'accessing' }
PannSare >> numberOfShellfishes [ 

	<probe>
	^ self plots sum: [ : plot | plot numberOfShellfishes ].
]

{ #category : 'closure' }
PannSare >> open [
    closed := false.
    closureStartDay := 0.
]

{ #category : 'accessing' }
PannSare >> plots [ 

	^ self components.
]

{ #category : 'accessing' }
PannSare >> populations [

	| populations |
	populations := self plots collect: #shellfishPopulation.
	
	^ populations.
]

{ #category : 'printing' }
PannSare >> printOn: aStream [

	aStream
		nextPutAll: 'Mudflat ';
		nextPutAll: name
]

{ #category : 'accessing' }
PannSare >> recruitCapacity [

	^ recruitCapacity
]

{ #category : 'accessing' }
PannSare >> recruitCapacity: anObject [

	recruitCapacity := anObject
]
