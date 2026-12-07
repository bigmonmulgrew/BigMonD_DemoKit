using UnityEngine;
using UnityEngine.AI;

public class EnemySpawner : MonoBehaviour
{
    [SerializeField] GameObject enemyPrefab;
    [SerializeField, Min(0)] int count = 5;

    private void Start()
    {
        CreateEnemies();
    }
    void CreateEnemies()
    {
        if (count <= 0) return;

        if (enemyPrefab == null)
        {
            Debug.LogWarning("Assign an enemy prefab to the spawner.", this);
            return;
        }

        var mesh = NavMesh.CalculateTriangulation();
        int triangleCount = mesh.indices.Length / 3;

        if (triangleCount == 0)
        {
            Debug.LogWarning("The spawner couldn't find a NavMesh.", this);
            return;
        }

        for (int i = 0; i < count; i++)
        {
            

            // Choose a random triangle
            int index = Random.Range(0, triangleCount) * 3;

            //Select the vertices of the triangle
            Vector3 a = mesh.vertices[mesh.indices[index]];
            Vector3 b = mesh.vertices[mesh.indices[index + 1]];
            Vector3 c = mesh.vertices[mesh.indices[index + 2]];

            // Pick a random point inside the chosen triangle.
            float u = Random.value;
            float v = Random.value;
            if (u + v > 1f)
            {
                u = 1f - u;
                v = 1f - v;
            }

            Vector3 position = a + u * (b - a) + v * (c - a);
            Instantiate(enemyPrefab, position, Quaternion.identity, transform);
        }
    }
}