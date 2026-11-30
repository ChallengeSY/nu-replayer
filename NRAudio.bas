enum SoundFX
	SFX_BEAM = 0
	SFX_TORP
	SFX_FIGHTER
	SFX_EXPLODE
	SFX_MAX
end enum

dim shared as byte SkipSounds = 0

#IFDEF __NR_AUDIO__
#include "SDL/SDL.bi"
#include "SDL/SDL_mixer.bi"

const clipCount = SFX_MAX - 1
dim shared as Mix_Chunk ptr clip(clipCount)
dim shared as integer clipChannel(clipCount)

dim as string SFXNames(clipCount)
for CID as ubyte = 0 to clipCount
	clip(CID) = NULL
	clipChannel(CID) = -1
next CID

dim audio_rate as integer
dim audio_format as Uint16
dim audio_channels as integer
dim audio_buffers as integer

audio_rate = 44100
audio_format = AUDIO_S16
audio_channels = 2
audio_buffers = 4096/8

SDL_Init(SDL_INIT_AUDIO)

SFXNames(SFX_BEAM) = "beam"
SFXNames(SFX_TORP) = "torp"
SFXNames(SFX_FIGHTER) = "fighter"
SFXNames(SFX_EXPLODE) = "explosion"

AudioFailure = Mix_OpenAudio(audio_rate, audio_format, audio_channels, audio_buffers)

'Degrade gracefully, if sound fails
if AudioFailure = 0 then
	Mix_QuerySpec(@audio_rate, @audio_format, @audio_channels)
	
	for PID as short = 0 to clipCount
		clip(PID) = Mix_LoadWAV("sfx/"+SFXNames(PID)+".wav")
	next PID
end if

sub setVolume(PreviewClip as byte = 0)
	if AudioFailure = 0 then	
		for PID as short = 0 to clipCount	
			dim as double SFXModifier
				
			if PID < SFX_EXPLODE then
				SFXModifier = 0.2
			else
				SFXModifier = 1.0
			end if
			
			Mix_VolumeChunk(clip(PID),ceil(SoundVolume*SFXModifier))
			
			if PreviewClip AND PID = SFX_BEAM then
				SkipSounds = 0
				playClip(PID)
			end if
		next PID
	end if
end sub

sub playClip(ID as byte)
	if audioFailure = 0 ANDALSO SkipSounds = 0 AND ID >= 0 then
		clipChannel(ID) = Mix_PlayChannel(-1, clip(ID), 0)
	end if
end sub
#ELSE
#IFNDEF __FORCE_OFFLINE__
#include "SDL/SDL.bi"
#ENDIF

AudioFailure = 1

'These functions are intentionally blank, if audio is omitted
sub setVolume(PreviewClip as byte = 0)

end sub

sub playClip(ID as byte)
	
end sub
#ENDIF
