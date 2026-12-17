# Builds the kit-based textures (glue screens and shared buttons); returns {archive path: image}.
import os
from PIL import Image
from kitmap import *
from slots import slot_frame
from recolor import swap
O1='orig/Interface__'; O2='orig2/Interface__'
def o(n):
    for d in (O2,O1):
        if os.path.exists(d+n+'.png'): return Image.open(d+n+'.png').convert('RGBA')
    raise FileNotFoundError(n)
def build():
    T={}
    def put(n,im): T['Interface\\'+n.replace('__','\\')+'.blp']=im
    for blue in ('','-Blue'):
        b=bbox(o('Glues__Common__Glue-Panel-Button-Up'))
        put('Glues__Common__Glue-Panel-Button-Up'+blue,button((256,64),b,'up'))
        put('Glues__Common__Glue-Panel-Button-Down'+blue,button((256,64),b,'down'))
        put('Glues__Common__Glue-Panel-Button-Highlight'+blue,glow((256,64),(8,4,152,40)))
    put('Glues__Common__Glue-Panel-Button-Disabled',button((256,64),bbox(o('Glues__Common__Glue-Panel-Button-Up')),'disabled'))
    for n in ('UI-Panel-Button-Up','UI-Panel-Button-Down','UI-Panel-Button-Disabled'):
        st='down' if 'Down' in n else 'disabled' if 'Disabled' in n else 'up'
        put('Buttons__'+n,button((128,32),(1,1,79,22),st))
    put('Buttons__UI-Panel-Button-Highlight',glow((128,32),(2,1,78,21),0.45))
    for n in ('UI-DialogBox-Button-Up','UI-DialogBox-Button-Down'):
        put('Buttons__'+n,button((128,32),(0,0,127,23),'down' if 'Down' in n else 'up'))
    # login edit boxes: dark inset with wooden caps, same three-slice layout
    put('Common__Common-Input-Border',into((128,32),hslice(kit('sheet4_04'),128,20,0.6),(0,0)))
    put('Buttons__UI-CheckBox-Up',fit_part((32,32),'sheet2_05',(4,4,27,27)))
    put('Buttons__UI-CheckBox-Down',fit_part((32,32),'sheet2_05',(5,5,27,27)))
    put('Buttons__UI-CheckBox-Check',swap(o('Buttons__UI-CheckBox-Check'),0,'brass'))
    put('Buttons__UI-CheckBox-Highlight',swap(o('Buttons__UI-CheckBox-Highlight'),0,'glow'))
    for side,part in (('Left','sheet6_09'),('Right','sheet6_10')):
        b=bbox(o(f'Glues__Common__Glue-{side}Arrow-Button-Up'))
        put(f'Glues__Common__Glue-{side}Arrow-Button-Up',fit_part((32,32),part,b))
        put(f'Glues__Common__Glue-{side}Arrow-Button-Down',fit_part((32,32),part,(b[0]+1,b[1]+1,b[2],b[3])))
        put(f'Glues__Common__Glue-{side}Arrow-Button-Highlight',swap(o(f'Glues__Common__Glue-{side}Arrow-Button-Highlight'),0,'glow'))
    # race and class rings: the kit ring bent onto CoA's ring radius, icon hole kept
    put('Glues__CharacterCreate__IconBorderRace',ring((256,256),'sheet6_02',53,66))
    put('Glues__CharacterCreate__IconBorderClass',ring((256,256),'sheet6_01',53,66))
    put('Glues__CharacterCreate__IconBorderRace_H',ring((256,256),'sheet6_00',53,66,halo=(255,190,80),shadow=False))
    for n in ('Glues__CharacterSelect__Glue-CharacterSelect-Highlight','Glues__Common__Glue-Panel-Button-Glow','Glues__CharacterSelect__Glue-Char-Up-Glow','Glues__CharacterSelect__Glue-Char-Down-Glow'):
        put(n,swap(o(n),0,'glow'))
    for i,n in enumerate(('Glues__CharacterSelect__Glue-Char-Up','Glues__CharacterSelect__Glue-Char-Down','Glues__CharacterCreate__TopNavi','Glues__CharacterCreate__bottomline','Glues__CharacterCreate__Frame-Sides','Glues__CharacterCreate__CharacterCreate-Arrow','Glues__CharacterCreate__UI-RotationRight-Big-Up','Glues__CharacterCreate__UI-RotationRight-Big-Down','Glues__CharacterCreate__UI-CharacterCreate-Gender_Round')):
        put(n,swap(o(n),i+40,'material'))
    import slots
    # action bar and bag slots: the kit's wooden slot; the overlay borders keep the icon's square open
    put('Buttons__UI-Quickslot2',slot_frame((64,64),bbox(o('Buttons__UI-Quickslot2')),hole=True))
    put('Buttons__UI-Quickslot',slot_frame((64,64),bbox(o('Buttons__UI-Quickslot')),hole=False))
    put('Buttons__UI-EmptySlot',slot_frame((64,64),bbox(o('Buttons__UI-EmptySlot')),hole=False))
    put('Buttons__UI-EmptySlot-Disabled',slot_frame((64,64),bbox(o('Buttons__UI-EmptySlot-Disabled')),hole=False))
    put('Buttons__UI-Slot-Background',slot_frame((64,64),bbox(o('Buttons__UI-Slot-Background')),hole=False))
    put('Buttons__UI-Quickslot-Depress',slot_frame((64,64),bbox(o('Buttons__UI-Quickslot-Depress')),hole=True,glow=True))
    # the stone gryphons at the ends of the action bar go: nothing of the kit stands in for them
    from PIL import Image as _I
    for n in ('MainMenuBar__UI-MainMenuBar-EndCap-Dwarf','MainMenuBar__UI-MainMenuBar-EndCap-Human'): put(n,_I.new('RGBA',(128,128),(0,0,0,0)))
    put('Glues__CharacterCreate__UI-CharacterCreatePatchwerk',swap(o('Glues__CharacterCreate__UI-CharacterCreatePatchwerk'),77,'material'))
    return T
