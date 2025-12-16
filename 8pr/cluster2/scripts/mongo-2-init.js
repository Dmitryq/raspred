db = db.getSiblingDB("admin");
db.createUser({
  user: "user2",
  pwd: "user2",
  roles: [ { role: "readWrite", db: "db2" } ]
});
db.createUser({
  user: "user1",
  pwd: "user1",
  roles: [
    { role: "read", db: "db2" },
  ]
});

db = db.getSiblingDB("db2");
db.data.insertMany([
  { name: "test3", value: Math.random() },
  { name: "test4", value: Math.random() }
]);
