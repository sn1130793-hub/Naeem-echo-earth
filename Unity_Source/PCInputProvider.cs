using UnityEngine;
public sealed class PCInputProvider : MonoBehaviour {
 public PlayerInputState Read(){ return new PlayerInputState { Move=new Vector2(Input.GetAxisRaw("Horizontal"),Input.GetAxisRaw("Vertical")).normalized, Look=new Vector2(Input.GetAxis("Mouse X"),Input.GetAxis("Mouse Y")), Sprint=Input.GetKey(KeyCode.LeftShift), Fire=Input.GetMouseButton(0), Reload=Input.GetKeyDown(KeyCode.R), Interact=Input.GetKeyDown(KeyCode.E), Jump=Input.GetButtonDown("Jump") }; }
}