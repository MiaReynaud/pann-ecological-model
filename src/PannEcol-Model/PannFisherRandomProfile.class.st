Class {
	#name : 'PannFisherRandomProfile',
	#superclass : 'PannFisherProfile',
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannFisherRandomProfile >> color [

	^ CMColor red
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfChoosingMudflat1 [ 

	^ 0.546
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfChoosingMudflat2 [

	^ 0.328
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfChoosingMudflat3 [

	^ 0.126
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfFishing [ 

	^ 0.711
]
