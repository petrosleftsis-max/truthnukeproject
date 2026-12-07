## The notices the game has to carry, shown on the title screen's Credits page (main_menu.gd "Credits").
##
## Kept here as text rather than read from LICENSE, addons/dialogue_manager/LICENSE and fonts/*-OFL.txt at the time,
## because an export packs only resources and scripts: those files are not in a download, and this is. The menu suite
## checks each one still matches its file, word for word. Godot's own notice and the licences of what Godot is built
## from are asked of the engine itself (godot_notice, godot_parts), so they are always this build's. The music and
## the sound effects have no licence file: their credits are written here (TRACKS, SOUNDS), as the game's page has them.
##
## No class_name: preloaded by path (main_menu.gd), so nothing has to be imported first.

## Where each notice comes from, for the check that keeps them the same.
const FILES := {
	"demo": "res://LICENSE",
	"dialogue_manager": "res://addons/dialogue_manager/LICENSE",
	"alegreya_sans": "res://fonts/AlegreyaSans-OFL.txt",
	"cinzel": "res://fonts/Cinzel-OFL.txt",
}

## The music, a credit for each track in audio/music by its file's name without the extension (the name Music.play
## and a MapSetup use), as the designer credits them on the game's page (2026-12-07). Scott Buckley's are CC BY 4.0,
## in the words his site asks for. The menu suite fails on a track in audio/music with no line here, so a new one has
## to be credited before it ships.
const TRACKS := [
	{"file": "Scott Buckley - Filaments",
		"credit": "\"Filaments\" by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au"},
	{"file": "Scott Buckley - Childhood",
		"credit": "\"Childhood\" by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au"},
	{"file": "Scott Buckley - Permafrost",
		"credit": "\"Permafrost\" by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au"},
	{"file": "Scott Buckley - The Long Dark",
		"credit": "\"The Long Dark\" by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au"},
	{"file": "Glitch - Prehistory",
		"credit": "\"Prehistory\" by Glitch - free download: breakingcopyright.com/song/glitch-prehistory"},
	{"file": "Mehul ShaRma - CURSE",
		"credit": "\"CURSE\" by Mehul ShaRma - free download: breakingcopyright.com/song/mehul-sharma-curse"},
	{"file": "Vadim Krakhmal - Mountain Spirit",
		"credit": "\"Mountain Spirit\" by Vadim Krakhmal - free download: breakingcopyright.com/song/vadim-krakhmal-mountain-spirit"},
	{"file": "Tokyo Music Walker - Gotta Go",
		"credit": "\"Gotta Go\" by Tokyo Music Walker - free download: breakingcopyright.com/song/tokyo-music-walker-gotta-go"},
	{"file": "My_Gospel_is_Gunpowder_feat_The_Epoch_House_Choir_Instrumental_Version",
		"credit": "\"My Gospel Is Gunpowder\" (feat. The Epoch House Choir, instrumental version) by Lappy - free to use with credit, not commercially, as Lappy says on their YouTube channel"},
	{"file": "Luce_del_Desiderio",
		"credit": "\"Luce del Desiderio\" by Lappy - free to use with credit, not commercially, as Lappy says on their YouTube channel"},
	{"file": "Elegy_of_the_End",
		"credit": "\"Elegy of the End\" by Lappy - free to use with credit, not commercially, as Lappy says on their YouTube channel"},
]

## Where the sound effects and the sounds of places come from, as the game's page says.
const SOUNDS := "Sound effects from Free Sound Effects: youtube.com/@freesoundeffects9182"

## The licence Scott Buckley's tracks are released under, named in full where it can be read.
const CC_BY := "Creative Commons Attribution 4.0 International (CC BY 4.0): creativecommons.org/licenses/by/4.0"

const DEMO_LICENCE := """MIT License

Copyright (c) 2023 

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."""

const DIALOGUE_MANAGER_LICENCE := """MIT License

Copyright (c) 2022-present Nathan Hoad and Dialogue Manager contributors.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""

const ALEGREYA_SANS_LICENCE := """Copyright 2013 The Alegreya Sans Project Authors (https://github.com/huertatipografica/Alegreya-Sans)

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
http://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded, 
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
"""

const CINZEL_LICENCE := """Copyright 2020 The Cinzel Project Authors (https://github.com/NDISCOVER/Cinzel)

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
http://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded, 
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
"""

## Each notice by its key in FILES.
static func notice(key: String) -> String:
	match key:
		"demo":
			return DEMO_LICENCE
		"dialogue_manager":
			return DIALOGUE_MANAGER_LICENCE
		"alegreya_sans":
			return ALEGREYA_SANS_LICENCE
		"cinzel":
			return CINZEL_LICENCE
		"music":
			return music_notice()
		"sound_effects":
			return SOUNDS
	return ""


## Every track's credit, a line each, and the licence the CC BY ones are under.
static func music_notice() -> String:
	var lines := PackedStringArray()
	for track in TRACKS:
		lines.append(track.credit)
	lines.append("")
	lines.append(CC_BY)
	return "\n".join(lines)


## The credit for a track by its file's name without the extension, or "" for one with none.
static func credit_for_track(file: String) -> String:
	for track in TRACKS:
		if track.file == file:
			return track.credit
	return ""


## Godot's own: who holds it, and its MIT licence, as this engine says.
static func godot_notice() -> String:
	return Engine.get_license_text()


## Everything Godot is built from, as this engine says: each part, who holds it and under which licence, and then
## each of those licences in full.
static func godot_parts() -> String:
	var lines := PackedStringArray()
	for part in Engine.get_copyright_info():
		lines.append(str(part.get("name", "")))
		for piece in part.get("parts", []):
			for holder in piece.get("copyright", []):
				lines.append("    (c) %s" % holder)
			lines.append("    %s" % piece.get("license", ""))
		lines.append("")
	var texts: Dictionary = Engine.get_license_info()
	var names := texts.keys()
	names.sort()
	for licence_name in names:
		lines.append("")
		lines.append("-- %s --" % licence_name)
		lines.append("")
		lines.append(str(texts[licence_name]))
	return "\n".join(lines)
