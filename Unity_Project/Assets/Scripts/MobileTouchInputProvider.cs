using UnityEngine;
public sealed class MobileTouchInputProvider : MonoBehaviour {
 public Vector2 Move {get;set;} public Vector2 Look {get;set;} public bool Fire {get;set;} public bool Sprint {get;set;} public bool Interact {get;set;}
 public PlayerInputState Read()=>new PlayerInputState{Move=Move,Look=Look,Fire=Fire,Sprint=Sprint,Interact=Interact};
}