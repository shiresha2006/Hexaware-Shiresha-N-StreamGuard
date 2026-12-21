use hospitalDB;

db.createCollection("clinical_notes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["visitId", "patientId", "diagnosis", "notes"],
      properties: {
        visitId: { bsonType: "int" },
        patientId: { bsonType: "int" },
        diagnosis: { bsonType: "string" },
        notes: { bsonType: "string" }
      }
    }
  }
});

// Two different document shapes in the same collection
db.clinical_notes.insertMany([
  // Shape 1: vitals + follow-up
  {
    visitId: 1,
    patientId: 1,
    diagnosis: "Hypertension",
    notes: "BP slightly elevated; reduce sodium.",
    vitals: { bp: "145/92", pulse: 78 },
    followUpDays: 14
  },
  // Shape 2: lab results + imaging array
  {
    visitId: 3,
    patientId: 3,
    diagnosis: "Knee Sprain",
    notes: "Mild swelling, no fracture seen.",
    imaging: ["X-Ray Left Knee"],
    physiotherapySessions: 6
  }
]);

// Query by diagnosis
db.clinical_notes.find({ diagnosis: "Hypertension" }).pretty();