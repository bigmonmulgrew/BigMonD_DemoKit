using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;

namespace Utils
{


    public class MeshGenerator : MonoBehaviour
    {
        const int SEGMENTS_PER_FACE = 32;
        public class OpeningDirections
        {
            public bool forward = true;
            public bool back;
            public bool left;
            public bool right;
            public bool up;
            public bool down;
        }
        public static Mesh GenerateSphere(float radius, float openingWidth, float openingHeight, OpeningDirections directions)
        {
            if (radius <= 0f)                   throw new System.ArgumentOutOfRangeException(nameof(radius), "Radius must be greater than zero.");
            if (SEGMENTS_PER_FACE < 1)          throw new System.ArgumentOutOfRangeException(nameof(SEGMENTS_PER_FACE), "Segments per face must be at least 1.");
            
            if (openingWidth < 0f 
                || openingHeight < 0f)          throw new System.ArgumentOutOfRangeException("Opening dimensions cannot be negative.");
            
            if (openingWidth > 2f * radius 
                || openingHeight > 2f * radius) throw new System.ArgumentOutOfRangeException("Opening dimensions must fit within the cube face (at most 2 × radius).");

            var vertices  = new List<Vector3>();
            var normals   = new List<Vector3>();
            var uvs       = new List<Vector2>();
            var triangles = new List<int>();

            AddFace(Vector3.right,   directions.right,   radius, openingWidth, openingHeight, vertices, normals, uvs, triangles);
            AddFace(Vector3.left,    directions.left,    radius, openingWidth, openingHeight, vertices, normals, uvs, triangles);
            AddFace(Vector3.up,      directions.up,      radius, openingWidth, openingHeight, vertices, normals, uvs, triangles);
            AddFace(Vector3.down,    directions.down,    radius, openingWidth, openingHeight, vertices, normals, uvs, triangles);
            AddFace(Vector3.forward, directions.forward, radius, openingWidth, openingHeight, vertices, normals, uvs, triangles);
            AddFace(Vector3.back,    directions.back,    radius, openingWidth, openingHeight, vertices, normals, uvs, triangles);

            var mesh = new Mesh { name = "Cube Sphere" };
            if (vertices.Count > 65535) mesh.indexFormat = IndexFormat.UInt32;
            mesh.SetVertices(vertices);
            mesh.SetNormals(normals);
            mesh.SetUVs(0, uvs);
            mesh.SetTriangles(triangles, 0);
            mesh.RecalculateBounds();
            return mesh;
        }
        private static void AddFace(
        Vector3 facingDirection, bool hasOpening,
        float radius, float openingWidth, float openingHeight,
        List<Vector3> vertices, List<Vector3> normals, List<Vector2> uvs, List<int> triangles)
        {
            (Vector3 axisU, Vector3 axisV) = GetUVAxis(facingDirection);
            

            float halfOpeningU = openingWidth / (2f * radius);
            float halfOpeningV = openingHeight / (2f * radius);
            List<float> us = MakeCoordinates(hasOpening ? -halfOpeningU : 0f, hasOpening ? halfOpeningU : 0f, hasOpening && openingWidth > 0f);
            List<float> vs = MakeCoordinates(hasOpening ? -halfOpeningV : 0f, hasOpening ? halfOpeningV : 0f, hasOpening && openingHeight > 0f);

            int firstVertex = vertices.Count;
            int columns = us.Count;
            for (int y = 0; y < vs.Count; y++)
            {
                for (int x = 0; x < us.Count; x++)
                {
                    Vector3 cubePoint = facingDirection + axisU * us[x] + axisV * vs[y];
                    Vector3 normal = cubePoint.normalized;
                    vertices.Add(normal * radius);
                    normals.Add(-normal);   // Negative normal since we want to draw on the inside face
                    uvs.Add(new Vector2((us[x] + 1f) * 0.5f, (vs[y] + 1f) * 0.5f));
                }
            }

            for (int y = 0; y < vs.Count - 1; y++)
            {
                for (int x = 0; x < us.Count - 1; x++)
                {
                    float centerU = (us[x] + us[x + 1]) * 0.5f;
                    float centerV = (vs[y] + vs[y + 1]) * 0.5f;
                    bool insideOpening = hasOpening && openingWidth > 0f && openingHeight > 0f
                        && centerU > -halfOpeningU && centerU < halfOpeningU
                        && centerV > -halfOpeningV && centerV < halfOpeningV;
                    if (insideOpening) continue;

                    int a = firstVertex + y * columns + x;
                    int b = a + 1;
                    int d = a + columns;
                    int c = d + 1;
                    // axisU × axisV points in from this face, so this winding is inward
                    triangles.Add(a); triangles.Add(c); triangles.Add(b);
                    triangles.Add(a); triangles.Add(d); triangles.Add(c);
                }
            }
        }

        static (Vector3, Vector3) GetUVAxis(Vector3 normal)
        {
            if (normal.x != 0f) return (Vector3.up * Mathf.Sign(normal.x), Vector3.forward);

            if (normal.y != 0f) return (Vector3.forward * Mathf.Sign(normal.y), Vector3.right);

            if (normal.z != 0f) return (Vector3.right * Mathf.Sign(normal.z), Vector3.up);

            throw new ArgumentException("Normal must be a nonzero axis vector.");
        }

        static List<float> MakeCoordinates(float openingMin, float openingMax, bool insertOpeningEdges)
        {
            var values = new List<float>(SEGMENTS_PER_FACE + 3);
            for (int i = 0; i <= SEGMENTS_PER_FACE; i++) values.Add(-1f + 2f * i / SEGMENTS_PER_FACE);
            if (insertOpeningEdges)
            {
                values.Add(openingMin);
                values.Add(openingMax);
            }
            values.Sort();
            for (int i = values.Count - 1; i > 0; i--)
            {
                if (Mathf.Abs(values[i] - values[i - 1]) < 0.000001f) values.RemoveAt(i);
            }
            return values;
        }

        
    }
}