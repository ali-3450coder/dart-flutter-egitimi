def rename(db, item_id, name):
    db.execute("UPDATE labels SET name = ? WHERE id = ?", (name, item_id))
    db.commit()
