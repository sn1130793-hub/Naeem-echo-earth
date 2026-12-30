using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.AI;
using UnityEngine.SceneManagement;
using EchoEarth;

public static class EchoEarthProjectBuilder
{
    [MenuItem("ECHO EARTH/Build Starter Scene")]
    public static void Build()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
        var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
        ground.name = "World_Ground";
        ground.transform.localScale = new Vector3(20,1,20);
        ground.GetComponent<Renderer>().sharedMaterial = MakeMaterial("Ground_Moss", new Color(.16f,.22f,.17f), .9f);
        var city = new GameObject("Abandoned_City");
        var builder = city.AddComponent<AbandonedCityBuilder>();
        builder.Generate();

        var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Player_Survivor";
        player.tag = "Player";
        player.transform.position = new Vector3(0,1,0);
        Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
        player.AddComponent<CharacterController>();
        player.AddComponent<SurvivorHealth>();
        player.AddComponent<InventorySystem>();
        player.AddComponent<PCInputProvider>();
        var router = player.AddComponent<InputRouter>();
        var routerSO = new SerializedObject(router);
        routerSO.FindProperty("pc").objectReferenceValue = player.GetComponent<PCInputProvider>();
        routerSO.ApplyModifiedPropertiesWithoutUndo();
        var motor = player.AddComponent<SurvivorMotor>();
        var motorSO = new SerializedObject(motor);
        motorSO.FindProperty("input").objectReferenceValue = router;
        motorSO.ApplyModifiedPropertiesWithoutUndo();
        player.GetComponent<Renderer>().sharedMaterial = MakeMaterial("Survivor_Prototype", new Color(.18f,.28f,.24f), .65f);

        var cam = Camera.main;
        if (cam != null) {
            cam.transform.position = new Vector3(0,4,-7);
            cam.transform.LookAt(player.transform.position + Vector3.up);
            var rig = cam.gameObject.AddComponent<ThirdPersonCameraRig>();
            var so = new SerializedObject(rig);
            so.FindProperty("target").objectReferenceValue = player.transform;
            so.ApplyModifiedPropertiesWithoutUndo();
        }

        var light = GameObject.Find("Directional Light");
        if (light != null) {
            light.transform.rotation = Quaternion.Euler(45,-35,0);
            light.GetComponent<Light>().shadows = LightShadows.Soft;
        }
        var manager = new GameObject("Echo_Game_Manager");
        manager.AddComponent<GameBootstrap>();
        var spawner = new GameObject("Zombie_Wave_Spawner");
        spawner.AddComponent<EchoWaveSpawner>();

        EditorSceneManager.SaveScene(scene, "Assets/Scenes/EchoEarth_Prototype.unity");
        AssetDatabase.SaveAssets();
        Debug.Log("ECHO EARTH starter scene created. Bake a NavMesh before testing ZombieAI.");
    }

    static Material MakeMaterial(string name, Color color, float smoothness)
    {
        var shader = Shader.Find("Universal Render Pipeline/Lit");
        if (shader == null) shader = Shader.Find("Standard");
        var mat = new Material(shader) { name = name, color = color };
        if (mat.HasProperty("_Smoothness")) mat.SetFloat("_Smoothness", smoothness);
        AssetDatabase.CreateAsset(mat, "Assets/Materials/" + name + ".mat");
        return mat;
    }
}