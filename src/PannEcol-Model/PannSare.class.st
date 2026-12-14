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

{ #category : 'pov' }
PannSare >> aspectDefault: look [
	<aspect>
	
	super aspectDefault: look.
	look borderThickness: 0.01.
	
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

{ #category : 'accessing' }
PannSare >> recruitCapacity [

	^ recruitCapacity
]

{ #category : 'accessing' }
PannSare >> recruitCapacity: anObject [

	recruitCapacity := anObject
]
