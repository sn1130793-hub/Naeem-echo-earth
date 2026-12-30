using UnityEngine;
public sealed class EchoAudioEmitter : MonoBehaviour {
 [SerializeField] AudioSource source; [SerializeField] AudioClip[] footsteps,impacts,ambience;
 public void PlayFootstep(){PlayRandom(footsteps);} public void PlayImpact(){PlayRandom(impacts);} public void PlayAmbience(){if(source&&ambience.Length>0){source.clip=ambience[Random.Range(0,ambience.Length)];source.loop=true;source.Play();}}
 void PlayRandom(AudioClip[] clips){if(source&&clips!=null&&clips.Length>0)source.PlayOneShot(clips[Random.Range(0,clips.Length)]);}
}