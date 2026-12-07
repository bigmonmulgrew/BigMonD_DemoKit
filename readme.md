This repository serves as a protfolio for David Mulgrew, otherwise known as BigMonMulgrew or BigMonD.

The main attraction is a Unity project that can be found in the folder **BigMonD\_DemoKit** which ccontains a collection of tools available for Unity Engine. For individual tool readme check the readme folder for a more detailed description.

See folder BigMonD\_DemoKit for the Unity project. Projects imported for 

All tools are commented at points of developer integration with instructions and provide scene and object samples. If there are no comments it is not intended that the tool be edited.

Tools included

**Utils: Debugger** - Extends Unity's Debugging toolkit to give more options including file, screen and remote logging. Also triggers Unity’s own debug logger for consistency.

**Utils: Pool Manager** – An object pooling system. Similar to Unity’s pool manager system but includes an experimental prototype to build pools dynamically based on object configuration allowing non-prefabbed objects with duplicates to be pooled. 

**ReadMe box** – A component that adds a small readme field to gameobjects which sorts automatically to the top, just under transform. This allows notes to be left for other developers and improves the visibility

**Audio Randomiser** - Attaches to an audio source and applies some minor random variation to prevent audio fatigue if the sound is repeated

**Character controller** – A modular Character controller system. In terms of featuer density sits between the Unity Starter assets character controller and the Unreal Engine character controller. Utilises a modular interface system to reduce overhead while still allowing a wide range of features. Includes multi threading taking some small inspiration from Unity’s ECS and DOTS. Tested with thousands of characters.
