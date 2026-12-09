using UnityEngine;
using BMD.DataTypes;
public class MinMaxValueDemo : MonoBehaviour
{
    [SerializeField] IntRange intExample;
    [SerializeField] FloatRange floatExample;
    [SerializeField] Vector2Range vector2Example;
    [SerializeField] Vector3Range vector3Example;

    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {
        Debug.Log($"Int Example: 5 is between intExample: {intExample.Contains(5)}");
        Debug.Log($"Float Example: 2.41f is between floatExample: {floatExample.Contains(2.41f)}");

        Debug.Log($"Vector2 Example: (5,5) is between vector2Example: {vector2Example.Contains(new(5, 5))}");

        Debug.Log($"Vector3 Example: (5,5,5) is between vector3Example: {vector3Example.Contains(new(5, 5,5))}");
    }

    // Update is called once per frame
    void Update()
    {
        
    }
}
