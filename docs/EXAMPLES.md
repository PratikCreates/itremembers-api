# ItRemembers Examples

## Demo Inbox Seed

### Request
`POST /inbox/demo-seed?user_id=demo-user&environment_id=personal-env`

### Response
```json
{
  "items": [
    {
      "id": "inbox-1",
      "user_id": "demo-user",
      "environment_id": "personal-env",
      "kind": "alert",
      "title": "Philips internship alert",
      "summary": "Gmail email matched your CS eligibility filter and includes a Friday deadline.",
      "source_type": "gmail",
      "metadata": {
        "company": "Philips",
        "deadline": "2026-03-27T17:00:00+05:30",
        "salary": "12 LPA",
        "link": "https://example.com/apply"
      }
    },
    {
      "id": "inbox-2",
      "user_id": "demo-user",
      "environment_id": "personal-env",
      "kind": "approval",
      "title": "Create reminder for internship deadline",
      "summary": "Schedule a reminder today at 7:00 PM for the Philips application cutoff.",
      "source_type": "system",
      "metadata": {
        "proposed_action": "create_reminder",
        "target_deadline": "2026-03-27T17:00:00+05:30"
      }
    }
  ]
}
```

## Create Smart Memory Item

### Request
`POST /memory/items`

```json
{
  "user_id": "demo-user",
  "environment_id": "personal-env",
  "source_type": "smart_note",
  "title": "Scholarship deadline",
  "subtitle": "Recovered from notes",
  "body": "Submit the scholarship application before Friday evening.",
  "metadata": {
    "origin": "smart-note-sheet"
  }
}
```

## Search Memory

### Request
`GET /memory/search?user_id=demo-user&environment_id=personal-env&query=scholarship`

### Response shape
```json
{
  "items": [
    {
      "id": "memory-1",
      "source_type": "smart_note",
      "title": "Scholarship deadline",
      "subtitle": "Recovered from notes",
      "body": "Submit the scholarship application before Friday evening.",
      "score": 9.5,
      "snippet": "Submit the scholarship application before Friday evening."
    }
  ]
}
```

## Chat Ask

### Request
`POST /chat/ask`

```json
{
  "query": "What deadline am I missing?",
  "user_id": "demo-user",
  "environment_id": "personal-env"
}
```

### Expected behavior
- retrieve top memory hits
- optionally synthesize a short answer through the Nebius fast model
- return citations and suggested actions
