using System.Collections;
using UnityEngine;
using UnityEngine.AI;

[RequireComponent(typeof(NavMeshAgent))]
public class EnemyStressDemo : BMD.CharacterController
{
    static int EnemyCount = 0;
    [SerializeField, Min(0.01f)] private float interval = 1f;

    // All enemies in the stress-test scene share the same baked NavMesh.
    static NavMeshTriangulation mesh;
    NavMeshAgent agent;

    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
    static void ClearMeshCache()
    {
        mesh = default;
    }

    void OnEnable()
    {
        EnemyCount++;
    }
    void OnDisable()
    {
        EnemyCount--;
    }
 
    void SetupAgent()
    {

        agent = GetComponent<NavMeshAgent>();

        // Manual movement mode: agent does NOT move or rotate the transform
        agent.updatePosition = false;
        agent.updateRotation = false;
        agent.updateUpAxis = true; // keep this true for normal humanoids

        StartCoroutine(MoveToNavMesh());

        agent.nextPosition = transform.position;
    }
    IEnumerator MoveToNavMesh()
    {
        yield return null;

        // Auto-align agent to navmesh height
        if (NavMesh.SamplePosition(transform.position, out NavMeshHit hit, 2f, NavMesh.AllAreas))
        {
            agent.Warp(hit.position);
            agent.nextPosition = transform.position;
        }
        else
        {
            Debug.LogError($"{name}: Could not find navmesh under enemy {name}!", this);
        }
    }

    protected override void Start()
    {
        base.Start();

        SetupAgent();

        StartCoroutine(Wander());
    }

    private IEnumerator Wander()
    {
        // We randomise the initail delay so that all agents are staggered
        float initialDelay = Mathf.Max(0.01f, interval);
        WaitForSeconds wanderCheckWait = new(initialDelay);

        yield return new WaitForSeconds(Random.Range(0f, initialDelay));

        while (true)
        {
            if (isActiveAndEnabled && agent.isActiveAndEnabled && agent.isOnNavMesh && !agent.pathPending)
            {
                if (!agent.hasPath || agent.pathStatus != NavMeshPathStatus.PathComplete ||
                    HasReachedDestination())
                {
                    ChooseDestination();
                }
            }

            yield return wanderCheckWait;
        }
    }

    private void ChooseDestination()
    {
        if (!agent.isOnNavMesh)
        {
            Debug.LogWarning($"{name}: NavMeshAgent is not on a NavMesh. Cannot MoveTo().", this);
            return;
        }

        if (mesh.indices == null || mesh.indices.Length == 0) mesh = NavMesh.CalculateTriangulation();

        int triangleCount = mesh.indices.Length / 3;
        if (triangleCount == 0) return;

        int i = Random.Range(0, triangleCount) * 3;
        Vector3 a = mesh.vertices[mesh.indices[i]];
        Vector3 b = mesh.vertices[mesh.indices[i + 1]];
        Vector3 c = mesh.vertices[mesh.indices[i + 2]];

        float u = Random.value;
        float v = Random.value;
        if (u + v > 1f)
        {
            u = 1f - u;
            v = 1f - v;
        }
        
        bool success = agent.SetDestination(a + u * (b - a) + v * (c - a));
        if (success) agent.isStopped = false;
    }


    protected override void FixedUpdate()
    {
        moveDirection = Vector3.zero;

        if (agent != null && agent.isActiveAndEnabled && agent.isOnNavMesh &&
            !agent.pathPending && agent.hasPath && !HasReachedDestination() &&
            agent.speed > 0f)
        {
            Vector3 steering = agent.desiredVelocity;
            steering.y = 0f;
            moveDirection = Vector3.ClampMagnitude(steering / agent.speed, 1f);
        }

        base.FixedUpdate();
    }

    public bool HasReachedDestination()
    {
        if (agent.pathPending) return false;

        // remainingDistance is valid even when updatePosition=false (it uses internal nextPosition)
        return agent.hasPath && agent.remainingDistance <= agent.stoppingDistance;
    }

    private void LateUpdate()
    {
        if (agent.isActiveAndEnabled && agent.isOnNavMesh) agent.nextPosition = transform.position;
    }
}
