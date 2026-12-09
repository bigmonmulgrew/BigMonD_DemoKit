This repository serves as a protfolio for David Mulgrew, otherwise known as BigMonMulgrew or BigMonD.

Many projects are linked as Git submodules and are not downloaded automatically. Run **MANAGE\_SUBMODULES.bat** to download and manage these

The main attraction is a Unity project that can be found in the folder **BigMonD\_DemoKit** which contains a collection of tools available for Unity Engine. This is not a submodule and is always downloaded. For individual tool readme check the readme folder for a more detailed description.

See folder **BigMonD\_DemoKit** for the Unity project. Projects imported from external repos are added as submodules and will need to be manually downloaded using the Manage Submodules tool.

Most of the submodules linked are public but since this portfolio also doubles as my own demo toolkit some submodules are private

All tools have comments that make it clear where a developer is likley to need to make changes or call APIs. For Unity projects each tool provides one or more scene and object examples showing the simplest way to setup the tool as well as other common anticipated uses.

Tools included in this repository.



**Utils: Debugger**
---
<p align="center"><img src="Images/UnityRemoteDebugger.jpg" alt="unity remote debugger web view." width="500"></p>
Extends Unity's Debugging toolkit to give more options including file, screen and remote logging. Also triggers Unity’s own debug logger for consistency.


**Utils: Pool Manager**
---
An object pooling system. Similar to Unity’s pool manager system but includes an experimental prototype to build pools dynamically based on object configuration allowing non-prefabbed objects with duplicates to be pooled.


**ReadMe box**
---
<p align="center"><img src="Images/ReadmeBox.jpg" alt="Readme box demonstration" width="500"></p>
A component that adds a small readme field to gameobjects which sorts automatically to the top, just under transform. This allows notes to be left for other developers and improves the visibility


**Audio Randomiser**
---
Attaches to an audio source applies randomised variation to the sound as the audio plays creating a simple randomised distortion.


**Character controller**
---
<p align="center"><img src="Images/CharacterController.jpg" alt="Character Controller Demonstration" width="500"></p>
A modular Character controller system. In terms of featuer density sits between the Unity Starter assets character controller and the Unreal Engine character controller. Utilises a modular interface system to reduce overhead while still allowing a wide range of features. Includes multi threading taking some small inspiration from Unity’s ECS and DOTS. Tested with thousands of characters.

**Proc Gen System**
---
<p align="center"><img src="Images/ProcGenSystem.jpg" alt="Procedural Generation System Demonstration" width="500"></p>
A system which builds a multi branch procedurally generated path of rooms. Supports many different methods of linking rooms together to increase the number of variations using the same number of assets and allow significant shape visibility. Includes a bread crumbing system for games that include it and generation throttling both for performance if hiding it or as an interesting visualisation to show the player.

**Utils: Material Manager**
---
<p align="center"><img src="Images/MaterialCreator.jpg" alt="Material Creator preview" width="500"></p>
Takes an existing material and creates a set of material instances based on a predefined colour palette. Allows you to configure your own palettes with different numbers of colours. Use to create quick colour alternatives of materials.

**DataTypes: Range**
---
<p align="center"><img src="Images/MinMaxRange.jpg" alt="Min/Max Range" width="500"></p>
A simple wrapper for two other variables if regularly working with them in pairs as a min and max. Includes editor widgets to improve UI. Currently supports int, float, vector2, vector3.

**XR Auto Camera**
---
<p align="center"><img src="Images/XRautoCamera.jpg" alt="XR auto camera setup" width="500"></p>
Attach this script to a normal camera and the camera will be turned into an XR camera at runtime. Use a checkbox to toggle it on and off to select easy debugging on local machine vs XR headset.

**Automated Lighting Baking**
---
<p align="center"><img src="Images/AutomaticLightBaking.jpg" alt="Automated Light Baking" width="500"></p> – Allow Shadowing of local geometry around a light such as the lamp shade to be baked and then applied in a way it appears realtime in engine. Includes tools to automate parts of the process while allowing finer grained control where needed.

**Real World Map Generator**
---
<p align="center"><img src="Images/BuildTownGreybox.jpg" alt="Build Town Greybox" width="500"></p>
Pulls data from ordinance survey and other free online APIs to build a 3D representation of the real world. This is a MVP proof of concept for several future projects that use automated map building or augmented reality.

**Artificial Audio Sampling**
---
This project builds a library of audio samples with different characteristics, allowing a specified resolution/accuracy. This library can then be used to process a real audio file and create a new one built from entirely artificial and prerecorded audio samples. Using a high resolution library these are indistinguishable to the average user on standard audio equipment. This provides no practical function on its own and exists to allow easy experimentation with different methods of creating artificial audio or distorting audio to make it sound artificial while maintaining the human ability to add emotion to the delivery.

**3LM Template**
---
<p align="center"><img src="Images/3LMTemplate.jpg" alt="Local Large Language Model Template" width="500"></p>
This is a starter research prototype created to reduce the work needed to setup a local large language model. It contains a docker stack and some automation tools to make setup trivial. It includes a web interface to talk to the LLM. The app also has comments in two places to suggest ideal palaces to insert additional processing. It works out of the box to get a local agent working in a web interface.

**3LM BigMonD**
---
<p align="center"><img src="Images/3LMBigMonD.jpg" alt="Local Large Language Model BigMonD extension" width="500"></p>
This an extension of my 3LM template which extends it for my own daily needs including multiple model selection, agentic flows, out of hours task processing including time budgeting, file workspace, tool calls, local and online database storage, shared user projects and different RAG testing options.

**Lexical Analysis**
---
<p align="center"><img src="Images/LexicalAnalysisExample.jpg" alt="Lexical Analysis Language Style Matching example" width="500"></p>
This project provides a toolkit to analyse text conversations and produce reporting and analytics to allow measurement and comparison of the types, strength and styles or relationships between participants.

**Play For Freedom**
---
<p align="center"><img src="Images/PlayForFreedom.jpg" alt="PlayForFreedom game demo" width="500"></p>
This project was the result of a personal challenge. Using unfamiliar tools I was building a working prototype on a live Twitch stream. The game is a twin stick shooter with multiplayer support. The full videos and timelapses are on YouTube and can be found here [https://www.youtube.com/playlist?list=PLJAJ1CAiN5AI](https://www.youtube.com/playlist?list=PLJAJ1CAiN5AI)

**ToDo App**
---
This is a simple todo list application. What makes this unique is its network syncronisation method which is as much the point of this app as the ToDo lists. Lists have three privacy settings, local only, preview only and public. Local only does not display on network browse. Preview shows the list with some basic info, allowing someone to request access. Public allows complete access. Once a user has a list this list will sync with any other users with access on the same network. Nothing is ever fully online, although that is a feature under consideration. This allows data to update as staff are in proximity to each other without travelling online. Two staff that share the same network in a coffee shop will sync any shared lists.

**Camera Focus Test** 
---
<p align="center"><img src="Images/CameraFocusTest.jpg" alt="Screenshot showing the camera focus text" width="500"></p>
This application is an experiment in providing and easy and flexible way to offset the camera at different points in the arc as it moves around a character. It includes visualisations for the current camera focus (green) and the current camera position (red)

**DerbyGPT 3**
---
<p align="center"><img src="Images/AIGroupChat.png" alt="DerbyGPT AI Group Chat Web interface" width="500"></p>
DerbyGPT 3 is the third iteration of an Ai personality framework designed to integrate LLMs into different context including social settings, group chat, videogames and many more. This version includes a personality builder allowing for quick and easy edits to personality profiles and includes an API to allow easy integration into any application.

**AI System Prep and reporting Tool**
---
This toolkit scans a system for several different types of AI inference hardware including Nvidia CUDA compatible GPU, AMD NPU and general CPU. It then configures all the necessary libraries, benchmarks the system and reports what is available and detailed system spec and setup details. A line by line installation guide is also included as reference for users needing to make changes as they run through the installation.

**VR Stroke GRASP**
---
This is a VR project designed for stroke survivors. The original brief targets users with restricted mobility and aims to create a game, or game based experience which users can engage with post stroke. This project explores going beyond that to extremely restricted users. The project starts and appears to be a simple shooting range but integrates three methods of aiming that require spatial tracking and aims to engage the parts of the brain responsible for movement and spatial reasoning.

It also included a VR widget which allows quick building of XR user interfacfe which can be shot to activvate and for developers mimics the setup of a unioty Button.

**Music**
---
This project contains an audio processing toolkit that processes any audio file into a set of sequenced events. Music is not required but this was the original design intent. The project includes an extremely simple demonstration of frame by frame event activation using processed sequences. The event sequence can esily be setup to trigger many different event systems to create audio reactive systems that are deterministic but unique to each different audio composition.

**Journey of The Farmer king**
---
<p align="center"><img src="Images/JourneyOfTheFarmerKing.jpg" alt="text" width="500"></p>
This is a simple twin stick shooter game inspired by the Stardew Valley mini game Journey of the Prairie King. It includes an online leaderboard to encourage competition. It was also used as reference while I was teaching first year Games programming at University in 2026.

**Hex Grid Teaching Sample**
---
This project is a teaching sample used to show building the same project in C#, python and Unity (also wuith C#). The project is commented and includes notes on extending or modifying the project and discussions of how different elements are handled. 

**Solar System**
---
A scale model of the solar system in Unity including syncronised orbits and child bodies. Beware the scale makes objects difficult to see when zoomed out far enough to see more than one object.

**Procedural Planet**
---
This is an experiment in generating a runtime modifyable planet mesh similar to that used the in 3D version of the polulous game.

**Unity Relay MVP**
---
This project demonstrates the minimum viable product of setting up a custom relay server, without any filtering or discovery. All players see all players in one instance of the game.

**DerbyGPT China**
---
This project is built in Godot Game engine while in China. The project was an exploratory prototype to assist in teaching English/Chinese where the AI must determine when to switch language to assist a student without explressly being told to or being provided rules. This was used as a platform for exploring AI intuition and how this can vary by model and based on system prompt and chat history.  

**LLM adventure farm**
---
This Unreal Engine project explores different methods of allowing a generative AI to interpret teh game world. They react to triggers and game state such as water leaking out of an empty bucket, and the quality of water. This project forms a simple treasure hunt with multiple options. The main feature is to allow the LLM to control teh NPC dialogue and react to game state.

**Title**
---
<p align="center"><img src="Images/name.jpg" alt="text" width="500"></p>
Info