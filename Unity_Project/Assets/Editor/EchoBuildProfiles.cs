using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class EchoBuildProfiles
{
    [MenuItem("ECHO EARTH/Build/Windows 64-bit")]
    public static void BuildWindows()
    {
        Build("Builds/Windows/EchoEarth.exe", BuildTarget.StandaloneWindows64);
    }

    [MenuItem("ECHO EARTH/Build/Android")]
    public static void BuildAndroid()
    {
        if (!EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android))
        {
            Debug.LogError("Could not switch to Android. Install Android Build Support (SDK, NDK and OpenJDK) in Unity Hub.");
            return;
        }
        Build("Builds/Android/EchoEarth.apk", BuildTarget.Android);
    }

    static void Build(string output, BuildTarget target)
    {
        const string scene = "Assets/Scenes/EchoEarth_Prototype.unity";
        if (!File.Exists(scene))
        {
            Debug.LogError("Starter scene missing. Run ECHO EARTH → Build Starter Scene first.");
            return;
        }
        Directory.CreateDirectory(Path.GetDirectoryName(output));
        var options = new BuildPlayerOptions
        {
            scenes = new[] { scene },
            locationPathName = output,
            target = target,
            options = BuildOptions.None
        };
        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result == BuildResult.Succeeded)
            Debug.Log("ECHO EARTH build succeeded: " + output + " (" + report.summary.totalSize + " bytes)");
        else
            Debug.LogError("ECHO EARTH build failed: " + report.summary.result);
    }
}