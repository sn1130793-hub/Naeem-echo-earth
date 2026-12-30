using UnityEngine;
[CreateAssetMenu(menuName="ECHO EARTH/Item Definition")]
public sealed class ItemDefinition : ScriptableObject { public string itemId; public string displayName; [TextArea] public string description; public Sprite icon; public GameObject worldPrefab; public bool consumable; public int stackLimit=99; }