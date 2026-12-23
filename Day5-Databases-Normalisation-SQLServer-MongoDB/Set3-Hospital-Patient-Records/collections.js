// Day5 | Shakthi | Adapted practice assignment
// Day 5 - Set 3: Variable-Structure Clinical Notes in MongoDB 8.0 (mongosh)

db = db.getSiblingDB("hospital_records_db");

// Create clinical_notes collection with $jsonSchema validation allowing variable optional fields
db.createCollection("clinical_notes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["visit_id", "patient_id", "diagnosis", "recorded_at"],
      properties: {
        visit_id: { bsonType: "int" },
        patient_id: { bsonType: "int" },
        diagnosis: { bsonType: "string" },
        recorded_at: { bsonType: "date" }
      },
      additionalProperties: true
    }
  }
});

// Insert documents of two different shapes
db.clinical_notes.insertMany([
  {
    // Shape 1: Outpatient cardiology note with vitals & medication
    visit_id: NumberInt(1),
    patient_id: NumberInt(1),
    diagnosis: "Mild Hypertension",
    vitals: { bp: "138/88", pulse: NumberInt(76) },
    medications: ["Amlodipine 5mg"],
    recorded_at: new Date("2026-10-05T10:30:00Z")
  },
  {
    // Shape 2: Orthopedic physiotherapy note with imaging & exercises
    visit_id: NumberInt(2),
    patient_id: NumberInt(2),
    diagnosis: "Knee Sprain",
    xray_findings: "No fracture; mild soft-tissue swelling",
    rehab_plan: ["Ice pack 15 mins", "Quad stretches"],
    follow_up_weeks: NumberInt(2),
    recorded_at: new Date("2026-10-12T15:00:00Z")
  }
]);

// Query by diagnosis
print("=== Clinical notes matching 'Mild Hypertension' ===");
printjson(db.clinical_notes.find({ diagnosis: "Mild Hypertension" }).toArray());
