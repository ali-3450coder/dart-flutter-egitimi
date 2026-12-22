def rename(db, item_id, name):
    with db:
        db.execute("UPDATE labels SET name = ? WHERE id = ?", (name, item_id))
        db.execute("INSERT INTO changes (label_id) VALUES (?)", (item_id,))
