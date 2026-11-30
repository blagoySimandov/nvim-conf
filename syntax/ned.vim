if exists("b:current_syntax")
  finish
endif

syn keyword nedTodo contained TODO FIXME XXX NOTE
syn match nedComment "//.*$" contains=nedTodo,@Spell

syn keyword nedStructure simple module network channel moduleinterface channelinterface
syn keyword nedKeyword package import extends like property allowunconnected
syn keyword nedConditional if
syn keyword nedRepeat for
syn keyword nedSection types parameters gates submodules connections
syn keyword nedType bool int double string xml object
syn keyword nedDirection input output inout
syn keyword nedModifier volatile const default ask
syn keyword nedBuiltin sizeof index typename exists this parent
syn keyword nedBoolean true false
syn keyword nedConstant nan inf undefined nullptr

syn match nedSectionLabel "\<\(types\|parameters\|gates\|submodules\|connections\)\>\s*\(allowunconnected\)\?\s*:"me=e-1 contains=nedSection,nedKeyword
syn match nedTypeName "\(\<\(simple\|module\|network\|channel\|moduleinterface\|channelinterface\)\s\+\)\@<=\h\w*"
syn match nedProperty "@\h[[:alnum:]_:-]*"
syn match nedArrow "<-->\|-->\|<--\|++"
syn match nedNumber "\<\d\+\(\.\d*\)\?\([eE][+-]\?\d\+\)\?\(\s*[a-zA-Z]\+\)\?\>"
syn match nedNumber "\<0[xX]\x\+\>"
syn region nedString start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=@Spell

hi def link nedTodo Todo
hi def link nedComment Comment
hi def link nedStructure Structure
hi def link nedKeyword Keyword
hi def link nedConditional Conditional
hi def link nedRepeat Repeat
hi def link nedSection Label
hi def link nedType Type
hi def link nedDirection StorageClass
hi def link nedModifier StorageClass
hi def link nedBuiltin Function
hi def link nedBoolean Boolean
hi def link nedConstant Constant
hi def link nedTypeName Typedef
hi def link nedProperty PreProc
hi def link nedArrow Operator
hi def link nedNumber Number
hi def link nedString String

let b:current_syntax = "ned"
