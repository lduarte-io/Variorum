//
//  MeasuringOnly.swift
//  VariorumMobile
//
//  THE COMPILE STOP. On this branch the phone target builds one app, the measuring one, and only its Debug configuration
//  sets `MEASURING_BUILD`. This file is outside that flag on purpose: a build without it ends here with the sentence
//  below and makes no app.
//
//  WHAT IT PREVENTS. The scheme's Run, Profile and Archive actions name the Release configuration, and Release still
//  carries the RELEASED app's identifier, name and entitlements. An app made that way from this branch would be
//  installed over the author's own app, on top of her library. (R-A6,
//  `notes/plans/vm-297-phone-editor-measuring-build.md`)
//

#if !MEASURING_BUILD
#error("This branch builds only the measuring app: use -configuration Debug")
#endif
