using UnityEditor.XR.LegacyInputHelpers;
using UnityEngine;
using UnityEngine.SpatialTracking;
using Utils;

[RequireComponent(typeof(Camera))]
public class XRCameraConverter : MonoBehaviour
{ 
    enum ViewStyle
    {
        BigScreenTV = 0,
        PassthroughTV = 1,
        FullVRView = 2,
        ExperimentalOmiscreen = 3

    }

    const string ENVIRONMENTAL_ANCHOR_NAME = "Environmental Anchor";
    

    [SerializeField] bool lauchInXRMode;
    [Tooltip("" +
        "Big Screen TV: provides a static VR environment with a large viewing window simulating a large cinema screen.\n\n" +
        "Passthrough TV: provides a passthrough environment with a large viewing window simulating a large cinema screen.\n\n" +
        "Full VR view: gives full VR support. WARNING, this is the most likely to cause disorientation.\n\n" +
        "Experimental Omniscreen: Provides a VR enviroment intended anchor the user and prevent disorientation, " +
        "but surrounds the user with multiple VR screens. ")]
    [SerializeField] ViewStyle viewStyle;
    
    [SerializeField] float screenDistance = 2;
    [SerializeField] float screenWidth = 4;
    [SerializeField] float screenHeight = 3
        ;
    [SerializeField] Material material;
    #region Cached references
    GameObject cameraOffsetGO;
    CameraOffset cameraOffset;
    GameObject mainXRCamera;
    TrackedPoseDriver trackedPoseDriver;
    #endregion
    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {
        SetupXRCamera();
        AddEnvironmentalAnchor();
    }

    private void AddEnvironmentalAnchor()
    {
        if (!lauchInXRMode) return; // No need for this if not in vr mode
        GameObject sphereObject = new(ENVIRONMENTAL_ANCHOR_NAME);
        
        sphereObject.transform.SetParent(cameraOffsetGO.transform, false);
        sphereObject.transform.localPosition = new(0, cameraOffset.cameraYOffset, 0);
        Mesh mesh;

        switch (viewStyle)
        {
            default:
            case ViewStyle.FullVRView:
                Debug.LogWarning("Full VR view should be used with care due to user disorientation and cybersickness.");
                mesh = new();
                break;
            case ViewStyle.PassthroughTV:
                Debug.LogWarning("Material for pass through not setup, defaulting to BigScreen TV");
                mesh = MeshGenerator.GenerateSphere(2, screenWidth, screenHeight, new());
                break;
            case ViewStyle.BigScreenTV:
                mesh = MeshGenerator.GenerateSphere(2, screenWidth, screenHeight, new());
                break;
            case ViewStyle.ExperimentalOmiscreen:
                mesh = MeshGenerator.GenerateSphere(2, screenWidth, screenHeight, new() { 
                    forward = true, 
                    back    = true,
                    left    = true,
                    right   = true,
                    up      = true,
                    down    = true,
                });
                break;
        }

        if (mesh == null) return;

        sphereObject.AddComponent<MeshFilter>().sharedMesh = mesh;
        MeshRenderer meshRenderer = sphereObject.AddComponent<MeshRenderer>();
        if (material != null) meshRenderer.sharedMaterial = material;
    }

    private void SetupXRCamera()
    {
        if (!lauchInXRMode) return; 

        
        // Build the hierarrchy
        name = $"{name} (XRRig)";
        tag = "Untagged";
        cameraOffsetGO = new("Camera Offset");
        cameraOffsetGO.transform.parent = transform;
        cameraOffsetGO.transform.localPosition = Vector3.zero;

        mainXRCamera = new("Main Camera (XR)");
        mainXRCamera.transform.parent = cameraOffsetGO.transform;
        mainXRCamera.transform.localPosition = Vector3.zero;

        // Create components
        cameraOffset = gameObject.AddComponent<CameraOffset>();
        cameraOffset.cameraFloorOffsetObject = cameraOffsetGO;
        
        Camera oldCamera = GetComponent<Camera>();
        mainXRCamera.AddComponent<Camera>().CopyFrom(oldCamera);
        oldCamera.enabled = false;

        Destroy(GetComponent<AudioListener>());
        mainXRCamera.AddComponent<AudioListener>();
        

        trackedPoseDriver = mainXRCamera.AddComponent<TrackedPoseDriver>();
        
    }

    [ContextMenu("Generate Cube Sphere   (debug)")]
    public void Generate()
    {
#if UNITY_EDITOR
        // Replace the previous generated child and keep this action undoable in the Editor.
        Transform existing = transform.Find(ENVIRONMENTAL_ANCHOR_NAME);
        if (existing != null) UnityEditor.Undo.DestroyObjectImmediate(existing.gameObject);
#endif
        GameObject sphereObject = new(ENVIRONMENTAL_ANCHOR_NAME);
#if UNITY_EDITOR
        UnityEditor.Undo.RegisterCreatedObjectUndo(sphereObject, "Generate Cube Sphere");
#endif
        sphereObject.transform.SetParent(transform, false);
        Mesh mesh;
        try
        {
            mesh = MeshGenerator.GenerateSphere(2, 1.6f, .9f, new());
        }
        catch
        {
#if UNITY_EDITOR
            UnityEditor.Undo.DestroyObjectImmediate(sphereObject);
#else
            Destroy(sphereObject);
#endif
            throw;
        }

        sphereObject.AddComponent<MeshFilter>().sharedMesh = mesh;
        MeshRenderer meshRenderer = sphereObject.AddComponent<MeshRenderer>();
        if (material != null) meshRenderer.sharedMaterial = material;
    }

}
